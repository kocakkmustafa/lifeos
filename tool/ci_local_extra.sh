#!/usr/bin/env bash
# LIFE-025 — ci_local.sh'in EK kabul adımları (tek kapı). Kullanım: bash tool/ci_local_extra.sh <adım>
#   adımlar: deno · arch · sql · rust · secrets · osv · license
# (değişen satır kapsaması ayrı: tool/ci_local_diffcov.py)
#
# Çıkış sözleşmesi:  0 = PASS · 1 = FAIL · 77 = UNRUN (araç/ortam yok; son satır `UNRUN(<neden>)`) · 78 = SKIP (koşul yok, örn. rust/ yok)
# UNRUN sessiz geçmez: ci_local.sh sonuç satırında `unrun=<n>` olarak sayar. Araç KURULMAZ; yalnız ücretsiz yerel araç aranır.
# Ortam: CI_LOCAL_ROOT (varsayılan: betiğin deposu) · CI_LOCAL_OUT (kayıt dizini) · CI_LOCAL_BASE (taban dal, varsayılan main)
#        SUPABASE_DB_URL (yerel stack; varsayılan postgresql://postgres:postgres@127.0.0.1:<supabase/config.toml [db] port>/postgres)
# Sır değeri HİÇBİR adımda yazdırılmaz (gitleaks --redact).
set -u

ROOT="${CI_LOCAL_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
OUT="${CI_LOCAL_OUT:-$ROOT/build/ci_local/extra}"
BASE="${CI_LOCAL_BASE:-main}"
cd "$ROOT" || exit 70

unrun() { echo "UNRUN($1)"; exit 77; }
skip()  { echo "SKIP($1)"; exit 78; }
need()  { command -v "$1" >/dev/null 2>&1 || unrun "$1 yok"; }

# Taban ile HEAD'in ortak atası (değişen aralığın başı); bulunamazsa boş.
merge_base() { git merge-base "$BASE" HEAD 2>/dev/null; }

step="${1:-}"
case "$step" in
  deno)
    # LIFE-195 kapısı (CI'daki `edge-functions` işi): deno check/test --frozen. Deno yoksa UNRUN, FAIL değil.
    need deno
    bash tool/edge_functions_check.sh
    ;;

  arch)
    # Mimari kural testi (flutter test) — tool/architecture_check.sh'tan ayrı, Dart tarafı kapısı.
    [ -f test/architecture_test.dart ] || skip "test/architecture_test.dart yok"
    need flutter
    flutter test --reporter compact test/architecture_test.dart
    ;;

  sql)
    # supabase/tests/*.sql — yerel Supabase stack'ine karşı (tool/rls_contract_check.sh ile aynı sözleşme).
    ls supabase/tests/*.sql >/dev/null 2>&1 || skip "supabase/tests/*.sql yok"
    need psql
    # Bağlantı noktası supabase/config.toml [db] port'undan türer (sabit 54322 varsayımı yok).
    DB_PORT="$(awk '/^\[/{s=($0=="[db]")} s && /^port[[:space:]]*=/{gsub(/[^0-9]/,"",$0); print; exit}' supabase/config.toml 2>/dev/null)"
    DB_URL="${SUPABASE_DB_URL:-postgresql://postgres:postgres@127.0.0.1:${DB_PORT:-54322}/postgres}"
    psql "$DB_URL" -tAc 'select 1' >/dev/null 2>&1 || unrun "stack yok"
    rc=0
    n=0
    for f in supabase/tests/*.sql; do
      n=$((n+1))
      echo "   → $(basename "$f")"
      psql "$DB_URL" -v ON_ERROR_STOP=1 -q -f "$f" || { echo "❌ düştü: $f" >&2; rc=1; }
    done
    echo "sql: $n dosya koşuldu"
    exit $rc
    ;;

  rust)
    [ -f rust/crate/Cargo.toml ] || skip "rust/ yok"
    need cargo
    M=rust/crate/Cargo.toml
    rc=0
    cargo test --locked --manifest-path "$M" || rc=1
    cargo clippy --locked --manifest-path "$M" --all-targets -- -D warnings || rc=1
    exit $rc
    ;;

  secrets)
    # gitleaks: yalnız değişen aralık (taban..HEAD); sır DEĞERİ yazdırılmaz (--redact). Bulgu: dosya:satır görünür.
    need gitleaks
    mb="$(merge_base)"
    [ -n "$mb" ] || unrun "taban $BASE yok"
    if [ "$(git rev-parse HEAD)" = "$mb" ]; then echo "aralık boş (HEAD == taban)"; exit 0; fi
    if gitleaks git --help >/dev/null 2>&1; then
      gitleaks git --redact --no-banner --log-opts="$mb..HEAD" "$ROOT"
    else
      gitleaks detect --redact --no-banner --source "$ROOT" --log-opts="$mb..HEAD"
    fi
    ;;

  osv)
    # Bağımlılık açığı: pubspec.lock (+ rust varsa Cargo.lock ve rust/pubspec.lock). Ağ gerekir (osv.dev, ücretsiz).
    need osv-scanner
    args=(-L pubspec.lock)
    [ -f rust/pubspec.lock ] && args+=(-L rust/pubspec.lock)
    [ -f rust/crate/Cargo.lock ] && args+=(-L rust/crate/Cargo.lock)
    if command -v curl >/dev/null 2>&1; then
      curl -sS -o /dev/null --max-time 8 https://api.osv.dev/v1/query -X POST -d '{}' >/dev/null 2>&1 || unrun "ağ yok (osv.dev)"
    fi
    osv-scanner scan source "${args[@]}"
    ;;

  license)
    # Dart bağımlılık lisansları (pub önbelleği); copyleft/ticari-kısıtlı lisans = FAIL. Rust için cargo-deny varsa.
    need python3
    rc=0
    PYTHONDONTWRITEBYTECODE=1 python3 -I tool/license_check.py --lock pubspec.lock || rc=$?
    [ "$rc" -eq 77 ] && unrun "lisans denetlenemedi: lisanssiz/onbellekte-yok paket var (ayrıntı license.log)"
    if [ -f rust/crate/deny.toml ] && command -v cargo-deny >/dev/null 2>&1; then
      (cd rust/crate && cargo deny --locked check licenses) || rc=1
    fi
    exit $rc
    ;;

  *)
    echo "kullanım: bash tool/ci_local_extra.sh deno|arch|sql|rust|secrets|osv|license" >&2
    exit 64
    ;;
esac
