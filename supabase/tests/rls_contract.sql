-- LIFEOS-P0-04 — RLS contract test (roadmap §9 LIFEOS-P0-04, item 2).
--
-- Run with:  bash tool/rls_contract_check.sh
-- Requires a local stack (`supabase start` + `supabase db reset`).
--
-- WHAT THIS ASSERTS, and why each half is necessary:
--
--   NEGATIVE — a second, fully valid authenticated user cannot SELECT, UPDATE
--   or DELETE another user's rows, and an unauthenticated caller sees nothing.
--
--   POSITIVE — the owner CAN read their own row. This half is not decoration.
--   Without it the whole file passes when the tables are simply unreachable:
--   before supabase/seed.sql was added, `authenticated` held no DML at all
--   locally, so every negative assertion here would have succeeded with
--   "permission denied" and proven nothing about the policies (DEFTER L-147,
--   L-158). A security test that cannot tell "denied by policy" from "denied
--   by missing grant" is worse than no test, because it looks like coverage.
--
--   COVERAGE — every RLS-enabled public table with a user_id column must
--   appear in the spec below or in the documented exclusion list. A table
--   added later fails this file instead of quietly going untested. That is
--   the same drift that let clearAllUserData() cover 5 of 30 boxes for months.
--
-- NOT COVERED HERE, and covered by tool/api_contract_check.sh instead: expired
-- tokens, forged signatures and the anon-key boundary. Those live at the
-- gateway, not in Postgres — auth.uid() merely reads request.jwt.claims, which
-- PostgREST sets only after validating the token, so asserting them here would
-- prove the database trusts a claim it is handed. Which it must.
--
-- Roles are switched with SET LOCAL inside an explicit transaction. Outside
-- one, SET LOCAL silently does nothing and every query keeps running as the
-- superuser — which bypasses RLS and makes the whole file vacuous. Measured
-- 2026-08-19: that mistake showed anon reading a victim's profile row, a
-- "finding" that was purely an artefact of the missing transaction.

\set ON_ERROR_STOP on

BEGIN;

CREATE TEMP TABLE _spec (
  tbl          text PRIMARY KEY,
  extra_cols   text NOT NULL DEFAULT '',
  extra_vals   text NOT NULL DEFAULT ''
) ON COMMIT DROP;

INSERT INTO _spec (tbl, extra_cols, extra_vals) VALUES
  ('trackers',                 '', ''),
  ('ai_memory_facts',          '', ''),
  ('daily_snapshots',          '', ''),
  ('device_health_kit',        '', ''),
  ('user_categories',          '', ''),
  ('user_entries',             '', ''),
  ('weekly_insights',          '', ''),
  ('user_profiles',            '', ''),
  ('tracker_entries',          ', occurred_at', $$, now()$$),
  ('subscriptions',
     ', store, product_id, tier, period, status, original_transaction_id',
     $$, 'apple', 'p1', 'plus', 'monthly', 'active', 'tx-victim'$$),
  ('encrypted_sync_records',
     ', id, record_type, schema_version, key_version, nonce_b64, ciphertext_b64, content_hash, device_id, updated_at',
     $$, gen_random_uuid(), 'tracker', 1, 1, 'bm9uY2U=', 'Y2lwaGVy', 'hash', 'dev-victim', now()$$),
  ('user_profiles_placeholder_removed', '', '');
DELETE FROM _spec WHERE tbl = 'user_profiles_placeholder_removed';

-- Tables deliberately NOT covered here, each with a reason. Anything absent
-- from BOTH lists fails the coverage guard below.
CREATE TEMP TABLE _excluded (tbl text PRIMARY KEY, reason text NOT NULL)
  ON COMMIT DROP;
INSERT INTO _excluded VALUES
  ('account_deletion_receipts',
   'server-side only: zero RLS policies, and 20260819100000 explicitly REVOKEs authenticated. Written solely by the delete-account Edge Function through a service-role client, which bypasses RLS. There is no owner to read it, so the owner-can-read control below would be wrong here rather than useful.'),
  ('household_members',
   'household sharing is not activated (roadmap §5: pending R2 privacy/authorization review). Its policies are membership-derived rather than user_id-owned, so they need their own fixture and belong with that work, not here.');

