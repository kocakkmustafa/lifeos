-- LIFE-186 PR-B: contract for the sync recovery registry
-- (20261203100000_sync_recovery_registry.sql), plus the LIFE-213 blocks that
-- share its fixtures: D1 rotation columns (20261216500000) and D2 guard order
-- (20261216600000). The D3 proof branch (20261216900000) has its own file,
-- sync_recovery_proof_contract.sql; here a proof-bearing probe carries the
-- right proof wherever it is meant to reach a later rule. The D4 step-up rule
-- (20261217000000) is measured in sync_recovery_step_up_contract.sql; here the
-- wrapper blocks run as a user who signed in 5 minutes ago.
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
--   ROTATION - (LIFE-213 D1) verifier format, no UPDATE, the proof is never stored;
--              (D2) the guard order: proof cleared first, verifier required,
--              sequence before the cap, cap last, multi-row INSERT.
--   SESSIONS - the pairing state machine in the database (version 2 since L2-124,
--              20261224100000: commitment, answer, reveal that fits the commitment,
--              approve, consume; version 1 refused): server-decided lifetime,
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
-- LIFE-213 D4: an insert without a proof needs a recent real sign-in (JWT amr,
-- at most 600 s old). The wrapper blocks below measure the older rules, so they
-- run with the claims of a user who signed in with a password 5 minutes ago.
-- The step-up rule itself is measured in sync_recovery_step_up_contract.sql.
CREATE FUNCTION _sr_probe.signed_in(p_sub uuid) RETURNS text LANGUAGE sql STABLE AS $f$
  SELECT jsonb_build_object('sub', p_sub, 'role', 'authenticated', 'session_id', p_sub,
    'amr', jsonb_build_array(jsonb_build_object('method', 'password',
      'timestamp', floor(extract(epoch FROM now()))::bigint - 300)))::text
$f$;
GRANT EXECUTE ON FUNCTION _sr_probe.signed_in(uuid) TO authenticated;
-- L2-124: the commitment of pairing version 2 and the digest of a key, as the
-- phones compute them (lib/core/sync/sync_pairing.dart).
CREATE FUNCTION _sr_probe.commit(p_user uuid, p_key text) RETURNS text LANGUAGE sql IMMUTABLE AS $f$
  SELECT rtrim(translate(encode(sha256(convert_to('lifeos.pairing.commit.v2', 'UTF8') || '\x00'::bytea
    || convert_to(p_user::text, 'UTF8') || '\x00'::bytea || convert_to(p_key, 'UTF8')), 'base64'), '+/', '-_'), '=')
$f$;
CREATE FUNCTION _sr_probe.digest(p_key text) RETURNS text LANGUAGE sql IMMUTABLE AS $f$
  SELECT rtrim(translate(encode(sha256(decode(rpad(translate(p_key, '-_', '+/'), 44, '='), 'base64')), 'base64'), '+/', '-_'), '=')
$f$;
GRANT EXECUTE ON FUNCTION _sr_probe.commit(uuid, text), _sr_probe.digest(text) TO authenticated;

-- ---------------------------------------------------------------- CATALOG
DO $catalog$
DECLARE
  t text; r text; p text; c record; expected boolean;
  -- LIFE-213 D1 (20261216500000): rotation_verifier_b64 and rotation_proof_b64
  -- are insert-only for the owner (the proof is a write path; it is never stored).
  w_ins text[] := ARRAY['user_id','generation','key_version','wrapper_version','locator_b64','wrapper_b64',
                        'rotation_verifier_b64','rotation_proof_b64'];
  s_ins text[] := ARRAY['user_id','requester_device_id','requester_commitment_b64'];
  s_upd text[] := ARRAY['approver_device_id','approver_public_key_b64','approved_wrapper_b64','consumed_at',
                        'requester_public_key_b64','requester_key_digest_b64'];
  s_svc_sel text[] := ARRAY['id','expires_at','approved_at','consumed_at'];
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

  -- LIFE-213 D1: both rotation columns exist, are nullable and have NO default
  -- (existing rows stay as they are: no backfill, no value invented for them).
  FOREACH p IN ARRAY ARRAY['rotation_verifier_b64','rotation_proof_b64'] LOOP
    IF NOT EXISTS (SELECT 1 FROM pg_attribute
                    WHERE attrelid = 'public.sync_recovery_wrappers'::regclass
                      AND attname = p AND NOT attisdropped
                      AND atttypid = 'text'::regtype AND NOT attnotnull AND NOT atthasdef) THEN
      RAISE EXCEPTION 'sync_recovery_wrappers.% missing, not text, NOT NULL or has a default', p;
    END IF;
  END LOOP;
  -- The two rotation CHECKs exist under their names with their rules (#642
  -- review P3-2): renaming or loosening one fails here.
  IF (SELECT pg_get_constraintdef(oid) FROM pg_constraint
       WHERE conrelid = 'public.sync_recovery_wrappers'::regclass AND contype = 'c'
         AND conname = 'sync_recovery_wrappers_rotation_proof_never_stored')
     IS DISTINCT FROM 'CHECK ((rotation_proof_b64 IS NULL))' THEN
    RAISE EXCEPTION 'proof CHECK sync_recovery_wrappers_rotation_proof_never_stored missing or changed';
  END IF;
  IF COALESCE((SELECT position($re$'^[A-Za-z0-9_-]{43}$'$re$ IN pg_get_constraintdef(oid)) FROM pg_constraint
       WHERE conrelid = 'public.sync_recovery_wrappers'::regclass AND contype = 'c'
         AND conname = 'sync_recovery_wrappers_rotation_verifier_format'), 0) = 0 THEN
    RAISE EXCEPTION 'verifier CHECK sync_recovery_wrappers_rotation_verifier_format missing or changed';
  END IF;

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
  -- Trigger functions are never callable by any API role.
  FOREACH r IN ARRAY ARRAY['anon','authenticated','service_role'] LOOP
    IF has_function_privilege(r, 'public.sync_recovery_wrappers_guard()', 'EXECUTE')
       OR has_function_privilege(r, 'public.sync_pairing_sessions_guard()', 'EXECUTE') THEN
      RAISE EXCEPTION 'trigger function EXECUTE leaked to %', r;
    END IF;
  END LOOP;
