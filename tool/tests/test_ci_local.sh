#!/usr/bin/env bash
# LIFE-006 — tool/ci_local.sh sözleşme testi (flutter gerektirmez): --dry-run kaydı ve kanca düşüşü.
set -u
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/ci_local_test.XXXXXX")" || exit 70
fail=0
ok()  { echo "ok   - $1"; }
bad() { echo "FAIL - $1"; fail=1; }

# 1) dry-run: çıkış 0, son satır biçimi (LIFE-025 makbuzu: tam sha + kirli), 14 adım (pr profili), ağır adımlar kilit etiketi taşır.
out="$("$ROOT/tool/ci_local.sh" --dry-run --out "$TMP/pr" 2>&1)"; rc=$?
[ "$rc" -eq 0 ] && ok "dry-run çıkış 0" || bad "dry-run çıkış $rc"
echo "$out" | grep -qE '^CI-LOCAL PLAN · profil=pr · analyze=- · test=- · kapsama=- · unrun=0 · skip=0 · süre=[0-9]+s · kilit=(evet|dış|hayır|yok) · out=.* · taban=([0-9a-f]{8}|yok) · sha=[0-9a-f]{40} · kirli=(evet|hayır)$' \
  && ok "son satır biçimi (sha=<40> · kirli=)" || bad "son satır biçimi"
[ "$(tail -n 1 "$TMP/pr/result.txt" | grep -cE ' · sha=[0-9a-f]{40} · kirli=(evet|hayır)$')" = 1 ] \
  && ok "result.txt SON satırı makbuz" || bad "result.txt son satır makbuz değil"
[ "$(wc -l < "$TMP/pr/steps.tsv" | tr -d ' ')" = 14 ] && ok "pr profili 14 adım" || bad "pr profili adım sayısı"
[ -f "$TMP/pr/summary.md" ] && [ -f "$TMP/pr/result.txt" ] && ok "summary.md + result.txt" || bad "kayıt dosyaları"
# LIFE-025 (d): --dry-run yeni adımları listeler.
for s in deno secrets license osv arch_test sql rust diff_cov; do
  echo "$out" | grep -q "\[PLAN\] $s " && ok "dry-run adım listesinde: $s" || bad "dry-run adım listesinde yok: $s"
done

# 2) quick profili 6 adım, main profili 16 adım.
"$ROOT/tool/ci_local.sh" --dry-run --quick --out "$TMP/q" >/dev/null 2>&1
[ "$(wc -l < "$TMP/q/steps.tsv" | tr -d ' ')" = 6 ] && ok "quick 6 adım" || bad "quick adım sayısı"
"$ROOT/tool/ci_local.sh" --dry-run --main --out "$TMP/m" >/dev/null 2>&1
[ "$(wc -l < "$TMP/m/steps.tsv" | tr -d ' ')" = 16 ] && ok "main 16 adım" || bad "main adım sayısı"

# 3) --no-lock kaydı: kilit=hayır.
"$ROOT/tool/ci_local.sh" --dry-run --no-lock --out "$TMP/nl" 2>&1 | grep -q 'kilit=hayır' && ok "--no-lock kilit=hayır" || bad "--no-lock"

# 4) bilinmeyen seçenek 64 ile çıkar.
"$ROOT/tool/ci_local.sh" --yok >/dev/null 2>&1; [ "$?" -eq 64 ] && ok "bilinmeyen seçenek 64" || bad "bilinmeyen seçenek kodu"

# 5) LIFE-214: rust/ yoksa (rust/ öncesi taban, ör. release/1.6.x) pubget'in rust adımı hatasız ATLANIR.
mkdir -p "$TMP/eski"
out="$(bash "$ROOT/tool/ci_local_rust_pubget.sh" "$TMP/eski" 2>&1)"; rc=$?
{ [ "$rc" -eq 0 ] && echo "$out" | grep -q 'atlandı'; } && ok "rust/ yok: atlandı, çıkış 0" || bad "rust/ yok: rc=$rc"

# 6) rust/pubspec.yaml varsa `flutter pub get --enforce-lockfile` rust/ İÇİNDE koşar; flutter düşerse adım düşer.
mkdir -p "$TMP/yeni/rust" "$TMP/yeni/bin"
: > "$TMP/yeni/rust/pubspec.yaml"
printf '#!/bin/sh\necho "$PWD|$*" >> "%s/flutter.calls"\nexit "${FAKE_FLUTTER_RC:-0}"\n' "$TMP" > "$TMP/yeni/bin/flutter"
chmod +x "$TMP/yeni/bin/flutter"
PATH="$TMP/yeni/bin:$PATH" bash "$ROOT/tool/ci_local_rust_pubget.sh" "$TMP/yeni" >/dev/null 2>&1; rc=$?
{ [ "$rc" -eq 0 ] && grep -q '/yeni/rust|pub get --enforce-lockfile' "$TMP/flutter.calls"; } \
  && ok "rust/ var: rust/ içinde pub get --enforce-lockfile koştu, çıkış 0" || bad "rust/ var: rc=$rc"
