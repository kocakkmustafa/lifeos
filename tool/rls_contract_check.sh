#!/usr/bin/env bash
# LIFEOS-P0-04 — runs the RLS contract test against the LOCAL Supabase stack.
#
# Fails loudly on a violation: rls_contract.sql RAISEs, psql -v ON_ERROR_STOP=1
# turns that into a non-zero exit. The whole file runs in a transaction ending
# in ROLLBACK, so it leaves no fixtures behind.
set -euo pipefail

DB_URL="${SUPABASE_DB_URL:-postgresql://postgres:postgres@127.0.0.1:54322/postgres}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if ! psql "$DB_URL" -tAc 'select 1' >/dev/null 2>&1; then
  echo "❌ No local Supabase database at $DB_URL"
  echo "   Start one first:  supabase start && supabase db reset"
  exit 2
fi

echo "🔒 Running database contracts against $DB_URL ..."
for f in "$HERE"/supabase/tests/*.sql; do
  echo "   → $(basename "$f")"
  psql "$DB_URL" -v ON_ERROR_STOP=1 -q -f "$f"
done
echo "✅ Database contracts clean."