END
$catalog$;
\echo 'PASS CATALOG: RLS, exact table+column privileges, invoker functions, purge service-only, trigger functions closed'

-- --------------------------------------------------------------- FIXTURES
INSERT INTO auth.users(id) VALUES
  ('92100000-0000-0000-0000-000000000001'),
  ('92100000-0000-0000-0000-000000000002');
INSERT INTO auth.sessions (id, user_id) SELECT u.id, u.id FROM auth.users u ON CONFLICT (id) DO NOTHING;
-- Already-expired session of user A, and one expired 10 days ago (purge target).
INSERT INTO public.sync_pairing_sessions
  (id, user_id, requester_device_id, requester_commitment_b64, created_at, expires_at)
VALUES
  ('92100000-0000-0000-0000-0000000000e1', '92100000-0000-0000-0000-000000000001', 'dev-expired',
   repeat('K', 43), now() - interval '20 minutes', now() - interval '10 minutes'),
  ('92100000-0000-0000-0000-0000000000e2', '92100000-0000-0000-0000-000000000001', 'dev-old',
   repeat('K', 43), now() - interval '10 days 10 minutes', now() - interval '10 days');

-- An approved, never consumed session whose time ran out: the sealed payload is
-- still stored. The guard trigger (correctly) refuses to create such a row, so the
-- fixture is written with triggers bypassed (superuser, rolled back at the end).
SET LOCAL session_replication_role = replica;
INSERT INTO public.sync_pairing_sessions
  (id, user_id, requester_device_id, requester_commitment_b64, requester_public_key_b64, requester_key_digest_b64,
   created_at, expires_at, approver_device_id, approver_public_key_b64, answered_at, approved_wrapper_b64, approved_at)
VALUES
  ('92100000-0000-0000-0000-0000000000e3', '92100000-0000-0000-0000-000000000001', 'dev-unclaimed',
   repeat('K', 43), repeat('A', 43), repeat('B', 22), now() - interval '30 minutes', now() - interval '20 minutes',
   'dev-old', repeat('C', 43), now() - interval '27 minutes', 'c2VhbGVk', now() - interval '25 minutes');
-- L2-124: a request of version 1, written before version 2 existed. It ended
-- (so that it does not count against the live cap below); the version is
-- refused before the end is looked at.
INSERT INTO public.sync_pairing_sessions
  (id, user_id, pairing_version, requester_device_id, requester_public_key_b64, requester_key_digest_b64,
   created_at, expires_at)
VALUES
  ('92100000-0000-0000-0000-0000000000f1', '92100000-0000-0000-0000-000000000001', 1, 'dev-v1',
   repeat('A', 43), repeat('B', 22), now() - interval '12 minutes', now() - interval '2 minutes');
SET LOCAL session_replication_role = origin;

-- ------------------------------------------------------ WRAPPERS as user A
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims',
  _sr_probe.signed_in('92100000-0000-0000-0000-000000000001'), true);
DO $wrappers_a$
DECLARE n integer; g integer;
BEGIN
  -- LIFE-213 D2: every insert carries a rotation verifier (the guard refuses a
  -- row without one, 22023), so each probe below names one and still reaches the
  -- rule it measures.
  INSERT INTO public.sync_recovery_wrappers(user_id, generation, key_version, wrapper_version, locator_b64, wrapper_b64, rotation_verifier_b64)
    VALUES (auth.uid(), 1, 1, 1, repeat('L', 22), 'd3JhcHBlZA==', repeat('v', 43));
  SELECT count(*) INTO n FROM public.sync_recovery_wrappers WHERE user_id = auth.uid();
  IF n <> 1 THEN RAISE EXCEPTION 'owner wrapper SELECT positive failed: %', n; END IF;

  -- repeated generation (55000, the sequence guard fires before the unique
  -- constraint, which stays as a second layer) and repeated locator (23505)
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64)
    VALUES (%L,1,1,1,%L,'x',repeat('v',43))$q$, auth.uid(), repeat('M', 22)), '55000');  -- repeated generation: not "exactly the next one"
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64)
    VALUES (%L,2,1,1,%L,'x',repeat('v',43))$q$, auth.uid(), repeat('L', 22)), '23505');
  -- format checks (23514): locator too short / bad chars, payload charset;
  -- generation 0 is refused by the sequence guard first (55000), the CHECK >= 1 is
  -- only a second layer and is never reached through the trigger
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64)
    VALUES (%L,2,1,1,'short','x',repeat('v',43))$q$, auth.uid()), '23514');
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64)
    VALUES (%L,2,1,1,%L,'x',repeat('v',43))$q$, auth.uid(), repeat('!', 22)), '23514');
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64)
    VALUES (%L,0,1,1,%L,'x',repeat('v',43))$q$, auth.uid(), repeat('N', 22)), '55000');  -- below the next generation: the guard decides
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64)
    VALUES (%L,2,1,1,%L,'not base64 !',repeat('v',43))$q$, auth.uid(), repeat('P', 22)), '23514');
  -- the client cannot choose created_at or id (column grants): 42501
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64,created_at)
    VALUES (%L,2,1,1,%L,'x',repeat('v',43),now() - interval '1 year')$q$, auth.uid(), repeat('Q', 22)), '42501');
  -- immutable: no UPDATE privilege at all (42501), even on a harmless column
  PERFORM _sr_probe.denied($q$UPDATE public.sync_recovery_wrappers SET wrapper_b64 = 'x'$q$, '42501');

  -- cap: 8 rows per account; the 9th is refused with 54000
  FOR g IN 2..8 LOOP
    INSERT INTO public.sync_recovery_wrappers(user_id, generation, key_version, wrapper_version, locator_b64, wrapper_b64, rotation_verifier_b64)
      VALUES (auth.uid(), g, 1, 1, repeat(chr(64 + g), 22), 'eA==', repeat('v', 43));
  END LOOP;
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64)
    VALUES (%L,9,1,1,%L,'x',repeat('v',43))$q$, auth.uid(), repeat('Z', 22)), '54000');

  -- Strictly sequential generations: no jump to a huge number, no gap, no retired
  -- number coming back (all 55000). Probed with room under the cap of 8 further down.
