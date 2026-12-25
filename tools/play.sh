#!/bin/bash
# Makes the signed release bundle for Google Play. Uses .env.testflight, the same private test server as TestFlight.
#   bash tools/play.sh key      make the upload key once, in ~/.paw-rescue. Keep a copy of that folder somewhere safe
#   bash tools/play.sh build    builds/play/PawRescue.aab
#   bash tools/play.sh upload   send it to internal testing, never to production
set -euo pipefail
cd "$(dirname "$0")/.."
root="$PWD"; keys="$HOME/.paw-rescue"; out="$root/builds/play"; log=.local/play
export JAVA_HOME="$HOME/.sdkman/candidates/java/current"
export ANDROID_HOME="$HOME/Library/Android/sdk"
case "${1:-}" in
key)
 test ! -f "$keys/upload.jks" || { echo "The key is there already"; exit 0; }
 umask 077; mkdir -p "$keys"
 openssl rand -hex 24 >"$keys/upload.pass"
 "$JAVA_HOME/bin/keytool" -genkeypair -keystore "$keys/upload.jks" -storetype PKCS12 -alias upload -keyalg RSA -keysize 4096 -validity 10000 -dname "CN=Paw Rescue upload" -storepass:file "$keys/upload.pass" -keypass:file "$keys/upload.pass" 2>/dev/null
 echo "PASS upload key made in $keys"
 ;;
