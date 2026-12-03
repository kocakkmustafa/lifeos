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

# Geçici dizin ($TMP) küçüktür ve işletim sistemi temizler; silme bilerek yapılmaz (rm -r yasağı).
[ "$fail" -eq 0 ] && echo "ci_local sözleşme testi: TEMİZ" || echo "ci_local sözleşme testi: DÜŞTÜ"
exit "$fail"
