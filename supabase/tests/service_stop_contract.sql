-- L2-223: the one switch for AI, sync and external access
-- (migration 20261224000000_service_stop_switch.sql, docs/SERVICE_STOP.md).
--
-- Proves, in this order:
--   1. every table an account can reach carries the policy sync_stop, except
--      public.subscriptions (found from the catalogue, so a new table counts);
--   2. nobody but the owner turns the switch: an account and the job role of
--      the functions are refused at the table and at both turning functions;
--   3. open: the account reads and writes its rows, the functions get true;
--   4. sync stopped alone: every way an account reaches a row of its own ends
--      in 423 (PT423) and every write is refused; nothing is hidden, written
--      or removed; the plan stays readable; AI and external stay open;
--   5. ai and external stopped each alone: false, counted, sync untouched;
--   6. a missing or unknown part counts as stopped;
--   7. resume opens everything again and the log holds each turn.
-- Runs on the local stack and in supabase/local/replay.py. Synthetic rows only,
-- everything ends in ROLLBACK. Never on a real project.
\set ON_ERROR_STOP on

BEGIN;
-- Names in expressions come out with their schema, whatever the caller's path is.
SET LOCAL search_path = '';

-- 1. Coverage, from the catalogue.
DO $$
DECLARE
  missing text;
BEGIN
  SELECT string_agg(c.relname, ', ' ORDER BY c.relname) INTO missing
    FROM pg_class c
   WHERE c.relnamespace = 'public'::regnamespace AND c.relkind IN ('r', 'p')
     AND c.relname <> 'subscriptions'
     AND (has_table_privilege('authenticated', c.oid, 'SELECT,INSERT,UPDATE,DELETE')
          OR has_any_column_privilege('authenticated', c.oid, 'SELECT,INSERT,UPDATE'))
     AND NOT EXISTS (
       SELECT 1 FROM pg_policies p
        WHERE p.schemaname = 'public' AND p.tablename = c.relname AND p.policyname = 'sync_stop'
          AND p.permissive = 'RESTRICTIVE' AND p.cmd = 'ALL' AND p.roles = '{authenticated}'
          -- sync_recovery_wrappers calls it directly: its delete policy reads the
          -- table itself, where a sub-select would be refused as recursion.
          AND (p.qual, p.with_check) = (
                CASE WHEN c.relname = 'sync_recovery_wrappers' THEN 'public.sync_open()'
                     ELSE '( SELECT public.sync_open() AS sync_open)' END,
                CASE WHEN c.relname = 'sync_recovery_wrappers' THEN 'public.sync_open()'
                     ELSE '( SELECT public.sync_open() AS sync_open)' END));
  IF missing IS NOT NULL THEN
    RAISE EXCEPTION 'tables an account can reach without the stop policy: %', missing;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND policyname = 'sync_stop') THEN
    RAISE EXCEPTION 'no sync_stop policy at all';
  END IF;
  IF (SELECT count(*) FROM ops_private.service_stops) <> 3
     OR EXISTS (SELECT 1 FROM ops_private.service_stops WHERE stopped) THEN
    RAISE EXCEPTION 'expected three parts, all open after the migration';
  END IF;
END
$$;

-- 2. Who may turn it.
DO $$
DECLARE
  r text;
  f text;
BEGIN
  FOREACH r IN ARRAY ARRAY['anon', 'authenticated', 'service_role'] LOOP
    FOREACH f IN ARRAY ARRAY['ops_private.service_stop(text[],text)', 'ops_private.service_resume(text[],text)'] LOOP
      IF has_function_privilege(r, f, 'EXECUTE') THEN
        RAISE EXCEPTION '% may call %', r, f;
      END IF;
    END LOOP;
    IF has_schema_privilege(r, 'ops_private', 'USAGE')
       OR has_table_privilege(r, 'ops_private.service_stops', 'SELECT,INSERT,UPDATE,DELETE,TRUNCATE')
       OR has_table_privilege(r, 'ops_private.service_stop_log', 'SELECT,INSERT,UPDATE,DELETE,TRUNCATE') THEN
      RAISE EXCEPTION '% reaches the switch table', r;
    END IF;
  END LOOP;
  IF has_function_privilege('anon', 'public.service_open(text)', 'EXECUTE')
     OR has_function_privilege('authenticated', 'public.service_open(text)', 'EXECUTE')
     OR NOT has_function_privilege('service_role', 'public.service_open(text)', 'EXECUTE') THEN
    RAISE EXCEPTION 'service_open: only the job role';
  END IF;
  IF has_function_privilege('anon', 'public.sync_open()', 'EXECUTE')
     OR has_function_privilege('service_role', 'public.sync_open()', 'EXECUTE')
     OR NOT has_function_privilege('authenticated', 'public.sync_open()', 'EXECUTE') THEN
    RAISE EXCEPTION 'sync_open: only accounts, for their policy';
  END IF;
