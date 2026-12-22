#!/usr/bin/env bash
# LIFE-203 — rust/crate için tek kapı. Komut listesi tek yerde (yerel: tool/ci_local_extra.sh rust · uzak: gate-extras).
# Sıra: fmt --check · clippy -D warnings · test · cargo-deny (advisories, bans, licenses, sources; deny.toml'a göre)
#   · cargo-deny bağımlılık listesi (yalnız gönderilen sandıklar; deny-shipped.toml'a göre).
# Yasak çağrılar clippy'de (clippy.toml), yasak semboller ve sürüm kilidi testte (tests/gate.rs) denetlenir.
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

unrun=""
# Bileşen/araç yoksa o adım UNRUN sayılır; başka adım düştüyse FAIL baskın kalır.
if cargo fmt --version >/dev/null 2>&1; then
  run cargo fmt --check
else
  echo "UNRUN(rustfmt yok)"; unrun=1
fi
if cargo clippy --version >/dev/null 2>&1; then
  run cargo clippy --locked --all-targets -- -D warnings
else
  echo "UNRUN(clippy yok)"; unrun=1
fi
run cargo test --locked
if cargo deny --version >/dev/null 2>&1; then
  run cargo deny --locked check
  run cargo deny --config deny-shipped.toml --locked check bans
else
  echo "UNRUN(cargo-deny yok)"; unrun=1
fi

[ "$rc" -ne 0 ] && exit 1
[ -n "$unrun" ] && exit 77
exit 0