build)
 test -f "$keys/upload.jks" || { echo "Run: bash tools/play.sh key"; exit 1; }
 if [ ! -f .local/bundletool/bundletool.jar ]; then # Google's own tool, checked against its published fingerprint
  mkdir -p .local/bundletool
  curl -fsSL -o .local/bundletool/new.jar https://github.com/google/bundletool/releases/download/1.18.3/bundletool-all-1.18.3.jar
  echo "a099cfa1543f55593bc2ed16a70a7c67fe54b1747bb7301f37fdfd6d91028e29  .local/bundletool/new.jar" | shasum -a 256 -c - >/dev/null
  mv .local/bundletool/new.jar .local/bundletool/bundletool.jar
 fi
 free=$(df -m / | tail -1 | awk '{print $4}')
 [ "$free" -gt 1600 ] || { echo "Needs 1.6 GB of free space, this Mac has $free MB"; exit 1; }
 mkdir -p "$out" "$log"
 app="$root/builds/play/app"; pack="$root/builds/play/pack"; mods="$root/builds/play/modules"
 tool(){ "$JAVA_HOME/bin/java" -jar "$root/.local/bundletool/bundletool.jar" "$@"; }
 back(){ env -u MOBILE_ENV python3 "$root/tools/configure_mobile.py" >/dev/null; }
 trap 'cd "$root"; back; rm -rf "$root/builds/play/app" "$root/builds/play/pack" "$root/builds/play/modules" "$root/builds/play/export.apk" "$root/builds/play/export.apk.idsig"' EXIT
 version="$(sed -n 's/^config\/version="\(.*\)"/\1/p' "$root/client/project.godot")"
 code="${VERSION_CODE:-$(( $(date +%s) / 60 ))}"

 # First the app without pictures and models. Those would be copied several times and fill the disk.
 unzip -qo .local/editor_data/export_templates/4.5.1.stable/android_source.zip -x 'libs/debug/*' -d "$app"
 cd "$app"
 sed -i '' 's/compileSdk         : 35/compileSdk         : 36/' config.gradle
 sed -i '' '/assetPacks = /d' build.gradle
 sed -i '' '/assetPackInstallTime/d' settings.gradle
 # The same additions as tools/studio.sh, but no plain http.
 sed -i '' 's/<supports-screens/<uses-permission android:name="android.permission.INTERNET" \/>\n    <uses-permission android:name="android.permission.VIBRATE" \/>\n    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" \/>\n    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" \/>\n    <supports-screens/;s/android:screenOrientation="landscape"/android:screenOrientation="sensorLandscape"/;s/<\/application>/    <receiver android:name="no.potehavn.harbor.Reminders" android:exported="false">\n        <intent-filter>\n            <action android:name="android.intent.action.BOOT_COMPLETED" \/>\n            <action android:name="android.intent.action.MY_PACKAGE_REPLACED" \/>\n        <\/intent-filter>\n    <\/receiver>\n    <\/application>/;s|@mipmap/icon|@mipmap/paw_harbor|' AndroidManifest.xml
 # Children play this, so the app never asks the phone for its advertising number.
 sed -i '' "s|<supports-screens|<uses-permission android:name=\"com.google.android.gms.permission.AD_ID\" tools:node=\"remove\" />\n    <uses-permission android:name=\"android.permission.ACCESS_ADSERVICES_AD_ID\" tools:node=\"remove\" />\n    <uses-permission android:name=\"android.permission.ACCESS_ADSERVICES_ATTRIBUTION\" tools:node=\"remove\" />\n    <uses-permission android:name=\"android.permission.ACCESS_ADSERVICES_TOPICS\" tools:node=\"remove\" />\n    <supports-screens|" AndroidManifest.xml
 ads="$(sed -n 's/^ADMOB_ANDROID_APP_ID=//p' "$root/.env.testflight")"
 sed -i '' "s|</application>|    <meta-data android:name=\"com.google.android.gms.ads.APPLICATION_ID\" android:value=\"${ads:-ca-app-pub-3940256099942544~3347511713}\" />\n    <meta-data android:name=\"com.google.android.gms.ads.DELAY_APP_MEASUREMENT_INIT\" android:value=\"true\" />\n    </application>|" AndroidManifest.xml
 sed -i '' 's/godot-project-name[^<]*/Paw Rescue/g' res/values*/godot_project_name_string.xml
 mkdir -p src/no/potehavn/harbor res/mipmap-nodpi
 cp "$root"/mobile/android/*.java src/no/potehavn/harbor/
 cp -R "$root"/mobile/android/res/ res/
 cp "$root/client/art/icon.png" res/mipmap-nodpi/paw_harbor.png
 sed -i '' 's|^dependencies {|dependencies {\
    implementation "com.android.billingclient:billing:9.1.0"\
    implementation "com.google.android.gms:play-services-ads:25.6.0"\
    implementation "com.google.android.ump:user-messaging-platform:4.0.0"\
    implementation "androidx.credentials:credentials:1.5.0"\
    implementation "androidx.credentials:credentials-play-services-auth:1.5.0"\
    implementation "com.google.android.libraries.identity.googleid:googleid:1.1.1"|' build.gradle
 cat >>gradle.properties <<P
export_package_name=no.potehavn.harbor
export_version_name=$version
export_version_code=$code
export_version_target_sdk=36
export_enabled_abis=arm64-v8a
perform_signing=false
P
 echo "sdk.dir=$ANDROID_HOME" >local.properties
 chmod +x gradlew
 ./gradlew --no-daemon --max-workers=2 bundleStandardRelease >"$root/$log/gradle.log" 2>&1 || { grep -vE "^[[:space:]]+at " "$root/$log/gradle.log" | tail -25; exit 1; }
 mkdir -p "$mods/base"
 tool dump config --bundle "$(ls "$app"/build/outputs/bundle/standardRelease/*.aab)" >"$mods/config.json"
 unzip -qo "$app"/build/outputs/bundle/standardRelease/*.aab 'base/*' -d "$mods"
 cd "$root"; rm -rf "$root/builds/play/app"
 (cd "$mods/base" && zip -qr -0 ../base.zip .); rm -rf "$root/builds/play/modules/base"
 echo "app part ready"

 # Then the game itself, as a pack that Play installs together with the app.
 MOBILE_ENV=.env.testflight python3 tools/configure_mobile.py
 grep -q '^server_url="https://' client/mobile.cfg || { echo "The test build needs an https server"; exit 1; }
 .local/Godot.app/Contents/MacOS/Godot --headless --path client --export-debug Android "$out/export.apk" >"$log/export.log" 2>&1
 back; echo "exported"
 mkdir -p "$pack/manifest"
 cat >"$pack/AndroidManifest.xml" <<P
<manifest xmlns:android="http://schemas.android.com/apk/res/android" xmlns:dist="http://schemas.android.com/apk/distribution" package="no.potehavn.harbor" split="assetPackInstallTime"><dist:module dist:type="asset-pack"><dist:fusing dist:include="true"/><dist:delivery><dist:install-time/></dist:delivery></dist:module></manifest>
P
 "$ANDROID_HOME/build-tools/35.0.0/aapt2" link --proto-format -o "$pack/m.zip" --manifest "$pack/AndroidManifest.xml" -I "$ANDROID_HOME/platforms/android-36/android.jar"
 unzip -qo "$pack/m.zip" AndroidManifest.xml -d "$pack/manifest"; rm "$pack/m.zip" "$pack/AndroidManifest.xml"
 unzip -qo "$out/export.apk" 'assets/*' -d "$pack"; rm "$out/export.apk"
 (cd "$pack" && zip -qr -1 "$mods/assetPackInstallTime.zip" manifest assets); rm -rf "$root/builds/play/pack"
 rm -f "$out/PawRescue.aab"
 tool build-bundle --modules="$mods/base.zip,$mods/assetPackInstallTime.zip" --config="$mods/config.json" --output="$out/PawRescue.aab"
 "$JAVA_HOME/bin/jarsigner" -keystore "$keys/upload.jks" -storepass:file "$keys/upload.pass" -sigalg SHA256withRSA -digestalg SHA-256 "$out/PawRescue.aab" upload >/dev/null
 "$JAVA_HOME/bin/jarsigner" -verify "$out/PawRescue.aab" >/dev/null
 tool validate --bundle="$out/PawRescue.aab" >/dev/null
 ! tool dump manifest --bundle="$out/PawRescue.aab" | grep -qE "AD_ID|ADSERVICES_(TOPICS|ATTRIBUTION)" || { echo "The app asks for the advertising number. Children play this."; exit 1; }
 echo "PASS bundle $version ($code) $(du -h "$out/PawRescue.aab" | cut -f1)"
 ;;
upload) python3 tools/play_upload.py;;
*) sed -n 2,5p "$0";;
esac
