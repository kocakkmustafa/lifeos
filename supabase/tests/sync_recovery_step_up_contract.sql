-- LIFE-213 D4: contract for the step-up rule and the anonymous refusal of
-- sync_recovery_wrappers_guard (20261217000000_sync_recovery_guard_d4_step_up.sql).
-- Design note §12.2 (the rule), §12.3 (order and decision table), §12.7 (S1, S5,
-- S6, S7, S8), §13.1 (anonymous rows).
-- Synthetic LOCAL disposable replay only. Never production. The whole file runs
-- in one transaction that ends in ROLLBACK, so it leaves nothing behind.
--
-- What is measured:
--   S5  - first generation and a legacy predecessor: no step-up → LS401, step-up
--         → accepted.
--   S7  - every cell of the decision table with its exact SQLSTATE, with and
--         without step-up; a full table answers LS401 / 28000 before 54000.
--   S8  - the rule's robustness: amr not an array, entries that are not objects,
--         timestamps and methods of the wrong JSON type, methods outside the
--         allowed list (token_refresh, anonymous, ...), the 600 s boundary. No
--         shape raises an error: all are LS401.
--   S1  - the attack: a stale token cannot add generation 2..8 without the proof
--         (LS401, or 28000 with a wrong proof), also when the newest generation
--         is older than 7 days; the real user's proof still works.
--   S6  - the delete policy did not change: a fresh-token attacker who adds a
--         generation by step-up cannot delete the real newest generation.
--   ANON - §13.1: an anonymous session writes nothing (LS401), right proof
--         included; is_anonymous that is missing or not JSON true decides nothing.
-- Every negative assertion checks the EXACT SQLSTATE. "would_accept" probes run
-- the insert and roll it back, so the many accepted shapes do not fill the cap.
-- All values below are synthetic test values derived from fixed labels.
\set ON_ERROR_STOP on
BEGIN;

CREATE SCHEMA _su_probe;
CREATE SEQUENCE _su_probe.loc_seq;
CREATE SEQUENCE _su_probe.n_refused;   -- counters survive the probes' rollbacks
CREATE SEQUENCE _su_probe.n_accepted;

CREATE FUNCTION _su_probe.b64url(p bytea) RETURNS text LANGUAGE sql IMMUTABLE AS $f$
  SELECT rtrim(translate(encode(p, 'base64'), '+/', '-_'), '=')
$f$;
-- 32 test bytes standing in for a rotation proof value, and its verifier (the
-- formula is pinned to outside-computed pairs in sync_recovery_proof_contract.sql).
CREATE FUNCTION _su_probe.ps(p_label text) RETURNS bytea LANGUAGE sql IMMUTABLE AS $f$
  SELECT sha256(convert_to('su-probe:' || p_label, 'UTF8'))
$f$;
CREATE FUNCTION _su_probe.proof(p_label text) RETURNS text LANGUAGE sql IMMUTABLE AS $f$
  SELECT _su_probe.b64url(_su_probe.ps(p_label))
$f$;
CREATE FUNCTION _su_probe.verifier(p_label text) RETURNS text LANGUAGE sql IMMUTABLE AS $f$
  SELECT _su_probe.b64url(sha256(convert_to('lifeos.option-c.rotation-verifier.v1', 'UTF8')
                                 || '\x00'::bytea || _su_probe.ps(p_label)))
$f$;

-- One VALUES tuple; the locator is unique.
CREATE FUNCTION _su_probe.tuple(p_gen integer, p_verifier text, p_proof text DEFAULT NULL,
                                p_user uuid DEFAULT NULL) RETURNS text
LANGUAGE sql AS $f$
  SELECT format('(%L,%s,1,1,%L,%L,%L,%L)', COALESCE(p_user, auth.uid()), p_gen,
                'loc' || lpad(nextval('_su_probe.loc_seq')::text, 19, '0'),
                'eA==', p_verifier, p_proof)
$f$;
CREATE FUNCTION _su_probe.ins(VARIADIC p_tuples text[]) RETURNS text LANGUAGE sql AS $f$
  SELECT 'INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,'
      || 'locator_b64,wrapper_b64,rotation_verifier_b64,rotation_proof_b64) VALUES '
      || array_to_string(p_tuples, ', ')
$f$;
-- Accepted and kept.
CREATE FUNCTION _su_probe.ok(p_sql text) RETURNS void LANGUAGE plpgsql AS $f$
BEGIN
  EXECUTE p_sql;
  PERFORM nextval('_su_probe.n_accepted');
END
$f$;
-- Accepted, then rolled back (the row is not kept). Any refusal of the
-- statement itself is not caught here and fails the file with its own error.
CREATE FUNCTION _su_probe.would_accept(p_sql text) RETURNS void LANGUAGE plpgsql AS $f$
BEGIN
  BEGIN
    EXECUTE p_sql;
    RAISE EXCEPTION 'probe rollback' USING errcode = 'SU000';
  EXCEPTION WHEN SQLSTATE 'SU000' THEN
    PERFORM nextval('_su_probe.n_accepted');
  END;
END
$f$;
CREATE FUNCTION _su_probe.denied(p_sql text, p_state text) RETURNS void LANGUAGE plpgsql AS $f$
BEGIN
  BEGIN
    EXECUTE p_sql;
  EXCEPTION WHEN OTHERS THEN
    IF SQLSTATE = p_state THEN
      PERFORM nextval('_su_probe.n_refused');
      RETURN;
    END IF;
    RAISE EXCEPTION 'expected SQLSTATE % but got % (%): % [claims %]', p_state, SQLSTATE, SQLERRM, p_sql,
      current_setting('request.jwt.claims', true);
  END;
  RAISE EXCEPTION 'statement unexpectedly succeeded: % [claims %]', p_sql,
    current_setting('request.jwt.claims', true);
