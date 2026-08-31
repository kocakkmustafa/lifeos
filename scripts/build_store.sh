#!/usr/bin/env bash
#
# LifeOS — MAĞAZA (store) release build'i. Secret'ları .env'den okur → COMMIT'LENEBİLİR.
#
# run_device.sh'in release karşılığı: aynı dart-define'ları geçirir ama `flutter build` yapar.
# Eksik dart-define = SupabaseConfig boş döner → app backend'siz açılır → Apple 2.1 / Play bozuk.
#
# Kullanım:
#   bash scripts/build_store.sh                 # Android App Bundle (.aab) — Play
#   BUILD_IOS=1 bash scripts/build_store.sh     # iOS (.ipa) — App Store
#
# ÖN KOŞUL: .env dolu olmalı (SUPABASE_URL/ANON_KEY + diğerleri) VE
#           LifeOS Supabase projesi UYANIK olmalı (reviewer bağlanabilsin).
#
# NOT: Cloud AI mağazada KAPALI (ENABLE_CLOUD_AI default=false, 5.1.2(i)) → GEMINI_API_KEY
#      bilinçli olarak GEÇİLMEZ. E2E flag'i release'de GEÇİLMEZ.
set -euo pipefail
cd "$(dirname "$0")/.."

verify_provider_release_evidence() {
  : "${PROVIDER_ROTATION_RECEIPT:?provider rotation receipt required before signing}"
  : "${PROVIDER_ROTATION_RECEIPT_SHA256:?provider rotation receipt hash required}"
  : "${PROVIDER_BINARY_SCAN_RECEIPT:?binary scan receipt required before signing}"
  : "${PROVIDER_BINARY_SCAN_RECEIPT_SHA256:?binary scan receipt hash required}"
  : "${PROVIDER_PRIVACY_PARITY_RECEIPT:?privacy parity receipt required before signing}"
  : "${PROVIDER_PRIVACY_PARITY_RECEIPT_SHA256:?privacy parity receipt hash required}"
  : "${PROVIDER_INDEPENDENT_R2_RECEIPT:?independent R2 receipt required before signing}"
  : "${PROVIDER_INDEPENDENT_R2_RECEIPT_SHA256:?independent R2 receipt hash required}"
  : "${EXPECTED_CANDIDATE_COMMIT:?candidate commit required before signing}"
  : "${EXPECTED_CANDIDATE_TREE:?candidate tree required before signing}"
  : "${UNSIGNED_ANDROID_ARTIFACT:?unsigned Android artifact required}"
  : "${UNSIGNED_IOS_ARTIFACT:?unsigned iOS artifact required}"
  for pair in \
    "$PROVIDER_ROTATION_RECEIPT:$PROVIDER_ROTATION_RECEIPT_SHA256" \
    "$PROVIDER_BINARY_SCAN_RECEIPT:$PROVIDER_BINARY_SCAN_RECEIPT_SHA256" \
    "$PROVIDER_PRIVACY_PARITY_RECEIPT:$PROVIDER_PRIVACY_PARITY_RECEIPT_SHA256" \
    "$PROVIDER_INDEPENDENT_R2_RECEIPT:$PROVIDER_INDEPENDENT_R2_RECEIPT_SHA256"; do
    path="${pair%:*}"
    expected="${pair##*:}"
    test -f "$path" || { echo "provider release evidence rejected" >&2; exit 2; }
    test "$(shasum -a 256 "$path" | awk '{print $1}')" = "$expected" || {
      echo "provider release evidence rejected" >&2
      exit 2
    }
  done
  python3 tool/provider_release_receipt_check.py \
    --rotation "$PROVIDER_ROTATION_RECEIPT" \
    --scan "$PROVIDER_BINARY_SCAN_RECEIPT" \
    --privacy "$PROVIDER_PRIVACY_PARITY_RECEIPT" \
    --independent-r2 "$PROVIDER_INDEPENDENT_R2_RECEIPT" \
    --commit "$EXPECTED_CANDIDATE_COMMIT" \
    --tree "$EXPECTED_CANDIDATE_TREE" \
    --artifact "$UNSIGNED_ANDROID_ARTIFACT" \
    --artifact "$UNSIGNED_IOS_ARTIFACT"
}

if [[ "${1:-}" == "prepare-unsigned" ]]; then
  echo "Unsigned preparation requires a separate action-time build packet." >&2
  exit 3
fi

# No store release build or signing path may run before the exact provider
# rotation/privacy/R2/binary-scan evidence has been hash-bound and validated.
verify_provider_release_evidence

if [[ "${1:-}" == "sign" ]]; then
  if [[ "${BYOK_TEST_MODE:-0}" == 1 ]]; then
    test -x "${BYOK_SIGNING_SPY:?test signing spy required}"
    exec "$BYOK_SIGNING_SPY"
  fi
  echo "READY_FOR_SEPARATE_ACTION_TIME_SIGNING"
  exit 3
fi

if [[ "${BYOK_TEST_MODE:-0}" == 1 && -n "${BYOK_BUILD_SPY:-}" ]]; then
  test -x "$BYOK_BUILD_SPY"
  exec "$BYOK_BUILD_SPY"
fi

# macOS 26 codesign-provenance wrapper — iOS cihaz/arşiv build'leri için (Android'de zararsız).
export PATH="$HOME/.local/bin:$PATH"
export LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8

# .env'i güvenle yükle (KEY=value; yorum/boş satırları atla, değeri execute ETME).
if [[ -f .env ]]; then
  while IFS='=' read -r key val; do
    [[ "$key" =~ ^[[:space:]]*# ]] && continue
    [[ -z "$key" ]] && continue
    export "$key=$val"
  done < .env
else
  echo "✗ .env bulunamadı — secret'lar olmadan build backend'siz çıkar. Durduruldu." >&2
  exit 1
fi

# Kritik secret'lar dolu mu? (boşsa reviewer'a boş app gider → kesin red)
: "${SUPABASE_URL:?SUPABASE_URL .env'de boş — durduruldu}"
: "${SUPABASE_ANON_KEY:?SUPABASE_ANON_KEY .env'de boş — durduruldu}"

PROFILE="${GEMMA_PROFILE:-standard}"
TRIAL="${PAYWALL_TRIAL_DAYS:-14}"

# Tüm store build'lerinde ortak dart-define seti (GEMINI/E2E HARİÇ — bilinçli).
DEFINES=(
  --dart-define=SUPABASE_URL="${SUPABASE_URL}"
  --dart-define=SUPABASE_ANON_KEY="${SUPABASE_ANON_KEY}"
  --dart-define=SENTRY_DSN="${SENTRY_DSN:-}"
  --dart-define=GEMMA_PROFILE="${PROFILE}"
  --dart-define=PAYWALL_TRIAL_DAYS="${TRIAL}"
)

echo "▶ LifeOS store build · profile=${PROFILE} · trial=${TRIAL}g · Supabase=VAR · Sentry=${SENTRY_DSN:+VAR}${SENTRY_DSN:-YOK}"
flutter pub get

if [[ "${BUILD_IOS:-0}" == "1" ]]; then
  # iCloud (~/Documents) codesign'ı bozar → build/ çıktısını iCloud-dışı dizine symlink'le.
  OUT="$HOME/lifeos_buildout"
  if [[ ! -L build && ! -e build ]]; then mkdir -p "$OUT" && ln -s "$OUT" build; fi
  echo "▶ flutter build ipa --release  (build/ → ${OUT})"
  exec flutter build ipa --release "${DEFINES[@]}"
else
  echo "▶ flutter build appbundle --release"
  exec flutter build appbundle --release "${DEFINES[@]}"
fi
