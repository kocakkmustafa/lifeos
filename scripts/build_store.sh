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
  --dart-define=HUGGINGFACE_TOKEN="${HUGGINGFACE_TOKEN:-}"
  --dart-define=GEMMA_PROFILE="${PROFILE}"
  --dart-define=COINGECKO_API_KEY="${COINGECKO_API_KEY:-}"
  --dart-define=FINNHUB_API_KEY="${FINNHUB_API_KEY:-}"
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