END
$f$;

-- "Now" in whole seconds, as the guard reads it (transaction time).
CREATE FUNCTION _su_probe.now_s() RETURNS bigint LANGUAGE sql STABLE AS $f$
  SELECT floor(extract(epoch FROM now()))::bigint
$f$;
-- One amr entry / a one-entry amr array, p_age seconds old.
CREATE FUNCTION _su_probe.e(p_method text, p_age numeric) RETURNS jsonb LANGUAGE sql STABLE AS $f$
  SELECT jsonb_build_object('method', p_method, 'timestamp', _su_probe.now_s() - p_age)
$f$;
CREATE FUNCTION _su_probe.amr(p_method text, p_age numeric) RETURNS jsonb LANGUAGE sql STABLE AS $f$
  SELECT jsonb_build_array(_su_probe.e(p_method, p_age))
$f$;
-- The claims of a signed-in user (set like PostgREST does, for this
-- transaction). SQL NULL p_amr leaves the amr claim out.
CREATE FUNCTION _su_probe.login(p_user uuid, p_amr jsonb, p_extra jsonb DEFAULT '{}') RETURNS void
LANGUAGE sql AS $f$
  SELECT set_config('request.jwt.claims',
    (jsonb_build_object('sub', p_user, 'role', 'authenticated', 'session_id', p_user)
     || CASE WHEN p_amr IS NULL THEN '{}'::jsonb ELSE jsonb_build_object('amr', p_amr) END
     || p_extra)::text, true)
$f$;
-- A password sign-in 5 minutes ago (step-up holds) / 11 minutes ago (it does not).
CREATE FUNCTION _su_probe.fresh(p_user uuid) RETURNS void LANGUAGE sql AS $f$
  SELECT _su_probe.login(p_user, _su_probe.amr('password', 300))
$f$;
CREATE FUNCTION _su_probe.stale(p_user uuid) RETURNS void LANGUAGE sql AS $f$
  SELECT _su_probe.login(p_user, _su_probe.amr('password', 660))
$f$;

-- S8: the rule against every claim shape, for one account at its next
-- generation p_gen, WITHOUT a proof. Nothing is kept. Called for a K2, a K3 and
-- a K4 account below, so the rule is the same in all three proofless cells.
CREATE FUNCTION _su_probe.s8(p_user uuid, p_gen integer) RETURNS void LANGUAGE plpgsql AS $f$
DECLARE
  t bigint := _su_probe.now_s();
  q text := _su_probe.ins(_su_probe.tuple(p_gen, _su_probe.verifier('s8'), NULL, p_user));
  a jsonb; x jsonb; m text; age numeric;
  fresh jsonb := _su_probe.e('password', 300);
  stale jsonb := _su_probe.e('password', 660);