FAKE_FLUTTER_RC=1 PATH="$TMP/yeni/bin:$PATH" bash "$ROOT/tool/ci_local_rust_pubget.sh" "$TMP/yeni" >/dev/null 2>&1
[ "$?" -eq 1 ] && ok "rust/ pub get düşerse adım 1 ile düşer" || bad "rust/ pub get düşüşü yutuldu"

# 7) kök verilmezse 64.
bash "$ROOT/tool/ci_local_rust_pubget.sh" >/dev/null 2>&1; [ "$?" -eq 64 ] && ok "rust pubget: kök yok 64" || bad "rust pubget: kullanım kodu"

# 8) LIFE-220: test adımı iki aşamadır — önce `--exclude-tags nested-flutter`, sonra `--tags nested-flutter
#    --concurrency=1`; iki aşamanın sayımı toplanır; biri düşerse adım 1 ile düşer (ikisi de koşar).
mkdir -p "$TMP/iki/bin"
printf '#!/bin/sh\necho "$*" >> "%s/iki.calls"\ncase "$*" in\n  *--exclude-tags*) echo "00:01 +10 ~1: All tests passed!"; exit "${FAKE_RC1:-0}" ;;\n  *--tags*) echo "00:01 +3 -${FAKE_F2:-0}: done"; exit "${FAKE_RC2:-0}" ;;\nesac\nexit 99\n' "$TMP" > "$TMP/iki/bin/flutter"
chmod +x "$TMP/iki/bin/flutter"
out="$(FLUTTER="$TMP/iki/bin/flutter" bash "$ROOT/tool/ci_local_test.sh" 2>&1)"; rc=$?
{ [ "$rc" -eq 0 ] && echo "$out" | tail -n 1 | grep -q '^00:00 +13 ~1: toplam'; } \
  && ok "test adımı: iki aşama, sayım toplandı (+13 ~1), çıkış 0" || bad "test adımı toplam: rc=$rc son='$(echo "$out" | tail -n 1)'"
[ "$(sed -n 1p "$TMP/iki.calls")" = "test --reporter compact --exclude-tags nested-flutter" ] \
  && [ "$(sed -n 2p "$TMP/iki.calls")" = "test --reporter compact --concurrency=1 --tags nested-flutter" ] \
  && ok "test adımı: aşama sırası ve bayraklar" || bad "test adımı: aşama sırası/bayrakları"
out="$(FAKE_RC2=1 FAKE_F2=1 FLUTTER="$TMP/iki/bin/flutter" bash "$ROOT/tool/ci_local_test.sh" 2>&1)"; rc=$?
{ [ "$rc" -eq 1 ] && echo "$out" | tail -n 1 | grep -q '^00:00 +13 ~1 -1: toplam'; } \
  && ok "test adımı: 2. aşama düşerse çıkış 1, düşen sayılır" || bad "test adımı 2. aşama düşüşü: rc=$rc"
out="$(FAKE_RC1=1 FLUTTER="$TMP/iki/bin/flutter" bash "$ROOT/tool/ci_local_test.sh" 2>&1)"; rc=$?
[ "$rc" -eq 1 ] && [ "$(grep -c -e '--concurrency=1 --tags' "$TMP/iki.calls")" -ge 3 ] \
  && ok "test adımı: 1. aşama düşse de 2. aşama koşar, çıkış 1" || bad "test adımı 1. aşama düşüşü: rc=$rc"

# 9) LIFE-025 makbuz: temiz ağaçta PASS + sha=<40> · kirli=hayır; kirli ağaçta PASS YAZILAMAZ (FAIL · kirli=evet);
#    araç yoksa adım FAIL değil UNRUN(<araç> yok) olur ve sonuç satırında sayılır. Sahte depo + sahte deno ile (flutter gerekmez).
R="$TMP/repo"; mkdir -p "$R/tool" "$R/bin"
cp "$ROOT/tool/ci_local.sh" "$ROOT/tool/ci_local_extra.sh" "$R/tool/"
printf '#!/bin/sh\nexit 0\n' > "$R/tool/edge_functions_check.sh"
printf '#!/bin/sh\nexit 0\n' > "$R/bin/deno"; chmod +x "$R/bin/deno"
git -C "$R" init -q -b main 2>/dev/null
git -C "$R" add -- tool bin
git -C "$R" -c user.email=t@t -c user.name=t -c commit.gpgsign=false commit -q -m fixture 2>/dev/null
HEADSHA="$(git -C "$R" rev-parse HEAD)"
RUNPATH="$R/bin:/usr/bin:/bin"
PATH="$RUNPATH" "$R/tool/ci_local.sh" --only deno --no-lock --out "$TMP/e1" >/dev/null 2>&1; rc=$?
last="$(tail -n 1 "$TMP/e1/result.txt")"
{ [ "$rc" -eq 0 ] && echo "$last" | grep -q "^CI-LOCAL KISMI · profil=kismi(deno) · .* · skip=0 · .* · taban=[0-9a-f]\{8\} · sha=$HEADSHA · kirli=hayır$"; } \
  && ok "makbuz: kısmi koşu PASS DEĞİL KISMI; taban=<8> sha=<40> kirli=hayır" || bad "makbuz kısmi: rc=$rc son='$last'"
