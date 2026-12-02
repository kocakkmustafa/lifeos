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

echo "Checking layer rules, feature cycles and file-size ceiling (LIFE-149)..."

# Katman kuralları (application/, domain->core, core/data/shared->features, sunum->Drift/Hive), özellik döngüsü ve
# dosya boyutu tavanı. Mevcut ihlaller tool/architecture_baseline.tsv'de; YENİ ihlal kırar (ayrıntı: tool/architecture_rules.py).
if command -v python3 >/dev/null 2>&1; then
  if ! PYTHONDONTWRITEBYTECODE=1 python3 -I tool/architecture_rules.py --check; then
    FAIL=1
  fi
else
  echo "❌ python3 gerekli (tool/architecture_rules.py)."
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
