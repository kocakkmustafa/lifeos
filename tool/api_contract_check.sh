#!/usr/bin/env bash
# LIFEOS-P0-04 — API-level auth/RLS contract against the LOCAL Supabase stack.
#
# Run with:  bash tool/api_contract_check.sh
# Requires:  supabase start && supabase db reset
#
# WHY THIS EXISTS SEPARATELY FROM supabase/tests/rls_contract.sql:
# that file talks to Postgres directly, which is the right place to prove
# POLICIES. It is the wrong place to prove anything about TOKENS. `auth.uid()`
# simply reads the request.jwt.claims GUC, which PostgREST sets only AFTER it
# has validated the token — so a SQL-level "expired JWT" test would set the
# claim itself and prove nothing except that the database trusts what it is
# handed, which it must. Token expiry, signature forgery and the anon boundary
# are only real over HTTP, through the same gateway the app uses.
#
# Keys are read from `supabase status` at runtime, never hardcoded here.
#
# NOT COVERED, deliberately, so the gap is visible rather than implied:
# rate limiting. GoTrue's limits are configuration, and the local stack ships
# defaults that differ from the hosted project's, so a test here would assert
# a local config value while telling you nothing about production — and it
# would burn wall-clock hammering the auth endpoint to do it. Verifying the
# real limits belongs with the production auth review, not this file.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$HERE"

STATUS="$(supabase status -o json 2>/dev/null || supabase status 2>/dev/null)"
API_URL="$(printf '%s' "$STATUS"  | python3 -c 'import json,sys;print(json.load(sys.stdin)["API_URL"])')"
ANON_KEY="$(printf '%s' "$STATUS" | python3 -c 'import json,sys;print(json.load(sys.stdin)["ANON_KEY"])')"
SRV_KEY="$(printf '%s' "$STATUS"  | python3 -c 'import json,sys;print(json.load(sys.stdin)["SERVICE_ROLE_KEY"])')"
JWT_SECRET="$(printf '%s' "$STATUS" | python3 -c 'import json,sys;print(json.load(sys.stdin)["JWT_SECRET"])')"

if [ -z "${API_URL:-}" ]; then
  echo "❌ No local Supabase stack. Run: supabase start && supabase db reset"
  exit 2
fi

FAILURES=0
check() { # check <description> <expected> <actual>
  if [ "$2" = "$3" ]; then
    printf '  ✅ %s\n' "$1"
  else
    printf '  ❌ %s — expected [%s], got [%s]\n' "$1" "$2" "$3"
    FAILURES=$((FAILURES + 1))
  fi
}

mint_jwt() { # mint_jwt <sub> <exp_offset_seconds> <secret>
  python3 - "$1" "$2" "$3" <<'PY'
import base64, hashlib, hmac, json, sys, time
sub, offset, secret = sys.argv[1], int(sys.argv[2]), sys.argv[3]
b64 = lambda b: base64.urlsafe_b64encode(b).rstrip(b'=').decode()
header  = b64(json.dumps({"alg": "HS256", "typ": "JWT"}, separators=(',', ':')).encode())
now     = int(time.time())
payload = b64(json.dumps({
    "sub": sub, "role": "authenticated", "aud": "authenticated",
    "iat": now - 10, "exp": now + offset,
}, separators=(',', ':')).encode())
signing = f"{header}.{payload}".encode()
sig     = b64(hmac.new(secret.encode(), signing, hashlib.sha256).digest())
print(f"{header}.{payload}.{sig}")
PY
}

admin_delete_user() {
  curl -s -o /dev/null -X DELETE "$API_URL/auth/v1/admin/users/$1" \
    -H "apikey: $SRV_KEY" -H "Authorization: Bearer $SRV_KEY" || true
}

echo "🔐 API contract against $API_URL"

# ── fixtures ────────────────────────────────────────────────────────────────
VICTIM_EMAIL="victim.$$@rls.test"
ATTACKER_EMAIL="attacker.$$@rls.test"
PASSWORD='Passw0rd!23'

create_user() {
  curl -s -X POST "$API_URL/auth/v1/admin/users" \
    -H "apikey: $SRV_KEY" -H "Authorization: Bearer $SRV_KEY" \
    -H "Content-Type: application/json" \
    -d "{\"email\":\"$1\",\"password\":\"$PASSWORD\",\"email_confirm\":true}" \
  | python3 -c 'import json,sys;print(json.load(sys.stdin).get("id",""))'
}
sign_in() {
  curl -s -X POST "$API_URL/auth/v1/token?grant_type=password" \
    -H "apikey: $ANON_KEY" -H "Content-Type: application/json" \
    -d "{\"email\":\"$1\",\"password\":\"$PASSWORD\"}" \
  | python3 -c 'import json,sys;print(json.load(sys.stdin).get("access_token",""))'
}

