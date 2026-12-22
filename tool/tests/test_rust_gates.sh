#!/usr/bin/env bash
# LIFE-203 — rust/gates.sh sözleşme testi, SAHTE cargo ile (gerçek cargo gerekmez).
# Sözleşme: 0 PASS · 1 FAIL · 77 UNRUN · 78 SKIP; bir adım düşse de beş adım koşar; FAIL, UNRUN'a baskın.
set -u
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TMP="$(mktemp -d "${TMPDIR:-/tmp}/rust_gates_test.XXXXXX")" || exit 70
trap 'rm -rf "$TMP"' EXIT
fail=0
ok()  { echo "ok   - $1"; }
bad() { echo "FAIL - $1"; fail=1; }

# mk <ad> → sahte depo ($TMP/<ad>): gates.sh + rust/crate/Cargo.toml + bin/cargo (davranış ortam değişkenlerinden).
#   FAKE_FAIL=<alt komut>  → o alt komut (fmt|clippy|test|deny) 1 ile düşer
#   FAKE_NO=<alt komut>    → `<alt> --version` 1 ile düşer (bileşen/araç yok)
#   FAKE_LOG               → çağrı kaydı
mk() {
  local R="$TMP/$1"
  mkdir -p "$R/rust/crate" "$R/bin"
  cp "$ROOT/rust/gates.sh" "$R/rust/"
  : > "$R/rust/crate/Cargo.toml"
  cat > "$R/bin/cargo" <<'EOF'
#!/bin/sh
echo "$*" >> "$FAKE_LOG"
sub="$1"
case "$2" in --version) [ "${FAKE_NO:-}" = "$sub" ] && exit 1; exit 0 ;; esac
[ "${FAKE_FAIL:-}" = "$sub" ] && exit 1
exit 0
EOF
  chmod +x "$R/bin/cargo"
  echo "$R"
}

# run <depo> → rc; env: FAKE_FAIL / FAKE_NO dışarıdan verilir. PATH'te yalnız sahte bin + sistem.
run() {
  local R="$1"; : > "$TMP/log"
  FAKE_LOG="$TMP/log" PATH="$R/bin:/usr/bin:/bin" bash "$R/rust/gates.sh" >"$TMP/out" 2>&1
  return $?
}
ran() { grep -c "^$1 " "$TMP/log"; }

R="$(mk a)"

# 1) hepsi geçer: 0
run "$R"; rc=$?
[ "$rc" -eq 0 ] && ok "hepsi geçer: 0" || bad "PASS rc=$rc"

# 2) bir adım düşer: sonuç 1, beş adım da koşar (cargo-deny iki kez)
for s in fmt clippy test deny; do
  FAKE_FAIL="$s" run "$R"; rc=$?
  n=$(( $(grep -c '^fmt --check' "$TMP/log") + $(grep -c '^clippy --locked' "$TMP/log") + $(grep -c '^test --locked' "$TMP/log") + $(grep -c '^deny --locked check' "$TMP/log") + $(grep -c '^deny --config deny-shipped.toml --locked check bans$' "$TMP/log") ))
  { [ "$rc" -eq 1 ] && [ "$n" -eq 5 ]; } && ok "$s düşer: sonuç 1, beş adım da koştu" || bad "$s düşer: rc=$rc koşan=$n"
done

# 3) cargo-deny yok: 77, UNRUN(cargo-deny yok); diğer üçü koşar
FAKE_NO=deny run "$R"; rc=$?
{ [ "$rc" -eq 77 ] && grep -q '^UNRUN(cargo-deny yok)$' "$TMP/out" && [ "$(ran test)" -eq 1 ]; } \
  && ok "cargo-deny yok: 77 + UNRUN(cargo-deny yok)" || bad "deny yok: rc=$rc"

# 4) rustfmt / clippy bileşeni yok: 77
FAKE_NO=fmt run "$R"; rc=$?
{ [ "$rc" -eq 77 ] && grep -q '^UNRUN(rustfmt yok)$' "$TMP/out"; } && ok "rustfmt yok: 77" || bad "fmt yok: rc=$rc"
FAKE_NO=clippy run "$R"; rc=$?
{ [ "$rc" -eq 77 ] && grep -q '^UNRUN(clippy yok)$' "$TMP/out"; } && ok "clippy yok: 77" || bad "clippy yok: rc=$rc"

# 5) FAIL, UNRUN'a baskın: deny yok + test düşer → 1
FAKE_NO=deny FAKE_FAIL=test run "$R"; rc=$?
[ "$rc" -eq 1 ] && ok "FAIL baskın (deny yok + test düşer): 1" || bad "baskınlık rc=$rc"

# 6) cargo yok: 77, UNRUN(cargo yok)
FAKE_LOG="$TMP/log" PATH="/usr/bin:/bin" bash "$R/rust/gates.sh" >"$TMP/out" 2>&1; rc=$?
{ [ "$rc" -eq 77 ] && grep -q '^UNRUN(cargo yok)$' "$TMP/out"; } && ok "cargo yok: 77" || bad "cargo yok: rc=$rc"

# 7) crate yok: 78
rm -rf "$R/rust/crate"
run "$R"; rc=$?
{ [ "$rc" -eq 78 ] && grep -q '^SKIP(' "$TMP/out"; } && ok "crate yok: 78" || bad "crate yok: rc=$rc"

[ "$fail" -eq 0 ] && echo "rust gates testi: TEMİZ" || echo "rust gates testi: DÜŞTÜ"
exit "$fail"
