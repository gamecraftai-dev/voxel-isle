#!/usr/bin/env bash
# Builds the signed release APK (arm64-v8a + armeabi-v7a) and writes the SHA-256 file.
# Needs: Godot 4.7.2 stable + matching export templates, JDK 17, Android SDK (build-tools 35.0.1, platform 35),
# and the three GODOT_ANDROID_KEYSTORE_RELEASE_* environment variables (keystore is never committed).
set -euo pipefail
GODOT="${GODOT:-godot}"
VERSION="$(sed -n 's/^config\/version="\(.*\)"/\1/p' project.godot)"
OUT="builds/voxel-isle-${VERSION}.apk"
mkdir -p builds
"$GODOT" --headless --path . --export-release "Android APK" "$OUT"
rm -f "${OUT}.idsig"
( cd builds && sha256sum "voxel-isle-${VERSION}.apk" > "voxel-isle-${VERSION}.apk.sha256" && cat "voxel-isle-${VERSION}.apk.sha256" )
