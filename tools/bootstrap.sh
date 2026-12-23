set -eu
mkdir -p .local
cd .local
url=https://github.com/godotengine/godot-builds/releases/download/4.5.1-stable
curl -fsSL --retry 5 --retry-all-errors "$url/SHA512-SUMS.txt" -o sums
fetch(){
 f=Godot_v4.5.1-stable_$1
 test -f "$f" || curl -fLsS --retry 5 --retry-all-errors "$url/$f" -o "$f"
 grep " $f$" sums | shasum -a 512 -c -
}
fetch macos.universal.zip
unzip -qo Godot_v4.5.1-stable_macos.universal.zip
touch Godot.app/Contents/MacOS/_sc_
fetch export_templates.tpz
d=editor_data/export_templates
mkdir -p "$d"
unzip -qo Godot_v4.5.1-stable_export_templates.tpz 'templates/android*' 'templates/ios.zip' -d "$d"
mkdir -p "$d/4.5.1.stable"
cp -R "$d/templates/." "$d/4.5.1.stable"