END
$wrappers_a$;
RESET ROLE;
\echo 'PASS WRAPPERS (owner): uniqueness, format checks, immutability, cap'

-- Age generations 1..7 by 8 days (generation 8 stays fresh). The wrapper table is
-- immutable for every role with triggers on, so the fixture bypasses them
-- (superuser; rolled back at the end).
SET LOCAL session_replication_role = replica;
UPDATE public.sync_recovery_wrappers
   SET created_at = now() - interval '8 days'
 WHERE user_id = '92100000-0000-0000-0000-000000000001' AND generation <= 7;
SET LOCAL session_replication_role = origin;

-- ------------------------------------------------------ WRAPPERS as user B
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims',
  _sr_probe.signed_in('92100000-0000-0000-0000-000000000002'), true);
DO $wrappers_b$
DECLARE n integer;
BEGIN
  SELECT count(*) INTO n FROM public.sync_recovery_wrappers;
  IF n <> 0 THEN RAISE EXCEPTION 'cross-user wrapper SELECT leaked % row(s)', n; END IF;
  -- Unqualified DELETE references no column, so only the DELETE policy can stop it.
  -- User A holds six aged, superseded wrappers (1..6) that A itself could delete,
  -- so a loosened policy would remove them here (a vacuous 0 is not possible).
  DELETE FROM public.sync_recovery_wrappers;
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 0 THEN RAISE EXCEPTION 'cross-user wrapper DELETE removed % row(s)', n; END IF;
  -- B has no wrappers: the first generation must be exactly 1 (the CHECK >= 1 is a
  -- second layer behind the guard), and a first insert of 2 is refused too.
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64)
    VALUES (%L,0,1,1,%L,'x',repeat('v',43))$q$, auth.uid(), repeat('N', 22)), '55000');
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64)
    VALUES (%L,2,1,1,%L,'x',repeat('v',43))$q$, auth.uid(), repeat('N', 22)), '55000');
  -- forged owner: WITH CHECK refuses (42501)
  PERFORM _sr_probe.denied($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64)
    VALUES ('92100000-0000-0000-0000-000000000001',1,1,1,'RRRRRRRRRRRRRRRRRRRRRR','x',repeat('v',43))$q$, '42501');  -- generation 1: the guard (running as B, under RLS) sees no rows of A, so only WITH CHECK can refuse
END
$wrappers_b$;
RESET ROLE;

-- ------------------------------------------------ WRAPPERS as user A (delete)
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims',
  _sr_probe.signed_in('92100000-0000-0000-0000-000000000001'), true);
DO $wrappers_a2$
DECLARE n integer; g integer;
BEGIN
  -- The newest generation is never deletable; generation 7 has a newer sibling
  -- (8) but that sibling is only minutes old, so 7 is not deletable either.
  DELETE FROM public.sync_recovery_wrappers WHERE generation = 8;
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 0 THEN RAISE EXCEPTION 'newest wrapper was deleted by its owner: %', n; END IF;
  DELETE FROM public.sync_recovery_wrappers WHERE generation = 7;
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 0 THEN RAISE EXCEPTION 'a wrapper superseded only by a fresh row was deleted: %', n; END IF;
  -- A blind DELETE of the whole account removes the six aged, superseded ones only.
  DELETE FROM public.sync_recovery_wrappers;
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 6 THEN RAISE EXCEPTION 'blind owner DELETE removed % row(s), expected 6', n; END IF;
  SELECT count(*), min(generation) INTO n, g FROM public.sync_recovery_wrappers;
  IF n <> 2 OR g <> 7 THEN RAISE EXCEPTION 'generations 7 and 8 must survive: % row(s), min %', n, g; END IF;
  -- Strictly sequential generations (55000): a retired number, a repeat, a gap and
  -- the integer maximum (the "freeze rotation / delete the real wrapper" attack).
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64)
    VALUES (%L,3,1,1,%L,'x',repeat('v',43))$q$, auth.uid(), repeat('S', 22)), '55000');
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64)
    VALUES (%L,8,1,1,%L,'x',repeat('v',43))$q$, auth.uid(), repeat('U', 22)), '55000');
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64)
    VALUES (%L,10,1,1,%L,'x',repeat('v',43))$q$, auth.uid(), repeat('V', 22)), '55000');
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64)
    VALUES (%L,2147483647,1,1,%L,'x',repeat('v',43))$q$, auth.uid(), repeat('W', 22)), '55000');
  -- Rotation works: exactly the next generation inserts; the older ones stay
  -- (not deletable until the new one is a week old).
  INSERT INTO public.sync_recovery_wrappers(user_id, generation, key_version, wrapper_version, locator_b64, wrapper_b64, rotation_verifier_b64)
    VALUES (auth.uid(), 9, 1, 1, repeat('T', 22), 'eA==', repeat('v', 43));
  DELETE FROM public.sync_recovery_wrappers;
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 0 THEN RAISE EXCEPTION 'wrappers superseded only by fresh rows were deleted: %', n; END IF;
END
$wrappers_a2$;
RESET ROLE;
\echo 'PASS WRAPPERS (delete rules): newest + freshly superseded not deletable, blind DELETE keeps them, sequential generations, rotation'

