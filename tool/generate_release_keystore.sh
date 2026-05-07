#!/usr/bin/env bash
# Generates the Android upload keystore and key.properties for release builds.
#
# Run once on the machine that will produce signed bundles. The generated
# keystore stays out of git (`android/*.jks` is gitignored) — store the file
# and the password in your team password manager.
#
# Usage:
#   ./tool/generate_release_keystore.sh
#
# Output:
#   android/upload-keystore.jks
#   android/key.properties

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ANDROID_DIR="$ROOT_DIR/android"
KEYSTORE_PATH="$ANDROID_DIR/upload-keystore.jks"
KEY_PROPS_PATH="$ANDROID_DIR/key.properties"

if [[ -f "$KEYSTORE_PATH" || -f "$KEY_PROPS_PATH" ]]; then
  echo "❌ Keystore or key.properties already exists."
  echo "   Delete them manually if you intend to regenerate (this will"
  echo "   invalidate any previously published Play Store builds)."
  exit 1
fi

if ! command -v keytool >/dev/null 2>&1; then
  echo "❌ keytool not found on PATH."
  echo "   Install JDK 17+ (e.g. \`brew install --cask zulu17\`) and retry."
  exit 1
fi

read -r -p "Key alias [upload]: " KEY_ALIAS
KEY_ALIAS=${KEY_ALIAS:-upload}

echo
echo "You will be prompted for two passwords:"
echo "  1) keystore password — protects the .jks file"
echo "  2) key password       — protects the alias inside it"
echo "Use the same value for both unless you have a reason not to."
echo

keytool -genkeypair \
  -v \
  -keystore "$KEYSTORE_PATH" \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -alias "$KEY_ALIAS"

echo
read -r -s -p "Re-enter the keystore password (for key.properties): " STORE_PASS
echo
read -r -s -p "Re-enter the key password         (for key.properties): " KEY_PASS
echo

cat > "$KEY_PROPS_PATH" <<EOF
storePassword=$STORE_PASS
keyPassword=$KEY_PASS
keyAlias=$KEY_ALIAS
storeFile=upload-keystore.jks
EOF

chmod 600 "$KEY_PROPS_PATH"

echo
echo "✅ Done."
echo "   Keystore : $KEYSTORE_PATH"
echo "   Props    : $KEY_PROPS_PATH (chmod 600)"
echo
echo "Both files are gitignored. Back them up to your password manager."
echo "Build a signed bundle with:"
echo "   flutter build appbundle --release"