VICTIM_ID="$(create_user "$VICTIM_EMAIL")"
ATTACKER_ID="$(create_user "$ATTACKER_EMAIL")"
trap 'admin_delete_user "$VICTIM_ID"; admin_delete_user "$ATTACKER_ID"' EXIT

VICTIM_JWT="$(sign_in "$VICTIM_EMAIL")"
ATTACKER_JWT="$(sign_in "$ATTACKER_EMAIL")"

if [ -z "$VICTIM_JWT" ] || [ -z "$ATTACKER_JWT" ]; then
  echo "❌ could not obtain access tokens — auth stack not usable"
  exit 1
fi

rest() { # rest <method> <path> <jwt> [body]
  local m="$1" p="$2" j="$3" b="${4:-}"
  if [ -n "$b" ]; then
    curl -s -X "$m" "$API_URL/rest/v1/$p" -H "apikey: $ANON_KEY" \
      -H "Authorization: Bearer $j" -H "Content-Type: application/json" \
      -H "Prefer: return=representation" -d "$b"
  else
    curl -s -X "$m" "$API_URL/rest/v1/$p" -H "apikey: $ANON_KEY" \
      -H "Authorization: Bearer $j" -H "Prefer: return=representation"
  fi
}
rest_code() { # rest_code <method> <path> <jwt>
  curl -s -o /dev/null -w '%{http_code}' -X "$1" "$API_URL/rest/v1/$2" \
    -H "apikey: $ANON_KEY" -H "Authorization: Bearer $3"
}
count_rows() { python3 -c 'import json,sys
try:
    d = json.load(sys.stdin)
    print(len(d) if isinstance(d, list) else 0)
except Exception:
    print(-1)'; }

# Seed one row owned by the victim, through the API as the victim.
rest POST "trackers" "$VICTIM_JWT" \
  "{\"user_id\":\"$VICTIM_ID\",\"title\":\"victim tracker\"}" > /dev/null

# ── 1. POSITIVE CONTROL ─────────────────────────────────────────────────────
# Without this the negatives below all pass on a stack where nothing is
# reachable at all — the failure mode that made the SQL contract's positive
# control necessary (DEFTER L-162).
check "owner reads own row (positive control)" "1" \
  "$(rest GET "trackers?select=id" "$VICTIM_JWT" | count_rows)"

# ── 2. CROSS-USER READ ──────────────────────────────────────────────────────
check "attacker reads victim rows" "0" \
  "$(rest GET "trackers?select=id" "$ATTACKER_JWT" | count_rows)"

# ── 3. CROSS-USER DELETE / UPDATE ───────────────────────────────────────────
check "attacker deletes victim rows" "0" \
  "$(rest DELETE "trackers?user_id=eq.$VICTIM_ID" "$ATTACKER_JWT" | count_rows)"
check "attacker updates victim rows" "0" \
  "$(rest PATCH "trackers?user_id=eq.$VICTIM_ID" "$ATTACKER_JWT" '{"title":"pwned"}' | count_rows)"
check "victim row survived the attacks" "1" \
  "$(rest GET "trackers?select=id" "$VICTIM_JWT" | count_rows)"

# ── 4. FORGED user_id ───────────────────────────────────────────────────────
# The attacker's token is valid; only the row's claimed owner is a lie.
check "attacker writes a row owned by the victim" "0" \
  "$(rest POST "trackers" "$ATTACKER_JWT" \
      "{\"user_id\":\"$VICTIM_ID\",\"title\":\"planted\"}" | count_rows)"

# ── 5. EXPIRED JWT ──────────────────────────────────────────────────────────
# Correctly signed, correct subject, simply past exp. Only the gateway can
# reject this; the database would happily trust the claim.
EXPIRED_JWT="$(mint_jwt "$VICTIM_ID" -3600 "$JWT_SECRET")"
check "expired JWT is rejected" "401" "$(rest_code GET "trackers?select=id" "$EXPIRED_JWT")"

# ── 6. FORGED SIGNATURE ─────────────────────────────────────────────────────
FORGED_JWT="$(mint_jwt "$VICTIM_ID" 3600 "wrong-secret-wrong-secret-wrong-secret")"
check "wrongly-signed JWT is rejected" "401" "$(rest_code GET "trackers?select=id" "$FORGED_JWT")"

# ── 7. ANON ─────────────────────────────────────────────────────────────────
ANON_ROWS="$(curl -s "$API_URL/rest/v1/trackers?select=id" -H "apikey: $ANON_KEY" | count_rows)"
check "anon key alone reads nothing" "0" "$ANON_ROWS"

# ── 8. REPLAYED DELETE ──────────────────────────────────────────────────────
# The victim deletes their own row twice. The second call must be a safe no-op,
# not a 5xx and not a resurrection.
FIRST="$(rest DELETE "trackers?user_id=eq.$VICTIM_ID" "$VICTIM_JWT" | count_rows)"
SECOND_CODE="$(rest_code DELETE "trackers?user_id=eq.$VICTIM_ID" "$VICTIM_JWT")"
check "owner's first delete removes the row" "1" "$FIRST"
# "Safe no-op" means any 2xx, not one specific code: PostgREST answers 204 when
# a DELETE matches nothing and 200 when asked to return a representation. The
# property under test is that a replay is neither an error nor a resurrection —
# pinning it to 200 was asserting an implementation detail, and the first run
# failed on exactly that rather than on any real defect.
case "$SECOND_CODE" in
  2*) check "replayed delete is a safe no-op (2xx)" "ok" "ok" ;;
  *)  check "replayed delete is a safe no-op (2xx)" "ok" "$SECOND_CODE" ;;