-- ------------------------------------- ROTATION COLUMNS (LIFE-213 D1) as user A
-- A holds generations 7, 8, 9 when this block starts and 7..11 when it ends (10
-- and 11 are inserted below; room under the cap). The proof column CHECK itself
-- is probed with triggers bypassed further down: through the D2 guard a proof is
-- cleared before the CHECK runs.
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims',
  _sr_probe.signed_in('92100000-0000-0000-0000-000000000001'), true);
DO $rotation_a$
DECLARE s record;
  -- Known-answer pair (computed outside Postgres): the proof is base64url of the
  -- 32 bytes 0x00..0x1f; v is base64url(SHA-256("lifeos.option-c.rotation-
  -- verifier.v1" || 0x00 || those bytes)). Synthetic test values.
  kat_proof text := 'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8';
  v text := 'a-JzinMOVfsbIbYAeEGWtOQh0MMXw1ps3Q67Z8i_MK4';  -- 43 base64url chars, with '-' and '_'
BEGIN
  INSERT INTO public.sync_recovery_wrappers(user_id, generation, key_version, wrapper_version, locator_b64, wrapper_b64, rotation_verifier_b64)
    VALUES (auth.uid(), 10, 1, 1, repeat('a', 22), 'eA==', v);
  SELECT * INTO s FROM public.sync_recovery_wrappers WHERE user_id = auth.uid() AND generation = 10;
  IF s.rotation_verifier_b64 IS DISTINCT FROM v OR s.rotation_proof_b64 IS NOT NULL THEN
    RAISE EXCEPTION 'verifier not stored as sent, or a proof is stored';
  END IF;
  -- Verifier format (23514): 42 and 44 chars, standard-base64 '+' and '=' padding.
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64)
    VALUES (%L,11,1,1,%L,'x',%L)$q$, auth.uid(), repeat('b', 22), repeat('v', 42)), '23514');
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64)
    VALUES (%L,11,1,1,%L,'x',%L)$q$, auth.uid(), repeat('b', 22), repeat('v', 44)), '23514');
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64)
    VALUES (%L,11,1,1,%L,'x',%L)$q$, auth.uid(), repeat('b', 22), repeat('v', 42) || '+'), '23514');
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64)
    VALUES (%L,11,1,1,%L,'x',%L)$q$, auth.uid(), repeat('b', 22), repeat('v', 42) || '='), '23514');
  -- Immutable: neither rotation column can be updated (no UPDATE grant, 42501).
  PERFORM _sr_probe.denied($q$UPDATE public.sync_recovery_wrappers SET rotation_verifier_b64 = NULL$q$, '42501');
  PERFORM _sr_probe.denied($q$UPDATE public.sync_recovery_wrappers SET rotation_proof_b64 = NULL$q$, '42501');
  -- LIFE-213 D2 (K0): the guard takes the proof out of the row before anything
  -- else can fail, so a proof-bearing insert is stored with NULL (never the
  -- proof). D3 checks it against generation 10's verifier, so the probe sends
  -- the matching proof.
  INSERT INTO public.sync_recovery_wrappers(user_id, generation, key_version, wrapper_version, locator_b64, wrapper_b64, rotation_verifier_b64, rotation_proof_b64)
    VALUES (auth.uid(), 11, 1, 1, repeat('c', 22), 'eA==', v, kat_proof);
  SELECT * INTO s FROM public.sync_recovery_wrappers WHERE user_id = auth.uid() AND generation = 11;
  IF s.rotation_proof_b64 IS NOT NULL OR s.rotation_verifier_b64 IS DISTINCT FROM v THEN
    RAISE EXCEPTION 'D2: proof stored, or verifier changed';
  END IF;
END
$rotation_a$;
RESET ROLE;
\echo 'PASS ROTATION COLUMNS (D1): verifier stored as sent + format 23514, no UPDATE; (D2) a proof-bearing insert is stored with NULL'

-- --------------------------------- GUARD ORDER (LIFE-213 D2) as user A
-- Fixed order (design note §12.3): UPDATE 55000, lock, K0 clear the proof, K1
-- verifier required 22023, sequence 55000, cap 54000 LAST. A holds 7..11 here.
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims',
  _sr_probe.signed_in('92100000-0000-0000-0000-000000000001'), true);
DO $guard_a$
DECLARE n integer;
  -- Same known-answer pair as above: generation 11 carries verifier v, so
  -- kat_proof is the right proof for generation 12 (and for 15 after 14 below).
  kat_proof text := 'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8';
  v text := 'a-JzinMOVfsbIbYAeEGWtOQh0MMXw1ps3Q67Z8i_MK4';
