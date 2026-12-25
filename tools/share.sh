#!/bin/bash
# Gives an uploaded build to the group External testers and asks Apple for the beta review that belongs to it.
#   bash tools/share.sh 202612241331      share it
#   bash tools/share.sh 202612241331 look only say which groups have it
# Works in one Safari window of its own, where the owner is already signed in to App Store Connect. No key, no password.
# The words for "What to Test" come from content/whats-new.json. Nothing is released in the App Store by this.
set -eu
cd "$(dirname "$0")/.."
no=${1:?build number}; how=${2:-share}
base=https://appstoreconnect.apple.com/teams/56865be1-299c-4af4-a495-c69af24758c2/apps/6851138736/testflight/ios
mark=share$RANDOM
js(){ osascript - "$mark" "$1" <<'A'
on run argv
tell application "Safari"
repeat with w in windows
repeat with t in tabs of w
if (URL of t) contains (item 1 of argv) then return (do JavaScript (item 2 of argv) in t)
end repeat
end repeat
end tell
return "NO TAB"
end run
A
}
go(){ osascript - "$mark" "$1" <<'A' >/dev/null
on run argv
tell application "Safari"
repeat with w in windows
repeat with t in tabs of w
if (URL of t) contains (item 1 of argv) then
set URL of t to (item 2 of argv)
return
end if
end repeat
end repeat
make new document with properties {URL:(item 2 of argv)}
end tell
end run
A
}
# Asks the page the same question until it has an answer. The page draws itself slowly.
till(){ n=0; while [ $n -lt ${3:-40} ]; do got=$(js "$2"); case "$got" in ""|"missing value"|"NO TAB") sleep 1;; *) echo "$got"; return 0;; esac; n=$((n+1)); done; echo "STOPPED: $1" >&2; js 'document.body.innerText.slice(0,900)' >&2; return 1; }
press(){ echo "(()=>{const b=[...document.querySelectorAll('button')].filter(b=>b.innerText.trim()==='$1'&&!b.disabled).pop();if(!b)return '';b.click();return 'pressed $1'})()"; }
# The list of groups says 0 until it has been fetched, so "not shared" is only believed after a while.
groups(){ till "the page of the build did not open" "(()=>/Groups? \\(\\d+\\)/.test(document.body.innerText)?'open':'')()" >/dev/null
 n=0; while [ $n -lt 15 ]; do case "$(js "(()=>/Groups? \\(\\d[\\s\\S]*External testers[\\s\\S]*Individual Testers/.test(document.body.innerText)?'yes':'no')()")" in yes) echo "External testers has it"; return 0;; esac; sleep 1; n=$((n+1)); done; echo "not shared yet"; }
# Its own page is closed again, and nothing else.
shut(){ osascript - "$1" <<'A' >/dev/null 2>&1 || true
on run argv
tell application "Safari"
repeat with i from (count of windows) to 1 by -1
repeat with j from (count of tabs of window i) to 1 by -1
if (URL of tab j of window i) contains (item 1 of argv) then close tab j of window i
end repeat
end repeat
end tell
end run
A
}
trap 'shut "$mark"' EXIT
go "$base?fresh=$mark"
link=$(till "build $no is not in the list yet" "(()=>{const a=[...document.querySelectorAll('a')].find(a=>a.innerText.includes('$no'));return a?a.href.split('?')[0]:''})()" 60)
go "$link?fresh=$mark"
now=$(groups)
echo "$no: $now"
case "$now" in *"has it") exit 0;; esac
[ "$how" = look ] && exit 0
till "no Add Group button" "(()=>{const b=[...document.querySelectorAll('button')].find(b=>/^Add Groups?\$/.test(b.innerText.trim())||/add group/i.test(b.getAttribute('aria-label')||''));if(!b)return '';b.click();return 'pressed Add Group'})()"
till "the group is not in the box" "(()=>{const c=[...document.querySelectorAll('input[type=checkbox]')].find(c=>{let e=c;for(let i=0;i<6&&e;i++,e=e.parentElement)if(/External testers/.test(e.innerText||''))return !/Internal/.test(e.innerText);return false});if(!c)return '';if(!c.checked)c.click();return 'chose External testers'})()"
till "Next did not open" "$(press Next)"
words(){ python3 -c "import json,sys;print(json.dumps(json.load(open('content/whats-new.json'))[sys.argv[1]]))" "$1"; }
fill(){ echo "(()=>{const e=document.getElementById('localizations[$1].whatsNew');if(!e)return '';e.focus();const r=document.createRange();r.selectNodeContents(e);const s=getSelection();s.removeAllRanges();s.addRange(r);document.execCommand('insertText',false,$2);return e.innerText.trim().length>20?'wrote $1':''})()"; }
till "no box for the Norwegian words" "$(fill no "$(words no)")"
till "no English tab" "(()=>{const b=[...document.querySelectorAll('button,a,[role=tab]')].find(b=>/^English \\(U\\.S\\.\\)/.test(b.innerText.trim()));if(!b)return document.getElementById('localizations[en-us].whatsNew')?'English is open':'';b.click();return 'English'})()"
till "no box for the English words" "$(fill en-us "$(words en)")"
sleep 1
till "Submit for Review is not ready" "$(press 'Submit for Review')"
sleep 6
go "$link?fresh=$mark"
sleep 4
now=$(groups)
echo "$no: $now"
case "$now" in *"has it") exit 0;; esac
exit 1
