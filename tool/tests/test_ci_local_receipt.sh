#!/usr/bin/env bash
# LIFE-025 — ci_local.sh makbuz sözleşmesi, SAHTE araçlarla uçtan uca (flutter/ağ/cargo gerekmez):
# PASS yalnız pr/main + unrun=0 + temiz ağaç + sabit HEAD; EKSİK (çıkış 2) · HIZLI · KISMI · FAIL · 64 ve skip sayımı.
set -u
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/ci_local_receipt.XXXXXX")" || exit 70
fail=0
ok()  { echo "ok   - $1"; }
bad() { echo "FAIL - $1"; fail=1; }

# mk <ad> → temiz sahte depo (tüm araçlar sahte; her adım PASS verir). Yol: $TMP/<ad>
mk() {
  local R="$TMP/$1"
  mkdir -p "$R/tool/tests" "$R/bin" "$R/lib" "$R/test" "$R/supabase/tests" "$R/supabase/local" "$R/rust/crate"
  cp "$ROOT/tool/ci_local.sh" "$ROOT/tool/ci_local_extra.sh" "$ROOT/tool/ci_local_test.sh" \
     "$ROOT/tool/ci_local_rust_pubget.sh" "$ROOT/tool/ci_local_diffcov.py" "$R/tool/"
  cp "$ROOT/rust/gates.sh" "$R/rust/"
  for s in architecture_check.sh honesty_check.sh edge_functions_check.sh android_components.sh; do printf '#!/bin/sh\nexit 0\n' > "$R/tool/$s"; done
  for s in tool/license_check.py tool/component_check.py tool/policy_check.py tool/build_settings.py tool/tests/test_policy_check.py tool/generate_catalog_locales.py tool/tests/test_generate_catalog_locales.py tool/legal_site_parity.test.mjs tool/startup_measurement_contract.test.mjs supabase/local/migration_proof.py supabase/local/replay.py supabase/local/ai_gateway_races.py supabase/local/load_shapes.py supabase/local/sync_capacity.py; do
    printf 'import sys\nsys.exit(0)\n' > "$R/$s"
  done
  : > "$R/test/architecture_test.dart"; : > "$R/supabase/tests/a.sql"; : > "$R/rust/crate/Cargo.toml"; : > "$R/lib/a.dart"
  for b in rg node deno gitleaks osv-scanner curl psql cargo; do printf '#!/bin/sh\nexit 0\n' > "$R/bin/$b"; done
  cat > "$R/bin/flutter" <<'EOF'
#!/bin/sh
case "$1" in
  --version) echo "Flutter fake"; exit 0 ;;
  analyze) [ -n "${FAKE_MOVE_HEAD:-}" ] && git -c user.email=t@t -c user.name=t -c commit.gpgsign=false commit -q --allow-empty -m kayma; echo "No issues found!"; exit 0 ;;
  test)
    while [ $# -gt 0 ]; do [ "$1" = "--coverage-path" ] && { shift; mkdir -p "$(dirname "$1")"; printf 'SF:lib/a.dart\nDA:1,1\nend_of_record\n' > "$1"; }; shift; done
    echo "00:01 +5: All tests passed!"; exit 0 ;;
esac
exit 0
EOF
  chmod +x "$R"/bin/*
  git -C "$R" init -q -b main 2>/dev/null
  git -C "$R" add -- . 2>/dev/null
  git -C "$R" -c user.email=t@t -c user.name=t -c commit.gpgsign=false commit -q -m fixture 2>/dev/null
  echo "$R"
}
run() { # run <repo> <out> <args...> → çıkış kodu; stdout/stderr atılır
  local R="$1" O="$2"; shift 2
  PATH="$R/bin:/usr/bin:/bin" "$R/tool/ci_local.sh" --no-lock --out "$TMP/$O" "$@" >/dev/null 2>"$TMP/$O.err"
}
last() { tail -n 1 "$TMP/$1/result.txt"; }

# A) her şey koştu → PASS, çıkış 0, unrun=0, skip=0, taban/sha/kirli.
R="$(mk a)"; run "$R" oa; rc=$?
L="$(last oa)"; SHA="$(git -C "$R" rev-parse HEAD)"
{ [ "$rc" -eq 0 ] && echo "$L" | grep -q "^CI-LOCAL PASS · profil=pr · .* · unrun=0 · skip=0 · .* · taban=[0-9a-f]\{8\} · sha=$SHA · kirli=hayır$"; } \
  && ok "pr profili, hepsi koştu: PASS, çıkış 0" || bad "A PASS: rc=$rc son='$L' hata='$(cat "$TMP/oa.err")'"
N="$(grep -c . "$TMP/oa/steps.tsv")"
{ [ "$N" = 14 ] && ! grep -qE $'\t(FAIL|UNRUN)\t' "$TMP/oa/steps.tsv"; } \
  && ok "A: 14 adım, FAIL/UNRUN yok" || bad "A: adım sayısı $N (beklenen 14) ya da FAIL/UNRUN adım var"

# B) unrun>0 (psql + cargo yok) → EKSİK, çıkış 2, PASS değil. Araçlar bin'den çıkarılıp yeniden commit'lenmez; PATH'ten gizlenir.
R="$(mk b)"; mkdir -p "$TMP/b-bin"; for b in rg node deno gitleaks osv-scanner curl flutter; do cp "$R/bin/$b" "$TMP/b-bin/"; done
PATH="$TMP/b-bin:/usr/bin:/bin" "$R/tool/ci_local.sh" --no-lock --out "$TMP/ob" >/dev/null 2>&1; rc=$?
L="$(last ob)"
{ [ "$rc" -eq 2 ] && echo "$L" | grep -q '^CI-LOCAL EKSİK · profil=pr · .* · unrun=2(sql,rust) · '; } \
  && ok "unrun>0: EKSİK, çıkış 2, unrun=2(sql,rust)" || bad "B EKSİK: rc=$rc son='$L'"

# C) --quick → HIZLI (PASS değil), çıkış 0.
R="$(mk c)"; run "$R" oc --quick; rc=$?; L="$(last oc)"
{ [ "$rc" -eq 0 ] && echo "$L" | grep -q '^CI-LOCAL HIZLI · profil=quick · '; } && ok "--quick: HIZLI, çıkış 0" || bad "C HIZLI: rc=$rc son='$L'"

# D) --only: KISMI; bilinmeyen ad 64; profilde koşmayan ad 64 (adım koşmadan PASS yok).
R="$(mk d)"; run "$R" od --only deno; rc=$?; L="$(last od)"
{ [ "$rc" -eq 0 ] && echo "$L" | grep -q '^CI-LOCAL KISMI · profil=kismi(deno) · '; } && ok "--only: KISMI" || bad "D KISMI: rc=$rc son='$L'"
run "$R" od2 --only yok_adi; [ "$?" -eq 64 ] && ok "--only bilinmeyen ad: 64" || bad "D bilinmeyen ad kodu"
run "$R" od3 --quick --only license; [ "$?" -eq 64 ] && ok "--only profilde koşmayan ad: 64" || bad "D profil dışı ad kodu"

# E) HEAD koşu sırasında kayarsa FAIL (makbuz geçersiz), çıkış 1.
R="$(mk e)"; FAKE_MOVE_HEAD=1 run "$R" oe; rc=$?; L="$(last oe)"
{ [ "$rc" -eq 1 ] && echo "$L" | grep -q '^CI-LOCAL FAIL · ' && grep -q 'HEAD koşu sırasında değişti' "$TMP/oe.err"; } \
  && ok "HEAD kaydı: FAIL, çıkış 1" || bad "E HEAD kayması: rc=$rc son='$L'"

# F) kirli ağaç: PASS yok; skip sayımı: rust/ yok → skip=1(rust) ve PASS.
R="$(mk f)"; : > "$R/iz.txt"; run "$R" of; rc=$?; L="$(last of)"
{ [ "$rc" -eq 1 ] && echo "$L" | grep -q '^CI-LOCAL FAIL · .* · kirli=evet$'; } && ok "kirli ağaç: FAIL" || bad "F kirli: rc=$rc son='$L'"
R="$(mk g)"; git -C "$R" rm -q -r rust >/dev/null 2>&1; git -C "$R" -c user.email=t@t -c user.name=t -c commit.gpgsign=false commit -q -m rustsiz 2>/dev/null
run "$R" og; rc=$?; L="$(last og)"
{ [ "$rc" -eq 0 ] && echo "$L" | grep -q '^CI-LOCAL PASS · .* · unrun=0 · skip=1(rust) · '; } && ok "rust/ yok: skip=1(rust), PASS" || bad "G skip: rc=$rc son='$L'"

# I) sql adımının beş yardımcı betiği sonucu belirler: biri düşerse FAIL (çıkış 1); replay, yarış ya da yük denemesi 77 verirse EKSİK (çıkış 2).
for spec in "migration_proof 1" "replay 1" "replay 77" "ai_gateway_races 1" "ai_gateway_races 77" "load_shapes 1" "load_shapes 77" "sync_capacity 1" "sync_capacity 77"; do
  set -- $spec
  R="$(mk "i-$1-$2")"; printf 'import sys\nsys.exit(%s)\n' "$2" > "$R/supabase/local/$1.py"
  git -C "$R" -c user.email=t@t -c user.name=t -c commit.gpgsign=false commit -q -am dusen 2>/dev/null
  run "$R" "oi-$1-$2"; rc=$?; L="$(last "oi-$1-$2")"
  if [ "$2" = 77 ]; then want=2; pattern='^CI-LOCAL EKSİK · .* · unrun=1(sql) · '; else want=1; pattern='^CI-LOCAL FAIL · '; fi
  { [ "$rc" -eq "$want" ] && echo "$L" | grep -q "$pattern" && [ "$(grep -cE $'\t(FAIL|UNRUN)\t' "$TMP/oi-$1-$2/steps.tsv")" = 1 ]; } \
    && ok "$1 çıkış $2: makbuz çıkış $want" || bad "I $1 $2: rc=$rc son='$L'"
done

# H) Yeniden giriş koruması (iç içe kilit isteği yok). Sahte kilit aracı her çağrıyı ve KENDİ ortamındaki
#    AGIR_IS_KILIDI_TUTULUYOR değerini kaydeder (arac=), sonra komutu koşar; sahte cargo (rust adımının çocuğu) aldığı
#    değeri kaydeder (cocuk=). Değişken araca değil, yalnız kilit alındıktan sonra çocuğa gitmeli. Dış değer sızmasın: env -u.
cat > "$TMP/fakelock" <<'EOF'
#!/bin/sh
echo "arac tutuluyor=${AGIR_IS_KILIDI_TUTULUYOR:-bos}" >> "$FAKE_LOCK_LOG"
[ "$1" = calistir ] && [ "$2" = -- ] || exit 64
shift 2
exec "$@"
EOF
mkdir -p "$TMP/hbin"
printf '#!/bin/sh\necho "cocuk tutuluyor=${AGIR_IS_KILIDI_TUTULUYOR:-bos}" >> "$FAKE_LOCK_LOG"\nexit 0\n' > "$TMP/hbin/cargo"
chmod +x "$TMP/fakelock" "$TMP/hbin/cargo"
R="$(mk h)"
# H1) kilit tutulmuyor: üç ağır adım (rust, test, apk_smoke) kilidi ister; araç değişkeni görmez, çocuk (rust/gates.sh'in 8 cargo çağrısı: fmt --version, clippy --version, fmt --check, clippy, test, deny --version, iki deny check) görür; kilit=evet.
: > "$TMP/h1.lock"
env -u AGIR_IS_KILIDI_TUTULUYOR FAKE_LOCK_LOG="$TMP/h1.lock" AGIR_IS_KILIDI="$TMP/fakelock" PATH="$TMP/hbin:$R/bin:/usr/bin:/bin" \
  "$R/tool/ci_local.sh" --out "$TMP/oh1" >/dev/null 2>&1; rc=$?; L="$(last oh1)"
{ [ "$rc" -eq 0 ] && echo "$L" | grep -q '^CI-LOCAL PASS · .* · kilit=evet · ' \
  && [ "$(grep -c '^arac tutuluyor=bos$' "$TMP/h1.lock")" = 3 ] && [ "$(grep -c '^arac ' "$TMP/h1.lock")" = 3 ] \
  && [ "$(grep -c '^cocuk tutuluyor=1$' "$TMP/h1.lock")" = 8 ] && [ "$(grep -c '^cocuk ' "$TMP/h1.lock")" = 8 ]; } \
  && ok "kilit tutulmuyor: 3 ağır adım kilit ister, araç değişkeni görmez, çocuk tutuluyor=1, kilit=evet" \
  || bad "H1: rc=$rc son='$L' kilit-kaydı='$(tr '\n' ';' < "$TMP/h1.lock")'"
# H2) çağıran kilidi tutuyor: hiçbir adım kilidi yeniden istemez (iç içe bekleme yok), makbuz kilit=dış, PASS.
: > "$TMP/h2.lock"
AGIR_IS_KILIDI_TUTULUYOR=1 FAKE_LOCK_LOG="$TMP/h2.lock" AGIR_IS_KILIDI="$TMP/fakelock" PATH="$R/bin:/usr/bin:/bin" \
  "$R/tool/ci_local.sh" --out "$TMP/oh2" >/dev/null 2>&1; rc=$?; L="$(last oh2)"
{ [ "$rc" -eq 0 ] && echo "$L" | grep -q '^CI-LOCAL PASS · .* · kilit=dış · ' && [ ! -s "$TMP/h2.lock" ] \
  && [ "$(awk -F'\t' '$4=="dış"' "$TMP/oh2/steps.tsv" | wc -l | tr -d ' ')" = 3 ]; } \
  && ok "kilit tutuluyor: yeniden istek 0, 3 ağır adım kilit=dış, PASS" \
  || bad "H2: rc=$rc son='$L' kilit-kaydı='$(tr '\n' ';' < "$TMP/h2.lock")'"
# H3) --no-lock baskındır: değişken olsa da kilit=hayır, istek 0.
: > "$TMP/h3.lock"
AGIR_IS_KILIDI_TUTULUYOR=1 FAKE_LOCK_LOG="$TMP/h3.lock" AGIR_IS_KILIDI="$TMP/fakelock" PATH="$R/bin:/usr/bin:/bin" \
  "$R/tool/ci_local.sh" --no-lock --out "$TMP/oh3" >/dev/null 2>&1; rc=$?; L="$(last oh3)"
{ [ "$rc" -eq 0 ] && echo "$L" | grep -q ' · kilit=hayır · ' && [ ! -s "$TMP/h3.lock" ]; } \
  && ok "--no-lock + değişken: kilit=hayır, istek 0" || bad "H3: rc=$rc son='$L'"

[ "$fail" -eq 0 ] && echo "ci_local makbuz testi: TEMİZ" || echo "ci_local makbuz testi: DÜŞTÜ"
exit "$fail"
