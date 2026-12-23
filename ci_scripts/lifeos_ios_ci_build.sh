#!/usr/bin/env bash
# Non-interactive App Store archive+export via ASC API key (-allowProvisioningUpdates).
# Bypasses flutter's hanging xcodebuild signing.
set -x
set -uo pipefail
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT" || exit 1
export PATH="$HOME/.local/bin:$PATH" LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8

# L2-199: names and expected values come from tool/policy/build_settings.json. A missing, unknown or wrong one
# stops here, before anything is removed or built. Tracing is off from here on: .env holds values.
# LIFEOS_BUILD_CHANNEL: store (also for a build that testers get first) or closed_test.
set +x
source .env 2>/dev/null
export SUPABASE_URL SUPABASE_ANON_KEY SENTRY_DSN  # only these; flutter and xcodebuild need nothing else of .env
: "${LIFEOS_BUILD_CHANNEL:?LIFEOS_BUILD_CHANNEL must be closed_test or store}"
SETTINGS="$(mktemp)" || exit 2
trap 'rm -f "$SETTINGS"' EXIT
python3 -I tool/build_settings.py write --channel "$LIFEOS_BUILD_CHANNEL" --out "$SETTINGS" || { echo "SETTINGS_FAIL"; exit 2; }

# lifeos_buildout yoksa oluştur ve build symlink'i kur (2026-06-27 reorg: dizin temizlendi)
if [ ! -d "$HOME/lifeos_buildout" ]; then
  mkdir -p "$HOME/lifeos_buildout"
  cd "$REPO_ROOT"
  rm -rf build
  ln -sfn "$HOME/lifeos_buildout" build
fi

# ASC API key credentials come from the environment only (values are never logged).
: "${APPLE_KEY_ID:?APPLE_KEY_ID must be set in the environment}"
: "${APPLE_ISSUER_ID:?APPLE_ISSUER_ID must be set in the environment}"
KEYID="$APPLE_KEY_ID"
ISSUER="$APPLE_ISSUER_ID"
KEYPATH="$HOME/.appstoreconnect/private_keys/AuthKey_${KEYID}.p8"
echo "ASC credentials loaded from environment (APPLE_KEY_ID, APPLE_ISSUER_ID)"

ARCH="$HOME/lifeos_buildout/RunnerCI.xcarchive"
EXPORT="$HOME/lifeos_buildout/ipa_ci"
rm -rf "$ARCH" "$EXPORT"

echo "=== STEP 1: flutter config-only (writes the settings into Generated.xcconfig) ==="
flutter build ios --release --config-only --dart-define-from-file="$SETTINGS" || { echo "CONFIG_ONLY_FAIL"; exit 2; }

echo "=== STEP 2: xcodebuild archive (API key, non-interactive provisioning) ==="
xcodebuild -workspace ios/Runner.xcworkspace -scheme Runner -configuration Release \
  -archivePath "$ARCH" \
  -allowProvisioningUpdates \
  -authenticationKeyPath "$KEYPATH" -authenticationKeyID "$KEYID" -authenticationKeyIssuerID "$ISSUER" \
  -destination 'generic/platform=iOS' \
  DEVELOPMENT_TEAM=T5HZGYBWK8 \
  archive || { echo "ARCHIVE_FAIL"; exit 3; }

echo "=== STEP 3: xcodebuild exportArchive (App Store IPA, API key) ==="
xcodebuild -exportArchive -archivePath "$ARCH" -exportPath "$EXPORT" \
  -exportOptionsPlist ios/ExportOptions.plist \
  -allowProvisioningUpdates \
  -authenticationKeyPath "$KEYPATH" -authenticationKeyID "$KEYID" -authenticationKeyIssuerID "$ISSUER" \
  || { echo "EXPORT_FAIL"; exit 4; }

echo "=== DONE ==="
ls -la "$EXPORT"/*.ipa
