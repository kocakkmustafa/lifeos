-- LIFE-186 PR-B: contract for the sync recovery registry
-- (20261203100000_sync_recovery_registry.sql).
-- Synthetic LOCAL disposable replay only. Never production. The whole file runs
-- in one transaction that ends in ROLLBACK, so it leaves nothing behind.
--
-- What is measured, and why each part exists:
--   CATALOG  - RLS on; exact per-role TABLE and COLUMN privileges (a table-only ACL
--              check misses column grants); no TRUNCATE/REFERENCES/TRIGGER for the
--              client roles; the three functions are SECURITY INVOKER with a pinned
--              search_path; purge is service-role only.
--   WRAPPERS - owner CRUD limits, immutability (no UPDATE), uniqueness, format
--              checks, the 8-row cap, cross-user invisibility and forged-owner insert.
--   SESSIONS - the pairing state machine in the database: server-decided lifetime,
--              approve once, consume once (payload erased), no approval of an
--              expired session, a different approving device, the live-session cap,
--              no client DELETE, cross-user denial.
--   BACKEND  - service role purge works, only deletes old rows, and cannot read the
--              sealed payload or touch the wrapper table.
-- Every negative assertion goes through _sr_probe.denied(), which checks the
-- EXACT SQLSTATE: a different error (for instance a missing grant where a policy
-- denial was meant) fails the file instead of passing as "denied".
\set ON_ERROR_STOP on
BEGIN;

CREATE SCHEMA _sr_probe;
GRANT USAGE ON SCHEMA _sr_probe TO anon, authenticated, service_role;
CREATE FUNCTION _sr_probe.denied(p_sql text, p_state text) RETURNS void
LANGUAGE plpgsql AS $f$
BEGIN
  BEGIN
    EXECUTE p_sql;
  EXCEPTION WHEN OTHERS THEN
    IF SQLSTATE = p_state THEN RETURN; END IF;
    RAISE EXCEPTION 'expected SQLSTATE % but got % (%): %', p_state, SQLSTATE, SQLERRM, p_sql;
  END;
  RAISE EXCEPTION 'statement unexpectedly succeeded: %', p_sql;
END
$f$;
GRANT EXECUTE ON FUNCTION _sr_probe.denied(text, text) TO anon, authenticated, service_role;

-- ---------------------------------------------------------------- CATALOG
DO $catalog$
DECLARE
  t text; r text; p text; c record; expected boolean;
  w_ins text[] := ARRAY['user_id','generation','key_version','wrapper_version','locator_b64','wrapper_b64'];
  s_ins text[] := ARRAY['user_id','requester_device_id','requester_public_key_b64','requester_key_digest_b64'];
  s_upd text[] := ARRAY['approver_device_id','approver_public_key_b64','approved_wrapper_b64','consumed_at'];
  s_svc_sel text[] := ARRAY['id','expires_at'];