BEGIN
  -- amr missing, or not a JSON array (a lone fresh entry object included).
  PERFORM _su_probe.login(p_user, NULL);
  PERFORM _su_probe.denied(q, 'LS401');
  FOREACH a IN ARRAY ARRAY['null'::jsonb, '"password"', '123', 'true', '{}', '[]', fresh,
                           jsonb_build_object('0', fresh)] LOOP
    PERFORM _su_probe.login(p_user, a);
    PERFORM _su_probe.denied(q, 'LS401');
  END LOOP;

  -- Entries that do not count, alone and next to a stale real sign-in: not an
  -- object (string, number, null, boolean, nested array); no timestamp; the
  -- timestamp as text, null, boolean, array, object; no method; the method as
  -- null, number, array, object. None raises a cast error.
  FOREACH x IN ARRAY ARRAY[
    '"password"'::jsonb, '123', 'null', 'true', jsonb_build_array(fresh),
    '{"method":"password"}',
    jsonb_build_object('method', 'password', 'timestamp', (t - 300)::text),
    '{"method":"password","timestamp":null}',
    '{"method":"password","timestamp":true}',
    jsonb_build_object('method', 'password', 'timestamp', jsonb_build_array(t - 300)),
    jsonb_build_object('method', 'password', 'timestamp', jsonb_build_object('value', t - 300)),
    jsonb_build_object('timestamp', t - 300),
    '{"method":null}'::jsonb || jsonb_build_object('timestamp', t - 300),
    jsonb_build_object('method', 123, 'timestamp', t - 300),
    jsonb_build_object('method', jsonb_build_array('password'), 'timestamp', t - 300),
    jsonb_build_object('method', jsonb_build_object('password', true), 'timestamp', t - 300)]
  LOOP
    PERFORM _su_probe.login(p_user, jsonb_build_array(x));
    PERFORM _su_probe.denied(q, 'LS401');
    PERFORM _su_probe.login(p_user, jsonb_build_array(x, stale));
    PERFORM _su_probe.denied(q, 'LS401');
  END LOOP;

  -- Methods that never count, fresh, alone and on top of a stale real sign-in
  -- (a refreshed token must not look like a sign-in): token_refresh, anonymous;
  -- totp (a second factor; a stolen session could enrol its own);
  -- email_change and invite (out until the H1 check); names Supabase Auth has
  -- but the list does not; near misses of allowed names (exact match only).
  FOREACH m IN ARRAY ARRAY[
    'token_refresh', 'anonymous', 'totp', 'email_change', 'invite',
    'phone', 'mfa/phone', 'mfa/webauthn', 'mfa/recovery_code', 'passkey',
    'oauth_provider/authorization_code',
    'PASSWORD', 'Password', ' password', 'password ', '', 'pass', 'otp2', 'sso', 'saml',
    'email', 'signup', 'unknown']
  LOOP
    PERFORM _su_probe.login(p_user, _su_probe.amr(m, 300));
    PERFORM _su_probe.denied(q, 'LS401');
    PERFORM _su_probe.login(p_user, jsonb_build_array(_su_probe.e(m, 60), stale));
    PERFORM _su_probe.denied(q, 'LS401');
  END LOOP;

  -- Too old: 601 s (one second past the window), 11 minutes, an hour, two days,
  -- and the timestamps 0 and -1.
  FOREACH age IN ARRAY ARRAY[601, 660, 3600, 172800, t, t + 1] LOOP
    PERFORM _su_probe.login(p_user, _su_probe.amr('password', age));
    PERFORM _su_probe.denied(q, 'LS401');
  END LOOP;
  -- Too far ahead: more than 300 s in the future is not counted as a sign-in
  -- (fail closed): 301 s, an hour, a year, a millisecond-scale value (what a
  -- future Auth version might write), and a huge one. Also on top of a stale
  -- real sign-in; the far-future entry must not mask it, and next to a fresh one
  -- it is skipped, not poisonous.
  FOREACH age IN ARRAY ARRAY[-301, -3600, -31536000, -t * 1000, -t * 1000000, -1e15] LOOP
    PERFORM _su_probe.login(p_user, _su_probe.amr('password', age));
    PERFORM _su_probe.denied(q, 'LS401');
    PERFORM _su_probe.login(p_user, jsonb_build_array(_su_probe.e('password', age), stale));
    PERFORM _su_probe.denied(q, 'LS401');
    PERFORM _su_probe.login(p_user, jsonb_build_array(_su_probe.e('password', age), fresh));
    PERFORM _su_probe.would_accept(q);
  END LOOP;

  -- Inside the window: exactly 600 s, 599 s, 5 minutes, half a second less
  -- (a fractional timestamp), now, and a timestamp up to 300 s in the future
  -- (a clock difference; age 0), 300 s ahead exactly being the last one.
  FOREACH age IN ARRAY ARRAY[600, 599, 300, 299.5, 0, -1, -60, -299, -300] LOOP
    PERFORM _su_probe.login(p_user, _su_probe.amr('password', age));
    PERFORM _su_probe.would_accept(q);
  END LOOP;
  -- Every allowed sign-in method, 5 minutes old.
  FOREACH m IN ARRAY ARRAY['password', 'otp', 'magiclink', 'oauth', 'email/signup',
                           'recovery', 'sso/saml', 'web3'] LOOP
    PERFORM _su_probe.login(p_user, _su_probe.amr(m, 300));
    PERFORM _su_probe.would_accept(q);
  END LOOP;
  -- One counted fresh entry is enough, wherever it stands; entries that do not
  -- count are skipped, they do not poison the claim.
  PERFORM _su_probe.login(p_user, jsonb_build_array(
    _su_probe.e('token_refresh', 60), '"x"'::jsonb, 'null'::jsonb,
    jsonb_build_object('method', 'password', 'timestamp', (t - 60)::text), stale, fresh));
  PERFORM _su_probe.would_accept(q);
  PERFORM _su_probe.login(p_user, jsonb_build_array(_su_probe.e('otp', 300), stale));
  PERFORM _su_probe.would_accept(q);
  PERFORM _su_probe.login(p_user, jsonb_build_array(stale, _su_probe.e('otp', 300)));
  PERFORM _su_probe.would_accept(q);

  -- is_anonymous (§13.1): JSON true refuses even with a fresh allowed sign-in;
  -- text, false, null, a number, an array or object, or no claim at all decide
  -- nothing, so the fresh sign-in is accepted.
  PERFORM _su_probe.login(p_user, jsonb_build_array(fresh), '{"is_anonymous":true}');
  PERFORM _su_probe.denied(q, 'LS401');
  FOREACH x IN ARRAY ARRAY['"true"'::jsonb, '"false"', 'false', 'null', '1', '[true]', '{"value":true}'] LOOP
    PERFORM _su_probe.login(p_user, jsonb_build_array(fresh), jsonb_build_object('is_anonymous', x));
    PERFORM _su_probe.would_accept(q);
    -- ... and decides nothing in the other direction either: no step-up → LS401.
    PERFORM _su_probe.login(p_user, jsonb_build_array(stale), jsonb_build_object('is_anonymous', x));
    PERFORM _su_probe.denied(q, 'LS401');
  END LOOP;
  -- Only the anonymous method, fresh, with the flag missing or false (an account
  -- linked after an anonymous start can look like this): no step-up.
  PERFORM _su_probe.login(p_user, _su_probe.amr('anonymous', 60));
  PERFORM _su_probe.denied(q, 'LS401');
  PERFORM _su_probe.login(p_user, _su_probe.amr('anonymous', 60), '{"is_anonymous":false}');
  PERFORM _su_probe.denied(q, 'LS401');

  -- Multi-row INSERT: one statement with two rows (this generation and the next)
  -- gets the same answer as the single row. The first row decides: no step-up →
  -- LS401 and nothing is kept; an anonymous session → LS401 even with a fresh
  -- allowed sign-in.
  PERFORM _su_probe.stale(p_user);
  PERFORM _su_probe.denied(_su_probe.ins(
    _su_probe.tuple(p_gen, _su_probe.verifier('s8m1'), NULL, p_user),
    _su_probe.tuple(p_gen + 1, _su_probe.verifier('s8m2'), NULL, p_user)), 'LS401');
  PERFORM _su_probe.login(p_user, jsonb_build_array(fresh), '{"is_anonymous":true}');
  PERFORM _su_probe.denied(_su_probe.ins(
    _su_probe.tuple(p_gen, _su_probe.verifier('s8m1'), NULL, p_user),
    _su_probe.tuple(p_gen + 1, _su_probe.verifier('s8m2'), NULL, p_user)), 'LS401');

  -- The whole claim set missing, empty or not an object: no error. There is no
  -- sub either, so under RLS the guard sees no row of the account: for it the
  -- next generation is 1. A first generation is refused for the missing
  -- step-up (LS401), any other one already by the sequence rule (55000).
  FOREACH m IN ARRAY ARRAY['', '{}', 'null', '[]', '"x"', '0'] LOOP
    PERFORM set_config('request.jwt.claims', m, true);
    PERFORM _su_probe.denied(q, CASE WHEN p_gen = 1 THEN 'LS401' ELSE '55000' END);
  END LOOP;
