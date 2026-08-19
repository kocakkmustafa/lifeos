#!/usr/bin/env bash
# LIFEOS-P0-04 — synthetic availability monitor (roadmap §9 item 5).
#
#   auth  →  write ciphertext  →  read back  →  delete  →  verify gone
#
# Run with:   bash tool/synthetic_monitor.sh
# Against production:  SUPABASE_URL=... SUPABASE_ANON_KEY=... \
#                      SUPABASE_SERVICE_KEY=... bash tool/synthetic_monitor.sh
# Defaults to the local stack when those are unset.
#
# ISOLATION FROM REAL USERS — the roadmap's hard requirement, met structurally
# rather than by convention:
#   * the account is created per run with a unique address under the reserved
#     `synthetic-monitor+<run>@lifeos.invalid` domain (.invalid can never be
#     registered or receive mail, RFC 2606);
#   * every row it writes is owned by that account's user_id, so RLS keeps it
#     out of every real user's reads by the same rule that separates two real
#     users;
#   * the account and its rows are deleted at the end of the run, and the
#     delete cascades;
#   * the payload is a fixed non-secret string, never real user data.
# The monitor therefore cannot merge with production user data even if a run
# dies halfway: the worst residue is one orphaned synthetic account.
#
# OUTPUT: appends one JSON line per run to the log so 30-day availability is a
# count over the file rather than a claim. Each line carries the step that
# failed, if any, so an outage can be attributed rather than just counted.
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOG="${SYNTHETIC_LOG:-$HERE/.synthetic-monitor.log.jsonl}"

if [ -n "${SUPABASE_URL:-}" ]; then
  API_URL="$SUPABASE_URL"; ANON_KEY="${SUPABASE_ANON_KEY:?set SUPABASE_ANON_KEY}"
  SRV_KEY="${SUPABASE_SERVICE_KEY:?set SUPABASE_SERVICE_KEY}"; TARGET="remote"
else
  STATUS="$(supabase status -o json 2>/dev/null || true)"
  if [ -z "$STATUS" ]; then
    echo "❌ No local stack and no SUPABASE_URL. Run: supabase start"
    exit 2
  fi
  API_URL="$(printf '%s' "$STATUS" | python3 -c 'import json,sys;print(json.load(sys.stdin)["API_URL"])')"
  ANON_KEY="$(printf '%s' "$STATUS" | python3 -c 'import json,sys;print(json.load(sys.stdin)["ANON_KEY"])')"
  SRV_KEY="$(printf '%s' "$STATUS" | python3 -c 'import json,sys;print(json.load(sys.stdin)["SERVICE_ROLE_KEY"])')"
  TARGET="local"
fi

RUN_ID="$(python3 -c 'import uuid;print(uuid.uuid4().hex[:12])')"
STARTED="$(python3 -c 'import datetime;print(datetime.datetime.now(datetime.timezone.utc).isoformat())')"
EMAIL="synthetic-monitor+${RUN_ID}@lifeos.invalid"
PASSWORD="Synthetic!${RUN_ID}"
STEP="start"; USER_ID=""; T0=$(date +%s)

finish() {
  local ok="$1" failed_step="$2"
  local ended elapsed
  ended="$(python3 -c 'import datetime;print(datetime.datetime.now(datetime.timezone.utc).isoformat())')"
  elapsed=$(( $(date +%s) - T0 ))
  if [ -n "$USER_ID" ]; then
    curl -s -o /dev/null -X DELETE "$API_URL/auth/v1/admin/users/$USER_ID" \
      -H "apikey: $SRV_KEY" -H "Authorization: Bearer $SRV_KEY" || true
  fi
  python3 - "$LOG" "$RUN_ID" "$TARGET" "$STARTED" "$ended" "$elapsed" "$ok" "$failed_step" <<'PY'
import json, sys
log, run, target, started, ended, elapsed, ok, step = sys.argv[1:9]
with open(log, 'a') as f:
    f.write(json.dumps({
        "run_id": run, "target": target, "started_at": started,
        "ended_at": ended, "duration_s": int(elapsed),
        "ok": ok == "1", "failed_step": None if ok == "1" else step,
    }) + "\n")
PY
  if [ "$ok" = "1" ]; then
    echo "✅ synthetic round trip OK (${elapsed}s, target=$TARGET, run=$RUN_ID)"
    exit 0
  fi
  echo "❌ synthetic round trip FAILED at step '$failed_step' (target=$TARGET, run=$RUN_ID)"
  exit 1
}
die() { finish 0 "$STEP"; }