BEGIN
  FOREACH t IN ARRAY ARRAY['sync_recovery_wrappers','sync_pairing_sessions'] LOOP
    IF NOT (SELECT relrowsecurity FROM pg_class WHERE oid = ('public.'||t)::regclass) THEN
      RAISE EXCEPTION 'RLS missing on %', t;
    END IF;
    -- Table-level privileges (column grants do not count here).
    FOREACH r IN ARRAY ARRAY['anon','authenticated','service_role'] LOOP
      FOREACH p IN ARRAY ARRAY['SELECT','INSERT','UPDATE','DELETE','TRUNCATE','REFERENCES','TRIGGER'] LOOP
        expected := (r = 'authenticated' AND p = 'SELECT')
          OR (r = 'authenticated' AND t = 'sync_recovery_wrappers' AND p = 'DELETE')
          OR (r = 'service_role' AND t = 'sync_pairing_sessions' AND p = 'DELETE');
        IF has_table_privilege(r, 'public.'||t, p) IS DISTINCT FROM expected THEN
          RAISE EXCEPTION 'unexpected table privilege %.% % (expected %)', r, t, p, expected;
        END IF;
      END LOOP;
    END LOOP;
    -- Column-level privileges: the real surface (INSERT/UPDATE are column grants).
    FOR c IN SELECT attname FROM pg_attribute
      WHERE attrelid = ('public.'||t)::regclass AND attnum > 0 AND NOT attisdropped LOOP
      FOREACH r IN ARRAY ARRAY['anon','authenticated','service_role'] LOOP
        FOREACH p IN ARRAY ARRAY['SELECT','INSERT','UPDATE'] LOOP
          expected := CASE
            WHEN r = 'authenticated' AND p = 'SELECT' THEN true
            WHEN r = 'authenticated' AND p = 'INSERT' AND t = 'sync_recovery_wrappers' THEN c.attname = ANY(w_ins)
            WHEN r = 'authenticated' AND p = 'INSERT' AND t = 'sync_pairing_sessions' THEN c.attname = ANY(s_ins)
            WHEN r = 'authenticated' AND p = 'UPDATE' AND t = 'sync_pairing_sessions' THEN c.attname = ANY(s_upd)
            WHEN r = 'service_role' AND p = 'SELECT' AND t = 'sync_pairing_sessions' THEN c.attname = ANY(s_svc_sel)
            ELSE false END;
          IF has_column_privilege(r, 'public.'||t, c.attname, p) IS DISTINCT FROM expected THEN
            RAISE EXCEPTION 'unexpected column privilege %.%.% % (expected %)', r, t, c.attname, p, expected;
          END IF;
        END LOOP;
      END LOOP;
    END LOOP;
  END LOOP;

  -- Functions: invoker, pinned search_path; purge is backend-only.
  IF (SELECT count(*) FROM pg_proc WHERE pronamespace = 'public'::regnamespace
        AND proname IN ('sync_recovery_wrappers_guard','sync_pairing_sessions_guard','purge_sync_pairing_sessions')) <> 3 THEN
    RAISE EXCEPTION 'expected exactly 3 sync recovery functions';
  END IF;
  IF EXISTS (SELECT 1 FROM pg_proc WHERE pronamespace = 'public'::regnamespace
        AND proname IN ('sync_recovery_wrappers_guard','sync_pairing_sessions_guard','purge_sync_pairing_sessions')
        AND (prosecdef OR NOT EXISTS (SELECT 1 FROM unnest(COALESCE(proconfig, ARRAY[]::text[])) cfg
                                       WHERE cfg LIKE 'search\_path=%' ESCAPE '\'))) THEN
    RAISE EXCEPTION 'sync recovery function is SECURITY DEFINER or has no pinned search_path';
  END IF;
  IF has_function_privilege('anon', 'public.purge_sync_pairing_sessions(interval)', 'EXECUTE')
     OR has_function_privilege('authenticated', 'public.purge_sync_pairing_sessions(interval)', 'EXECUTE')
     OR NOT has_function_privilege('service_role', 'public.purge_sync_pairing_sessions(interval)', 'EXECUTE') THEN
    RAISE EXCEPTION 'purge_sync_pairing_sessions EXECUTE boundary is wrong';
  END IF;
END
$catalog$;
\echo 'PASS CATALOG: RLS, exact table+column privileges, invoker functions, purge service-only'

-- --------------------------------------------------------------- FIXTURES
INSERT INTO auth.users(id) VALUES
  ('92100000-0000-0000-0000-000000000001'),
  ('92100000-0000-0000-0000-000000000002');
-- Already-expired session of user A, and one expired 10 days ago (purge target).
INSERT INTO public.sync_pairing_sessions
  (id, user_id, requester_device_id, requester_public_key_b64, requester_key_digest_b64, created_at, expires_at)
VALUES
  ('92100000-0000-0000-0000-0000000000e1', '92100000-0000-0000-0000-000000000001', 'dev-expired',
   repeat('A', 43), repeat('B', 22), now() - interval '20 minutes', now() - interval '10 minutes'),
  ('92100000-0000-0000-0000-0000000000e2', '92100000-0000-0000-0000-000000000001', 'dev-old',
   repeat('A', 43), repeat('B', 22), now() - interval '10 days 10 minutes', now() - interval '10 days');

-- ------------------------------------------------------ WRAPPERS as user A
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims',
  '{"sub":"92100000-0000-0000-0000-000000000001","role":"authenticated"}', true);
DO $wrappers_a$
DECLARE n integer; g integer;
BEGIN
  INSERT INTO public.sync_recovery_wrappers(user_id, generation, key_version, wrapper_version, locator_b64, wrapper_b64)
    VALUES (auth.uid(), 1, 1, 1, repeat('L', 22), 'd3JhcHBlZA==');
  SELECT count(*) INTO n FROM public.sync_recovery_wrappers WHERE user_id = auth.uid();
  IF n <> 1 THEN RAISE EXCEPTION 'owner wrapper SELECT positive failed: %', n; END IF;

  -- uniqueness: generation and locator (23505)
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64)
    VALUES (%L,1,1,1,%L,'x')$q$, auth.uid(), repeat('M', 22)), '23505');
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64)
    VALUES (%L,2,1,1,%L,'x')$q$, auth.uid(), repeat('L', 22)), '23505');
  -- format checks (23514): locator too short / bad chars, generation 0, payload charset
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64)
    VALUES (%L,2,1,1,'short','x')$q$, auth.uid()), '23514');
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64)
    VALUES (%L,2,1,1,%L,'x')$q$, auth.uid(), repeat('!', 22)), '23514');
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64)
    VALUES (%L,0,1,1,%L,'x')$q$, auth.uid(), repeat('N', 22)), '23514');
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64)
    VALUES (%L,2,1,1,%L,'not base64 !')$q$, auth.uid(), repeat('P', 22)), '23514');
  -- the client cannot choose created_at or id (column grants): 42501
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,created_at)
    VALUES (%L,2,1,1,%L,'x',now() - interval '1 year')$q$, auth.uid(), repeat('Q', 22)), '42501');
  -- immutable: no UPDATE privilege at all (42501), even on a harmless column
  PERFORM _sr_probe.denied($q$UPDATE public.sync_recovery_wrappers SET wrapper_b64 = 'x'$q$, '42501');

  -- cap: 8 rows per account; the 9th is refused with 54000
  FOR g IN 2..8 LOOP
    INSERT INTO public.sync_recovery_wrappers(user_id, generation, key_version, wrapper_version, locator_b64, wrapper_b64)
      VALUES (auth.uid(), g, 1, 1, repeat(chr(64 + g), 22), 'eA==');
  END LOOP;
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64)
    VALUES (%L,9,1,1,%L,'x')$q$, auth.uid(), repeat('Z', 22)), '54000');

  -- owner delete works (positive control for the negative DELETE checks below)
  DELETE FROM public.sync_recovery_wrappers WHERE generation = 8;
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 1 THEN RAISE EXCEPTION 'owner wrapper DELETE failed: %', n; END IF;
END
$wrappers_a$;
RESET ROLE;
\echo 'PASS WRAPPERS (owner): uniqueness, format checks, immutability, cap, delete'

