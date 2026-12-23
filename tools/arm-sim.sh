set -eu
base="$PWD"
cd .local
if [ ! -d godot-4.5.1-stable ]; then
 curl -fsSL https://codeload.github.com/godotengine/godot/tar.gz/refs/tags/4.5.1-stable -o source.tgz
 tar xzf source.tgz
fi
cd godot-4.5.1-stable
uvx --from scons==4.9.1 scons -j4 platform=ios arch=arm64 target=template_debug simulator=yes optimize=none debug_symbols=no modules_enabled_by_default=no module_gdscript_enabled=yes module_text_server_fb_enabled=yes module_freetype_enabled=yes module_svg_enabled=yes module_jpg_enabled=yes module_webp_enabled=yes module_mbedtls_enabled=yes module_regex_enabled=yes module_noise_enabled=yes module_basis_universal_enabled=yes module_godot_physics_3d_enabled=yes module_godot_physics_2d_enabled=yes
cp bin/*simulator*.a "$base/builds/ios/PawHarbor.xcframework/ios-arm64_x86_64-simulator/libgodot.a"
