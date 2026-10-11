-- Local test-environment parity. Runs ONLY on `supabase db reset`; it is never
-- sent to the remote project by `supabase db push`. That is the whole point:
-- everything here exists to make LOCAL tests measure what production measures,
-- and none of it may change production's security posture.
--
-- WHY THIS FILE EXISTS (measured 2026-08-19, LIFEOS-P0-04 prerequisite):
-- a hosted Supabase project runs `ALTER DEFAULT PRIVILEGES ... GRANT ALL ... TO
-- anon, authenticated, service_role` on the public schema, so a table created
-- there is broadly granted and RLS is what restricts it. A bare
-- `supabase start` does NOT reproduce that. Measured on a fresh `db reset`,
-- `authenticated` and `service_role` held only REFERENCES/TRIGGER/TRUNCATE on
-- every table created by a migration without explicit grants:
--
--   ai_memory_facts · daily_snapshots · device_health_kit · households ·
--   household_members · household_invitations · subscriptions · webhook_events
--   (and service_role on encrypted_sync_records)
--
-- With no SELECT/INSERT/UPDATE/DELETE, any cross-user RLS test over these
-- tables passes with "permission denied" — measuring the missing grant instead
-- of the policy, and going green whether the policy is right or wrong. That is
-- worse than an untested policy, because it looks tested. (DEFTER L-147 saw
-- one instance of this; the sweep above shows it is the general case.)
--
-- DELIBERATELY NOT GRANTED HERE: `anon`. Production's effective anon state on
-- the tables this project revokes (20260520_advisor_fixes.sql) is "no DML", and
-- locally anon already has no DML — the end states match, so nothing needs to
-- be reproduced and granting anon here could only make a local test PASS where
-- production FAILS. See the OPEN QUESTION at the bottom.
--
-- An earlier attempt put these grants in the two baseline migration files.
-- That was wrong and was reverted: migrations run against the remote project,
-- and a `GRANT ... TO anon` on user_profiles would have ADDED anon access in
-- production, with no later migration revoking it.

-- Candidate tables must have at least one RLS policy. A table with no
-- policies is not user-facing — it is written server-side by a service-role
-- client — and migrations revoke `authenticated` from those on purpose
-- (20260819100000_account_deletion_receipts.sql does exactly that). Blanket-
-- granting would quietly undo that intent and make local MORE permissive than
-- production, which is the same class of mistake as the reverted migration
-- edit described above, just pointing the other way. The candidate set comes
-- from pg_policies; the immutable erasure-marker table is excluded below.
do $$
declare
  t record;
begin
  -- The erasure-marker migration grants authenticated SELECT/INSERT and
  -- service_role SELECT only; a policy does not imply full CRUD permission.
  for t in
    select tablename
    from pg_tables
    where schemaname = 'public'
      and pg_tables.tablename <> 'tracker_erasure_markers'
      and exists (select 1 from pg_policies p
                  where p.schemaname = 'public' and p.tablename = pg_tables.tablename)
  loop
    execute format(
      'grant select, insert, update, delete on public.%I to authenticated, service_role',
      t.tablename);
  end loop;

  for t in
    select schemaname, viewname as tablename
    from pg_views
    where schemaname = 'public'
  loop
    execute format(
      'grant select on public.%I to authenticated, service_role',
      t.tablename);
  end loop;
end $$;

-- OPEN QUESTION for LIFEOS-P0-04, recorded rather than assumed:
-- production may grant `anon` DML on public.user_profiles. The platform default
-- grants it at creation, and unlike trackers/tracker_entries/user_categories/
-- user_entries/v_tracker_daily_agg — all revoked from anon by
-- 20260520_advisor_fixes.sql — NO migration ever revokes anon from
-- user_profiles. 20260520's own comment records that base grants let anon read
-- these tables even with RLS enabled, so if that holds for user_profiles it is
-- a live exposure. This CANNOT be settled locally, because local never granted
-- anon anything in the first place. It needs a read of the real project's
-- grants, which `supabase db pull` currently cannot do here ("permission denied
-- to alter role"). Verify before P0-04 is accepted; do not assume either way.