END
$$;

INSERT INTO auth.users (id) VALUES
  ('22300000-0000-0000-0000-000000000001'), ('22300000-0000-0000-0000-000000000002');
INSERT INTO auth.sessions (id, user_id) SELECT u.id, u.id FROM auth.users u ON CONFLICT (id) DO NOTHING;
INSERT INTO public.trackers (id, user_id, title) VALUES
  ('22300000-0000-0000-0000-000000000101', '22300000-0000-0000-0000-000000000001', 'stop A');
INSERT INTO public.tracker_entries (id, user_id, tracker_id, occurred_at, value_text) VALUES
  ('22300000-0000-0000-0000-000000000201', '22300000-0000-0000-0000-000000000001',
   '22300000-0000-0000-0000-000000000101', now(), 'A');
-- A recovery wrapper of A: the one table whose stop policy calls the function
-- directly (its delete policy reads the table itself). Written past its guard.
SET LOCAL session_replication_role = replica;
INSERT INTO public.sync_recovery_wrappers (user_id, generation, key_version, wrapper_version, locator_b64, wrapper_b64, rotation_verifier_b64)
VALUES ('22300000-0000-0000-0000-000000000001', 1, 1, 1, repeat('S', 22), 'x', repeat('v', 43));
SET LOCAL session_replication_role = origin;
INSERT INTO public.subscriptions (user_id, store, product_id, tier, period, status, original_transaction_id, store_event_at)
VALUES ('22300000-0000-0000-0000-000000000001', 'apple', 'p1', 'plus', 'monthly', 'active', 'stop-a', now());

-- The account tries every way it has; each answer goes into _seen.
CREATE TEMP TABLE _seen (step text, way text, answer text) ON COMMIT DROP;
GRANT ALL ON _seen TO authenticated, service_role;
CREATE FUNCTION pg_temp.as_account(p_step text, p_user uuid) RETURNS void LANGUAGE plpgsql AS $$
DECLARE
  w text;
  n bigint;
  ans text;
  ways text[][] := ARRAY[
    ['read trackers', 'SELECT count(*) FROM public.trackers'],
    ['read entries', 'SELECT count(*) FROM public.tracker_entries'],
    ['read encrypted', 'SELECT count(*) FROM public.encrypted_sync_records'],
    ['read markers', 'SELECT count(*) FROM public.tracker_erasure_markers'],
    ['add tracker', format('WITH x AS (INSERT INTO public.trackers (id, user_id, title) VALUES (gen_random_uuid(), %L, %L) RETURNING 1) SELECT count(*) FROM x', p_user, 'new')],
    ['change tracker', 'WITH x AS (UPDATE public.trackers SET title = title WHERE id IS NOT NULL RETURNING 1) SELECT count(*) FROM x'],
    ['delete entry', 'WITH x AS (DELETE FROM public.tracker_entries WHERE id = ''22300000-0000-0000-0000-000000000201'' RETURNING 1) SELECT count(*) FROM x'],
    ['erase rpc', 'SELECT count(*) FROM public.erase_tracker_records(ARRAY[''22300000-0000-0000-0000-000000000101'']::uuid[], ARRAY[]::uuid[], ARRAY[]::uuid[])'],
    ['erase records rpc', 'SELECT count(*) FROM public.erase_sync_records(ARRAY[gen_random_uuid()])'],
    ['read plan', 'SELECT count(*) FROM public.subscriptions'],
    ['read wrappers', 'SELECT count(*) FROM public.sync_recovery_wrappers'],
    ['delete wrappers', 'WITH x AS (DELETE FROM public.sync_recovery_wrappers WHERE true RETURNING 1) SELECT count(*) FROM x']
  ];
  i int;