END
$f$;

GRANT USAGE ON SCHEMA _su_probe TO authenticated;
GRANT USAGE ON ALL SEQUENCES IN SCHEMA _su_probe TO authenticated;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA _su_probe TO authenticated;

-- --------------------------------------------------------------- CATALOG
DO $catalog$
DECLARE r text; f record;
BEGIN
  SELECT * INTO f FROM pg_proc
   WHERE oid = 'public.sync_recovery_wrappers_guard()'::regprocedure;
  IF f.prosecdef OR f.proconfig IS DISTINCT FROM ARRAY['search_path=""'] THEN
    RAISE EXCEPTION 'guard must stay SECURITY INVOKER with an empty search_path: %', f.proconfig;
  END IF;
  FOREACH r IN ARRAY ARRAY['anon','authenticated','service_role'] LOOP
    IF has_function_privilege(r, 'public.sync_recovery_wrappers_guard()', 'EXECUTE') THEN
      RAISE EXCEPTION 'guard EXECUTE leaked to %', r;
    END IF;
  END LOOP;
  IF EXISTS (SELECT 1 FROM aclexplode(f.proacl) a WHERE a.grantee = 0) THEN
    RAISE EXCEPTION 'guard EXECUTE leaked to PUBLIC';
  END IF;
  -- The rule is inline (§12.2): besides the guard only the trigger of the
  -- current root (L2-124), which no role may call either, so no new EXECUTE
  -- and no /rpc surface.
  IF (SELECT array_agg(proname::text ORDER BY proname) FROM pg_proc
       WHERE pronamespace = 'public'::regnamespace AND proname LIKE 'sync\_recovery%' ESCAPE '\')
     IS DISTINCT FROM ARRAY['sync_recovery_wrappers_current_root', 'sync_recovery_wrappers_guard'] THEN
    RAISE EXCEPTION 'expected exactly the guard and the current-root trigger as public sync_recovery functions';
  END IF;
  FOREACH r IN ARRAY ARRAY['anon','authenticated','service_role'] LOOP
    IF has_function_privilege(r, 'public.sync_recovery_wrappers_current_root()', 'EXECUTE') THEN
      RAISE EXCEPTION 'current-root trigger EXECUTE leaked to %', r;
    END IF;
  END LOOP;
  IF EXISTS (SELECT 1 FROM pg_proc p, aclexplode(p.proacl) a
              WHERE p.oid = 'public.sync_recovery_wrappers_current_root()'::regprocedure
                AND a.grantee = 0) THEN
    RAISE EXCEPTION 'current-root trigger EXECUTE leaked to PUBLIC';
  END IF;
  -- The delete policy did not change (§12.4): owner only, and only a row with a
  -- newer sibling that is itself at least 7 days old. Still three policies
  -- (select, insert, delete) and none for UPDATE.
  IF (SELECT pg_get_expr(polqual, polrelid) FROM pg_policy
       WHERE polrelid = 'public.sync_recovery_wrappers'::regclass
         AND polname = 'sync_recovery_wrappers_delete_superseded' AND polcmd = 'd')
     IS DISTINCT FROM (SELECT pg_get_expr(polqual, polrelid) FROM pg_policy
       WHERE polrelid = 'public.sync_recovery_wrappers'::regclass AND polcmd = 'd' AND polpermissive)
     OR COALESCE((SELECT position('7 days' IN pg_get_expr(polqual, polrelid)) FROM pg_policy
       WHERE polrelid = 'public.sync_recovery_wrappers'::regclass AND polcmd = 'd' AND polpermissive), 0) = 0
     OR COALESCE((SELECT position('amr' IN pg_get_expr(polqual, polrelid)) FROM pg_policy
       WHERE polrelid = 'public.sync_recovery_wrappers'::regclass AND polcmd = 'd' AND polpermissive), 1) <> 0 THEN
    RAISE EXCEPTION 'delete policy missing or changed';
  END IF;
  IF (SELECT array_agg(polcmd::text ORDER BY polcmd::text) FROM pg_policy
       WHERE polrelid = 'public.sync_recovery_wrappers'::regclass AND polpermissive)
     IS DISTINCT FROM ARRAY['a', 'd', 'r'] THEN
    RAISE EXCEPTION 'sync_recovery_wrappers must have exactly a select, an insert and a delete policy';
  END IF;
  -- L2-223: besides them only the restrictive stop switch of sync, which can only
  -- narrow (service_stop_contract.sql checks its expression); L2-124: and the
  -- restrictive sign-in rule (final_rights_contract.sql lists its expression),
  -- and the restrictive delete rules that keep the wrappers below a start over
  -- and, after a take-back, the ones of the roots of the start over.
  IF (SELECT array_agg(polname || ' ' || polcmd::text ORDER BY polname) FROM pg_policy
       WHERE polrelid = 'public.sync_recovery_wrappers'::regclass AND NOT polpermissive)
     IS DISTINCT FROM ARRAY['sync_recovery_wrappers_keep_after_take_back d',
                         'sync_recovery_wrappers_keep_before_restart d', 'sync_sign_in *', 'sync_stop *'] THEN
    RAISE EXCEPTION 'sync_recovery_wrappers must have no restrictive policy but sync_sign_in, sync_stop and the keep rules';
  END IF;
END
$catalog$;
\echo 'PASS CATALOG (D4): guard is invoker, empty search_path, EXECUTE closed; rule inline; delete policy unchanged'

-- -------------------------------------------------------------- FIXTURES
-- b1 the attacked account (S1, S6); b2 a K2 then K4 account (S5, S7); b3 holds a
-- legacy generation without a verifier (K3); b4 gets a full table; b5 and b6
-- are used from anonymous sessions; b7 never holds a row (S8 at generation 1).
INSERT INTO auth.users(id) VALUES
  ('92140000-0000-0000-0000-0000000000b1'),
  ('92140000-0000-0000-0000-0000000000b2'),
  ('92140000-0000-0000-0000-0000000000b3'),
  ('92140000-0000-0000-0000-0000000000b4'),
  ('92140000-0000-0000-0000-0000000000b5'),
  ('92140000-0000-0000-0000-0000000000b6'),
  ('92140000-0000-0000-0000-0000000000b7');
INSERT INTO auth.sessions (id, user_id) SELECT u.id, u.id FROM auth.users u ON CONFLICT (id) DO NOTHING;
-- The guard (correctly) refuses to create a row without a verifier, so the
-- legacy fixture is written with triggers bypassed (superuser, rolled back).
SET LOCAL session_replication_role = replica;
INSERT INTO public.sync_recovery_wrappers(user_id, generation, key_version, wrapper_version, locator_b64, wrapper_b64)
  VALUES ('92140000-0000-0000-0000-0000000000b3', 1, 1, 1, repeat('L', 22), 'eA==');
SET LOCAL session_replication_role = origin;

-- ------------------------------------- S5 + S7: K2 and K4 cells (account b2)
SET LOCAL ROLE authenticated;
DO $k2_k4$
DECLARE
  u uuid := '92140000-0000-0000-0000-0000000000b2'; n integer;
  v1 text := _su_probe.verifier('b2-1'); v2 text := _su_probe.verifier('b2-2');
BEGIN
  -- K2, no step-up: no proof → LS401; a proof (well-formed or not) → 22023.
  PERFORM _su_probe.stale(u);
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(1, v1)), 'LS401');
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(1, v1, _su_probe.proof('b2-1'))), '22023');
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(1, v1, 'short')), '22023');
  -- K2, step-up: a proof is still 22023 (step-up does not make it meaningful);
  -- no proof → accepted.
  PERFORM _su_probe.fresh(u);
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(1, v1, _su_probe.proof('b2-1'))), '22023');
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(1, v1, '')), '22023');
  SELECT count(*) INTO n FROM public.sync_recovery_wrappers;
  IF n <> 0 THEN RAISE EXCEPTION 'K2: a refused first generation left % row(s)', n; END IF;
  PERFORM _su_probe.ok(_su_probe.ins(_su_probe.tuple(1, v1)));

  -- K4, no step-up: no proof → LS401; wrong or malformed proof → 28000; the
  -- right proof → accepted (step-up is not asked for).
  PERFORM _su_probe.stale(u);
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(2, v2)), 'LS401');
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(2, v2, _su_probe.proof('wrong'))), '28000');
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(2, v2, 'short')), '28000');
  PERFORM _su_probe.would_accept(_su_probe.ins(_su_probe.tuple(2, v2, _su_probe.proof('b2-1'))));
  -- ... also with no amr claim at all.
  PERFORM _su_probe.login(u, NULL);
  PERFORM _su_probe.would_accept(_su_probe.ins(_su_probe.tuple(2, v2, _su_probe.proof('b2-1'))));
  -- K4, step-up: a wrong or malformed proof is NOT rescued (28000); no proof →
  -- accepted; the right proof → accepted.
  PERFORM _su_probe.fresh(u);
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(2, v2, _su_probe.proof('wrong'))), '28000');
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(2, v2, '')), '28000');
  PERFORM _su_probe.would_accept(_su_probe.ins(_su_probe.tuple(2, v2)));
  PERFORM _su_probe.would_accept(_su_probe.ins(_su_probe.tuple(2, v2, _su_probe.proof('b2-1'))));
  -- Order: verifier-required and the sequence rule answer before identity, so a
  -- caller without step-up sees their codes, not LS401.
  PERFORM _su_probe.stale(u);
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(2, NULL)), '22023');
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(3, v2)), '55000');
  SELECT count(*) INTO n FROM public.sync_recovery_wrappers;
  IF n <> 1 THEN RAISE EXCEPTION 'K4: probes changed the row count (% rows)', n; END IF;
