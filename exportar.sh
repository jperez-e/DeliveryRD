#!/usr/bin/env bash
# Exporta el APK firmado y la versión de Windows. Uso: ./exportar.sh
# La firma vive en signing/ (fuera de Git). Sin ella no se pueden publicar actualizaciones: haz copia.
set -e
cd "$(dirname "$0")"
G=toolchain/godot/Godot_v4.7.2-stable_win64_console.exe
JDK="${JDK:-C:/Program Files/Android/openjdk/jdk-21.0.8}"
SDK="${SDK:-$(cygpath -m "$LOCALAPPDATA")/Android/Sdk}"
CFG=toolchain/godot/editor_data/editor_settings-4.7.tres
sed -i '/^export\/android\/\(java\|android\)_sdk_path/d' "$CFG"
printf 'export/android/java_sdk_path = "%s"\nexport/android/android_sdk_path = "%s"\n' "$JDK" "$SDK" >> "$CFG"
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$(cygpath -m "$PWD/signing/deliveryrd.keystore")"
export GODOT_ANDROID_KEYSTORE_RELEASE_USER=deliveryrd
export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="$(sed -n 's/^password=//p' signing/clave.properties)"
mkdir -p builds/windows
rm -f builds/DeliveryRD.apk builds/windows/DeliveryRD.exe
"$G" --headless --path game --import
"$G" --headless --path game --export-release Android "$(cygpath -m "$PWD/builds/DeliveryRD.apk")"
"$G" --headless --path game --export-release Windows "$(cygpath -m "$PWD/builds/windows/DeliveryRD.exe")"
