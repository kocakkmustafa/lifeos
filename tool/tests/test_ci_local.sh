#!/usr/bin/env bash
# LIFE-006 — tool/ci_local.sh sözleşme testi (flutter gerektirmez): --dry-run kaydı ve kanca düşüşü.
set -u
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/ci_local_test.XXXXXX")" || exit 70
fail=0
ok()  { echo "ok   - $1"; }
bad() { echo "FAIL - $1"; fail=1; }

# 1) dry-run: çıkış 0, son satır biçimi, 6 adım (pr profili), ağır adımlar kilit etiketi taşır.
out="$("$ROOT/tool/ci_local.sh" --dry-run --out "$TMP/pr" 2>&1)"; rc=$?
[ "$rc" -eq 0 ] && ok "dry-run çıkış 0" || bad "dry-run çıkış $rc"
echo "$out" | grep -qE '^CI-LOCAL PLAN · profil=pr · sha=[0-9a-f]{8}(\+kirli)? · analyze=- · test=- · süre=[0-9]+s · kilit=(evet|hayır|yok) · out=' \
  && ok "son satır biçimi" || bad "son satır biçimi"
[ "$(wc -l < "$TMP/pr/steps.tsv" | tr -d ' ')" = 6 ] && ok "pr profili 6 adım" || bad "pr profili adım sayısı"
[ -f "$TMP/pr/summary.md" ] && [ -f "$TMP/pr/result.txt" ] && ok "summary.md + result.txt" || bad "kayıt dosyaları"

# 2) quick profili 4 adım, main profili 8 adım.
"$ROOT/tool/ci_local.sh" --dry-run --quick --out "$TMP/q" >/dev/null 2>&1
[ "$(wc -l < "$TMP/q/steps.tsv" | tr -d ' ')" = 4 ] && ok "quick 4 adım" || bad "quick adım sayısı"
"$ROOT/tool/ci_local.sh" --dry-run --main --out "$TMP/m" >/dev/null 2>&1
[ "$(wc -l < "$TMP/m/steps.tsv" | tr -d ' ')" = 8 ] && ok "main 8 adım" || bad "main adım sayısı"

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

# Geçici dizin ($TMP) küçüktür ve işletim sistemi temizler; silme bilerek yapılmaz (rm -r yasağı).
[ "$fail" -eq 0 ] && echo "ci_local sözleşme testi: TEMİZ" || echo "ci_local sözleşme testi: DÜŞTÜ"
exit "$fail"