END
$k2_k4$;
\echo 'PASS S5 (first generation) + S7 K2/K4 cells: LS401 without step-up, 22023 / 28000 for a proof with or without it, right proof needs no step-up'

-- ----------------------------------------- S5 + S7: K3 cells (account b3)
DO $k3$
DECLARE
  u uuid := '92140000-0000-0000-0000-0000000000b3'; n integer;
  v2 text := _su_probe.verifier('b3-2');
BEGIN
  -- Predecessor without a verifier, no step-up: no proof → LS401; proof → 22023.
  PERFORM _su_probe.stale(u);
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(2, v2)), 'LS401');
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(2, v2, _su_probe.proof('b3-1'))), '22023');
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(2, v2, 'short')), '22023');
  PERFORM _su_probe.fresh(u);
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(2, v2, _su_probe.proof('b3-1'))), '22023');
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(2, v2, '')), '22023');
  SELECT count(*) INTO n FROM public.sync_recovery_wrappers;
  IF n <> 1 THEN RAISE EXCEPTION 'K3: probes changed the row count (% rows)', n; END IF;
END
$k3$;
-- S8 on the K3 account (generation 2 after the legacy row), before its chain starts.
SELECT _su_probe.s8('92140000-0000-0000-0000-0000000000b3', 2);
DO $k3_accept$
DECLARE u uuid := '92140000-0000-0000-0000-0000000000b3';
BEGIN
  -- Step-up, no proof: the chain starts on top of the legacy row, and is proved
  -- from then on without step-up.
  PERFORM _su_probe.fresh(u);
  PERFORM _su_probe.ok(_su_probe.ins(_su_probe.tuple(2, _su_probe.verifier('b3-2'))));
  PERFORM _su_probe.stale(u);
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(3, _su_probe.verifier('b3-3'))), 'LS401');
  PERFORM _su_probe.ok(_su_probe.ins(_su_probe.tuple(3, _su_probe.verifier('b3-3'), _su_probe.proof('b3-2'))));