-- ------------------------------------------------------ WRAPPERS as user B
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims',
  '{"sub":"92100000-0000-0000-0000-000000000002","role":"authenticated"}', true);
DO $wrappers_b$
DECLARE n integer;
BEGIN
  SELECT count(*) INTO n FROM public.sync_recovery_wrappers;
  IF n <> 0 THEN RAISE EXCEPTION 'cross-user wrapper SELECT leaked % row(s)', n; END IF;
  -- Unqualified DELETE references no column, so only the DELETE policy can stop it.
  DELETE FROM public.sync_recovery_wrappers;
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 0 THEN RAISE EXCEPTION 'cross-user wrapper DELETE removed % row(s)', n; END IF;
  -- forged owner: WITH CHECK refuses (42501)
  PERFORM _sr_probe.denied($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64)
    VALUES ('92100000-0000-0000-0000-000000000001',20,1,1,'RRRRRRRRRRRRRRRRRRRRRR','x')$q$, '42501');
END
$wrappers_b$;
RESET ROLE;
SET LOCAL ROLE anon;
SELECT set_config('request.jwt.claims', '{}', true);
SELECT _sr_probe.denied('SELECT 1 FROM public.sync_recovery_wrappers', '42501');
SELECT _sr_probe.denied('SELECT 1 FROM public.sync_pairing_sessions', '42501');
RESET ROLE;
\echo 'PASS WRAPPERS (other user, anon): invisibility, blind DELETE, forged owner, anon denied'

-- ------------------------------------------------------ SESSIONS as user A
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims',
  '{"sub":"92100000-0000-0000-0000-000000000001","role":"authenticated"}', true);
DO $sessions_a$
DECLARE
  sid uuid; n integer; s record; i integer;
  pk text := repeat('C', 43);
