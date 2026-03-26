#!/bin/bash

echo "🔍 Running Architecture Purity Check..."

FAIL=0

echo "Checking domain layer for illegal imports..."

if rg -n "import .*data/" lib/domain; then
  echo "❌ Domain importing data layer detected."
  FAIL=1
fi

if rg -n "import .*core/database" lib/domain; then
  echo "❌ Domain importing database layer detected."
  FAIL=1
fi

if rg -n "import .*drift" lib/domain; then
  echo "❌ Domain importing Drift detected."
  FAIL=1
fi

if rg -n "_impl" lib/domain; then
  echo "❌ Domain importing implementation classes detected."
  FAIL=1
fi

echo "Checking composition root isolation..."

if rg -n "_impl" lib | rg -v "lib/app/di"; then
  echo "❌ Implementation classes used outside composition root."
  FAIL=1
fi

if [ "$FAIL" -eq 1 ]; then
  echo ""
  echo "🚫 ARCHITECTURE VIOLATION DETECTED."
  echo "Fix before committing."
  exit 1
else
  echo "✅ Architecture clean."
fi
