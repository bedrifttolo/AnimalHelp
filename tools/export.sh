set -eu
python3 tools/configure_mobile.py
g=.local/Godot.app/Contents/MacOS/Godot
export JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
export ANDROID_HOME="$HOME/Library/Android/sdk"
export PATH="$JAVA_HOME/bin:$ANDROID_HOME/platform-tools:$PATH"
mkdir -p builds/ios
"$g" --headless --path client --import
cfg=.local/editor_data/editor_settings-4.5.tres
if ! grep -q 'export/android/android_sdk_path =' "$cfg"; then
 sed -i '' "/^\[resource\]/a\\
export/android/android_sdk_path = \"$ANDROID_HOME\"\\
export/android/java_sdk_path = \"$JAVA_HOME\"\\
" "$cfg"
fi
"$g" --headless --path client --export-debug "$1"