BEGIN
  INSERT INTO public.sync_pairing_sessions(user_id, requester_device_id, requester_public_key_b64, requester_key_digest_b64)
    VALUES (auth.uid(), 'dev-new', repeat('A', 43), repeat('B', 22))
    RETURNING id INTO sid;
  SELECT * INTO s FROM public.sync_pairing_sessions WHERE id = sid;
  IF s.expires_at - s.created_at <> interval '10 minutes' THEN
    RAISE EXCEPTION 'lifetime is not the server default: %', s.expires_at - s.created_at;
  END IF;
  IF s.approved_at IS NOT NULL OR s.consumed_at IS NOT NULL OR s.approved_wrapper_b64 IS NOT NULL THEN
    RAISE EXCEPTION 'a new session must start unapproved and unconsumed';
  END IF;

  -- The client cannot pick the lifetime or pre-fill approval data (column grants, 42501).
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_pairing_sessions(user_id,requester_device_id,requester_public_key_b64,requester_key_digest_b64,expires_at)
    VALUES (%L,'dev-x',%L,%L,now() + interval '1 day')$q$, auth.uid(), repeat('A', 43), repeat('B', 22)), '42501');
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_pairing_sessions(user_id,requester_device_id,requester_public_key_b64,requester_key_digest_b64,approver_device_id)
    VALUES (%L,'dev-x',%L,%L,'dev-y')$q$, auth.uid(), repeat('A', 43), repeat('B', 22)), '42501');
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET expires_at = now() + interval '1 day' WHERE id = %L$q$, sid), '42501');
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET approved_at = now() WHERE id = %L$q$, sid), '42501');
  -- no client DELETE at all
  PERFORM _sr_probe.denied('DELETE FROM public.sync_pairing_sessions', '42501');

  -- State machine. Consume before approval: refused (55000).
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET consumed_at = now() WHERE id = %L$q$, sid), '55000');
  -- Approver must be a different device (23514).
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET approver_device_id='dev-new', approver_public_key_b64=%L, approved_wrapper_b64='c2VhbGVk' WHERE id = %L$q$, pk, sid), '23514');
  -- Valid approval: ROW_COUNT 1, approved_at stamped by the server.
  UPDATE public.sync_pairing_sessions
     SET approver_device_id = 'dev-old', approver_public_key_b64 = pk, approved_wrapper_b64 = 'c2VhbGVk'
   WHERE id = sid;
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 1 THEN RAISE EXCEPTION 'approval failed: %', n; END IF;
  SELECT * INTO s FROM public.sync_pairing_sessions WHERE id = sid;
  IF s.approved_at IS NULL OR s.consumed_at IS NOT NULL OR s.approved_wrapper_b64 IS DISTINCT FROM 'c2VhbGVk' THEN
    RAISE EXCEPTION 'approved state is wrong';
  END IF;
  -- Approve again / change the sealed payload / tamper while consuming: 55000.
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET approver_device_id='dev-evil', approver_public_key_b64=%L, approved_wrapper_b64='ZXZpbA==' WHERE id = %L$q$, pk, sid), '55000');
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET consumed_at = now(), approved_wrapper_b64 = 'b3RoZXI=' WHERE id = %L$q$, sid), '55000');
  -- Consume: server stamps consumed_at and ERASES the sealed payload.
  UPDATE public.sync_pairing_sessions SET consumed_at = now() WHERE id = sid;
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 1 THEN RAISE EXCEPTION 'consume failed: %', n; END IF;
  SELECT * INTO s FROM public.sync_pairing_sessions WHERE id = sid;
  IF s.consumed_at IS NULL OR s.approved_wrapper_b64 IS NOT NULL OR s.approved_at IS NULL THEN
    RAISE EXCEPTION 'consumed state is wrong (payload must be erased)';
  END IF;
  -- Single use: a second consume and a late approval are refused (55000).
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET consumed_at = now() WHERE id = %L$q$, sid), '55000');
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET approver_device_id='dev-old', approver_public_key_b64=%L, approved_wrapper_b64='c2VhbGVk' WHERE id = %L$q$, pk, sid), '55000');

  -- Expired session cannot be approved (55000).
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET approver_device_id='dev-old', approver_public_key_b64=%L, approved_wrapper_b64='c2VhbGVk' WHERE id = '92100000-0000-0000-0000-0000000000e1'$q$, pk), '55000');

  -- Live-session cap: the consumed and expired rows do not count; 5 live ones do.
  FOR i IN 1..5 LOOP
    INSERT INTO public.sync_pairing_sessions(user_id, requester_device_id, requester_public_key_b64, requester_key_digest_b64)
      VALUES (auth.uid(), 'dev-live-' || i, repeat('A', 43), repeat('B', 22));
  END LOOP;
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_pairing_sessions(user_id,requester_device_id,requester_public_key_b64,requester_key_digest_b64)
    VALUES (%L,'dev-live-6',%L,%L)$q$, auth.uid(), repeat('A', 43), repeat('B', 22)), '54000');
