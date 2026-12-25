set -eu
mkdir -p builds/android
unzip -qo .local/editor_data/export_templates/4.5.1.stable/android_source.zip -d builds/android
unzip -qo builds/PawHarbor.apk 'assets/*' -d builds/android
cd builds/android
sed -i '' 's/compileSdk         : 35/compileSdk         : 36/' config.gradle
sed -i '' 's/<supports-screens/<uses-permission android:name="android.permission.INTERNET" \/>\n    <supports-screens/;s/<application$/<application android:usesCleartextTraffic="true"/' AndroidManifest.xml
sed -i '' 's/godot-project-name[^<]*/Paw Rescue/g' res/values*/godot_project_name_string.xml
sed -i '' 's/android:screenOrientation="landscape"/android:screenOrientation="sensorLandscape"/' AndroidManifest.xml
# Local reminders: one small receiver that also wakes after a restart, and the permission the player is asked for.
sed -i '' 's/<supports-screens/<uses-permission android:name="android.permission.POST_NOTIFICATIONS" \/>\n    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" \/>\n    <supports-screens/;s/<\/application>/    <receiver android:name="no.potehavn.harbor.Reminders" android:exported="false">\n        <intent-filter>\n            <action android:name="android.intent.action.BOOT_COMPLETED" \/>\n            <action android:name="android.intent.action.MY_PACKAGE_REPLACED" \/>\n        <\/intent-filter>\n    <\/receiver>\n    <\/application>/' AndroidManifest.xml
# Films: Google's practice app. The app stops at once without this line.
sed -i '' 's|</application>|    <meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="ca-app-pub-3940256099942544~3347511713" />\n    <meta-data android:name="com.google.android.gms.ads.DELAY_APP_MEASUREMENT_INIT" android:value="true" />\n    </application>|' AndroidManifest.xml
mkdir -p src/no/potehavn/harbor
cp ../../mobile/android/*.java src/no/potehavn/harbor/
cp -R ../../mobile/android/res/ res/
# Google's own libraries for sign-in and the shop.
sed -i '' 's|^dependencies {|dependencies {\
    implementation "com.android.billingclient:billing:9.1.0"\
    implementation "com.google.android.gms:play-services-ads:25.6.0"\
    implementation "com.google.android.ump:user-messaging-platform:4.0.0"\
    implementation "androidx.credentials:credentials:1.5.0"\
    implementation "androidx.credentials:credentials-play-services-auth:1.5.0"\
    implementation "com.google.android.libraries.identity.googleid:googleid:1.1.1"|' build.gradle
mkdir -p res/mipmap-nodpi
cp ../../client/art/icon.png res/mipmap-nodpi/paw_harbor.png
sed -i '' 's|@mipmap/icon|@mipmap/paw_harbor|' AndroidManifest.xml
echo 'export_package_name=no.potehavn.harbor' >>gradle.properties
echo "debug_keystore_file=$PWD/../../.local/editor_data/keystores/debug.keystore" >>gradle.properties
echo 'perform_signing=true' >>gradle.properties
echo 'perform_zipalign=true' >>gradle.properties
echo "sdk.dir=$HOME/Library/Android/sdk" >local.properties
chmod +x gradlew
export JAVA_HOME="$HOME/.sdkman/candidates/java/current"
./gradlew --no-daemon --max-workers=2 assembleStandardDebug

for apk in ../PawHarbor.apk build/outputs/apk/standard/debug/android_debug.apk; do
 "$HOME/Library/Android/sdk/build-tools/35.0.0/apksigner" verify --verbose "$apk"
done
