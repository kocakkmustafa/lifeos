#!/usr/bin/env bash
# Unsigned release compilation only; never a store/signing entrypoint.
# Supply the intended absolute Flutter executable (CI currently pins 3.47.5):
# LIFEOS_FLUTTER_BIN=/absolute/sdk/bin/flutter bash scripts/release_build_smoke.sh
# Add BUILD_IOS=1 for an unsigned iOS release compilation.
set -euo pipefail
cd "$(dirname "$0")/.."

fail() {
  echo "$1" >&2
  exit 2
}

[[ "$#" == 0 ]] || fail "No arguments accepted; this command only compiles unsigned smoke artifacts."
case "${BUILD_IOS:-0}" in
  0|1) ;;
  *) fail "BUILD_IOS must be 0 or 1." ;;
esac

readonly lifeos_flutter_bin="${LIFEOS_FLUTTER_BIN:-}"
readonly lifeos_expected_flutter_version="3.47.5"
[[ "$lifeos_flutter_bin" == /* && -f "$lifeos_flutter_bin" && -x "$lifeos_flutter_bin" ]] ||
  fail "LIFEOS_FLUTTER_BIN must name an executable absolute Flutter path."
command -v python3 >/dev/null 2>&1 || fail "python3 is required to validate the Flutter version."

# Override inherited intent before any Flutter call. Gradle ignores local keys
# in this mode. iOS also receives --no-codesign below.
export LIFEOS_UNSIGNED_PREPARATION=1
if ! lifeos_flutter_version="$("$lifeos_flutter_bin" --version --machine |
  python3 -c 'import json, sys; print(json.load(sys.stdin)["frameworkVersion"])' 2>/dev/null)"; then
  fail "Unable to verify the requested Flutter executable."
fi
[[ "$lifeos_flutter_version" == "$lifeos_expected_flutter_version" ]] ||
  fail "Flutter version mismatch: this smoke command requires Flutter 3.47.5, matching CI."

# Enforce the resolved dependency lock before normal Flutter plugin preparation.
# --no-pub skips release plugin filtering and can retain dev-only registrants.
"$lifeos_flutter_bin" pub get --enforce-lockfile
lock_sha256() {
  python3 -c 'from pathlib import Path; import hashlib; print(hashlib.sha256(Path("pubspec.lock").read_bytes()).hexdigest())'
}
if ! lifeos_lock_sha_before="$(lock_sha256)"; then
  fail "Unable to fingerprint the enforced dependency lock."
fi
readonly lifeos_lock_sha_before
if [[ "${BUILD_IOS:-0}" == 1 ]]; then
  "$lifeos_flutter_bin" build ios --release --no-codesign --dart-define=BUILD_ENV=smoke
else
  "$lifeos_flutter_bin" build apk --release --dart-define=BUILD_ENV=smoke
fi

if ! lifeos_lock_sha_after="$(lock_sha256)"; then
  fail "Dependency lock missing after Flutter plugin preparation."
fi
[[ "$lifeos_lock_sha_after" == "$lifeos_lock_sha_before" ]] ||
  fail "Dependency lock changed during Flutter plugin preparation; artifact is not accepted."

echo "Unsigned release compilation finished; not a signed or submittable store artifact."
echo "Current AAB 16 KiB checks, provider/privacy/R2 receipts, immutable signing and final package verification remain separate gates."
