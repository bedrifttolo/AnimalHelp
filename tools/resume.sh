set -eu
g=.local/Godot.app/Contents/MacOS/Godot
p=profile=qa-$(uuidgen)
"$g" --headless --path client -s tests/resume.gd -- "$p" choose >.local/first
"$g" --headless --path client -s tests/resume.gd -- "$p" >.local/second
tail -1 .local/first
diff <(tail -1 .local/first) <(tail -1 .local/second)
