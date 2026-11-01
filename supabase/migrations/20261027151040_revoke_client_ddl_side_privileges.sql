-- Remove TRUNCATE/REFERENCES/TRIGGER (and MAINTAIN on Postgres 17+) from the
-- client roles on every public relation, and stop new tables receiving them.
--
-- 20260819200000 did this for anon only. authenticated kept all three on every
-- table and view the platform's legacy GRANT ALL default ever reached (14
-- tables + v_tracker_daily_agg, measured 2026-10-27 on both replays). RLS does
-- not restrain TRUNCATE: it is table-level, so no policy is consulted.
-- PostgREST never emits TRUNCATE and no RPC runs one, so there is no API path
-- today; this is the same defence in depth as the anon migration.
-- REFERENCES and TRIGGER only matter to a role creating DDL, which the client
-- roles never do.
--
-- The 2026-10-30 cutover (opted into by 20261027004714) revokes only DML on
-- future tables; these three stay in the default ACL. Revoking them here too
-- makes future tables match what this migration leaves on existing ones.
-- service_role keeps them: it is the server-side role and bypasses RLS anyway.
-- supabase_admin's defaults are not ours to alter (postgres is not a member).
--
-- A table-level REVOKE also revokes column-level grants of the same privilege;
-- no column REFERENCES grant exists, so nothing needs restating.
-- Derived from pg_class, as in 20260819200000, so a table this list never named
-- is covered too. Sequences carry no TRUNCATE/REFERENCES/TRIGGER privilege.
-- On a replay that already lacks them every REVOKE is a no-op.
do $$
declare
  t record;
  privs text := 'truncate, references, trigger';
begin
  -- MAINTAIN (VACUUM/ANALYZE/REINDEX/LOCK TABLE ...) exists from Postgres 17.
  if current_setting('server_version_num')::int >= 170000 then
    privs := privs || ', maintain';
  end if;

  for t in
    select c.relname
    from pg_class c
    join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public'
      and c.relkind in ('r', 'v', 'm', 'p', 'f')  -- table, view, matview,
                                                  -- partitioned, foreign
  loop
    execute format('revoke %s on public.%I from anon, authenticated', privs, t.relname);
  end loop;

  execute format(
    'alter default privileges for role postgres in schema public revoke %s on tables from anon, authenticated',
    privs);
end $$;