BEGIN
  PERFORM set_config('request.jwt.claims', json_build_object('sub', p_user, 'role', 'authenticated', 'session_id', p_user)::text, true);
  SET LOCAL ROLE authenticated;
  FOR i IN 1 .. array_length(ways, 1) LOOP
    w := ways[i][1];
    -- Each try is undone at once, so the next one starts from the same rows.
    BEGIN
      EXECUTE ways[i][2] INTO n;
      ans := 'rows ' || n;
      RAISE EXCEPTION USING ERRCODE = 'P0004', MESSAGE = 'undo';
    EXCEPTION
      WHEN SQLSTATE 'P0004' THEN NULL;
      WHEN SQLSTATE 'PT423' THEN ans := 'stopped ' || SQLERRM;
      WHEN OTHERS THEN ans := 'error ' || SQLSTATE;
    END;
    INSERT INTO _seen VALUES (p_step, w, ans);
  END LOOP;
  RESET ROLE;
END
$$;
CREATE FUNCTION pg_temp.as_job(p_step text) RETURNS void LANGUAGE plpgsql AS $$
DECLARE
  s text;
BEGIN
  SET LOCAL ROLE service_role;
  FOREACH s IN ARRAY ARRAY['ai', 'external', 'sync'] LOOP
    INSERT INTO _seen VALUES (p_step, 'job ' || s, public.service_open(s)::text);
  END LOOP;
  RESET ROLE;
END
$$;
CREATE FUNCTION pg_temp.expect(p_step text, p_want text[][]) RETURNS void LANGUAGE plpgsql AS $$
DECLARE
  i int;
  got text;
BEGIN
  FOR i IN 1 .. array_length(p_want, 1) LOOP
    SELECT answer INTO got FROM _seen WHERE step = p_step AND way = p_want[i][1];
    IF got IS DISTINCT FROM p_want[i][2] THEN
      RAISE EXCEPTION '%: % answered %, expected %', p_step, p_want[i][1], coalesce(got, '(nothing)'), p_want[i][2];
    END IF;
  END LOOP;
END
$$;

-- 3. Open.
SELECT pg_temp.as_account('open', '22300000-0000-0000-0000-000000000001');
SELECT pg_temp.as_job('open');
SELECT pg_temp.expect('open', ARRAY[
  ['read trackers', 'rows 1'], ['read entries', 'rows 1'], ['add tracker', 'rows 1'],
  ['change tracker', 'rows 1'], ['delete entry', 'rows 1'], ['erase records rpc', 'rows 1'], ['read plan', 'rows 1'],
  ['read wrappers', 'rows 1'], ['delete wrappers', 'rows 0'],
  ['job ai', 'true'], ['job external', 'true'], ['job sync', 'true']]);
\echo 'PASS open: the account reads and writes, the functions are let through'

-- 4. Sync alone.
SELECT count(*) FROM ops_private.service_stop(ARRAY['sync'], 'contract');
SELECT pg_temp.as_account('sync', '22300000-0000-0000-0000-000000000001');
SELECT pg_temp.as_account('sync empty', '22300000-0000-0000-0000-000000000002');
SELECT pg_temp.as_job('sync');
-- A row of the account is never shown, written or removed. A read that meets
-- no row of the account answers "nothing" (the truth, nothing hidden); the
-- policy is only asked for a row it would let through.
SELECT pg_temp.expect('sync', ARRAY[
  ['read trackers', 'stopped service_paused'], ['read entries', 'stopped service_paused'],
  ['add tracker', 'stopped service_paused'], ['change tracker', 'stopped service_paused'],
  ['delete entry', 'stopped service_paused'], ['erase rpc', 'stopped service_paused'],
  ['erase records rpc', 'stopped service_paused'],
  ['read encrypted', 'rows 0'], ['read markers', 'rows 0'], ['read plan', 'rows 1'],
  ['read wrappers', 'stopped service_paused'], ['delete wrappers', 'stopped service_paused'],
  ['job ai', 'true'], ['job external', 'true'], ['job sync', 'false']]);
-- An account with no row of its own: a write is refused; a read or change
-- answers nothing or is refused, as the plan of the database meets rows.
SELECT pg_temp.expect('sync empty', ARRAY[['add tracker', 'stopped service_paused'], ['read plan', 'rows 0']]);
DO $$
DECLARE
  bad text;
BEGIN
  SELECT string_agg(way || ' = ' || answer, '; ') INTO bad FROM _seen
   WHERE step = 'sync empty' AND answer NOT IN ('rows 0', 'stopped service_paused');
  IF bad IS NOT NULL THEN
    RAISE EXCEPTION 'sync stopped, account without rows: %', bad;
  END IF;