PATH="/usr/bin:/bin" "$R/tool/ci_local.sh" --only deno --no-lock --out "$TMP/e3" >/dev/null 2>&1; rc=$?
last="$(tail -n 1 "$TMP/e3/result.txt")"
{ [ "$rc" -eq 0 ] && echo "$last" | grep -q ' · unrun=1(deno) · ' && grep -q $'\tUNRUN\t' "$TMP/e3/steps.tsv" && grep -q 'UNRUN(deno yok)' "$TMP/e3/steps.tsv"; } \
  && ok "deno yok: FAIL değil UNRUN(deno yok), sonuç satırında unrun=1(deno)" || bad "UNRUN sayımı: rc=$rc son='$last'"
: > "$R/iz.txt"   # izlenmeyen dosya = kirli ağaç
PATH="$RUNPATH" "$R/tool/ci_local.sh" --only deno --no-lock --out "$TMP/e2" >/dev/null 2>&1; rc=$?
last="$(tail -n 1 "$TMP/e2/result.txt")"
{ [ "$rc" -eq 1 ] && echo "$last" | grep -q "^CI-LOCAL FAIL · .* · kirli=evet$"; } \
  && ok "makbuz: kirli ağaçta PASS yazılmaz (FAIL, kirli=evet, çıkış 1)" || bad "makbuz kirli ağaç: rc=$rc son='$last'"

# 10) ek adım betiği: bilinmeyen adım 64; araç yokken secrets/sql UNRUN (77); sql'de stack yoksa UNRUN(stack yok).
bash "$ROOT/tool/ci_local_extra.sh" yok >/dev/null 2>&1; [ "$?" -eq 64 ] && ok "extra: bilinmeyen adım 64" || bad "extra: kullanım kodu"
out="$(PATH=/usr/bin:/bin bash "$ROOT/tool/ci_local_extra.sh" secrets 2>&1)"; rc=$?
{ [ "$rc" -eq 77 ] && echo "$out" | tail -n 1 | grep -qx 'UNRUN(gitleaks yok)'; } && ok "extra secrets: gitleaks yok → UNRUN(gitleaks yok)" || bad "extra secrets: rc=$rc"
out="$(PATH=/usr/bin:/bin bash "$ROOT/tool/ci_local_extra.sh" osv 2>&1)"; rc=$?
{ [ "$rc" -eq 77 ] && echo "$out" | tail -n 1 | grep -qx 'UNRUN(osv-scanner yok)'; } && ok "extra osv: araç yok → UNRUN" || bad "extra osv: rc=$rc"
# Edge Function kilitleri: kendiliğinden bulunur; okunamayan kilitte tarama başlamaz, kırmızı.
O="$TMP/osv"; mkdir -p "$O/bin" "$O/repo/tool" "$O/repo/supabase/functions/eski" "$O/repo/supabase/functions/bos"
cp "$ROOT/tool/deno_lock_packages.py" "$O/repo/tool/"
printf '#!/bin/sh\nexit 0\n' > "$O/bin/curl"
printf '#!/bin/sh\necho "$*"\nfor a in "$@"; do case "$a" in osv-scanner:*) cat "${a#osv-scanner:}";; esac; done\n' > "$O/bin/osv-scanner"
chmod +x "$O/bin/curl" "$O/bin/osv-scanner"
osv() { PATH="$O/bin:$PATH" CI_LOCAL_ROOT="$O/repo" CI_LOCAL_OUT="$O/out" bash "$ROOT/tool/ci_local_extra.sh" osv 2>&1; }
echo '{"version":"5","specifiers":{"npm:@s/a@1":"1.2.3"},"npm":{"@s/a@1.2.3_b@4.5.6":{},"b@4.5.6":{}}}' > "$O/repo/supabase/functions/eski/deno.lock"
echo '{"version":"5"}' > "$O/repo/supabase/functions/bos/deno.lock"
out="$(osv)"; rc=$?
{ [ "$rc" -eq 0 ] && grep -q 'scan source -L pubspec.lock -L osv-scanner:.*/eski.json$' <<<"$out" && grep -q 'bos uzak paket kullanmıyor' <<<"$out" \
  && grep -qF '{"name": "@s/a", "version": "1.2.3", "ecosystem": "npm"}' <<<"$out" && grep -qF '{"name": "b", "version": "4.5.6", "ecosystem": "npm"}' <<<"$out"; } \
  && ok "extra osv: deno.lock paketleri taranır, paketsiz fonksiyon adıyla söylenir" || bad "extra osv deno.lock: rc=$rc $out"
