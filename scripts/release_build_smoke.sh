#!/usr/bin/env bash
# Unsigned release compilation only; never a store/signing entrypoint.
# Supply the intended absolute Flutter executable (CI currently pins 3.44.9):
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
readonly lifeos_expected_flutter_version="3.44.9"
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
  fail "Flutter version mismatch: this smoke command requires Flutter 3.44.9, matching CI."

# Preserve the resolved dependency lock; the build must not resolve it again.
"$lifeos_flutter_bin" pub get --enforce-lockfile
if [[ "${BUILD_IOS:-0}" == 1 ]]; then
  "$lifeos_flutter_bin" build ios --release --no-codesign --no-pub
else
  "$lifeos_flutter_bin" build apk --release --no-pub
fi

echo "Unsigned release compilation finished; not a signed or submittable store artifact."
echo "Current AAB 16 KiB checks, provider/privacy/R2 receipts, immutable signing and final package verification remain separate gates."
