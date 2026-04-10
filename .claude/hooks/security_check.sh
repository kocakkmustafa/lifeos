#!/bin/bash
FILE="$1"
[[ "$FILE" != *.dart ]] && exit 0

ISSUES=0

# API key kontrolü
if grep -qE "(api_key|apiKey|secret|password)\s*=\s*['\"][^'\"]{8,}" "$FILE" 2>/dev/null; then
  grep -nE "(api_key|apiKey|secret|password)\s*=\s*['\"][^'\"]{8,}" "$FILE" | head -3 | while read line; do
    echo "🔴 GÜVENLİK [SECRET]: $FILE satır $line"
  done
  ISSUES=$((ISSUES+1))
fi

# HTTP kontrolü
if grep -qE "http://[^l]" "$FILE" 2>/dev/null; then
  echo "🔴 GÜVENLİK [HTTP]: $FILE — HTTPS kullan"
  ISSUES=$((ISSUES+1))
fi

# Korumasız print kontrolü
UNGUARDED=$(grep -n "print(" "$FILE" 2>/dev/null | grep -v "kDebugMode\|debugPrint\|//")
if [ -n "$UNGUARDED" ]; then
  COUNT=$(echo "$UNGUARDED" | wc -l | tr -d ' ')
  echo "⚠️  GÜVENLİK [LOG]: $FILE — $COUNT korumasız print() bulundu"
fi

[ $ISSUES -gt 0 ] && exit 1
exit 0