BEGIN
  -- K1: no verifier → 22023, before the sequence rule (a wrong generation too).
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64)
    VALUES (%L,12,1,1,%L,'x')$q$, auth.uid(), repeat('d', 22)), '22023');
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64)
    VALUES (%L,12,1,1,%L,'x',NULL)$q$, auth.uid(), repeat('d', 22)), '22023');
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64)
    VALUES (%L,99,1,1,%L,'x')$q$, auth.uid(), repeat('d', 22)), '22023');
  -- K0 runs on every branch: a proof-bearing insert that then fails on another
  -- rule fails with THAT rule's code, never the proof CHECK (23514), so the
  -- proof is gone before the row reaches any constraint. Repeated locator: 23505
  -- (the proof is the right one, so the D3 check lets the row reach the index).
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64,rotation_proof_b64)
    VALUES (%L,12,1,1,%L,'x',repeat('v',43),%L)$q$, auth.uid(), repeat('c', 22), kat_proof), '23505');
  -- Sequence before the proof check and the cap: wrong generation with a (wrong)
  -- proof → 55000, not 28000.
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64,rotation_proof_b64)
    VALUES (%L,13,1,1,%L,'x',repeat('v',43),repeat('p',43))$q$, auth.uid(), repeat('d', 22)), '55000');
  -- Multi-row INSERT: the BEFORE trigger of a later row sees the earlier rows of
  -- the same statement, so two consecutive generations go in together, and a
  -- repeated generation inside one statement is refused (55000, whole statement).
  INSERT INTO public.sync_recovery_wrappers(user_id, generation, key_version, wrapper_version, locator_b64, wrapper_b64, rotation_verifier_b64)
    VALUES (auth.uid(), 12, 1, 1, repeat('e', 22), 'eA==', repeat('v', 43)),
           (auth.uid(), 13, 1, 1, repeat('f', 22), 'eA==', repeat('v', 43));
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64)
    VALUES (%L,14,1,1,%L,'x',repeat('v',43)), (%L,14,1,1,%L,'x',repeat('v',43))$q$,
    auth.uid(), repeat('g', 22), auth.uid(), repeat('h', 22)), '55000');
  SELECT count(*) INTO n FROM public.sync_recovery_wrappers;
  IF n <> 7 THEN RAISE EXCEPTION 'D2: expected 7 rows (7..13), got %', n; END IF;
  INSERT INTO public.sync_recovery_wrappers(user_id, generation, key_version, wrapper_version, locator_b64, wrapper_b64, rotation_verifier_b64)
    VALUES (auth.uid(), 14, 1, 1, repeat('i', 22), 'eA==', v);
  -- Full (8 rows: 7..14). The cap answers LAST: a caller who fails an earlier
  -- rule sees that rule's code, not 54000 (D3: a wrong proof is 28000 even when
  -- the table is full; a row with the right proof reaches the cap, and so does
  -- a row without a proof once it passed step-up, D4).
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64)
    VALUES (%L,15,1,1,%L,'x')$q$, auth.uid(), repeat('j', 22)), '22023');
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64)
    VALUES (%L,99,1,1,%L,'x',repeat('v',43))$q$, auth.uid(), repeat('j', 22)), '55000');
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64,rotation_proof_b64)
    VALUES (%L,15,1,1,%L,'x',repeat('v',43),repeat('p',43))$q$, auth.uid(), repeat('j', 22)), '28000');
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64,rotation_proof_b64)
    VALUES (%L,15,1,1,%L,'x',repeat('v',43),%L)$q$, auth.uid(), repeat('j', 22), kat_proof), '54000');
  SELECT count(*) INTO n FROM public.sync_recovery_wrappers WHERE rotation_proof_b64 IS NOT NULL;
  IF n <> 0 THEN RAISE EXCEPTION 'D2: % row(s) store a proof', n; END IF;
END
$guard_a$;
RESET ROLE;
\echo 'PASS GUARD ORDER (D2): proof cleared on every branch, verifier required 22023, sequence 55000 before cap 54000, multi-row'

-- The proof column CHECK on its own (triggers bypassed; superuser; rolled back):
-- any non-NULL value is refused, not only a 43-char one (#642 review P3-1).
SET LOCAL session_replication_role = replica;
SELECT _sr_probe.denied(format($q$INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,locator_b64,wrapper_b64,rotation_verifier_b64,rotation_proof_b64)
  VALUES ('92100000-0000-0000-0000-000000000002',1,1,1,%L,'x',repeat('v',43),%L)$q$, repeat('k', 22), p), '23514')
  FROM unnest(ARRAY['', repeat('p', 43), repeat('p', 44)]) p;
SET LOCAL session_replication_role = origin;
\echo 'PASS PROOF CHECK (D1): empty, 43- and 44-char proofs refused by the column CHECK itself'
RESET ROLE;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims',
  '{"sub":"92100000-0000-0000-0000-000000000002","role":"authenticated","session_id":"92100000-0000-0000-0000-000000000002"}', true);
DO $rotation_b$
DECLARE n integer;
BEGIN
  SELECT count(*) INTO n FROM public.sync_recovery_wrappers WHERE rotation_verifier_b64 IS NOT NULL;
  IF n <> 0 THEN RAISE EXCEPTION 'cross-user verifier SELECT leaked % row(s)', n; END IF;
END
$rotation_b$;
RESET ROLE;
\echo 'PASS ROTATION COLUMNS (other user): no verifier of another account is visible'
SET LOCAL ROLE anon;
SELECT set_config('request.jwt.claims', '{}', true);
SELECT _sr_probe.denied('SELECT 1 FROM public.sync_recovery_wrappers', '42501');
SELECT _sr_probe.denied('SELECT 1 FROM public.sync_pairing_sessions', '42501');
RESET ROLE;
\echo 'PASS WRAPPERS (other user, anon): invisibility, blind DELETE, forged owner, anon denied'

