-- Verification for MVP RLS/schema/indexes on trackers and tracker_entries

-- 1) RLS status
-- Fixed 2026-08-19 (LIFEOS-P0-02, first-ever end-to-end run of this file):
-- pg_tables has no forcerowsecurity column (that lives on pg_class,
-- reachable via relforcerowsecurity) — this query has apparently never
-- successfully run before now.
SELECT c.relname AS tablename, c.relrowsecurity AS rowsecurity,
       c.relforcerowsecurity AS forcerowsecurity
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'public'
  AND c.relname IN ('trackers', 'tracker_entries');

-- 2) Policies list
SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual, with_check
FROM pg_policies
WHERE schemaname = 'public'
  AND tablename IN ('trackers', 'tracker_entries')
ORDER BY tablename, policyname;

-- 3) Column checks
SELECT table_name, column_name, is_nullable, column_default, data_type
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name IN ('trackers', 'tracker_entries')
  AND column_name IN ('user_id', 'occurred_at', 'entry_date')
ORDER BY table_name, column_name;

-- 4) Index checks
SELECT schemaname, tablename, indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'public'
  AND tablename IN ('trackers', 'tracker_entries')
  AND (
    indexname = 'idx_trackers_user_id' OR
    indexname = 'idx_tracker_entries_user_id' OR
    indexname = 'idx_tracker_entries_tracker_id_occurred_at_desc'
  )
ORDER BY tablename, indexname;

-- 4b) Quick checks: entry_date generated + key indexes
SELECT
  table_name,
  column_name,
  is_generated,
  generation_expression
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name = 'tracker_entries'
  AND column_name = 'entry_date';

SELECT indexname
FROM pg_indexes
WHERE schemaname = 'public'
  AND tablename IN ('trackers', 'tracker_entries')
  AND indexname IN (
    'idx_trackers_user_id',
    'idx_tracker_entries_user_id',
    'idx_tracker_entries_tracker_id_occurred_at_desc'
  )
ORDER BY indexname;

-- 5) Permission smoke tests (run as authenticated user)
-- NOTE: These are example queries. Execute after setting auth.uid() by logging in via Supabase.
-- Example insert (should succeed when user_id = auth.uid()):
-- INSERT INTO public.trackers (id, user_id, title, value_type, created_at, updated_at)
-- VALUES (gen_random_uuid(), auth.uid(), 'Test Tracker', 'number', now(), now());
--
-- Example select (should return only own rows):
-- SELECT id, user_id, title FROM public.trackers LIMIT 10;
--
-- Example forbidden insert (should fail):
-- INSERT INTO public.trackers (id, user_id, title, value_type, created_at, updated_at)
-- VALUES (gen_random_uuid(), '00000000-0000-0000-0000-000000000000', 'Bad', 'number', now(), now());

-- why: add quick generated/index verification

-- ============================================================
-- 6) encrypted_sync_records — cross-user RLS enforcement (LIFEOS-P0-02)
--
-- Self-contained: creates two throwaway auth.users fixtures, seeds one
-- row owned by user A, then acts AS each user in turn (via `SET LOCAL
-- ROLE authenticated` + `SET LOCAL request.jwt.claims`, matching how
-- PostgREST presents an authenticated session — auth.uid() reads
-- request.jwt.claims->>'sub', confirmed via
-- `SELECT pg_get_functiondef('auth.uid'::regproc)` before writing this).
--
-- Includes a POSITIVE control (user A can see their own row) alongside
-- every negative one — without it, a broken auth.uid() (e.g. returning
-- NULL for everyone) would make every negative check pass for the wrong
-- reason (nothing visible to ANYONE, not "RLS correctly scoped").
--
-- Wrapped in BEGIN...ROLLBACK: leaves no residue in any environment this
-- happens to be run against.
-- ============================================================

BEGIN;

INSERT INTO auth.users (
  instance_id, id, aud, role, email, encrypted_password,
  email_confirmed_at, created_at, updated_at,
  raw_app_meta_data, raw_user_meta_data, is_super_admin,
  confirmation_token, recovery_token, email_change, email_change_token_new
) VALUES
  ('00000000-0000-0000-0000-000000000000',
   '11111111-1111-1111-1111-111111111111',
   'authenticated', 'authenticated', 'p0-02-verify-a@example.invalid',
   crypt('not-a-real-password', gen_salt('bf')),
   now(), now(), now(), '{"provider":"email"}', '{}', false, '', '', '', ''),
  ('00000000-0000-0000-0000-000000000000',
   '22222222-2222-2222-2222-222222222222',
   'authenticated', 'authenticated', 'p0-02-verify-b@example.invalid',
   crypt('not-a-real-password', gen_salt('bf')),
   now(), now(), now(), '{"provider":"email"}', '{}', false, '', '', '', '')
ON CONFLICT (id) DO NOTHING;

-- Seed as table owner (bypasses RLS — fixture setup, not the thing under test).
INSERT INTO public.encrypted_sync_records (
  id, user_id, record_type, schema_version, key_version,
  nonce_b64, ciphertext_b64, content_hash, device_id, updated_at
) VALUES (
  '33333333-3333-3333-3333-333333333333',
  '11111111-1111-1111-1111-111111111111',
  'entry', 1, 1, 'bm9uY2U=', 'Y2lwaGVydGV4dA==', 'deadbeef', 'device-a', now()
);

