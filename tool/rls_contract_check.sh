#!/usr/bin/env bash
# LIFEOS-P0-04 — runs the RLS contract test against the LOCAL Supabase stack.
#
# Fails loudly on a violation: rls_contract.sql RAISEs, psql -v ON_ERROR_STOP=1
# turns that into a non-zero exit. The whole file runs in a transaction ending
# in ROLLBACK, so it leaves no fixtures behind.
set -euo pipefail

DB_URL="${SUPABASE_DB_URL:-postgresql://postgres:postgres@127.0.0.1:54322/postgres}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# LIFE-150: the contracts write fixtures (rolled back) and must never reach a
# remote database. Only a loopback URL of the exact form
#   postgres[ql]://[user[:password]@]{127.0.0.1|localhost|[::1]}[:port]/dbname
# is accepted: no query string (libpq honours ?host= / ?hostaddr=), no second
# host, and no PGHOSTADDR / PGSERVICE / PGSERVICEFILE in the environment
# (libpq would take the address or a service definition from them). Anything
# else stops with exit 3 before psql is run, the same code as
# supabase/local/lifeos-local-stack.sh.
local_url_re='^postgres(ql)?://([^@/?#,[:space:]]+@)?(127\.0\.0\.1|localhost|\[::1\])(:[0-9]{1,5})?/[A-Za-z0-9_]+$'
if [[ ! "$DB_URL" =~ $local_url_re ]] \
  || [ -n "${PGHOSTADDR:-}" ] || [ -n "${PGSERVICE:-}" ] \
  || [ -n "${PGSERVICEFILE:-}" ]; then
  echo "❌ SUPABASE_DB_URL is not a local loopback database; refusing to run." >&2
  exit 3
fi

# -X: a ~/.psqlrc (or PSQLRC) could \connect elsewhere; it is never read.
if ! psql -X "$DB_URL" -tAc 'select 1' >/dev/null 2>&1; then
  echo "❌ No local Supabase database at $DB_URL"
  echo "   Start one first:  supabase start && supabase db reset"
  exit 2
fi

echo "🔒 Running database contracts against $DB_URL ..."
for f in "$HERE"/supabase/tests/*.sql; do
  echo "   → $(basename "$f")"
  psql -X "$DB_URL" -v ON_ERROR_STOP=1 -q -f "$f"
done
echo "✅ Database contracts clean."
