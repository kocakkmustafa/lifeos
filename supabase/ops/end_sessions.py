#!/usr/bin/env python3
"""L2-121: end every session of one account or of all accounts. Steps: docs/END_SESSIONS.md.

  python3 -I supabase/ops/end_sessions.py STEP --target TARGET (--account UUID | --all) [--include-anonymous]

STEP    count      what would be ended; changes nothing. Also the check afterwards.
        guard-on   from now on the data API refuses an access token whose session is gone
        end        deletes the sessions, open e-mail links and codes, and assistant tokens
        guard-off  takes the guard away again (the way back)
        guard-clean  removes the guard's function; only when the API has reloaded
TARGET  local      runs on the local stack (127.0.0.1:3111)
        <ref>      a hosted project: PRINTS the SQL for that project's SQL editor and does nothing
                   else. This script has no network access to a hosted project and reads no key.
There is no default target: without one it asks, and without a terminal it stops.
"""
import argparse
import os
import re
import subprocess
import sys
import uuid

LOCAL_DB_URL = "postgresql://postgres:postgres@127.0.0.1:3111/postgres"
SCHEMA = "lifeos_session_guard"
HOOK = f"{SCHEMA}.check_session"
STEPS = ("count", "guard-on", "end", "guard-off", "guard-clean")

CURRENT_HOOK = """select substr(c, length('pgrst.db_pre_request=') + 1)
    from pg_catalog.pg_db_role_setting s
    join pg_catalog.pg_roles r on r.oid = s.setrole and r.rolname = 'authenticator'
    cross join unnest(s.setconfig) c
   where c like 'pgrst.db\\_pre\\_request=%' limit 1"""

# One function for `count` and `end`, so what is ended is exactly what was counted. A single
# statement calls it: everything happens, or nothing.
SESSIONS = """create or replace function pg_temp.lifeos_sessions(
  p_account uuid, p_all boolean, p_anonymous boolean, p_end boolean
) returns jsonb language plpgsql set search_path = '' as $sessions$
declare
  v_ids uuid[];
  v_skipped bigint;
  v_links bigint;
  v_codes bigint;
  v_flows bigint;
  v_assistants bigint := 0;
  v_result jsonb;
begin
  if p_all is distinct from (p_account is null) then
    raise exception 'name one account or all accounts';
  end if;
  if p_account is not null and not exists (select 1 from auth.users where id = p_account) then
    raise exception 'no such account; nothing was changed';
  end if;
  select coalesce(array_agg(u.id) filter (where p_anonymous or not u.is_anonymous), '{}'),
         count(*) filter (where u.is_anonymous and not p_anonymous)
    into v_ids, v_skipped
    from auth.users u where p_all or u.id = p_account;
  if p_account is not null and v_skipped > 0 then
    raise exception 'this account is anonymous: it could never sign in again; nothing was changed';
  end if;

  -- Every new session and assistant token needs a lock on its account that this one excludes: a
  -- sign-in that is under way finishes first and is ended too.
  if p_end then
    perform 1 from auth.users where id = any(v_ids) order by id for update;
  end if;

  -- Auth keeps an open e-mail code in the account itself, next to the link in one_time_tokens.
  select count(*) into v_codes from auth.users where id = any(v_ids) and '' <> concat(
    confirmation_token, recovery_token, email_change_token_current, email_change_token_new,
    phone_change_token, reauthentication_token);
  select count(*) into v_links from auth.one_time_tokens where user_id = any(v_ids);
  select count(*) into v_flows from auth.flow_state
    where user_id = any(v_ids) or (p_all and user_id is null);
  if to_regclass('mcp_private.tokens') is not null then
    select count(*) into v_assistants from mcp_private.tokens
      where user_id = any(v_ids) and revoked_at is null and expires_at > now();
  end if;
  select jsonb_build_object(
    'ended', p_end, 'at', now(), 'accounts', cardinality(v_ids),
    'anonymous_accounts_left_out', v_skipped,
    'sessions', count(*), 'oldest_session', min(s.created_at),
    'email_links', v_links, 'email_codes', v_codes, 'open_sign_ins', v_flows, 'assistant_tokens', v_assistants
  ) into v_result from auth.sessions s where s.user_id = any(v_ids);

  if p_end then
    -- An open recovery or sign-in mail would be a way back in: its link and its code.
    delete from auth.one_time_tokens where user_id = any(v_ids);
    update auth.users set confirmation_token = '', recovery_token = '', email_change_token_current = '',
      email_change_token_new = '', phone_change_token = '', reauthentication_token = ''
      where id = any(v_ids);
    delete from auth.flow_state where user_id = any(v_ids) or (p_all and user_id is null);
    if to_regclass('mcp_private.tokens') is not null then
      update mcp_private.tokens set revoked_at = now()
        where user_id = any(v_ids) and revoked_at is null;
      delete from mcp_private.snapshots s using mcp_private.tokens t
        where s.token_id = t.token_id and t.user_id = any(v_ids);
    end if;
    -- Refresh tokens from before sessions existed have no session.
    delete from auth.refresh_tokens where user_id = any(v_ids::text[]);
    -- Its refresh tokens and sign-in records go with the session (cascade).
    delete from auth.sessions where user_id = any(v_ids);
  end if;
  return v_result;
end $sessions$;
"""