END
$k3_accept$;
\echo 'PASS S5 (legacy predecessor) + S7 K3 cells: LS401 without step-up, proof 22023, chain starts by step-up'

-- --------------------------------------------- S8: the rule on K4 and K2
SELECT _su_probe.s8('92140000-0000-0000-0000-0000000000b2', 2);
SELECT _su_probe.s8('92140000-0000-0000-0000-0000000000b7', 1);
RESET ROLE;
DO $s8_kept_nothing$
BEGIN
  IF (SELECT count(*) FROM public.sync_recovery_wrappers
       WHERE user_id IN ('92140000-0000-0000-0000-0000000000b2', '92140000-0000-0000-0000-0000000000b7')) <> 1 THEN
    RAISE EXCEPTION 'S8 probes kept a row';
  END IF;
END
$s8_kept_nothing$;
\echo 'PASS S8 (K2, K3, K4): unreadable amr shapes, uncounted methods (token_refresh, anonymous, ...), 601 s → LS401 without an error; 600 s and each allowed method accepted'

-- ------------------------------------------------- S1: the attack (account b1)
SET LOCAL ROLE authenticated;
DO $s1_setup$
DECLARE u uuid := '92140000-0000-0000-0000-0000000000b1';
BEGIN
  -- The real user sets the recovery kit up right after signing in.
  PERFORM _su_probe.fresh(u);
  PERFORM _su_probe.ok(_su_probe.ins(_su_probe.tuple(1, _su_probe.verifier('b1-1'))));
END
$s1_setup$;
RESET ROLE;
CREATE FUNCTION _su_probe.s1_attack() RETURNS void LANGUAGE plpgsql AS $f$
DECLARE
  u uuid := '92140000-0000-0000-0000-0000000000b1'; g integer; a jsonb; n integer;
BEGIN
  -- A stolen session token: whatever its claims say, the last real sign-in is
  -- not recent. Seen as: 11 minutes old, two days old, no amr, a refresh entry
  -- on top of the old sign-in.
  FOREACH a IN ARRAY ARRAY[
    _su_probe.amr('password', 660), _su_probe.amr('password', 172800), 'null'::jsonb,
    jsonb_build_array(_su_probe.e('token_refresh', 5), _su_probe.e('password', 172800))]
  LOOP
    PERFORM _su_probe.login(u, a);
    -- Generation 2 with a verifier of the attacker's own, no proof: LS401, tried
    -- as often as the 7 generations the attack needs.
    FOR g IN 2..8 LOOP
      PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(2, _su_probe.verifier('evil-' || g))), 'LS401');
    END LOOP;
    -- Generations 3..8 are not "the next one" as long as 2 is not in: 55000.
    FOR g IN 3..8 LOOP
      PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(g, _su_probe.verifier('evil-' || g))), '55000');
    END LOOP;
    -- With a guessed proof, or the proof of its own new verifier: 28000.
    PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(2, _su_probe.verifier('evil-2'), _su_probe.proof('guess'))), '28000');
    PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(2, _su_probe.verifier('evil-2'), _su_probe.proof('evil-2'))), '28000');
  END LOOP;
  SELECT count(*) INTO n FROM public.sync_recovery_wrappers;
  IF n <> 1 THEN RAISE EXCEPTION 'S1: the attack changed the row count (% rows)', n; END IF;
END
$f$;
GRANT EXECUTE ON FUNCTION _su_probe.s1_attack() TO authenticated;
SET LOCAL ROLE authenticated;
SELECT _su_probe.s1_attack();
-- The same attack when the newest generation is older than 7 days (there is no
-- age-based acceptance of a proofless row). The table is immutable with
-- triggers on, so the fixture ages the row with them bypassed (superuser).
RESET ROLE;
SET LOCAL session_replication_role = replica;
UPDATE public.sync_recovery_wrappers SET created_at = now() - interval '8 days'
 WHERE user_id = '92140000-0000-0000-0000-0000000000b1' AND generation = 1;
SET LOCAL session_replication_role = origin;
SET LOCAL ROLE authenticated;
SELECT _su_probe.s1_attack();
DO $s1_real_user$
DECLARE u uuid := '92140000-0000-0000-0000-0000000000b1'; s record;
BEGIN
  -- The real user's device has not signed in for days either, but it holds the
  -- proof: generation 2 is accepted, and the proof is not stored.
  PERFORM _su_probe.login(u, _su_probe.amr('password', 172800));
  PERFORM _su_probe.ok(_su_probe.ins(_su_probe.tuple(2, _su_probe.verifier('b1-2'), _su_probe.proof('b1-1'))));
  SELECT * INTO s FROM public.sync_recovery_wrappers WHERE generation = 2;
  IF s.rotation_proof_b64 IS NOT NULL OR s.rotation_verifier_b64 IS DISTINCT FROM _su_probe.verifier('b1-2') THEN
    RAISE EXCEPTION 'S1: the proof is stored, or the verifier is not stored as sent';
  END IF;
