#!/bin/bash
# Honesty gate (FAZ 2.3) — catches the regression classes that repeatedly
# slipped past `analyze` + the test suite: fabricated data, dead buttons,
# resurrected fake screens, and creeping hardcoded design colors.
# Companion to tool/architecture_check.sh; both run in CI on every PR/push.
#
# Requires ripgrep (rg). Exit 1 on any hard violation.

echo "🔍 Running Honesty Check..."

FAIL=0

# ── (1) Fabricated biometrics ───────────────────────────────────────────────
# A non-zero numeric literal assigned to a biometric input param is the exact
# systemStrain/overtraining regression (restingHR: 62, hrvCurrent: 55, ...).
# Honest code reads real providers, or passes 0 (no contribution) / null.
echo "Checking for fabricated biometric constants..."
if rg -n --glob 'lib/features/**' -g '!*_test.dart' \
    -e '(restingHR(Current|Baseline)?|hrvCurrent|hrvBaseline|baselineHRV|baselineRHR|currentWeekLoad|previousWeekLoad)\s*:\s*[1-9][0-9.]*'; then
  echo "❌ Hardcoded biometric value passed to a health computation (fabricated data)."
  FAIL=1
fi

# ── (2) Dead buttons ────────────────────────────────────────────────────────
# Empty tap/press handlers = a control that looks live but does nothing.
echo "Checking for dead (empty) tap/press handlers..."
if rg -nU --glob 'lib/**' -g '!*_test.dart' \
    -e 'on(Pressed|Tap|Cta)\s*:\s*\(\s*\)\s*(async\s*)?\{\s*\}'; then
  echo "❌ Empty onPressed/onTap/onCta handler (dead button)."
  FAIL=1
fi

# ── (3) Resurrected fake health-connect screen ──────────────────────────────
# Deleted in FAZ 1.2 (permission always true, sync no-op). The real path is the
# HealthConnectCard widget → healthSyncProvider. This must not come back.
echo "Checking the fake /health/connect screen has not returned..."
if rg -n -g '!*_test.dart' -e 'HealthConnectScreen|/health/connect' lib/; then
  echo "❌ The fake /health/connect screen/route is back — use the real HealthConnectCard flow."
  FAIL=1
fi

# ── (4) Design-token color ratchet ──────────────────────────────────────────
# Named Colors.* outside the token/bridge files must not INCREASE beyond the
# current baseline. FAZ 4 lowers this number as leaks are migrated to LifeTokens;
# never raise it — that's how the design system erodes.
echo "Checking Colors.* leak ratchet..."
BASELINE=31
CURRENT=$(rg -n -g '!tokens.dart' -g '!glass_theme.dart' -g '!*_test.dart' \
    -e 'Colors\.(white|black|red|green|blue|grey|gray|amber|orange|yellow|purple|teal|cyan|pink|indigo|deepPurple|deepOrange|lightBlue|lightGreen|lime|brown)([0-9]{2,3})?' \
    lib/features lib/shared | wc -l | tr -d ' ')
echo "   Colors.* leaks: ${CURRENT} (baseline ${BASELINE})"
if [ "${CURRENT}" -gt "${BASELINE}" ]; then
  echo "❌ Colors.* leaks increased (${CURRENT} > ${BASELINE}). Use LifeTokens.* instead."
  FAIL=1
elif [ "${CURRENT}" -lt "${BASELINE}" ]; then
  echo "   ↓ Leaks reduced below baseline — lower BASELINE in tool/honesty_check.sh to ${CURRENT} to lock the gain."
fi

if [ "${FAIL}" -eq 1 ]; then
  echo ""
  echo "🚫 HONESTY VIOLATION DETECTED. Fix before committing."
  exit 1
else
  echo "✅ Honesty clean."
fi