-- ------------------------------------------------------ SESSIONS as user A
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims',
  '{"sub":"92100000-0000-0000-0000-000000000001","role":"authenticated","session_id":"92100000-0000-0000-0000-000000000001"}', true);
DO $sessions_a$
DECLARE
  sid uuid; n integer; s record; i integer;
  pk text := repeat('C', 43);
  rk text := repeat('A', 43);
  cm text := _sr_probe.commit(auth.uid(), repeat('A', 43));
  dg text := _sr_probe.digest(repeat('A', 43));
BEGIN
  -- L2-124: a request of version 2 carries only the commitment to its key.
  INSERT INTO public.sync_pairing_sessions(user_id, requester_device_id, requester_commitment_b64)
    VALUES (auth.uid(), 'dev-new', cm)
    RETURNING id INTO sid;
  SELECT * INTO s FROM public.sync_pairing_sessions WHERE id = sid;
  IF s.expires_at - s.created_at <> interval '10 minutes' THEN
    RAISE EXCEPTION 'lifetime is not the server default: %', s.expires_at - s.created_at;
  END IF;
  IF s.pairing_version <> 2 OR s.requester_public_key_b64 IS NOT NULL OR s.answered_at IS NOT NULL
     OR s.approved_at IS NOT NULL OR s.consumed_at IS NOT NULL OR s.approved_wrapper_b64 IS NOT NULL THEN
    RAISE EXCEPTION 'a new session must start with the commitment only';
  END IF;

  -- The client cannot pick the lifetime, the version or pre-fill later steps (column grants, 42501).
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_pairing_sessions(user_id,requester_device_id,requester_commitment_b64,expires_at)
    VALUES (%L,'dev-x',%L,now() + interval '1 day')$q$, auth.uid(), cm), '42501');
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_pairing_sessions(user_id,requester_device_id,requester_commitment_b64,approver_device_id)
    VALUES (%L,'dev-x',%L,'dev-y')$q$, auth.uid(), cm), '42501');
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_pairing_sessions(user_id,requester_device_id,requester_commitment_b64,pairing_version)
    VALUES (%L,'dev-x',%L,1)$q$, auth.uid(), cm), '42501');
  -- Version 1 (the key at once) is refused: the key is no insert column any more.
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_pairing_sessions(user_id,requester_device_id,requester_public_key_b64,requester_key_digest_b64)
    VALUES (%L,'dev-x',%L,%L)$q$, auth.uid(), rk, dg), '42501');
  -- Without a commitment there is no request (LR002, the guard).
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_pairing_sessions(user_id,requester_device_id)
    VALUES (%L,'dev-x')$q$, auth.uid()), 'LR002');
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_pairing_sessions(user_id,requester_device_id,requester_commitment_b64)
    VALUES (%L,'dev-x','short')$q$, auth.uid()), '23514');
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET expires_at = now() + interval '1 day' WHERE id = %L$q$, sid), '42501');
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET approved_at = now() WHERE id = %L$q$, sid), '42501');
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET answered_at = now() WHERE id = %L$q$, sid), '42501');
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET requester_commitment_b64 = %L WHERE id = %L$q$, repeat('K', 43), sid), '42501');
  -- no client DELETE at all
  PERFORM _sr_probe.denied('DELETE FROM public.sync_pairing_sessions', '42501');
  -- Device labels are plain tokens: no spaces, control or invisible characters (23514).
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_pairing_sessions(user_id,requester_device_id,requester_commitment_b64)
    VALUES (%L,E'dev‮evil',%L)$q$, auth.uid(), cm), '23514');

  -- State machine. Nothing before the answer: no use, no reveal, no approval (55000).
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET consumed_at = now() WHERE id = %L$q$, sid), '55000');
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET requester_public_key_b64 = %L, requester_key_digest_b64 = %L WHERE id = %L$q$, rk, dg, sid), '55000');
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET approver_device_id='dev-old', approver_public_key_b64=%L, approved_wrapper_b64='c2VhbGVk' WHERE id = %L$q$, pk, sid), '55000');
  -- Approver must be a different device (23514).
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET approver_device_id='dev-new', approver_public_key_b64=%L WHERE id = %L$q$, pk, sid), '23514');
  -- (a) the answer: ROW_COUNT 1, answered_at stamped by the server.
  UPDATE public.sync_pairing_sessions SET approver_device_id = 'dev-old', approver_public_key_b64 = pk WHERE id = sid;
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 1 THEN RAISE EXCEPTION 'answer failed: %', n; END IF;
  SELECT * INTO s FROM public.sync_pairing_sessions WHERE id = sid;
  IF s.answered_at IS NULL OR s.approved_at IS NOT NULL OR s.requester_public_key_b64 IS NOT NULL THEN
    RAISE EXCEPTION 'answered state is wrong';
  END IF;
  -- A second answer, an approval before the reveal: 55000.
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET approver_device_id='dev-evil', approver_public_key_b64=%L WHERE id = %L$q$, repeat('E', 43), sid), '55000');
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET approved_wrapper_b64='c2VhbGVk' WHERE id = %L$q$, sid), '55000');
  -- (b) the reveal must fit the commitment and its digest (LR003).
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET requester_public_key_b64 = %L, requester_key_digest_b64 = %L WHERE id = %L$q$,
    repeat('B', 43), _sr_probe.digest(repeat('B', 43)), sid), 'LR003');
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET requester_public_key_b64 = %L, requester_key_digest_b64 = %L WHERE id = %L$q$,
    rk, repeat('D', 43), sid), 'LR003');
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET requester_public_key_b64 = %L, requester_key_digest_b64 = %L WHERE id = %L$q$,
    rk || '=', dg, sid), 'LR003');
  UPDATE public.sync_pairing_sessions SET requester_public_key_b64 = rk, requester_key_digest_b64 = dg WHERE id = sid;
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 1 THEN RAISE EXCEPTION 'reveal failed: %', n; END IF;
  -- Revealed once: another key is refused (55000).
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET requester_public_key_b64 = %L, requester_key_digest_b64 = %L WHERE id = %L$q$,
    repeat('B', 43), _sr_probe.digest(repeat('B', 43)), sid), '55000');
  -- (c) the approval: approved_at stamped by the server.
  UPDATE public.sync_pairing_sessions SET approved_wrapper_b64 = 'c2VhbGVk' WHERE id = sid;
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 1 THEN RAISE EXCEPTION 'approval failed: %', n; END IF;
  SELECT * INTO s FROM public.sync_pairing_sessions WHERE id = sid;
  IF s.approved_at IS NULL OR s.consumed_at IS NOT NULL OR s.approved_wrapper_b64 IS DISTINCT FROM 'c2VhbGVk' THEN
    RAISE EXCEPTION 'approved state is wrong';
  END IF;
  -- Approve again / change the sealed payload / tamper while consuming: 55000.
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET approved_wrapper_b64='ZXZpbA==' WHERE id = %L$q$, sid), '55000');
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET consumed_at = now(), approved_wrapper_b64 = 'b3RoZXI=' WHERE id = %L$q$, sid), '55000');
  -- (d) Consume: server stamps consumed_at and ERASES the sealed payload.
  UPDATE public.sync_pairing_sessions SET consumed_at = now() WHERE id = sid;
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 1 THEN RAISE EXCEPTION 'consume failed: %', n; END IF;
  SELECT * INTO s FROM public.sync_pairing_sessions WHERE id = sid;
  IF s.consumed_at IS NULL OR s.approved_wrapper_b64 IS NOT NULL OR s.approved_at IS NULL THEN
    RAISE EXCEPTION 'consumed state is wrong (payload must be erased)';
  END IF;
  -- Single use: a second consume and a late approval are refused (55000).
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET consumed_at = now() WHERE id = %L$q$, sid), '55000');
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET approved_wrapper_b64='c2VhbGVk' WHERE id = %L$q$, sid), '55000');

  -- Expired session cannot be answered (55000).
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET approver_device_id='dev-old', approver_public_key_b64=%L WHERE id = '92100000-0000-0000-0000-0000000000e1'$q$, pk), '55000');
  -- A row of version 1 takes no step any more (LR002).
  PERFORM _sr_probe.denied(format($q$UPDATE public.sync_pairing_sessions SET approver_device_id='dev-old', approver_public_key_b64=%L, approved_wrapper_b64='c2VhbGVk' WHERE id = '92100000-0000-0000-0000-0000000000f1'$q$, pk), 'LR002');

  -- Live-session cap: the consumed and expired rows do not count; 5 live ones do.
  FOR i IN 1..5 LOOP
    INSERT INTO public.sync_pairing_sessions(user_id, requester_device_id, requester_commitment_b64)
      VALUES (auth.uid(), 'dev-live-' || i, cm);
  END LOOP;
  PERFORM _sr_probe.denied(format($q$INSERT INTO public.sync_pairing_sessions(user_id,requester_device_id,requester_commitment_b64)
    VALUES (%L,'dev-live-6',%L)$q$, auth.uid(), cm), '54000');
  -- A live, approved, unconsumed session (sealed payload present): the target of
  -- user B's blind consume attempts below.
  UPDATE public.sync_pairing_sessions SET approver_device_id = 'dev-old', approver_public_key_b64 = pk
   WHERE requester_device_id = 'dev-live-2';
  UPDATE public.sync_pairing_sessions SET requester_public_key_b64 = rk, requester_key_digest_b64 = dg
   WHERE requester_device_id = 'dev-live-2';
  UPDATE public.sync_pairing_sessions SET approved_wrapper_b64 = 'c2VhbGVk'
   WHERE requester_device_id = 'dev-live-2';
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 1 THEN RAISE EXCEPTION 'live approval fixture failed: %', n; END IF;
END
$sessions_a$;
RESET ROLE;
\echo 'PASS SESSIONS (owner): server lifetime, approve once, consume once + payload erased, expiry, cap, no client DELETE'

