#!/usr/bin/env bash
# LIFE-195: Supabase Edge Functions (Deno) için tek kapı. CI (architecture.yml) ve
# yerel eşlenik (tool/ci_local.sh) AYNI betiği koşar; komut listesi
# supabase/functions/README.md "Local sanity-check" ile birebir aynıdır.
#
# --frozen: bayat deno.lock sessizce yeniden yazılmaz, hata olur.
# Deno yoksa FAIL (CI'da setup-deno kurar; yerelde `brew install deno`).
set -u

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT" || exit 1

command -v deno >/dev/null 2>&1 || { echo "deno gerekli (Edge Function testleri); kurulu değil" >&2; exit 1; }
deno --version | head -1

FAIL=0
run() {
  echo "▶ $*"
  "$@" || { echo "❌ düştü: $*" >&2; FAIL=1; }
}

F=supabase/functions
run deno check --frozen --config "$F/apple-asn-v2/deno.json" "$F/apple-asn-v2/index.ts"
run deno test --frozen --no-prompt --config "$F/apple-asn-v2/deno.json" "$F/apple-asn-v2/"
run deno test --frozen --no-prompt --config "$F/ai-gateway/deno.json" "$F/ai-gateway/"
run deno test --frozen --no-prompt --config "$F/google-rtdn/deno.json" "$F/google-rtdn/"
run deno test --frozen --no-prompt --allow-read=supabase/migrations --config "$F/delete-account/deno.json" "$F/delete-account/"
run deno test --frozen --no-prompt --allow-read="$F/mcp/testdata" --config "$F/mcp/deno.json" "$F/mcp/"
run deno check --frozen --config "$F/ops-alarm/deno.json" "$F/ops-alarm/index.ts"
run deno test --frozen --no-prompt --allow-read="$F/ops-alarm/testdata" --config "$F/ops-alarm/deno.json" "$F/ops-alarm/"
# L2-166: dış erişimde her yanlış çağıran, gerçek işlev + geçici PostgreSQL ile. Sunucu araçları yoksa
# yerelde UNRUN yazılır; CI'da eksik araç hatadır.
echo "▶ supabase/local/mcp_refusals.py"
python3 -I supabase/local/mcp_refusals.py
rc=$?
if [ "$rc" -ne 0 ] && { [ "$rc" -ne 77 ] || [ -n "${CI:-}" ]; }; then
  echo "❌ düştü: mcp_refusals.py ($rc)" >&2; FAIL=1
fi
# _shared dizin olarak koşar: yeni *_test.ts dosyaları (import_pin, product_catalog, env_docs, service_headers…) kendiliğinden girer.
run deno test --frozen --no-prompt --allow-read="$F,supabase/config.toml,supabase/local,docs/AI_GATEWAY.md,supabase/migrations/20261216100000_store_webhook_ledger_rpc.sql,supabase/migrations/20261216400000_store_subscription_lookup.sql,supabase/migrations/20261216700000_store_subscription_bind_owner.sql,supabase/migrations/20261216800000_store_subscription_write.sql,supabase/migrations/20261223180000_store_account_gone.sql" "$F/_shared/"

if [ "$FAIL" -ne 0 ]; then
  echo "❌ Edge Functions kapısı kırmızı" >&2
  exit 1
fi
echo "✅ Edge Functions kapısı temiz"