DO $contract$
DECLARE
  victim   uuid := '11111111-1111-1111-1111-111111111111';
  attacker uuid := '22222222-2222-2222-2222-222222222222';
  r         record;
  missing   text;
  n         bigint;
  i         int;
  -- The spec is copied into arrays up front. A session that has SET LOCAL ROLE
  -- to `authenticated` or `anon` cannot read these temp tables, and the
  -- resulting "permission denied for table _spec" would abort the run before a
  -- single policy was exercised.
  tbls      text[];
  cols      text[];
  vals      text[];
BEGIN
  -- 0) COVERAGE GUARD ------------------------------------------------------
  SELECT string_agg(c.relname, ', ' ORDER BY c.relname) INTO missing
  FROM pg_class c
  JOIN pg_namespace ns ON ns.oid = c.relnamespace
  WHERE ns.nspname = 'public'
    AND c.relkind = 'r'
    AND c.relrowsecurity
    AND EXISTS (SELECT 1 FROM information_schema.columns col
                WHERE col.table_schema = 'public'
                  AND col.table_name = c.relname
                  AND col.column_name = 'user_id')
    AND c.relname NOT IN (SELECT tbl FROM _spec)
    AND c.relname NOT IN (SELECT tbl FROM _excluded);
  IF missing IS NOT NULL THEN
    RAISE EXCEPTION
      'RLS contract coverage gap: % has RLS and a user_id column but is neither tested nor excluded. Add it to _spec, or to _excluded with a reason.',
      missing;
  END IF;

  -- Any public table with RLS switched OFF is a finding on its own.
  SELECT string_agg(c.relname, ', ' ORDER BY c.relname) INTO missing
  FROM pg_class c
  JOIN pg_namespace ns ON ns.oid = c.relnamespace
  WHERE ns.nspname = 'public' AND c.relkind = 'r' AND NOT c.relrowsecurity;
  IF missing IS NOT NULL THEN
    RAISE EXCEPTION 'RLS is DISABLED on public table(s): %', missing;
  END IF;

  -- 1) FIXTURES ------------------------------------------------------------
  -- Cleared by EMAIL first, not just ON CONFLICT (id). auth.users has a unique
  -- partial index on email, so a leftover account with one of these addresses
  -- and a DIFFERENT id makes the insert below fail on that constraint — and
  -- the run then dies with "duplicate key value violates users_email_partial_key",
  -- which looks like a defect and is not one. Measured 2026-08-19 after an
  -- ad-hoc probe left such a user behind. A security gate that goes red for
  -- environmental reasons teaches people to ignore it, so this file makes
  -- itself hermetic instead of assuming a clean database. Safe: the whole
  -- transaction ends in ROLLBACK.
  DELETE FROM auth.users WHERE email IN ('victim@rls.test', 'attacker@rls.test');

  INSERT INTO auth.users (id, instance_id, aud, role, email,
                          encrypted_password, created_at, updated_at)
  VALUES
    (victim,   '00000000-0000-0000-0000-000000000000', 'authenticated',
     'authenticated', 'victim@rls.test',   'x', now(), now()),
    (attacker, '00000000-0000-0000-0000-000000000000', 'authenticated',
     'authenticated', 'attacker@rls.test', 'x', now(), now())
  ON CONFLICT (id) DO NOTHING;

  SELECT array_agg(tbl ORDER BY tbl),
         array_agg(extra_cols ORDER BY tbl),
         array_agg(extra_vals ORDER BY tbl)
    INTO tbls, cols, vals
  FROM _spec;

  FOR i IN 1 .. array_length(tbls, 1) LOOP
    EXECUTE format('INSERT INTO public.%I (user_id%s) VALUES (%L%s) ON CONFLICT DO NOTHING',
                   tbls[i], cols[i], victim, vals[i]);
  END LOOP;

  -- 2) POSITIVE CONTROL ----------------------------------------------------
  -- Proves the tables are reachable at all, so the negatives below mean
  -- "the policy denied it" rather than "nothing could get here".
  SET LOCAL ROLE authenticated;
  PERFORM set_config('request.jwt.claims',
    json_build_object('sub', victim, 'role', 'authenticated')::text, true);

  FOR i IN 1 .. array_length(tbls, 1) LOOP
    EXECUTE format('SELECT count(*) FROM public.%I WHERE user_id = %L', tbls[i], victim)
      INTO n;
    IF n < 1 THEN
      RAISE EXCEPTION
        'POSITIVE CONTROL FAILED on %: the owner cannot read their own row. Every negative assertion in this file is therefore vacuous — this is almost always a missing GRANT, not a policy.',
        tbls[i];
    END IF;
  END LOOP;
  RESET ROLE;

  -- 3) CROSS-USER READ -----------------------------------------------------
  SET LOCAL ROLE authenticated;
  PERFORM set_config('request.jwt.claims',
    json_build_object('sub', attacker, 'role', 'authenticated')::text, true);

  FOR i IN 1 .. array_length(tbls, 1) LOOP
    EXECUTE format('SELECT count(*) FROM public.%I', tbls[i]) INTO n;
    IF n <> 0 THEN
      RAISE EXCEPTION 'CROSS-USER READ on %: attacker sees % row(s)', tbls[i], n;
    END IF;
  END LOOP;

  -- 4) CROSS-USER WRITE / DELETE -------------------------------------------
  FOR i IN 1 .. array_length(tbls, 1) LOOP
    EXECUTE format('WITH u AS (UPDATE public.%I SET user_id = user_id WHERE user_id = %L RETURNING 1) SELECT count(*) FROM u',
                   tbls[i], victim) INTO n;
    IF n <> 0 THEN
      RAISE EXCEPTION 'CROSS-USER UPDATE on %: attacker changed % row(s)', tbls[i], n;
    END IF;

    EXECUTE format('WITH d AS (DELETE FROM public.%I WHERE user_id = %L RETURNING 1) SELECT count(*) FROM d',
                   tbls[i], victim) INTO n;
    IF n <> 0 THEN
      RAISE EXCEPTION 'CROSS-USER DELETE on %: attacker deleted % row(s)', tbls[i], n;
    END IF;
  END LOOP;

  -- 5) FORGED user_id ------------------------------------------------------
  -- The attacker writes a row claiming to be the victim's. WITH CHECK must
  -- refuse it; a table that accepts it lets one user plant data under another.
  FOR i IN 1 .. array_length(tbls, 1) LOOP
    BEGIN
      EXECUTE format('INSERT INTO public.%I (user_id%s) VALUES (%L%s)',
                     tbls[i], cols[i], victim,
                     replace(vals[i], 'victim', 'forged'));
      RAISE EXCEPTION 'FORGED INSERT accepted on %: attacker wrote a row owned by the victim', tbls[i];
    EXCEPTION
      WHEN insufficient_privilege THEN NULL;  -- expected: RLS refused it
      WHEN unique_violation THEN NULL;        -- refused for a different, also-safe reason
    END;
  END LOOP;
  RESET ROLE;

  -- 6) ANONYMOUS -----------------------------------------------------------
  SET LOCAL ROLE anon;
  PERFORM set_config('request.jwt.claims', NULL, true);
  FOR i IN 1 .. array_length(tbls, 1) LOOP
    BEGIN
      EXECUTE format('SELECT count(*) FROM public.%I', tbls[i]) INTO n;
      IF n <> 0 THEN
        RAISE EXCEPTION 'ANON READ on %: unauthenticated caller sees % row(s)', tbls[i], n;
      END IF;
    EXCEPTION
      WHEN insufficient_privilege THEN NULL;  -- no grant at all is also fine
    END;
  END LOOP;
  RESET ROLE;

  RAISE NOTICE 'RLS CONTRACT PASSED — % tables covered, % excluded',
    (SELECT count(*) FROM _spec), (SELECT count(*) FROM _excluded);
END
$contract$;

ROLLBACK;
