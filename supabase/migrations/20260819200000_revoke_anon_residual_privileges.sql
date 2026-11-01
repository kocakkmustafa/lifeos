-- LIFEOS-P0-04 — remove anon's residual table privileges.
--
-- FOUND BY INDEPENDENT REVIEW, 2026-08-19, and confirmed by execution rather
-- than by reading a grant table:
--
--     anon SELECT   public.user_profiles  -> blocked (42501)   [RLS holds]
--     anon TRUNCATE public.user_profiles  -> SUCCEEDED
--     after: user_profiles = 0 rows
--
-- RLS does not restrain TRUNCATE. It is a table-level privilege, so no policy
-- is consulted — the role that cannot read a single row can still delete every
-- row belonging to every user.
--
-- Where it came from: Supabase's platform default grants ALL on a new public
-- table to anon, authenticated and service_role, leaving anon with
-- REFERENCES/TRIGGER/TRUNCATE even where DML was never granted.
-- 20260520_advisor_fixes.sql already fixed exactly this, but only for the five
-- objects it named (trackers, tracker_entries, user_categories, user_entries,
-- v_tracker_daily_agg). Ten more tables were never covered:
--   ai_memory_facts · daily_snapshots · device_health_kit ·
--   household_invitations · household_members · households · subscriptions ·
--   user_profiles · webhook_events · weekly_insights
--
-- Reachability, stated honestly: PostgREST never emits TRUNCATE and this
-- project exposes no RPC, so there is no path to it from the API as it stands
-- today. This is defence in depth — one SECURITY DEFINER function or one
-- exposed RPC would turn it into total data loss for every user, and there is
-- no reason for anon to hold the privilege in the meantime.
--
-- Verified safe before writing this: no policy in the public schema references
-- anon, and anon holds no SELECT/INSERT/UPDATE/DELETE on any table. Nothing in
-- the product relies on these privileges.
--
-- Written as a loop rather than a list of names for the same reason the wipe
-- and the RLS contract are derived rather than enumerated: the hand-kept list
-- in 20260520 is precisely what drifted, and left ten tables behind.
-- Driven from pg_class rather than pg_tables/pg_views: pg_tables excludes
-- MATERIALIZED views, and `revoke ... on table` does not reach SEQUENCE
-- privileges. Neither exists in this schema today, so the narrower version was
-- correct — and would have silently missed the first matview or serial column
-- anyone added. Same reason the loop exists at all.
do $$
declare
  t record;
begin
  for t in
    select c.relname, c.relkind
    from pg_class c
    join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public'
      and c.relkind in ('r', 'v', 'm', 'p', 'f')  -- table, view, matview,
                                                  -- partitioned, foreign
  loop
    execute format('revoke all on public.%I from anon', t.relname);
  end loop;

  for t in
    select c.relname
    from pg_class c
    join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public' and c.relkind = 'S'
  loop
    execute format('revoke all on sequence public.%I from anon', t.relname);
  end loop;
end $$;

-- A table that genuinely needs anonymous access later must grant it
-- explicitly, in its own migration, which runs after this one.
