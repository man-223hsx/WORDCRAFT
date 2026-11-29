#!/data/data/com.termux/files/usr/bin/bash

set -euo pipefail

ROOT="$HOME/artcraft-android"
SOURCE="$ROOT/source/wordcraft"

export ANDROID_HOME="$HOME/android-sdk"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export CRAFT_I18N_DIR="$ROOT/source/craft-i18n"
export CARGO_TARGET_DIR="$ROOT/build/wordcraft/target"

export CARGO_PROFILE_RELEASE_CODEGEN_UNITS=16
export CARGO_PROFILE_RELEASE_LTO=off
export CARGO_PROFILE_RELEASE_OPT_LEVEL=2
export CARGO_PROFILE_RELEASE_STRIP=true
export CARGO_PROFILE_RELEASE_DEBUG=false

echo "=== COMPILANDO WORDCRAFT ==="

cd "$SOURCE"

cargo build --release \
  --target aarch64-linux-android \
  -p wordcraft-android --lib -j 3

echo "=== COPIANDO BIBLIOTECA ==="

cp "$CARGO_TARGET_DIR/aarch64-linux-android/release/libwordcraft_android.so" \
  apps/wordcraft-android/jniLibs/arm64-v8a/

echo "=== GENERANDO APK ==="

cd apps/wordcraft-android/android

bash gradlew --no-daemon \
  -Pandroid.aapt2FromMavenOverride="$PREFIX/bin/aapt2" \
  assembleRelease

echo "=== FIRMANDO APK ==="

cd "$ROOT"
mkdir -p output

TEMP_DIR="$(mktemp -d "$ROOT/output/.wordcraft.XXXXXX")"
trap 'rm -rf "$TEMP_DIR"' EXIT

apksigner sign \
  --ks "$HOME/firmas-apks/wordcraft-release.jks" \
  --ks-key-alias wordcraft \
  --out "$TEMP_DIR/WordCraft.apk" \
  "$SOURCE/apps/wordcraft-android/android/build/outputs/apk/release/wordcraft-android-release-unsigned.apk"

echo "=== VERIFICANDO FIRMA ==="

apksigner verify --verbose "$TEMP_DIR/WordCraft.apk"

mv "$TEMP_DIR/WordCraft.apk" "$ROOT/output/WordCraft.apk"

echo "=== COPIANDO A DESCARGAS ==="

cp "$ROOT/output/WordCraft.apk" "$HOME/storage/downloads/WordCraft.apk"

echo "================================"
echo " WORDCRAFT COMPILADO CORRECTAMENTE"
echo " Archivo: WordCraft.apk"
echo "================================"