mkdir -p "$O/repo/supabase/functions/yeni"; cp "$O/repo/supabase/functions/eski/deno.lock" "$O/repo/supabase/functions/yeni/"
osv | grep -q -- '-L osv-scanner:.*/yeni.json' && ok "extra osv: yeni fonksiyon kendiliğinden taranır" || bad "extra osv: yeni fonksiyon"
for bad_lock in '{' '{"version":"6"}' '{"version":"5","npm":{"adsiz":{}}}' '{"version":"5","jsr":{"@a/b@1.0.0":{}}}' '{"version":"5","remote":{"https://x/y.ts":"0"}}' '{"version":"5","specifiers":{"npm:b@4":"4.5.6"}}' ''; do
  if [ -n "$bad_lock" ]; then echo "$bad_lock" > "$O/repo/supabase/functions/yeni/deno.lock"; else
    mv "$O/repo/supabase/functions/yeni/deno.lock" "$O/repo/supabase/functions/yeni/index.ts"; fi
  out="$(osv)"; rc=$?
  { [ "$rc" -eq 1 ] && grep -q '❌ yeni/deno.lock' <<<"$out" && ! grep -q 'scan source' <<<"$out"; } \
    && ok "extra osv: '${bad_lock:-kilit yok}' kırmızı" || bad "extra osv: '${bad_lock:-kilit yok}' rc=$rc $out"
done
mkdir -p "$TMP/psqlbin"; printf '#!/bin/sh\nexit 2\n' > "$TMP/psqlbin/psql"; chmod +x "$TMP/psqlbin/psql"
out="$(PATH="$TMP/psqlbin:/usr/bin:/bin" bash "$ROOT/tool/ci_local_extra.sh" sql 2>&1)"; rc=$?
{ [ "$rc" -eq 77 ] && echo "$out" | tail -n 1 | grep -qx 'UNRUN(stack yok)'; } && ok "extra sql: stack yok → UNRUN(stack yok)" || bad "extra sql: rc=$rc"

# 11) değişen satır kapsaması + lisans denetimi (python birim testleri).
python3 -I "$ROOT/tool/tests/test_ci_local_python.py" >/dev/null 2>&1 && ok "diffcov + lisans python testleri" || bad "diffcov/lisans python testleri düştü"

# 12) kapsama bayrakları yalnız CI_LOCAL_COVERAGE_DIR varken eklenir (a1.info / a2.info).
mkdir -p "$TMP/cov/bin"
printf '#!/bin/sh\necho "$*" >> "%s/cov.calls"\necho "00:01 +1: ok"\nexit 0\n' "$TMP" > "$TMP/cov/bin/flutter"; chmod +x "$TMP/cov/bin/flutter"
CI_LOCAL_COVERAGE_DIR="$TMP/cov/out" FLUTTER="$TMP/cov/bin/flutter" bash "$ROOT/tool/ci_local_test.sh" >/dev/null 2>&1
[ "$(sed -n 1p "$TMP/cov.calls")" = "test --reporter compact --coverage --coverage-path $TMP/cov/out/a1.info --exclude-tags nested-flutter" ] \
  && [ "$(sed -n 2p "$TMP/cov.calls")" = "test --reporter compact --concurrency=1 --coverage --coverage-path $TMP/cov/out/a2.info --tags nested-flutter" ] \
  && ok "kapsama: iki aşama da --coverage-path alır" || bad "kapsama bayrakları"

# 13) LIFE-090a: step_gates politika denetimini ve testini çağırır, çıkış kodu rc=1 ile yayılır.
gates="$(sed -n '/^step_gates()/,/^}/p' "$ROOT/tool/ci_local.sh")"
{ echo "$gates" | grep -q 'python3 -I tool/policy_check.py || rc=1' && echo "$gates" | grep -q 'PYTHONDONTWRITEBYTECODE=1 python3 -I tool/tests/test_policy_check.py || rc=1'; } \
  && ok "step_gates policy_check + testini çağırır" || bad "step_gates policy_check çağrısı yok"

# Geçici dizin ($TMP) küçüktür ve işletim sistemi temizler; silme bilerek yapılmaz (rm -r yasağı).
[ "$fail" -eq 0 ] && echo "ci_local sözleşme testi: TEMİZ" || echo "ci_local sözleşme testi: DÜŞTÜ"
exit "$fail"
