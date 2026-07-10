#!/usr/bin/env bash
# Non-interactive App Store archive+export via ASC API key (-allowProvisioningUpdates).
# Bypasses flutter's hanging xcodebuild signing.
set -x
set -uo pipefail
cd "/Users/mustafakaankocak/Documents/YULAlab-AI/Projects/Apps/LifeOS" || exit 1
export PATH="$HOME/.local/bin:$PATH" LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8

# lifeos_buildout yoksa oluştur ve build symlink'i kur (2026-06-27 reorg: dizin temizlendi)
if [ ! -d "$HOME/lifeos_buildout" ]; then
  mkdir -p "$HOME/lifeos_buildout"
  cd "/Users/mustafakaankocak/Documents/YULAlab-AI/Projects/Apps/LifeOS"
  rm -rf build
  ln -sfn "$HOME/lifeos_buildout" build
fi

# .env -> dart-defines (same set as build_store.sh, GEMINI/E2E excluded)
set -a; source .env 2>/dev/null; set +a
PROFILE="${GEMMA_PROFILE:-standard}"; TRIAL="${PAYWALL_TRIAL_DAYS:-14}"
DEFINES=(
  --dart-define=SUPABASE_URL="${SUPABASE_URL}"
  --dart-define=SUPABASE_ANON_KEY="${SUPABASE_ANON_KEY}"
  --dart-define=SENTRY_DSN="${SENTRY_DSN:-}"
  --dart-define=HUGGINGFACE_TOKEN="${HUGGINGFACE_TOKEN:-}"
  --dart-define=GEMMA_PROFILE="${PROFILE}"
  --dart-define=COINGECKO_API_KEY="${COINGECKO_API_KEY:-}"
  --dart-define=FINNHUB_API_KEY="${FINNHUB_API_KEY:-}"
  --dart-define=PAYWALL_TRIAL_DAYS="${TRIAL}"
)

KEYID=$(grep -oE '"APPLE_KEY_ID"[^,}]*' /Users/mustafakaankocak/Documents/YULAlab-AI/.mcp.json | head -1 | sed -E 's/.*:[[:space:]]*"([^"]+)".*/\1/')
ISSUER=$(grep -oE '"APPLE_ISSUER_ID"[^,}]*' /Users/mustafakaankocak/Documents/YULAlab-AI/.mcp.json | head -1 | sed -E 's/.*:[[:space:]]*"([^"]+)".*/\1/')
KEYPATH="$HOME/.appstoreconnect/private_keys/AuthKey_${KEYID}.p8"
echo "KEYID=$KEYID ISSUER=${ISSUER:0:8}… KEYPATH=$KEYPATH"

ARCH="$HOME/lifeos_buildout/RunnerCI.xcarchive"
EXPORT="$HOME/lifeos_buildout/ipa_ci"
rm -rf "$ARCH" "$EXPORT"

echo "=== STEP 1: flutter config-only (writes dart-defines into Generated.xcconfig) ==="
flutter build ios --release --config-only "${DEFINES[@]}" || { echo "CONFIG_ONLY_FAIL"; exit 2; }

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