END
$s1_real_user$;
\echo 'PASS S1 (attack): a stale token adds nothing (LS401; 28000 with a wrong proof), also on a generation older than 7 days; the real proof is accepted'

-- ------------------------------ S6: the delete policy did not change (b1)
-- b1 holds generation 1 and the real newest generation 2; both are aged 8 days
-- here, so generation 1 is an aged-out superseded row that its owner could
-- always delete, and generation 2 is the one the attack aims at.
RESET ROLE;
SET LOCAL session_replication_role = replica;
UPDATE public.sync_recovery_wrappers SET created_at = now() - interval '8 days'
 WHERE user_id = '92140000-0000-0000-0000-0000000000b1';
SET LOCAL session_replication_role = origin;
SET LOCAL ROLE authenticated;
DO $s6$
DECLARE u uuid := '92140000-0000-0000-0000-0000000000b1'; n integer; g integer[];
BEGIN
  -- The attacker's token is FRESH (stolen within ten minutes of a real sign-in;
  -- residual risk §12.5): step-up lets it add generation 3 with its own verifier.
  PERFORM _su_probe.fresh(u);
  PERFORM _su_probe.ok(_su_probe.ins(_su_probe.tuple(3, _su_probe.verifier('evil-3'))));
  -- It cannot delete the real generation 2 (its only newer sibling was created
  -- in this transaction, so it is seconds old) nor its own generation 3 (the newest is never deletable).
  DELETE FROM public.sync_recovery_wrappers WHERE generation = 2;
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 0 THEN RAISE EXCEPTION 'S6: the real newest generation was deleted (% rows)', n; END IF;
  DELETE FROM public.sync_recovery_wrappers WHERE generation = 3;
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 0 THEN RAISE EXCEPTION 'S6: the newest generation was deleted (% rows)', n; END IF;
  -- A blind DELETE removes exactly generation 1, which was deletable before the
  -- attack as well (positive control: the policy still deletes what it always did).
  DELETE FROM public.sync_recovery_wrappers;
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 1 THEN RAISE EXCEPTION 'S6: blind DELETE removed % row(s), expected 1 (generation 1)', n; END IF;
  SELECT array_agg(generation ORDER BY generation) INTO g FROM public.sync_recovery_wrappers;
  IF g IS DISTINCT FROM ARRAY[2, 3] THEN RAISE EXCEPTION 'S6: generations 2 and 3 must survive, got %', g; END IF;

  -- The real user, with the proof of generation 2, is now refused (the
  -- predecessor is the attacker's row): 28000. Signing in again wins the chain
  -- back without a proof (§12.4: the holder of the credential wins).
  PERFORM _su_probe.stale(u);
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(4, _su_probe.verifier('b1-4'), _su_probe.proof('b1-2'))), '28000');
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(4, _su_probe.verifier('b1-4'))), 'LS401');
  PERFORM _su_probe.fresh(u);
  PERFORM _su_probe.ok(_su_probe.ins(_su_probe.tuple(4, _su_probe.verifier('b1-4'))));
  -- Still nothing of 2..4 is deletable: every newer sibling is only seconds old (this transaction).
  DELETE FROM public.sync_recovery_wrappers;
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 0 THEN RAISE EXCEPTION 'S6: rows superseded only by fresh rows were deleted (%)', n; END IF;
END
$s6$;
\echo 'PASS S6 (delete policy unchanged): a fresh-token attacker adds a generation by step-up but cannot delete the real newest one; the owner wins the chain back by signing in'

-- ------------------------------------ S7: a full table (account b4), cap LAST
DO $cap$
DECLARE u uuid := '92140000-0000-0000-0000-0000000000b4'; g integer; n integer;
  v9 text := _su_probe.verifier('b4-9');
BEGIN
  PERFORM _su_probe.fresh(u);
  PERFORM _su_probe.ok(_su_probe.ins(_su_probe.tuple(1, _su_probe.verifier('b4-1'))));
  PERFORM _su_probe.stale(u);
  FOR g IN 2..8 LOOP
    PERFORM _su_probe.ok(_su_probe.ins(_su_probe.tuple(g, _su_probe.verifier('b4-' || g), _su_probe.proof('b4-' || (g - 1)))));
  END LOOP;
  -- 8 rows, no step-up: no proof → LS401 (NOT 54000); wrong or malformed proof →
  -- 28000; no verifier → 22023; wrong generation → 55000.
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(9, v9)), 'LS401');
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(9, v9, _su_probe.proof('wrong'))), '28000');
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(9, v9, 'short')), '28000');
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(9, NULL)), '22023');
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(10, v9)), '55000');
  -- 8 rows, right proof (no step-up) → 54000: only a caller that passed
  -- identity learns that the table is full.
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(9, v9, _su_probe.proof('b4-8'))), '54000');
  -- 8 rows, step-up: no proof → 54000; a wrong proof is still 28000.
  PERFORM _su_probe.fresh(u);
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(9, v9)), '54000');
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(9, v9, _su_probe.proof('wrong'))), '28000');
  -- 8 rows, anonymous session with the right proof → LS401 (4b before the cap).
  PERFORM _su_probe.login(u, _su_probe.amr('password', 300), '{"is_anonymous":true}');
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(9, v9, _su_probe.proof('b4-8'))), 'LS401');
  -- L2-124: an anonymous sign-in reads nothing either; count as the owner.
  PERFORM _su_probe.fresh(u);
  SELECT count(*) INTO n FROM public.sync_recovery_wrappers;
  IF n <> 8 THEN RAISE EXCEPTION 'cap: account b4 must hold 8 rows, holds %', n; END IF;
END
$cap$;
\echo 'PASS S7 (full table): no step-up → LS401, wrong proof → 28000, and only step-up or the right proof reaches 54000'

