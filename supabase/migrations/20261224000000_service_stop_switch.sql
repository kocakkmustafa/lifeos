-- L2-223: one switch that stops AI, sync and external access, together or
-- each alone. Additive; way back: supabase/rollbacks/20261224000000_service_stop_switch.sql
-- How it is turned: docs/SERVICE_STOP.md
--
-- One row per part in ops_private.service_stops. It is read again for every
-- request, so a change counts for the next request, without a new app and
-- without a new deploy of a function, and it stays after a restart.
--
--   ai        the function ai-gateway asks public.service_open('ai') first
--   external  the function mcp asks public.service_open('external') first
--   sync      every table the app copies account data to carries the policy
--             sync_stop, which calls public.sync_open()
--
-- When the row cannot be read (missing, unknown part, a failed call) the
-- answer is "stopped". Only the owner of the database turns it
-- (ops_private.service_stop / service_resume); the job role of the functions
-- and every account signed in through the app can only read their own answer.
--
-- Each update names its rows (supabase/tests/unconditional_write_contract.sql).

create table ops_private.service_stops (
  scope text primary key check (scope in ('ai', 'sync', 'external')),
  stopped boolean not null default false,
  changed_at timestamptz not null default now(),
  -- A short reason in the words of whoever turned it; never a name or address.
  note text check (note is null or length(note) <= 200),
  -- Requests the functions turned away while stopped (ai, external). A refused
  -- sync request ends in an error that undoes its own transaction, so it is
  -- counted by the logs of the API, not here.
  stopped_requests bigint not null default 0,
  last_stopped_request_at timestamptz
);
alter table ops_private.service_stops enable row level security;

create table ops_private.service_stop_log (
  id bigint generated always as identity primary key,
  scope text not null,
  stopped boolean not null,
  at timestamptz not null default now(),
  by_role text not null default current_user,
  note text
);
alter table ops_private.service_stop_log enable row level security;

insert into ops_private.service_stops (scope) values ('ai'), ('sync'), ('external');

-- Turns parts off. Default: all three at once.
create function ops_private.service_stop(
  p_scopes text[] default array['ai', 'sync', 'external'],
  p_note text default null
)
returns table (scope text, stopped boolean, changed_at timestamptz)
language plpgsql security definer set search_path = '' as $$
begin
  if p_scopes is null or cardinality(p_scopes) = 0
     or exists (select 1 from unnest(p_scopes) s where s is null or s not in ('ai', 'sync', 'external')) then
    raise exception 'parts: ai, sync, external' using errcode = '22023';
  end if;
  update ops_private.service_stops t
     set stopped = true, changed_at = now(), note = left(p_note, 200)
   where t.scope = any (p_scopes);
  insert into ops_private.service_stop_log (scope, stopped, note)
  select s, true, left(p_note, 200) from unnest(p_scopes) s;
  return query select t.scope, t.stopped, t.changed_at from ops_private.service_stops t order by t.scope;
end
$$;

-- Turns parts on again. Default: all three at once.
create function ops_private.service_resume(
  p_scopes text[] default array['ai', 'sync', 'external'],
  p_note text default null
)
returns table (scope text, stopped boolean, changed_at timestamptz)
language plpgsql security definer set search_path = '' as $$
begin
  if p_scopes is null or cardinality(p_scopes) = 0
     or exists (select 1 from unnest(p_scopes) s where s is null or s not in ('ai', 'sync', 'external')) then
    raise exception 'parts: ai, sync, external' using errcode = '22023';
  end if;
  update ops_private.service_stops t
     set stopped = false, changed_at = now(), note = left(p_note, 200)
   where t.scope = any (p_scopes);
  insert into ops_private.service_stop_log (scope, stopped, note)
  select s, false, left(p_note, 200) from unnest(p_scopes) s;
  return query select t.scope, t.stopped, t.changed_at from ops_private.service_stops t order by t.scope;
end
$$;

-- For the functions: true only when the part is known and not stopped. A
-- refused request is counted here, so the count costs no second call.
create function public.service_open(p_scope text)
returns boolean language plpgsql security definer set search_path = '' set lock_timeout = '1s' as $$
declare
  v_stopped boolean;
begin
  select t.stopped into v_stopped from ops_private.service_stops t where t.scope = p_scope;
  if v_stopped is distinct from false then
    update ops_private.service_stops t
       set stopped_requests = t.stopped_requests + 1, last_stopped_request_at = now()
     where t.scope = p_scope;
    return false;
  end if;
  return true;
end
$$;

-- For the policies of the sync tables. Raises instead of hiding rows: an app
-- that read an empty answer could take it for data deleted on the server.
-- PT423 makes the API answer 423 (Locked). Not 503 on purpose: the client
-- library of the app repeats a read that got 503 or 520 three more times.
create function public.sync_open()
returns boolean language plpgsql stable security definer set search_path = '' as $$
begin
  if (select t.stopped from ops_private.service_stops t where t.scope = 'sync') is distinct from false then
    raise exception 'service_paused' using errcode = 'PT423', hint = 'sync';
  end if;
  return true;
end
$$;

revoke all on table ops_private.service_stops, ops_private.service_stop_log from public, anon, authenticated, service_role;
revoke all on function ops_private.service_stop(text[], text) from public, anon, authenticated, service_role;
revoke all on function ops_private.service_resume(text[], text) from public, anon, authenticated, service_role;
revoke all on function public.service_open(text) from public, anon, authenticated;
revoke all on function public.sync_open() from public, anon, service_role;
grant execute on function public.service_open(text) to service_role;
-- A policy calls its function with the rights of the account that asks.
grant execute on function public.sync_open() to authenticated;

-- The sub-select makes the database ask once per statement, not once per row.
-- Every table the app reads or writes account data in. A new one gets the
-- policy in its own migration (supabase/tests/service_stop_contract.sql
-- fails without it); public.subscriptions stays readable on purpose: it only
-- tells the app which plan was bought.
do $$
declare
  t text;
begin
  foreach t in array array[
    'ai_memory_facts', 'daily_snapshots', 'device_health_kit', 'encrypted_sync_records',
    'sync_pairing_sessions', 'sync_recovery_wrappers', 'tracker_entries', 'tracker_erasure_markers',
    'trackers', 'user_categories', 'user_entries', 'user_profiles', 'weekly_insights'
  ] loop
    execute format(
      'create policy sync_stop on public.%I as restrictive for all to authenticated '
      'using ((select public.sync_open())) with check ((select public.sync_open()))', t);
  end loop;
  -- Except sync_recovery_wrappers: its delete policy reads the table itself, and a
  -- policy with a sub-select on a table read inside its own policy is refused as
  -- infinite recursion. There the function is called directly (few rows per account).
  execute 'alter policy sync_stop on public.sync_recovery_wrappers '
          'using (public.sync_open()) with check (public.sync_open())';
end
$$;
