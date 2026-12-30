#!/usr/bin/env bash
# LIFE-150a — offline tests for two local gates:
#   1. tool/rls_contract_check.sh refuses any non-loopback database URL with
#      exit 3 before psql runs (a fake psql on PATH proves it is never reached
#      for a refused URL and keeps an accepted URL away from any real server).
#   2. tool/provider_binary_secret_check.sh flags synthetic Anthropic, Supabase
#      secret, service_role JWT and PEM private-key material, and lets the
#      public anon JWT through.
# Every synthetic token is assembled at run time, so this file holds no
# literal credential and secret scanners stay quiet on it.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
WORK="$(mktemp -d "${TMPDIR:-/tmp}/life150a.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

pass=0
fail=0
check() { # name expected actual
  if [ "$2" = "$3" ]; then
    pass=$((pass + 1))
  else
    fail=$((fail + 1))
    echo "FAIL: $1 (expected $2, got $3)" >&2
  fi
}

# --- 1. rls_contract_check.sh local-address guard ---------------------------
mkdir -p "$WORK/bin"
printf '#!/usr/bin/env bash\necho psql-called >> "%s/psql.log"\nexit 1\n' \
  "$WORK" > "$WORK/bin/psql"
chmod +x "$WORK/bin/psql"

rls() { # url [extra env assignments...]
  local url="$1"
  shift
  local rc=0
  env -u PGHOSTADDR -u PGSERVICE -u PGSERVICEFILE "$@" \
    PATH="$WORK/bin:$PATH" SUPABASE_DB_URL="$url" \
    bash "$HERE/tool/rls_contract_check.sh" >/dev/null 2>&1 || rc=$?
  echo "$rc"
}

local_pw="postgres"
for url in \
  "postgresql://postgres:${local_pw}@db.example.com:5432/postgres" \
  "postgresql://u@evil.example/?x=@127.0.0.1:1" \
  "postgresql://postgres:${local_pw}@127.0.0.1:54322/postgres?host=db.example.com" \
  "postgresql://postgres:${local_pw}@127.0.0.1:54322/postgres?hostaddr=10.0.0.1" \
  "postgresql://postgres@127.0.0.1:54322,db.example.com:5432/postgres" \
  "postgresql://postgres@127.0.0.1.example.com:54322/postgres" \
  "postgresql:///postgres?host=db.example.com" \
  "host=127.0.0.1 port=54322 dbname=postgres" \
  "mysql://postgres@127.0.0.1:3306/postgres" \
  "postgresql://127.0.0.1@evil.example/postgres" \
  "postgresql://postgres@127.0.0.1:54322/postgres?sslmode=disable" \
  "postgresql://postgres@LOCALHOST.example.com:54322/postgres"; do
  rm -f "$WORK/psql.log"
  check "refuse $url" 3 "$(rls "$url")"
  check "psql not reached for $url" absent \
    "$([ -e "$WORK/psql.log" ] && echo called || echo absent)"
done

default_url="postgresql://postgres:${local_pw}@127.0.0.1:54322/postgres"
check "PGHOSTADDR refused" 3 "$(rls "$default_url" PGHOSTADDR=10.0.0.1)"
check "PGSERVICE refused" 3 "$(rls "$default_url" PGSERVICE=prod)"
check "PGSERVICEFILE refused" 3 "$(rls "$default_url" PGSERVICEFILE=/x)"

for url in \
  "$default_url" \
  "postgres://postgres:${local_pw}@localhost:54322/postgres" \
  "postgresql://postgres@[::1]:54322/postgres" \
  "postgresql://127.0.0.1/postgres"; do
  rm -f "$WORK/psql.log"
  # Accepted: the guard lets it through to psql, which the fake fails → 2.
  check "accept $url" 2 "$(rls "$url")"
  check "psql reached for $url" called \
    "$([ -e "$WORK/psql.log" ] && echo called || echo absent)"
done