-- --------------------------------------- ANON (§13.1): accounts b5 and b6
DO $anon$
DECLARE
  u5 uuid := '92140000-0000-0000-0000-0000000000b5';
  u6 uuid := '92140000-0000-0000-0000-0000000000b6';
  anon jsonb := '{"is_anonymous":true}'; n integer;
  v2 text := _su_probe.verifier('b5-2');
BEGIN
  -- b5 has a proved chain (generation 1 written from a signed-in session).
  PERFORM _su_probe.fresh(u5);
  PERFORM _su_probe.ok(_su_probe.ins(_su_probe.tuple(1, _su_probe.verifier('b5-1'))));
  -- From an anonymous session, with a fresh ALLOWED sign-in method in amr:
  --   the RIGHT proof                → LS401 (not accepted, not 28000)
  --   a wrong or malformed proof     → LS401 (4b answers before identity)
  --   no proof                       → LS401
  --   a wrong generation             → LS401 (4b answers before the sequence rule)
  --   no verifier                    → 22023 (K1 answers before 4b)
  PERFORM _su_probe.login(u5, _su_probe.amr('password', 300), anon);
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(2, v2, _su_probe.proof('b5-1'))), 'LS401');
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(2, v2, _su_probe.proof('wrong'))), 'LS401');
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(2, v2, 'short')), 'LS401');
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(2, v2)), 'LS401');
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(7, v2, _su_probe.proof('b5-1'))), 'LS401');
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(2, NULL, _su_probe.proof('b5-1'))), '22023');
  -- The usual anonymous token (only the anonymous method in amr), right proof.
  PERFORM _su_probe.login(u5, _su_probe.amr('anonymous', 60), anon);
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(2, v2, _su_probe.proof('b5-1'))), 'LS401');
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(2, v2)), 'LS401');
  -- The same right proof from a session that is not anonymous is accepted, so
  -- the refusals above were the anonymous rule and nothing else.
  PERFORM _su_probe.stale(u5);
  PERFORM _su_probe.ok(_su_probe.ins(_su_probe.tuple(2, v2, _su_probe.proof('b5-1'))));

  -- b6 has no row: an anonymous session cannot start the chain (first
  -- generation), with a fresh allowed method, with the anonymous method only,
  -- and with a proof (LS401, not K2's 22023).
  PERFORM _su_probe.login(u6, _su_probe.amr('password', 300), anon);
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(1, _su_probe.verifier('b6-1'))), 'LS401');
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(1, _su_probe.verifier('b6-1'), _su_probe.proof('b6-0'))), 'LS401');
  PERFORM _su_probe.login(u6, _su_probe.amr('anonymous', 60), anon);
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(1, _su_probe.verifier('b6-1'))), 'LS401');
  -- After linking, is_anonymous is false but amr may still hold only the
  -- anonymous method: no step-up (the client asks for a new sign-in).
  PERFORM _su_probe.login(u6, _su_probe.amr('anonymous', 60), '{"is_anonymous":false}');
  PERFORM _su_probe.denied(_su_probe.ins(_su_probe.tuple(1, _su_probe.verifier('b6-1'))), 'LS401');
  -- is_anonymous as text or missing decides nothing: a fresh allowed sign-in
  -- starts the chain.
  PERFORM _su_probe.login(u6, _su_probe.amr('password', 300), '{"is_anonymous":"true"}');
  PERFORM _su_probe.would_accept(_su_probe.ins(_su_probe.tuple(1, _su_probe.verifier('b6-1'))));
  PERFORM _su_probe.login(u6, _su_probe.amr('password', 300));
  PERFORM _su_probe.ok(_su_probe.ins(_su_probe.tuple(1, _su_probe.verifier('b6-1'))));
END
$anon$;
\echo 'PASS ANON (13.1): an anonymous session writes nothing (LS401), right proof included; a missing or non-boolean is_anonymous decides nothing'

-- ----------------------------------------- claims that are not JSON at all
-- PostgREST only ever sets request.jwt.claims from a verified JWT; if it were
-- not JSON, auth.jwt() fails and the insert is refused (nothing is written).
SELECT set_config('request.jwt.claims', 'not json', true);
SELECT _su_probe.denied(_su_probe.ins(_su_probe.tuple(1, _su_probe.verifier('b7-1'), NULL,
  '92140000-0000-0000-0000-0000000000b7')), '22P02');
RESET ROLE;

-- ------------------------------------------------------------ END STATE
-- Superuser view: no row holds a proof; each account holds exactly what the
-- blocks above kept (b1: 2..4, b2: 1, b3: 1..3, b4: 1..8, b5: 1..2, b6: 1, b7: none).
DO $end_state$
DECLARE n integer; got text;
BEGIN
  SELECT count(*) INTO n FROM public.sync_recovery_wrappers WHERE rotation_proof_b64 IS NOT NULL;
  IF n <> 0 THEN RAISE EXCEPTION '% row(s) store a proof', n; END IF;
  SELECT string_agg(right(u::text, 2) || ':' || c, ' ' ORDER BY u) INTO got FROM (
    SELECT user_id u, count(*) c FROM public.sync_recovery_wrappers
     WHERE user_id::text LIKE '92140000-%' GROUP BY user_id) t;
  IF got IS DISTINCT FROM 'b1:3 b2:1 b3:3 b4:8 b5:2 b6:1' THEN
    RAISE EXCEPTION 'unexpected end state: %', got;
  END IF;
END
$end_state$;
\echo 'PASS END STATE: no stored row holds a proof; refused and rolled-back probes kept nothing'
SELECT 'COUNT refused=' || (nextval('_su_probe.n_refused') - 1)
    || ' accepted=' || (nextval('_su_probe.n_accepted') - 1) AS probes;
ROLLBACK;