-- ------------------------------------------------------ SESSIONS as user B
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims',
  '{"sub":"92100000-0000-0000-0000-000000000002","role":"authenticated","session_id":"92100000-0000-0000-0000-000000000002"}', true);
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
  PERFORM _sr_probe.denied($q$INSERT INTO public.sync_pairing_sessions(user_id,requester_device_id,requester_commitment_b64)
    VALUES ('92100000-0000-0000-0000-000000000001','dev-forged',repeat('K',43))$q$, '42501');
  -- BLIND cross-user UPDATEs: the statements name no column in WHERE, so the
  -- SELECT policy cannot mask a loosened UPDATE policy. Only the UPDATE policy
  -- stands between B and A's rows (a broken policy would let the trigger run on
  -- A's rows: consuming dev-live-2 and erasing its payload, or raising 55000).
  UPDATE public.sync_pairing_sessions SET consumed_at = now();
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 0 THEN RAISE EXCEPTION 'blind cross-user consume changed % row(s)', n; END IF;
  UPDATE public.sync_pairing_sessions
     SET approver_device_id = 'dev-b', approver_public_key_b64 = repeat('C', 43), approved_wrapper_b64 = 'ZXZpbA==';
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 0 THEN RAISE EXCEPTION 'blind cross-user approval changed % row(s)', n; END IF;
END
$sessions_b$;
RESET ROLE;
-- A's approved session is untouched: payload still sealed, not consumed.
DO $untouched$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public.sync_pairing_sessions
                  WHERE requester_device_id = 'dev-live-2' AND consumed_at IS NULL
                    AND approved_wrapper_b64 = 'c2VhbGVk') THEN
    RAISE EXCEPTION 'cross-user blind UPDATE altered the owner''s approved session';
  END IF;