GUARD_ON = f"""do $guard$
declare v_hook text := ({CURRENT_HOOK});
begin
  if v_hook is not null and v_hook <> '{HOOK}' then
    raise exception 'the API already runs another check before each request; nothing was changed';
  end if;
end $guard$;
create schema if not exists {SCHEMA};
revoke all on schema {SCHEMA} from public;
grant usage on schema {SCHEMA} to anon, authenticated, service_role;
create or replace function {HOOK}() returns void
language plpgsql stable security definer set search_path = '' as $check$
declare v_claims jsonb := nullif(current_setting('request.jwt.claims', true), '')::jsonb;
begin
  if coalesce(v_claims ->> 'role', 'anon') in ('anon', 'service_role') then return; end if;
  if exists (select 1 from auth.sessions s
              where s.id = (v_claims ->> 'session_id')::uuid
                and s.user_id = (v_claims ->> 'sub')::uuid) then return; end if;
  raise sqlstate 'PT401' using message = 'session ended';
end $check$;
revoke all on function {HOOK}() from public;
grant execute on function {HOOK}() to anon, authenticated, service_role;
alter role authenticator set pgrst.db_pre_request = '{HOOK}';
notify pgrst, 'reload config';
select 'guard on' as result;
"""

GUARD_OFF = f"""do $guard$
declare v_hook text := ({CURRENT_HOOK});
begin
  if v_hook is not null and v_hook <> '{HOOK}' then
    raise exception 'another check is set, not this guard; nothing was changed';
  end if;
end $guard$;
alter role authenticator reset pgrst.db_pre_request;
notify pgrst, 'reload config';
select 'guard off; keep the function until the API answers without it' as result;
"""

GUARD_CLEAN = f"""do $guard$
begin
  if ({CURRENT_HOOK}) is not distinct from '{HOOK}' then
    raise exception 'the guard is still on; every request would fail without its function';
  end if;
end $guard$;
drop function if exists {HOOK}();
drop schema if exists {SCHEMA};
select 'guard removed' as result;
"""


def sql_for(step, account=None, everyone=False, anonymous=False):
    if step in ("count", "end"):
        if everyone == (account is not None):
            raise ValueError("--account or --all")
        flag = lambda value: "true" if value else "false"
        who = f"'{uuid.UUID(str(account))}'::uuid" if account else "null"
        return (SESSIONS + f"select pg_temp.lifeos_sessions({who}, {flag(everyone)}, "
                f"{flag(anonymous)}, {flag(step == 'end')}) as result;\n")
    return {"guard-on": GUARD_ON, "guard-off": GUARD_OFF, "guard-clean": GUARD_CLEAN}[step]


def run_local(sql):
    """psql on the fixed local address; the caller's PG* settings cannot redirect it."""
    env = {k: v for k, v in os.environ.items() if not k.startswith("PG")}
    return subprocess.run(["psql", "-X", LOCAL_DB_URL, "-v", "ON_ERROR_STOP=1", "-q", "-A", "-t", "-1"],
                          input=sql, env=env, text=True, capture_output=True)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("step", choices=STEPS)
    parser.add_argument("--target")
    who = parser.add_mutually_exclusive_group()
    who.add_argument("--account", type=uuid.UUID)
    who.add_argument("--all", action="store_true", dest="everyone")
    parser.add_argument("--include-anonymous", action="store_true",
                        help="also accounts without a sign-in method; their cloud data becomes unreachable")
    args = parser.parse_args(argv)

    scoped = args.step in ("count", "end")
    if scoped and not (args.account or args.everyone):
        parser.error(f"{args.step} needs --account UUID or --all")
    if not scoped and (args.account or args.everyone or args.include_anonymous):
        parser.error(f"{args.step} works on the whole project; it takes no account")
    target = args.target
    if target is None and sys.stdin.isatty():
        print("Target (local, or the reference of a hosted project): ", end="", file=sys.stderr, flush=True)
        target = sys.stdin.readline().strip()
    if not target or not re.fullmatch(r"local|[a-z]{20}", target):
        parser.error("name the target: --target local, or the 20-letter reference of a hosted project")

    sql = sql_for(args.step, args.account, args.everyone, args.include_anonymous)
    if target != "local":
        print(f"-- L2-121 · {args.step} · for project {target} only\n-- The address of the SQL editor must "
              f"contain {target}. Another project: stop.\n{sql}", end="")
        print("Nothing was run. Paste the SQL into that project's SQL editor.", file=sys.stderr)
        return 0
    done = run_local(sql)
    print(done.stdout, end="")
    print(done.stderr, end="", file=sys.stderr)
    return 1 if done.returncode else 0


if __name__ == "__main__":
    sys.exit(main())