END
$sessions_a$;
RESET ROLE;
\echo 'PASS SESSIONS (owner): server lifetime, approve once, consume once + payload erased, expiry, cap, no client DELETE'

-- ------------------------------------------------------ SESSIONS as user B
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims',
  '{"sub":"92100000-0000-0000-0000-000000000002","role":"authenticated"}', true);
DO $sessions_b$
DECLARE n integer;
BEGIN
  SELECT count(*) INTO n FROM public.sync_pairing_sessions;
  IF n <> 0 THEN RAISE EXCEPTION 'cross-user session SELECT leaked % row(s)', n; END IF;
  -- B tries to approve one of A's LIVE sessions: the policy hides the row, 0 rows change.
  UPDATE public.sync_pairing_sessions
     SET approver_device_id = 'dev-b', approver_public_key_b64 = repeat('C', 43), approved_wrapper_b64 = 'ZXZpbA=='
   WHERE requester_device_id = 'dev-live-1';
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 0 THEN RAISE EXCEPTION 'cross-user session approval changed % row(s)', n; END IF;
  PERFORM _sr_probe.denied($q$INSERT INTO public.sync_pairing_sessions(user_id,requester_device_id,requester_public_key_b64,requester_key_digest_b64)
    VALUES ('92100000-0000-0000-0000-000000000001','dev-forged',repeat('A',43),repeat('B',22))$q$, '42501');
END
$sessions_b$;
RESET ROLE;
\echo 'PASS SESSIONS (other user): invisibility, no cross-user approval, forged owner'

-- ------------------------------------------------------------ BACKEND
SET LOCAL ROLE service_role;
SELECT set_config('request.jwt.claims', '{"role":"service_role"}', true);
DO $backend$
DECLARE n bigint;
BEGIN
  -- Only the 10-day-old row goes; the recently expired and live rows stay.
  SELECT public.purge_sync_pairing_sessions() INTO n;
  IF n <> 1 THEN RAISE EXCEPTION 'purge removed % row(s), expected exactly 1', n; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.sync_pairing_sessions WHERE id = '92100000-0000-0000-0000-0000000000e1') THEN
    RAISE EXCEPTION 'purge removed a row inside the keep window';
  END IF;
  PERFORM _sr_probe.denied($q$SELECT public.purge_sync_pairing_sessions(interval '5 minutes')$q$, '22023');
  -- Backend has no read of the sealed payload and no access to the wrapper table.
  PERFORM _sr_probe.denied('SELECT approved_wrapper_b64 FROM public.sync_pairing_sessions', '42501');
  PERFORM _sr_probe.denied('SELECT 1 FROM public.sync_recovery_wrappers', '42501');
  PERFORM _sr_probe.denied('DELETE FROM public.sync_recovery_wrappers', '42501');
END
$backend$;
RESET ROLE;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims',
  '{"sub":"92100000-0000-0000-0000-000000000001","role":"authenticated"}', true);
SELECT _sr_probe.denied('SELECT public.purge_sync_pairing_sessions()', '42501');
RESET ROLE;
\echo 'PASS BACKEND: purge deletes only old rows, no payload read, clients cannot purge'

-- ---------------------------------------------------- ACCOUNT DELETION
-- Both tables cascade from auth.users, so delete-account needs no extra step.
DO $cascade$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public.sync_recovery_wrappers WHERE user_id = '92100000-0000-0000-0000-000000000001')
     OR NOT EXISTS (SELECT 1 FROM public.sync_pairing_sessions WHERE user_id = '92100000-0000-0000-0000-000000000001') THEN
    RAISE EXCEPTION 'cascade fixture missing (positive control failed)';
  END IF;
  DELETE FROM auth.users WHERE id = '92100000-0000-0000-0000-000000000001';
  IF EXISTS (SELECT 1 FROM public.sync_recovery_wrappers WHERE user_id = '92100000-0000-0000-0000-000000000001')
     OR EXISTS (SELECT 1 FROM public.sync_pairing_sessions WHERE user_id = '92100000-0000-0000-0000-000000000001') THEN
    RAISE EXCEPTION 'account deletion left sync recovery rows behind';
  END IF;
END
$cascade$;
\echo 'PASS CASCADE: account deletion removes wrappers and sessions'
ROLLBACK;
