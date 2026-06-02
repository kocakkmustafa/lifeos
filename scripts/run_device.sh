#!/usr/bin/env bash
#
# LifeOS — cihazda (veya simülatörde) beyin/AI ile çalıştır.
#
# Secret'lar .env'den okunur (gitignored). BU SCRIPT SECRET İÇERMEZ → commit'lenebilir.
#
# Kullanım:
#   bash scripts/run_device.sh                       # Gemma 4 E2B (~2.4GB) — ilk test için önerilen
#   GEMMA_PROFILE=full bash scripts/run_device.sh    # Gemma 4 E4B (~4.3GB, +native ses/STT)
#   GEMMA_PROFILE=basic bash scripts/run_device.sh    # Gemma 3 1B (~0.5GB) — düşük RAM
#   bash scripts/run_device.sh -d <device-id>        # belirli cihaz seç (flutter devices)
#
# İlk çalıştırmada model cihaza İNER (Wi-Fi + Ayarlar → "Beyin AI'sını indir").
set -euo pipefail
cd "$(dirname "$0")/.."

# macOS 26 codesign-provenance wrapper — cihaz build'leri için (sim'de zararsız).
export PATH="$HOME/.local/bin:$PATH"
export LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8

# .env'i güvenle yükle (KEY=value; yorum/boş satırları atla, değeri execute ETME).
if [[ -f .env ]]; then
  while IFS='=' read -r key val; do
    [[ "$key" =~ ^[[:space:]]*# ]] && continue
    [[ -z "$key" ]] && continue
    export "$key=$val"
  done < .env
fi

PROFILE="${GEMMA_PROFILE:-standard}"
echo "▶ flutter run · GEMMA_PROFILE=${PROFILE} · HF token: ${HUGGINGFACE_TOKEN:+VAR}${HUGGINGFACE_TOKEN:-YOK}"

exec flutter run "$@" \
  --dart-define=HUGGINGFACE_TOKEN="${HUGGINGFACE_TOKEN:-}" \
  --dart-define=GEMMA_PROFILE="${PROFILE}" \
  --dart-define=SUPABASE_URL="${SUPABASE_URL:-}" \
  --dart-define=SUPABASE_ANON_KEY="${SUPABASE_ANON_KEY:-}" \
  --dart-define=GEMINI_API_KEY="${GEMINI_API_KEY:-}" \
  --dart-define=GEMINI_MODEL="${GEMINI_MODEL:-gemini-1.5-flash}" \
  --dart-define=SENTRY_DSN="${SENTRY_DSN:-}" \
  --dart-define=COINGECKO_API_KEY="${COINGECKO_API_KEY:-}" \
  --dart-define=FINNHUB_API_KEY="${FINNHUB_API_KEY:-}" \
  --dart-define=TWELVE_DATA_API_KEY="${TWELVE_DATA_API_KEY:-}" \
  --dart-define=MARKETAUX_API_KEY="${MARKETAUX_API_KEY:-}"