END
$$;
DO $$
BEGIN
  IF (SELECT count(*) FROM public.trackers WHERE user_id = '22300000-0000-0000-0000-000000000001') <> 1
     OR (SELECT count(*) FROM public.tracker_entries WHERE user_id = '22300000-0000-0000-0000-000000000001') <> 1 THEN
    RAISE EXCEPTION 'a refused request changed rows';
  END IF;
END
$$;
\echo 'PASS sync alone: every way of an account is 423, nothing written or hidden, the plan stays readable'

-- 5. AI alone, then external alone.
SELECT count(*) FROM ops_private.service_resume(ARRAY['sync']);
SELECT count(*) FROM ops_private.service_stop(ARRAY['ai']);
SELECT pg_temp.as_job('ai');
SELECT pg_temp.as_job('ai');
SELECT pg_temp.as_account('ai', '22300000-0000-0000-0000-000000000001');
SELECT pg_temp.expect('ai', ARRAY[['job ai', 'false'], ['job external', 'true'], ['job sync', 'true'], ['read trackers', 'rows 1']]);
SELECT count(*) FROM ops_private.service_resume(ARRAY['ai']);
SELECT count(*) FROM ops_private.service_stop(ARRAY['external']);
SELECT pg_temp.as_job('external');
SELECT pg_temp.expect('external', ARRAY[['job ai', 'true'], ['job external', 'false']]);
DO $$
BEGIN
  -- Two refused asks of the ai part above, one of the sync part, one external.
  IF (SELECT stopped_requests FROM ops_private.service_stops WHERE scope = 'ai') <> 2
     OR (SELECT stopped_requests FROM ops_private.service_stops WHERE scope = 'external') <> 1
     OR (SELECT last_stopped_request_at FROM ops_private.service_stops WHERE scope = 'ai') IS NULL THEN
    RAISE EXCEPTION 'refused requests not counted: %',
      (SELECT string_agg(scope || '=' || stopped_requests, ' ') FROM ops_private.service_stops);
  END IF;
END
$$;
\echo 'PASS each alone: a stopped part answers false and is counted, the others stay open'

-- 6. What cannot be read is stopped.
SELECT count(*) FROM ops_private.service_resume();
DELETE FROM ops_private.service_stops WHERE scope IN ('ai', 'sync');
SELECT pg_temp.as_job('missing');
SELECT pg_temp.as_account('missing', '22300000-0000-0000-0000-000000000001');
SELECT pg_temp.expect('missing', ARRAY[
  ['job ai', 'false'], ['job sync', 'false'], ['job external', 'true'],
  ['read trackers', 'stopped service_paused'], ['read plan', 'rows 1']]);
DO $$
BEGIN
  SET LOCAL ROLE service_role;
  IF public.service_open('everything') OR public.service_open(NULL) THEN
    RAISE EXCEPTION 'an unknown part was let through';
  END IF;
  RESET ROLE;
END
$$;
\echo 'PASS fail safe: a missing row or an unknown part is stopped'

-- 7. Resume, and the log.
INSERT INTO ops_private.service_stops (scope) VALUES ('ai'), ('sync');
SELECT count(*) FROM ops_private.service_stop(p_note => 'all');
SELECT pg_temp.as_job('all');
SELECT pg_temp.expect('all', ARRAY[['job ai', 'false'], ['job external', 'false'], ['job sync', 'false']]);
SELECT count(*) FROM ops_private.service_resume();
SELECT pg_temp.as_job('back');
SELECT pg_temp.as_account('back', '22300000-0000-0000-0000-000000000001');
SELECT pg_temp.expect('back', ARRAY[['job ai', 'true'], ['job external', 'true'], ['job sync', 'true'], ['read trackers', 'rows 1']]);
DO $$
BEGIN
  IF (SELECT count(*) FROM ops_private.service_stop_log) <> 14
     OR (SELECT count(*) FROM ops_private.service_stop_log WHERE by_role IS NULL) > 0 THEN
    RAISE EXCEPTION 'log: % lines', (SELECT count(*) FROM ops_private.service_stop_log);
  END IF;
  BEGIN
    PERFORM ops_private.service_stop(ARRAY['ai', 'everything']);
    RAISE EXCEPTION 'unknown part accepted';
  EXCEPTION WHEN SQLSTATE '22023' THEN NULL;
  END;
END
$$;
\echo 'PASS resume: all open again, each turn logged, an unknown part is refused'

ROLLBACK;
