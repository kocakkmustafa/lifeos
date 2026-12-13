#!/usr/bin/env bash
# LIFE-220 — ci_local `test` adımı: iki AŞAMA, art arda.
#
# Neden: `nested-flutter` etiketli testler kendi içinde `flutter test` başlatır (saat dilimi
# başına taze süreç). İç `flutter test` her açılışta `build/native_assets/macos/libsqlite3mc.dylib`
# dosyasını yeniden yazar. Dış `flutter_tester` aynı anda o kitaplığı yüklüyorsa macOS imza
# denetimi "code signature not valid … library load disallowed by system policy" ile yüklemeyi
# reddeder (kanıt: scratch/2026-12-03-lifeos-kalite/LIFE-220-kanitli-neden.md).
# Çözüm: ana paketi bu testler OLMADAN bitir, sonra yalnız bu testleri tek başına (dışarıda
# sqlite yükleyen başka süreç yokken) koş.
#
# Çıktı: iki aşamanın ham çıktısı + son satırda TOPLAM sayım. `tool/ci_local.sh` ayrıştırıcısı
# "son `+N ~S -F:` satırı"nı okur; o satır burada iki aşamanın toplamı olarak yazılır.
# Çıkış kodu: iki aşamadan biri düşerse 1 (ikisi de koşar; hangisinin düştüğü görünsün).
set -u
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT" || exit 70
FLUTTER="${FLUTTER:-flutter}"
TAG="nested-flutter"
TMPD="$(mktemp -d "${TMPDIR:-/tmp}/ci_local_test.XXXXXX")" || exit 70

# sayim <günlük> → "P S F" (günlüğün son `+N ~S -F:` satırı; yoksa "0 0 0")
sayim() {
  local line p s f
  line="$(tr '\r' '\n' < "$1" | grep -E '\+[0-9]+[^:]*:' | tail -n 1)"
  p="$(printf '%s' "$line" | sed -nE 's/.*\+([0-9]+).*/\1/p')"; p="${p:-0}"
  s="$(printf '%s' "$line" | sed -nE 's/.*~([0-9]+).*/\1/p')"; s="${s:-0}"
  f="$(printf '%s' "$line" | sed -nE 's/.*-([0-9]+).*/\1/p')"; f="${f:-0}"
  echo "$p $s $f"
}

# LIFE-025: CI_LOCAL_COVERAGE_DIR doluysa iki aşama da kapsama yazar (a1.info, a2.info); değişen-satır kapısı bunları okur.
# Boşsa komut satırı ESKİSİYLE birebir aynıdır.
COV1=(); COV2=()
if [ -n "${CI_LOCAL_COVERAGE_DIR:-}" ]; then
  mkdir -p "$CI_LOCAL_COVERAGE_DIR" || exit 70
  COV1=(--coverage --coverage-path "$CI_LOCAL_COVERAGE_DIR/a1.info")
  COV2=(--coverage --coverage-path "$CI_LOCAL_COVERAGE_DIR/a2.info")
fi

rc=0
echo "== aşama 1/2: ana paket (--exclude-tags $TAG)"
"$FLUTTER" test --reporter compact ${COV1[@]+"${COV1[@]}"} --exclude-tags "$TAG" 2>&1 | tee "$TMPD/a1.log"
r1=${PIPESTATUS[0]}
echo
echo "== aşama 2/2: iç içe flutter test (--tags $TAG, --concurrency=1)"
"$FLUTTER" test --reporter compact --concurrency=1 ${COV2[@]+"${COV2[@]}"} --tags "$TAG" 2>&1 | tee "$TMPD/a2.log"
r2=${PIPESTATUS[0]}
echo

read -r p1 s1 f1 <<< "$(sayim "$TMPD/a1.log")"
read -r p2 s2 f2 <<< "$(sayim "$TMPD/a2.log")"
P=$((p1 + p2)); S=$((s1 + s2)); F=$((f1 + f2))
if [ "$r1" -ne 0 ] || [ "$r2" -ne 0 ]; then rc=1; fi
echo "aşama 1 çıkış=$r1 (+$p1 ~$s1 -$f1) · aşama 2 çıkış=$r2 (+$p2 ~$s2 -$f2)"
# Son satır: ci_local ayrıştırıcısı bunu okur (biçim compact raporlayıcıyla aynı).
if [ "$F" -gt 0 ]; then
  echo "00:00 +$P ~$S -$F: toplam (iki aşama)"
else
  echo "00:00 +$P ~$S: toplam (iki aşama)"
fi
exit "$rc"
