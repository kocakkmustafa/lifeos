#!/usr/bin/env bash
#
# LifeOS — run with existing public Supabase and optional diagnostics config.
# Provider secrets are server-only. No local model or cloud AI is auto-enabled.
# Usage: bash scripts/run_device.sh -d <device-id>
#        with --release all three names below must have a value (SENTRY_DSN too), otherwise the build stops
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
    # Do not load provider secrets into the Flutter process environment.
    case "$key" in
      SUPABASE_URL|SUPABASE_ANON_KEY|SENTRY_DSN) export "$key=$val" ;;
    esac
  done < .env
fi

echo "▶ flutter run · AI gateway disabled by default"

# L2-199: a release run names its channel, otherwise the build stops (tool/policy/build_settings.json).
for arg in "$@"; do
  if [[ "$arg" == "--release" ]]; then
    settings="$(mktemp)"
    trap 'rm -f "$settings"' EXIT
    python3 -I tool/build_settings.py write --channel closed_test --out "$settings"
    flutter run "$@" --dart-define-from-file="$settings"
    exit
  fi
done

exec flutter run "$@" \
  --dart-define=SUPABASE_URL="${SUPABASE_URL:-}" \
  --dart-define=SUPABASE_ANON_KEY="${SUPABASE_ANON_KEY:-}" \
  --dart-define=SENTRY_DSN="${SENTRY_DSN:-}"