# --- 1b. ci_local_extra.sh `sql` step local-address guard (YENI-65) ----------
# Same rule as above. Refused → exit 3 and the fake psql is never run. Accepted
# → the guard passes, the fake psql fails `select 1` → UNRUN exit 77 with -X on
# that probe; a second fake psql (below) lets the per-file loop run and checks
# -X on every call. supabase/tests/*.sql exists, so the step is not skipped.
ls "$HERE"/supabase/tests/*.sql >/dev/null 2>&1 || { echo "supabase/tests/*.sql missing" >&2; exit 1; }
mkdir -p "$WORK/bin2"
printf '#!/usr/bin/env bash\necho "$*" >> "%s/psql2.log"\nexit 1\n' \
  "$WORK" > "$WORK/bin2/psql"
chmod +x "$WORK/bin2/psql"

extra_sql() { # url [extra env assignments...]
  local url="$1"
  shift
  local rc=0
  env -u PGHOSTADDR -u PGSERVICE -u PGSERVICEFILE "$@" \
    PATH="$WORK/bin2:$PATH" SUPABASE_DB_URL="$url" \
    bash "$HERE/tool/ci_local_extra.sh" sql >/dev/null 2>&1 || rc=$?
  echo "$rc"
}

for url in \
  "postgresql://postgres:${local_pw}@db.example.com:5432/postgres" \
  "postgresql://postgres:${local_pw}@127.0.0.1:54322/postgres?host=db.example.com" \
  "postgresql://postgres@127.0.0.1:54322,db.example.com:5432/postgres" \
  "postgresql://u@evil.example/?x=@127.0.0.1:1"; do
  rm -f "$WORK/psql2.log"
  check "extra sql refuse $url" 3 "$(extra_sql "$url")"
  check "extra sql psql not reached for $url" absent \
    "$([ -e "$WORK/psql2.log" ] && echo called || echo absent)"
done
rm -f "$WORK/psql2.log"
check "extra sql PGHOSTADDR refused" 3 "$(extra_sql "$default_url" PGHOSTADDR=10.0.0.1)"
check "extra sql PGSERVICE refused" 3 "$(extra_sql "$default_url" PGSERVICE=prod)"
check "extra sql PGSERVICEFILE refused" 3 "$(extra_sql "$default_url" PGSERVICEFILE=/x)"
check "extra sql psql not reached for env refusals" absent \
  "$([ -e "$WORK/psql2.log" ] && echo called || echo absent)"

for url in \
  "$default_url" \
  "postgres://postgres:${local_pw}@localhost:54322/postgres" \
  "postgresql://postgres@[::1]:54322/postgres"; do
  rm -f "$WORK/psql2.log"
  check "extra sql accept $url" 77 "$(extra_sql "$url")"
  check "extra sql psql reached for $url" called \
    "$([ -e "$WORK/psql2.log" ] && echo called || echo absent)"
  check "extra sql psql gets -X for $url" 0 \
    "$(grep -vc '^-X ' "$WORK/psql2.log" || true)"
done

# The per-file loop (`psql -X ... -f <file>`) is only reached when `select 1`
# succeeds, so a second fake psql answers 0 to every call. The step must then
# run 1 probe + one call per supabase/tests/*.sql file, every one with -X.
# L2-106: before the loop the step compares the applied migration list with the
# files, so this fake answers the history query with the repository's own list
# (one more call; the per-draft object lookups are counted out).
mkdir -p "$WORK/bin3"
printf '#!/usr/bin/env bash\necho "$*" >> "%s/psql3.log"\ncase "$*" in *schema_migrations*) cat "%s/applied.txt" ;; esac\nexit 0\n' \
  "$WORK" "$WORK" > "$WORK/bin3/psql"
chmod +x "$WORK/bin3/psql"
sql_files=$(find "$HERE/supabase/tests" -maxdepth 1 -name '*.sql' | wc -l | tr -d ' ')
extra_sql_loop() {
  local rc=0
  rm -f "$WORK/psql3.log"
  env -u PGHOSTADDR -u PGSERVICE -u PGSERVICEFILE \
    PATH="$WORK/bin3:$PATH" SUPABASE_DB_URL="$default_url" \
    bash "$HERE/tool/ci_local_extra.sh" sql >"$WORK/loop.out" 2>&1 || rc=$?
  echo "$rc"
}
: > "$WORK/applied.txt"
check "extra sql fails when no migration is applied" 1 "$(extra_sql_loop)"
for f in "$HERE"/supabase/migrations/*.sql; do
  basename "$f" .sql | sed 's/_/|/'
done > "$WORK/applied.txt"
# Without PostgreSQL server tools the replay step is UNRUN (77), not a failure of the loop.
want_rc=0
python3 -I -c 'import runpy, sys; sys.exit(0 if runpy.run_path(sys.argv[1])["server_tools"]() else 1)' \
  "$HERE/supabase/local/replay.py" || want_rc=77
loop_rc="$(extra_sql_loop)"
# A red here names its step: the loop drives the replay, the races and the load shapes for real.
[ "$loop_rc" = "$want_rc" ] || { grep -E '❌' "$WORK/loop.out"; tail -n 25 "$WORK/loop.out"; } >&2 || true
check "extra sql loop run exit" "$want_rc" "$loop_rc"
check "extra sql loop psql call count" "$((sql_files + 2))" \
  "$(grep -vc 'pg_proc\|pg_class' "$WORK/psql3.log" || true)"
check "extra sql loop -f calls" "$sql_files" \
  "$(grep -c ' -f ' "$WORK/psql3.log" || true)"
check "extra sql loop every call has -X" 0 \
  "$(grep -vc '^-X ' "$WORK/psql3.log" || true)"

# --- 2. provider_binary_secret_check.sh patterns -----------------------------
b64url() { base64 | tr '+/' '-_' | tr -d '=\n'; }
filler() { head -c "$1" /dev/zero | tr '\0' 'A'; }
jwt_for() { # role
  local h p
  h="$(printf '{"alg":"HS256","typ":"JWT"}' | b64url)"
  p="$(printf '{"iss":"supabase","ref":"localtest","role":"%s"}' "$1" | b64url)"
  printf '%s.%s.%s' "$h" "$p" "$(filler 43)"
}

scan() { # file → exit code of the scan
  local rc=0
  BYOK_SCAN_ROOT="$WORK/scan" bash "$HERE/tool/provider_binary_secret_check.sh" \
    --inventory "$WORK/scan/inventory.txt" "$1" >/dev/null 2>&1 || rc=$?
  echo "$rc"
}

payload() { # name content
  printf 'const header = 1;\n%s\nconst footer = 2;\n' "$2" > "$WORK/$1"
  echo "$WORK/$1"
}

check "clean file passes" 0 "$(scan "$(payload clean.txt 'nothing here sk-ant- prefix only')")"
check "anon JWT passes" 0 "$(scan "$(payload anon.txt "$(jwt_for anon)")")"
check "authenticated JWT passes" 0 \
  "$(scan "$(payload authn.txt "$(jwt_for authenticated)")")"
check "service_role JWT flagged" 1 \
  "$(scan "$(payload service.txt "$(jwt_for service_role)")")"
check "Anthropic key flagged" 1 \
  "$(scan "$(payload anthropic.txt "sk-an""t-api03-$(filler 40)")")"
check "Supabase secret key flagged" 1 \
  "$(scan "$(payload sbsecret.txt "sb_sec""ret_$(filler 32)")")"
check "PEM private key flagged" 1 \
  "$(scan "$(payload pem.txt "$(printf -- '-----BEGIN %s KEY-----' PRIVATE)")")"
check "RSA PEM private key flagged" 1 \
  "$(scan "$(payload pem_rsa.txt "$(printf -- '-----BEGIN RSA %s KEY-----' PRIVATE)")")"
check "old provider pattern still flagged" 1 \
  "$(scan "$(payload hf.txt "hf_$(filler 20)")")"

# A service_role JWT that straddles the 1 MiB read boundary is still found.
{
  filler $((1024 * 1024 - 100))
  jwt_for service_role
  printf '\n'
} > "$WORK/straddle.bin"
check "service_role JWT across chunk boundary" 1 "$(scan "$WORK/straddle.bin")"

# Inside an archive the extracted payload is scanned too. The member is
# DEFLATE-compressed so the token is not visible in the outer bytes: only the
# extraction path can find it.
mkdir -p "$WORK/zipsrc"
mixed="$(printf 'q7Wz3kLp9XvB2mNc8RtY5hJd4GsF6aE1' | b64url)"
payload zipsrc/key.txt "sk-an""t-api03-${mixed}" >/dev/null
(cd "$WORK/zipsrc" && python3 -I -c \
  'import zipfile; z = zipfile.ZipFile("../bundle.zip", "w", zipfile.ZIP_DEFLATED); z.write("key.txt"); z.close()')
check "zip hides the token from the outer scan" 1 \
  "$(python3 -I -c 'import sys; sys.exit(0 if b"api03" in open(sys.argv[1], "rb").read() else 1)' "$WORK/bundle.zip" && echo 0 || echo 1)"
check "Anthropic key inside deflated zip flagged" 1 "$(scan "$WORK/bundle.zip")"

# --- 3. local stack scripts (L2-106): guards, migration proof, function probe -
ROOT="$HERE"
python3 -I "$ROOT/tool/tests/test_lifeos_local_stack.py" || fail=$((fail + 1))
# L2-107: the rights contract notices each kind of new or widened object.
python3 -I "$ROOT/tool/tests/test_final_rights.py" || fail=$((fail + 1))
# L2-128: the key of the encrypted records with rows in place, and its way back.
python3 -I "$ROOT/tool/tests/test_encrypted_sync_owner_key.py" || fail=$((fail + 1))
# L2-148: each alarm with its fault made to happen, once, and over.
python3 -I "$ROOT/tool/tests/test_ops_alarms.py" || fail=$((fail + 1))
# L2-129: one write per version and the order of the server, side by side.
python3 -I "$ROOT/tool/tests/test_encrypted_sync_order.py" || fail=$((fail + 1))
# L2-123: one root key per account and a pairing that is good once, side by side.
python3 -I "$ROOT/tool/tests/test_sync_root_and_pairing.py" || fail=$((fail + 1))
# L2-124: pairing version 2, commitment before the key, side by side.
python3 -I "$ROOT/tool/tests/test_sync_pairing_v2.py" || fail=$((fail + 1))
# L2-124: an ended sign-in and a record under an earlier root key, refused by the server.
python3 -I "$ROOT/tool/tests/test_sync_sign_in.py" || fail=$((fail + 1))
# L2-124: a new root key in one step only one device wins, proven by the root before it.
python3 -I "$ROOT/tool/tests/test_sync_root_next.py" || fail=$((fail + 1))
# L2-124: each new root carries the root before it, closed under the new one.
python3 -I "$ROOT/tool/tests/test_sync_root_chain.py" || fail=$((fail + 1))
# L2-124: a start over by a fresh sign-in, and the way back of a device that holds the root before it.
python3 -I "$ROOT/tool/tests/test_sync_root_restart.py" || fail=$((fail + 1))
# L2-124: a root claim sent by a signed-in person names that person's account.
python3 -I "$ROOT/tool/tests/test_sync_root_claim_owner.py" || fail=$((fail + 1))
# L2-131: an update never lowers the format of an encrypted record; its way back.
python3 -I "$ROOT/tool/tests/test_encrypted_sync_keep_format.py" || fail=$((fail + 1))
# L2-230: the record type `record`, its erasure and the way back that refuses.
python3 -I "$ROOT/tool/tests/test_encrypted_sync_record_type.py" || fail=$((fail + 1))
# L2-130: the stored amount of an account and the limit on it, side by side.
python3 -I "$ROOT/tool/tests/test_encrypted_sync_usage_quota.py" || fail=$((fail + 1))
# L2-133: how much plain sync data is stored encrypted, and a removal that only rehearses.
python3 -I "$ROOT/tool/tests/test_plain_sync_data_state.py" || fail=$((fail + 1))
# L2-140: the retention job passes over rows a second session holds and takes them next time.
python3 -I "$ROOT/tool/tests/test_server_record_retention_locks.py" || fail=$((fail + 1))
# L2-140: rows past their day open the alarm, the job ends it; its way back ends it too.
python3 -I "$ROOT/tool/tests/test_server_record_retention_alarm.py" || fail=$((fail + 1))
# L2-006: an older form of the tracker tables and a fresh build end alike, no row lost.
python3 -I "$ROOT/tool/tests/test_tracker_forms.py" || fail=$((fail + 1))
# L2-220a: marks of the first month only with consent, gone with it; the way back; each protection counts.
python3 -I "$ROOT/tool/tests/test_usage_counts.py" || fail=$((fail + 1))
# L2-223: the stop switch in separate sessions, after a restart, and its way back.
python3 -I "$ROOT/tool/tests/test_service_stop.py" || fail=$((fail + 1))
# L2-211: one letter to many people: one mail each, nobody twice, no address in the log.
python3 -I "$ROOT/tool/tests/test_write_to_many.py" || fail=$((fail + 1))
# L2-223: the table of rights per function is what the code gives (docs/SERVER_RIGHTS.md).
python3 -I "$ROOT/tool/tests/test_server_rights.py" || fail=$((fail + 1))

echo "test_local_gate_patterns: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
