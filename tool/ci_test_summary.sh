#!/usr/bin/env bash
# QA-ALL-01: test + coverage özeti. Kullanım: tool/ci_test_summary.sh <test.log> [lcov.info]
# `flutter test --reporter compact` günlüğünden son "+geçen ~atlanan -düşen:" satırını
# ve lcov.info'dan toplam satır coverage yüzdesini okur; $GITHUB_STEP_SUMMARY'ye (yoksa stdout'a) yazar.
set -u
log="${1:-test.log}"
lcov="${2:-coverage/lcov.info}"
out="${GITHUB_STEP_SUMMARY:-/dev/stdout}"

passed=UNKNOWN; skipped=0; failed=0
if [ -f "$log" ]; then
  line=$(tr '\r' '\n' < "$log" | grep -E '\+[0-9]+[^:]*:' | tail -n 1)
  if [ -n "$line" ]; then
    passed=$(echo "$line" | sed -nE 's/.*\+([0-9]+).*/\1/p')
    skipped=$(echo "$line" | sed -nE 's/.*~([0-9]+).*/\1/p'); skipped=${skipped:-0}
    failed=$(echo "$line" | sed -nE 's/.*-([0-9]+).*/\1/p'); failed=${failed:-0}
  fi
fi

cov=UNKNOWN; lf=0; lh=0
if [ -f "$lcov" ]; then
  lf=$(awk -F: '/^LF:/{s+=$2} END{print s+0}' "$lcov")
  lh=$(awk -F: '/^LH:/{s+=$2} END{print s+0}' "$lcov")
  if [ "$lf" -gt 0 ]; then cov=$(awk -v h="$lh" -v f="$lf" 'BEGIN{printf "%.2f", h*100/f}'); fi
fi

{
  echo "### Test ve coverage özeti"
  echo ""
  echo "| Ölçüt | Değer |"
  echo "|---|---|"
  echo "| Geçen test | $passed |"
  echo "| Atlanan test | $skipped |"
  echo "| Düşen test | $failed |"
  echo "| Satır coverage | %$cov ($lh / $lf satır) |"
} >> "$out"
exit 0