-- --- 6a) POSITIVE control: owner (user A) sees their own row ---------
SET LOCAL ROLE authenticated;
SET LOCAL request.jwt.claims = '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}';

DO $$
DECLARE
  own_count INTEGER;
BEGIN
  SELECT count(*) INTO own_count
  FROM public.encrypted_sync_records
  WHERE id = '33333333-3333-3333-3333-333333333333';
  IF own_count <> 1 THEN
    RAISE EXCEPTION 'CONTROL FAILURE: owner (user A) SELECT returned % rows for their own row, expected 1 — auth.uid()/RLS setup itself is broken, negative checks below would be meaningless', own_count;
  END IF;
  RAISE NOTICE 'CONTROL PASS: owner sees exactly their own row (auth.uid() + RLS wiring confirmed live)';
END $$;

-- --- 6b) user_id immutability: even the owner cannot reassign it -----
DO $$
BEGIN
  BEGIN
    UPDATE public.encrypted_sync_records
    SET user_id = '22222222-2222-2222-2222-222222222222'
    WHERE id = '33333333-3333-3333-3333-333333333333';
    RAISE EXCEPTION 'RLS FAILURE: owner was able to reassign user_id to another user';
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLERRM LIKE 'RLS FAILURE%' THEN RAISE; END IF;
      RAISE NOTICE 'PASS: user_id reassignment rejected (%)', SQLERRM;
  END;
END $$;

RESET ROLE;

-- --- 6c) NEGATIVE checks: act as user B against user A's row ---------
SET LOCAL ROLE authenticated;
SET LOCAL request.jwt.claims = '{"sub":"22222222-2222-2222-2222-222222222222","role":"authenticated"}';

DO $$
DECLARE
  leaked INTEGER;
BEGIN
  SELECT count(*) INTO leaked
  FROM public.encrypted_sync_records
  WHERE id = '33333333-3333-3333-3333-333333333333';
  IF leaked <> 0 THEN
    RAISE EXCEPTION 'RLS FAILURE: user B SELECT leaked % row(s) owned by user A', leaked;
  END IF;
  RAISE NOTICE 'PASS: cross-user SELECT returns 0 rows';
END $$;

DO $$
BEGIN
  BEGIN
    INSERT INTO public.encrypted_sync_records (
      id, user_id, record_type, schema_version, key_version,
      nonce_b64, ciphertext_b64, content_hash, device_id, updated_at
    ) VALUES (
      '44444444-4444-4444-4444-444444444444',
      '11111111-1111-1111-1111-111111111111', -- forged owner
      'entry', 1, 1, 'bm9uY2U=', 'Y2lwaGVydGV4dA==', 'deadbeef', 'device-b', now()
    );
    RAISE EXCEPTION 'RLS FAILURE: user B inserted a row forging user_id = A';
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLERRM LIKE 'RLS FAILURE%' THEN RAISE; END IF;
      RAISE NOTICE 'PASS: cross-user forged INSERT rejected (%)', SQLERRM;
  END;
END $$;

DO $$
DECLARE
  affected INTEGER;
BEGIN
  UPDATE public.encrypted_sync_records SET updated_at = now(), revision = revision + 1
  WHERE id = '33333333-3333-3333-3333-333333333333';
  GET DIAGNOSTICS affected = ROW_COUNT;
  IF affected <> 0 THEN
    RAISE EXCEPTION 'RLS FAILURE: user B UPDATE affected % of user A''s row(s)', affected;
  END IF;
  RAISE NOTICE 'PASS: cross-user UPDATE affects 0 rows';
END $$;

DO $$
DECLARE
  affected INTEGER;
BEGIN
  DELETE FROM public.encrypted_sync_records
  WHERE id = '33333333-3333-3333-3333-333333333333';
  GET DIAGNOSTICS affected = ROW_COUNT;
  IF affected <> 0 THEN
    RAISE EXCEPTION 'RLS FAILURE: user B DELETE affected % of user A''s row(s)', affected;
  END IF;
  RAISE NOTICE 'PASS: cross-user DELETE affects 0 rows';
END $$;

RESET ROLE;

-- --- 6d) anon: no privilege at all, independent of RLS ----------------
SET LOCAL ROLE anon;

DO $$
BEGIN
  BEGIN
    PERFORM count(*) FROM public.encrypted_sync_records;
    RAISE EXCEPTION 'RLS FAILURE: anon role could SELECT from encrypted_sync_records at all';
  EXCEPTION
    WHEN insufficient_privilege THEN
      RAISE NOTICE 'PASS: anon role has no privilege on encrypted_sync_records';
    WHEN OTHERS THEN
      IF SQLERRM LIKE 'RLS FAILURE%' THEN RAISE; END IF;
      RAISE NOTICE 'PASS (rejected, unexpected error class): %', SQLERRM;
  END;
END $$;

RESET ROLE;

ROLLBACK;
