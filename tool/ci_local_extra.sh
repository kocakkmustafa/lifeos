#!/usr/bin/env bash
# LIFE-025 — ci_local.sh'in EK kabul adımları (tek kapı). Kullanım: bash tool/ci_local_extra.sh <adım>
#   adımlar: deno · arch · sql · rust · secrets · secrets-history · osv · license
# (değişen satır kapsaması ayrı: tool/ci_local_diffcov.py)
#
# Çıkış sözleşmesi:  0 = PASS · 1 = FAIL · 77 = UNRUN (araç/ortam yok; son satır `UNRUN(<neden>)`) · 78 = SKIP (koşul yok, örn. rust/ yok)
#                    3 = sql adımı yerel olmayan veritabanı adresini reddetti (psql koşulmadan; YENİ-65)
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
    # Bağlantı noktası supabase/config.toml [db] port'undan türer (sabit 54322 varsayımı yok).
    DB_PORT="$(awk '/^\[/{s=($0=="[db]")} s && /^port[[:space:]]*=/{gsub(/[^0-9]/,"",$0); print; exit}' supabase/config.toml 2>/dev/null)"
    DB_URL="${SUPABASE_DB_URL:-postgresql://postgres:postgres@127.0.0.1:${DB_PORT:-54322}/postgres}"
    # YENİ-65 (LIFE-150 ile aynı kural, tool/rls_contract_check.sh): testler fixture yazar; uzak veritabanına
    # ASLA gitmemeli. Yalnız postgres[ql]://[kullanıcı[:parola]@]{127.0.0.1|localhost|[::1]}[:port]/dbadı kabul;
    # sorgu dizisi (?host=/?hostaddr=), ikinci host ve ortamda PGHOSTADDR/PGSERVICE/PGSERVICEFILE red.
    # Red = çıkış 3 (bu betikte 0/1/64/70/77/78 dışında; unrun=77 ve skip=78 ile karışmaz), psql ÇAĞRILMADAN önce.
    local_url_re='^postgres(ql)?://([^@/?#,[:space:]]+@)?(127\.0\.0\.1|localhost|\[::1\])(:[0-9]{1,5})?/[A-Za-z0-9_]+$'
    if [[ ! "$DB_URL" =~ $local_url_re ]] \
      || [ -n "${PGHOSTADDR:-}" ] || [ -n "${PGSERVICE:-}" ] \
      || [ -n "${PGSERVICEFILE:-}" ]; then
      echo "❌ SUPABASE_DB_URL yerel (loopback) bir veritabanı değil ya da PGHOSTADDR/PGSERVICE/PGSERVICEFILE dolu; çalıştırılmadı." >&2
      exit 3
    fi
    need psql
    # -X: ~/.psqlrc (ya da PSQLRC) başka yere \connect edebilir; hiç okunmaz.
    psql -X "$DB_URL" -tAc 'select 1' >/dev/null 2>&1 || unrun "stack yok"
    need python3
    rc=0
    n=0
    # L2-106: testlerden önce, uygulanan liste dosyalarla aynı mı (sürüm, ad, sıra; uygulanmış taslak yok).
    python3 -I supabase/local/migration_proof.py "$DB_URL" || rc=1
    for f in supabase/tests/*.sql; do
      n=$((n+1))
      echo "   → $(basename "$f")"
      psql -X "$DB_URL" -v ON_ERROR_STOP=1 -q -f "$f" || { echo "❌ düştü: $f" >&2; rc=1; }
    done
    echo "sql: $n dosya koşuldu"
    # L2-106: aynı fonksiyon hakları, sunucunun varsayılan haklarıyla kurulan boş bir kümede (kendi geçici
    # PostgreSQL'i; stack'e dokunmaz). initdb yoksa adım UNRUN olur, sessizce geçmez.
    replay=0
    python3 -I supabase/local/replay.py || replay=$?
    [ "$replay" -eq 77 ] && [ "$rc" -eq 0 ] && unrun "initdb/pg_ctl yok"
    [ "$replay" -eq 0 ] || rc=1
    # L2-113: aynı anda gelen AI istekleri (kendi geçici kümesi): hesap sınırı ve bütçe aşılmıyor, aynı istek bir kez.
    races=0
    python3 -I supabase/local/ai_gateway_races.py || races=$?
    [ "$races" -eq 77 ] && [ "$rc" -eq 0 ] && unrun "initdb/pg_ctl yok"
    [ "$races" -eq 0 ] || rc=1
    # L2-146: üç yük biçimi ve iki kesinti (kendi geçici kümesi): sayılar ve son durumlar; süreler yalnız SENTETİK.
    load=0
    python3 -I supabase/local/load_shapes.py || load=$?
    [ "$load" -eq 77 ] && [ "$rc" -eq 0 ] && unrun "initdb/pg_ctl yok"
    [ "$load" -eq 0 ] || rc=1
    # L2-147: 1.000 ve 1.500 uydurma cihazla şifreli eşitleme (kendi geçici kümesi): son durumlar; süreler yalnız SENTETİK.
    capacity=0
    python3 -I supabase/local/sync_capacity.py || capacity=$?
    [ "$capacity" -eq 77 ] && [ "$rc" -eq 0 ] && unrun "initdb/pg_ctl yok"
    [ "$capacity" -eq 0 ] || rc=1
    exit $rc
    ;;

  rust)
    [ -f rust/crate/Cargo.toml ] || skip "rust/ yok"
    # Komut listesi tek yerde: rust/gates.sh (fmt, clippy, test, cargo-deny); çıkış sözleşmesi aynı (0/1/77/78).
    [ -f rust/gates.sh ] || skip "rust/gates.sh yok"
    bash rust/gates.sh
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

  secrets-history)
    # Whole history of HEAD with the rules of .gitleaks.toml and the answered list .gitleaksignore:
    # every old finding needs an answer there, so this step stays at zero findings. Values redacted.
    need gitleaks
    [ "$(git rev-parse --is-shallow-repository 2>/dev/null)" = "false" ] || unrun "shallow history"
    gitleaks git --redact --no-banner --log-opts="--full-history HEAD" --config "$ROOT/.gitleaks.toml" --gitleaks-ignore-path "$ROOT/.gitleaksignore" "$ROOT"
    ;;

  osv)
    # Bağımlılık açığı: pubspec.lock (+ rust varsa Cargo.lock ve rust/pubspec.lock) ve Edge Function kilitleri (deno.lock). Ağ gerekir (osv.dev, ücretsiz).
    need osv-scanner
    args=(-L pubspec.lock)
    [ -f rust/pubspec.lock ] && args+=(-L rust/pubspec.lock)
    [ -f rust/crate/Cargo.lock ] && args+=(-L rust/crate/Cargo.lock)
    if [ -d supabase/functions ]; then
      need python3
      # Dizin her koşuda yeni: eski bir listeden kalan dosya taranmaz.
      mkdir -p "$OUT" && lists="$(mktemp -d "$OUT/osv-deno.XXXXXX")" || exit 1
      found="$(python3 -I tool/deno_lock_packages.py supabase/functions "$lists")" || exit 1
      while IFS= read -r list; do
        [ -n "$list" ] && args+=(-L "osv-scanner:$list")
      done <<<"$found"
    fi
    if command -v curl >/dev/null 2>&1; then
      curl -sS -o /dev/null --max-time 8 https://api.osv.dev/v1/query -X POST -d '{}' >/dev/null 2>&1 || unrun "ağ yok (osv.dev)"
    fi
    osv-scanner scan source "${args[@]}"
    ;;

  license)
    # Dart bağımlılık lisansları (pub önbelleği; kök ve rust/ paketi); copyleft, ticari-kısıtlı ya da tanınmayan lisans = FAIL.
    # Swift, CocoaPods, Edge Function paketleri ve varlıklar: tool/policy/components.json kaydı (L2-197).
    # Android kitaplıkları apk_smoke adımında (çözülmüş Gradle grafiği ister).
    need python3
    rc=0
    comp=0
    python3 -I tool/component_check.py || comp=1
    for lock in pubspec.lock rust/pubspec.lock; do
      [ -f "$lock" ] || continue
      one=0
      PYTHONDONTWRITEBYTECODE=1 python3 -I tool/license_check.py --lock "$lock" || one=$?
      # Yasaklı lisans (1), denetlenemeyenden (77) ağır basar.
      if [ "$one" -ne 0 ] && [ "$rc" -ne 1 ]; then rc=$one; fi
    done
    [ "$comp" -eq 0 ] || rc=1
    [ "$rc" -eq 77 ] && unrun "lisans denetlenemedi: lisanssiz/onbellekte-yok paket var (ayrıntı license.log)"
    # Rust lisansları (cargo-deny licenses) artık `rust` adımında: rust/gates.sh tam `cargo deny check` koşar.
    exit $rc
    ;;

  *)
    echo "kullanım: bash tool/ci_local_extra.sh deno|arch|sql|rust|secrets|secrets-history|osv|license" >&2
    exit 64
    ;;
esac
