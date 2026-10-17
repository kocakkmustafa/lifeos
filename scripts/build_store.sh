#!/usr/bin/env bash
#
# LifeOS — candidate-bound store evidence gate (no implicit build/signing).
#
# Validate provider, privacy, independent review and exact unsigned artifacts.
# A separate sealed-artifact workflow must bind source and final signing output.
#
# Kullanım:
#   bash scripts/build_store.sh               # validate; stop before signing
#   bash scripts/build_store.sh sign          # validate; separate signing gate
#
# Missing or invalid evidence fails before any signing test spy can run.
# This script does not load .env, print credential values or change packages.
#
# Current API-first candidate keeps AI disabled, registry empty and budget unset.
# Do not inject provider credentials or E2E flags into this evidence-only gate.
set -euo pipefail
cd "$(dirname "$0")/.."

verify_provider_release_evidence() {
  : "${PROVIDER_ROTATION_RECEIPT:?provider rotation receipt required before signing}"
  : "${PROVIDER_ROTATION_RECEIPT_SHA256:?provider rotation receipt hash required}"
  : "${PROVIDER_BINARY_SCAN_RECEIPT:?binary scan receipt required before signing}"
  : "${PROVIDER_BINARY_SCAN_RECEIPT_SHA256:?binary scan receipt hash required}"
  : "${PROVIDER_PRIVACY_PARITY_RECEIPT:?privacy parity receipt required before signing}"
  : "${PROVIDER_PRIVACY_PARITY_RECEIPT_SHA256:?privacy parity receipt hash required}"
  : "${PROVIDER_INDEPENDENT_R2_RECEIPT:?independent R2 receipt required before signing}"
  : "${PROVIDER_INDEPENDENT_R2_RECEIPT_SHA256:?independent R2 receipt hash required}"
  : "${EXPECTED_CANDIDATE_COMMIT:?candidate commit required before signing}"
  : "${EXPECTED_CANDIDATE_TREE:?candidate tree required before signing}"
  : "${UNSIGNED_ANDROID_ARTIFACT:?unsigned Android artifact required}"
  : "${UNSIGNED_IOS_ARTIFACT:?unsigned iOS artifact required}"
  for pair in \
    "$PROVIDER_ROTATION_RECEIPT:$PROVIDER_ROTATION_RECEIPT_SHA256" \
    "$PROVIDER_BINARY_SCAN_RECEIPT:$PROVIDER_BINARY_SCAN_RECEIPT_SHA256" \
    "$PROVIDER_PRIVACY_PARITY_RECEIPT:$PROVIDER_PRIVACY_PARITY_RECEIPT_SHA256" \
    "$PROVIDER_INDEPENDENT_R2_RECEIPT:$PROVIDER_INDEPENDENT_R2_RECEIPT_SHA256"; do
    path="${pair%:*}"
    expected="${pair##*:}"
    test -f "$path" || { echo "provider release evidence rejected" >&2; exit 2; }
    test "$(shasum -a 256 "$path" | awk '{print $1}')" = "$expected" || {
      echo "provider release evidence rejected" >&2
      exit 2
    }
  done
  python3 tool/provider_release_receipt_check.py \
    --rotation "$PROVIDER_ROTATION_RECEIPT" \
    --scan "$PROVIDER_BINARY_SCAN_RECEIPT" \
    --privacy "$PROVIDER_PRIVACY_PARITY_RECEIPT" \
    --independent-r2 "$PROVIDER_INDEPENDENT_R2_RECEIPT" \
    --commit "$EXPECTED_CANDIDATE_COMMIT" \
    --tree "$EXPECTED_CANDIDATE_TREE" \
    --artifact "$UNSIGNED_ANDROID_ARTIFACT" \
    --artifact "$UNSIGNED_IOS_ARTIFACT"
}

if [[ "${1:-}" == "prepare-unsigned" ]]; then
  echo "Unsigned preparation requires a separate action-time build packet." >&2
  exit 3
fi

# No store release build or signing path may run before the exact provider
# rotation/privacy/R2/binary-scan evidence has been hash-bound and validated.
verify_provider_release_evidence

if [[ "${1:-}" == "sign" ]]; then
  if [[ "${BYOK_TEST_MODE:-0}" == 1 ]]; then
    test -x "${BYOK_SIGNING_SPY:?test signing spy required}"
    exec "$BYOK_SIGNING_SPY"
  fi
  echo "READY_FOR_SEPARATE_ACTION_TIME_SIGNING"
  exit 3
fi

if [[ "${BYOK_TEST_MODE:-0}" == 1 && -n "${BYOK_BUILD_SPY:-}" ]]; then
  test -x "$BYOK_BUILD_SPY"
  exec "$BYOK_BUILD_SPY"
fi

# The receipts bind the supplied unsigned artifact bytes, not a fresh build.
# A real signing flow must bind the clean source and sign those exact inputs,
# then verify the resulting package. Never resolve dependencies or rebuild here.
echo "IMMUTABLE_ARTIFACT_SIGNING_REQUIRED: evidence accepted; no build or signing was performed." >&2
exit 3