# 1) AUTH ────────────────────────────────────────────────────────────────────
STEP="auth.create"
USER_ID="$(curl -s -X POST "$API_URL/auth/v1/admin/users" \
  -H "apikey: $SRV_KEY" -H "Authorization: Bearer $SRV_KEY" \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"$EMAIL\",\"password\":\"$PASSWORD\",\"email_confirm\":true}" \
  | python3 -c 'import json,sys;print(json.load(sys.stdin).get("id",""))')"
[ -n "$USER_ID" ] || die

STEP="auth.signin"
JWT="$(curl -s -X POST "$API_URL/auth/v1/token?grant_type=password" \
  -H "apikey: $ANON_KEY" -H "Content-Type: application/json" \
  -d "{\"email\":\"$EMAIL\",\"password\":\"$PASSWORD\"}" \
  | python3 -c 'import json,sys;print(json.load(sys.stdin).get("access_token",""))')"
[ -n "$JWT" ] || die

REC_ID="$(python3 -c 'import uuid;print(uuid.uuid4())')"
rest() { curl -s -X "$1" "$API_URL/rest/v1/$2" -H "apikey: $ANON_KEY" \
  -H "Authorization: Bearer $JWT" -H "Content-Type: application/json" \
  -H "Prefer: return=representation" ${3:+-d "$3"}; }
rows() { python3 -c 'import json,sys
try:
    d=json.load(sys.stdin); print(len(d) if isinstance(d,list) else 0)
except Exception: print(-1)'; }

# 2) WRITE CIPHERTEXT ────────────────────────────────────────────────────────
# The payload is opaque by construction: this table only ever stores an
# already-encrypted envelope, so the monitor writes a fixed non-secret blob.
STEP="write.ciphertext"
NOW="$(python3 -c 'import datetime;print(datetime.datetime.now(datetime.timezone.utc).isoformat())')"
WROTE="$(rest POST "encrypted_sync_records" "{
  \"id\":\"$REC_ID\",\"user_id\":\"$USER_ID\",\"record_type\":\"tracker\",
  \"schema_version\":1,\"key_version\":1,
  \"nonce_b64\":\"c3ludGhldGljLW5vbmNl\",
  \"ciphertext_b64\":\"c3ludGhldGljLW1vbml0b3ItcGF5bG9hZA==\",
  \"content_hash\":\"synthetic\",\"device_id\":\"synthetic-monitor\",
  \"updated_at\":\"$NOW\"}" | rows)"
[ "$WROTE" = "1" ] || die

# 3) READ BACK ───────────────────────────────────────────────────────────────
STEP="read.back"
READ="$(rest GET "encrypted_sync_records?id=eq.$REC_ID&select=id,ciphertext_b64" | rows)"
[ "$READ" = "1" ] || die

# 4) DELETE ──────────────────────────────────────────────────────────────────
STEP="delete"
DELETED="$(rest DELETE "encrypted_sync_records?id=eq.$REC_ID" | rows)"
[ "$DELETED" = "1" ] || die

# 5) VERIFY GONE ─────────────────────────────────────────────────────────────
STEP="verify.gone"
LEFT="$(rest GET "encrypted_sync_records?id=eq.$REC_ID&select=id" | rows)"
[ "$LEFT" = "0" ] || die

finish 1 ""