END
$untouched$;
\echo 'PASS SESSIONS (other user): invisibility, no cross-user approval, forged owner, blind UPDATE changes nothing'

-- ----------------------------------------------- SESSIONS: 24 h total cap
-- 50 sessions created an hour ago (all consumed, so the live cap is not what
-- stops the 51st): refused. The same 50 rows created two days ago do not count,
-- so an unpurged backlog never locks pairing for good. Rows are written with
-- triggers bypassed (the guard refuses consumed-at-birth rows); rolled back.
INSERT INTO auth.users(id) VALUES
  ('92100000-0000-0000-0000-000000000003'),
  ('92100000-0000-0000-0000-000000000004');
INSERT INTO auth.sessions (id, user_id) SELECT u.id, u.id FROM auth.users u ON CONFLICT (id) DO NOTHING;
SET LOCAL session_replication_role = replica;
INSERT INTO public.sync_pairing_sessions
  (user_id, requester_device_id, requester_commitment_b64, requester_public_key_b64, requester_key_digest_b64,
   created_at, expires_at, approver_device_id, approver_public_key_b64, answered_at, approved_at, consumed_at)
SELECT u, 'dev-hist-' || g, repeat('K', 43), repeat('A', 43), repeat('B', 22),
       now() - age, now() - age + interval '10 minutes', 'dev-old', repeat('C', 43),
       now() - age + interval '1 minute', now() - age + interval '2 minutes', now() - age + interval '4 minutes'
  FROM (VALUES ('92100000-0000-0000-0000-000000000003'::uuid, interval '1 hour'),
               ('92100000-0000-0000-0000-000000000004'::uuid, interval '2 days')) v(u, age),
       generate_series(1, 50) g;
SET LOCAL session_replication_role = origin;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims',
  '{"sub":"92100000-0000-0000-0000-000000000003","role":"authenticated","session_id":"92100000-0000-0000-0000-000000000003"}', true);
SELECT _sr_probe.denied($q$INSERT INTO public.sync_pairing_sessions(user_id,requester_device_id,requester_commitment_b64)
  VALUES ('92100000-0000-0000-0000-000000000003','dev-51',repeat('K',43))$q$, '54000');
SELECT set_config('request.jwt.claims',
  '{"sub":"92100000-0000-0000-0000-000000000004","role":"authenticated","session_id":"92100000-0000-0000-0000-000000000004"}', true);
INSERT INTO public.sync_pairing_sessions(user_id, requester_device_id, requester_commitment_b64)
  VALUES ('92100000-0000-0000-0000-000000000004', 'dev-after-backlog', repeat('K', 43));
RESET ROLE;
\echo 'PASS SESSIONS (24 h cap): 50 recent sessions block the next, 50 stale ones do not'

-- ------------------------------------------------------------ BACKEND
SET LOCAL ROLE service_role;
SELECT set_config('request.jwt.claims', '{"role":"service_role"}', true);
DO $backend$
DECLARE n bigint;
BEGIN
  -- Two rows go: the 10-day-old one and the expired approved-never-consumed one
  -- (its sealed payload must not outlive the session). The recently expired
  -- unapproved row, consumed history and live rows stay.
  SELECT public.purge_sync_pairing_sessions() INTO n;
  IF n <> 2 THEN RAISE EXCEPTION 'purge removed % row(s), expected exactly 2', n; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.sync_pairing_sessions WHERE id = '92100000-0000-0000-0000-0000000000e1') THEN
    RAISE EXCEPTION 'purge removed a row inside the keep window';
  END IF;
  IF EXISTS (SELECT 1 FROM public.sync_pairing_sessions
              WHERE id IN ('92100000-0000-0000-0000-0000000000e2', '92100000-0000-0000-0000-0000000000e3')) THEN
    RAISE EXCEPTION 'purge left an old or expired-unconsumed approved row behind';
  END IF;
  PERFORM _sr_probe.denied($q$SELECT public.purge_sync_pairing_sessions(interval '5 minutes')$q$, '22023');
  -- Backend has no read of the sealed payload and no access to the wrapper table.
  PERFORM _sr_probe.denied('SELECT approved_wrapper_b64 FROM public.sync_pairing_sessions', '42501');
  PERFORM _sr_probe.denied('SELECT 1 FROM public.sync_recovery_wrappers', '42501');
  PERFORM _sr_probe.denied('DELETE FROM public.sync_recovery_wrappers', '42501');
END
$backend$;
RESET ROLE;
-- (superuser read: the service role has no column privilege on requester_device_id)
DO $live_kept$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public.sync_pairing_sessions
                  WHERE requester_device_id = 'dev-live-2' AND approved_wrapper_b64 IS NOT NULL) THEN
    RAISE EXCEPTION 'purge removed a live approved session';
  END IF;
END
$live_kept$;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims',
  '{"sub":"92100000-0000-0000-0000-000000000001","role":"authenticated","session_id":"92100000-0000-0000-0000-000000000001"}', true);
SELECT _sr_probe.denied('SELECT public.purge_sync_pairing_sessions()', '42501');
RESET ROLE;
\echo 'PASS BACKEND: purge deletes old and expired-unconsumed rows only, no payload read, clients cannot purge'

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