esac
check "row stays deleted after replay" "0" \
  "$(rest GET "trackers?select=id" "$VICTIM_JWT" | count_rows)"

# ── 9. SESSION REFRESH ──────────────────────────────────────────────────────
# A refresh token must mint a working access token. If refresh is broken the
# app silently logs people out roughly once an hour.
REFRESH_JSON="$(curl -s -X POST "$API_URL/auth/v1/token?grant_type=password" \
  -H "apikey: $ANON_KEY" -H "Content-Type: application/json" \
  -d "{\"email\":\"$VICTIM_EMAIL\",\"password\":\"$PASSWORD\"}")"
REFRESH_TOKEN="$(printf '%s' "$REFRESH_JSON" | python3 -c 'import json,sys;print(json.load(sys.stdin).get("refresh_token",""))')"
REFRESHED_JWT="$(curl -s -X POST "$API_URL/auth/v1/token?grant_type=refresh_token" \
  -H "apikey: $ANON_KEY" -H "Content-Type: application/json" \
  -d "{\"refresh_token\":\"$REFRESH_TOKEN\"}" \
  | python3 -c 'import json,sys;print(json.load(sys.stdin).get("access_token",""))')"
if [ -n "$REFRESHED_JWT" ]; then
  check "refreshed token works" "200" "$(rest_code GET "trackers?select=id" "$REFRESHED_JWT")"
else
  check "refreshed token works" "200" "no-token"
fi

# ── 10. PASSWORD RESET ──────────────────────────────────────────────────────
# Changing the password must actually take effect on the auth server: the new
# one works and — the half that is easy to get wrong — the OLD one stops.
NEW_PASSWORD='Rotated!Passw0rd456'
curl -s -o /dev/null -X PUT "$API_URL/auth/v1/admin/users/$VICTIM_ID" \
  -H "apikey: $SRV_KEY" -H "Authorization: Bearer $SRV_KEY" \
  -H "Content-Type: application/json" \
  -d "{\"password\":\"$NEW_PASSWORD\"}"

NEW_OK="$(curl -s -X POST "$API_URL/auth/v1/token?grant_type=password" \
  -H "apikey: $ANON_KEY" -H "Content-Type: application/json" \
  -d "{\"email\":\"$VICTIM_EMAIL\",\"password\":\"$NEW_PASSWORD\"}" \
  | python3 -c 'import json,sys;print("yes" if json.load(sys.stdin).get("access_token") else "no")')"
check "new password signs in" "yes" "$NEW_OK"

OLD_CODE="$(curl -s -o /dev/null -w '%{http_code}' -X POST \
  "$API_URL/auth/v1/token?grant_type=password" \
  -H "apikey: $ANON_KEY" -H "Content-Type: application/json" \
  -d "{\"email\":\"$VICTIM_EMAIL\",\"password\":\"$PASSWORD\"}")"
case "$OLD_CODE" in
  400|401) check "old password stops working" "ok" "ok" ;;
  *)       check "old password stops working" "ok" "HTTP $OLD_CODE" ;;
esac

# ── 11. RECOVERY ENDPOINT ───────────────────────────────────────────────────
# The app routes io.supabase.lifeos://reset-password off the PASSWORD_RECOVERY
# event (app.dart), so the endpoint behind it must at least accept the request.
RECOVER_CODE="$(curl -s -o /dev/null -w '%{http_code}' -X POST "$API_URL/auth/v1/recover" \
  -H "apikey: $ANON_KEY" -H "Content-Type: application/json" \
  -d "{\"email\":\"$VICTIM_EMAIL\"}")"
case "$RECOVER_CODE" in
  2*) check "password recovery is accepted (2xx)" "ok" "ok" ;;
  *)  check "password recovery is accepted (2xx)" "ok" "HTTP $RECOVER_CODE" ;;
esac

echo
if [ "$FAILURES" -ne 0 ]; then
  echo "❌ API contract FAILED — $FAILURES check(s)"
  exit 1
fi
echo "✅ API contract clean."
