#!/bin/bash
# .claude/hooks/post_edit.sh
# Dart/Flutter dosyası düzenlendiğinde çalışır.
# Hatalı dosyayı hemen tespit eder, Claude'a geri bildirir.

FILE="$1"

# Sadece Dart dosyaları için
if [[ "$FILE" != *.dart ]]; then
  exit 0
fi

# Dart format kontrolü (sadece uyarı, bloklamaz)
if command -v dart &> /dev/null; then
  FORMAT_RESULT=$(dart format --output=none "$FILE" 2>&1)
  if echo "$FORMAT_RESULT" | grep -q "Formatted"; then
    echo "⚠️  FORMAT: $FILE formatlanmamış — 'dart format $FILE' çalıştır"
  fi
fi

# Hızlı syntax kontrolü
if command -v dart &> /dev/null; then
  SYNTAX=$(dart analyze "$FILE" 2>&1 | grep -E "error|Error" | head -5)
  if [ -n "$SYNTAX" ]; then
    echo "🔴 SYNTAX HATASI: $FILE"
    echo "$SYNTAX"
    exit 1
  fi
fi

exit 0
