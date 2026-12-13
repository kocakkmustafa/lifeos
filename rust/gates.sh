#!/usr/bin/env bash
# LIFE-203 — rust/crate için tek kapı. Komut listesi tek yerde (yerel: tool/ci_local_extra.sh rust · uzak: gate-extras).
# Sıra: fmt --check · clippy -D warnings · test · cargo-deny (advisories, bans, licenses, sources; deny.toml'a göre).
# Biri düşerse sonuç düşer ama hepsi koşar. Araç sürümü rust/crate/rust-toolchain.toml'dan gelir.
# Çıkış: 0 PASS · 1 FAIL · 77 UNRUN (araç yok; son satır `UNRUN(<araç> yok)`) · 78 SKIP (crate yok)
set -u

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CRATE="$ROOT/rust/crate"

[ -f "$CRATE/Cargo.toml" ] || { echo "SKIP(rust/crate yok)"; exit 78; }
command -v cargo >/dev/null 2>&1 || { echo "UNRUN(cargo yok)"; exit 77; }

cd "$CRATE" || exit 70

rc=0
run() {
  echo "==> $*"
  "$@" || { echo "FAIL: $*" >&2; rc=1; }
}

run cargo fmt --check
run cargo clippy --locked --all-targets -- -D warnings
run cargo test --locked

if cargo deny --version >/dev/null 2>&1; then
  run cargo deny --locked check
else
  echo "UNRUN(cargo-deny yok)"
  # Önceki üç adım düştüyse FAIL baskındır; yoksa UNRUN.
  [ "$rc" -eq 0 ] && exit 77
fi

exit $rc
