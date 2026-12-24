-- LIFE-213 D3: contract for the proof branch of sync_recovery_wrappers_guard
-- (20261216900000_sync_recovery_guard_d3_proof.sql). Design note §8 S2, §12.3
-- decision table (proof cells of S7), §10 P2-5.
-- Synthetic LOCAL disposable replay only. Never production. The whole file runs
-- in one transaction that ends in ROLLBACK, so it leaves nothing behind.
--
-- What is measured:
--   KAT    - the verifier formula against two pairs computed outside Postgres.
--   K2     - first generation: any proof is refused (22023).
--   K3     - predecessor without a verifier (row written before LIFE-213): any
--            proof is refused (22023).
--   K4     - predecessor with a verifier: the right proof is accepted; a wrong,
--            spent, foreign or malformed one is 28000.
--   ORDER  - verifier-required (22023) and sequence (55000) answer before the
--            proof; the cap (54000) answers after it.
--   ZERO-KNOWLEDGE - no stored row ever holds a proof; no error text repeats it;
--            a refused insert does not spend it.
-- Every negative assertion checks the EXACT SQLSTATE.
-- All values below are synthetic test values derived from fixed labels.
\set ON_ERROR_STOP on
BEGIN;

CREATE SCHEMA _sp_probe;
CREATE SEQUENCE _sp_probe.loc_seq;

-- base64url without padding.
CREATE FUNCTION _sp_probe.b64url(p bytea) RETURNS text LANGUAGE sql IMMUTABLE AS $f$
  SELECT rtrim(translate(encode(p, 'base64'), '+/', '-_'), '=')
$f$;
-- 32 test bytes standing in for a rotation proof value (the client derives the
-- real one from the recovery kit with HKDF; the server never sees how).
CREATE FUNCTION _sp_probe.ps(p_label text) RETURNS bytea LANGUAGE sql IMMUTABLE AS $f$
  SELECT sha256(convert_to('sp-probe:' || p_label, 'UTF8'))
$f$;
CREATE FUNCTION _sp_probe.proof(p_label text) RETURNS text LANGUAGE sql IMMUTABLE AS $f$
  SELECT _sp_probe.b64url(_sp_probe.ps(p_label))
$f$;
CREATE FUNCTION _sp_probe.verifier_of(p bytea) RETURNS text LANGUAGE sql IMMUTABLE AS $f$
  SELECT _sp_probe.b64url(sha256(convert_to('lifeos.option-c.rotation-verifier.v1', 'UTF8') || '\x00'::bytea || p))
$f$;
CREATE FUNCTION _sp_probe.verifier(p_label text) RETURNS text LANGUAGE sql IMMUTABLE AS $f$
  SELECT _sp_probe.verifier_of(_sp_probe.ps(p_label))
$f$;

-- One VALUES tuple; the locator is unique unless one is given.
CREATE FUNCTION _sp_probe.tuple(p_gen integer, p_verifier text, p_proof text DEFAULT NULL,
                                p_user uuid DEFAULT NULL, p_locator text DEFAULT NULL,
                                p_wrapper text DEFAULT 'eA==') RETURNS text
LANGUAGE sql AS $f$
  SELECT format('(%L,%s,1,1,%L,%L,%L,%L)', COALESCE(p_user, auth.uid()), p_gen,
                COALESCE(p_locator, 'loc' || lpad(nextval('_sp_probe.loc_seq')::text, 19, '0')),
                p_wrapper, p_verifier, p_proof)
$f$;
CREATE FUNCTION _sp_probe.ins(VARIADIC p_tuples text[]) RETURNS text LANGUAGE sql AS $f$
  SELECT 'INSERT INTO public.sync_recovery_wrappers(user_id,generation,key_version,wrapper_version,'
      || 'locator_b64,wrapper_b64,rotation_verifier_b64,rotation_proof_b64) VALUES '
      || array_to_string(p_tuples, ', ')
$f$;
CREATE FUNCTION _sp_probe.ok(p_sql text) RETURNS void LANGUAGE plpgsql AS $f$
BEGIN
  EXECUTE p_sql;
END
$f$;
-- Exact SQLSTATE; with p_forbidden, the error message, detail and hint must not
-- repeat that text (the proof never comes back to the caller).
CREATE FUNCTION _sp_probe.denied(p_sql text, p_state text, p_forbidden text DEFAULT NULL) RETURNS void
LANGUAGE plpgsql AS $f$
DECLARE m text; d text; h text;
BEGIN
  BEGIN
    EXECUTE p_sql;
  EXCEPTION WHEN OTHERS THEN
    GET STACKED DIAGNOSTICS m = MESSAGE_TEXT, d = PG_EXCEPTION_DETAIL, h = PG_EXCEPTION_HINT;
    IF SQLSTATE <> p_state THEN
      RAISE EXCEPTION 'expected SQLSTATE % but got % (%): %', p_state, SQLSTATE, m, p_sql;
    END IF;
    -- (values shorter than 8 characters, such as '' or a blank, are not looked
    -- for: they would match ordinary words of the message)
    IF length(p_forbidden) >= 8 AND position(p_forbidden IN concat_ws(' ', m, d, h)) > 0 THEN
      RAISE EXCEPTION 'the error text of SQLSTATE % repeats the proof', p_state;
    END IF;
    RETURN;
  END;
  RAISE EXCEPTION 'statement unexpectedly succeeded: %', p_sql;
END
$f$;
-- The claims of a signed-in user (set like PostgREST does, for this transaction).
-- LIFE-213 D4: by default the last real sign-in is two days old, so every proof
-- cell in this file is measured WITHOUT step-up (the right proof needs none; a
-- wrong one is not rescued). p_recent = a password sign-in 5 minutes ago, used
-- only where a row is inserted without a proof.
CREATE FUNCTION _sp_probe.login(p_user uuid, p_recent boolean DEFAULT false) RETURNS void LANGUAGE sql AS $f$
  SELECT set_config('request.jwt.claims',
    jsonb_build_object('sub', p_user, 'role', 'authenticated', 'session_id', p_user,
      'amr', jsonb_build_array(jsonb_build_object('method', 'password',
        'timestamp', floor(extract(epoch FROM now()))::bigint
                     - CASE WHEN p_recent THEN 300 ELSE 172800 END)))::text, true)
$f$;
GRANT USAGE ON SCHEMA _sp_probe TO authenticated;
GRANT USAGE ON SEQUENCE _sp_probe.loc_seq TO authenticated;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA _sp_probe TO authenticated;

-- ------------------------------------------------------------------- KAT
-- Both pairs were computed outside Postgres (SHA-256 of the label, a zero byte
-- and the 32 bytes; base64url without padding), so the helper above and the
-- guard are held to the design's formula, not to each other.
DO $kat$
BEGIN
  IF _sp_probe.b64url('\x000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f'::bytea)
       <> 'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8'
     OR _sp_probe.verifier_of('\x000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f'::bytea)
       <> 'a-JzinMOVfsbIbYAeEGWtOQh0MMXw1ps3Q67Z8i_MK4' THEN
    RAISE EXCEPTION 'known-answer pair 1 does not hold';
  END IF;
  IF _sp_probe.b64url('\x16bf50251c50919fc93e4dc56e1668ae6017cae8e3f59672d621b0f82d1a926e'::bytea)
       <> 'Fr9QJRxQkZ_JPk3FbhZormAXyujj9ZZy1iGw-C0akm4'
     OR _sp_probe.verifier_of('\x16bf50251c50919fc93e4dc56e1668ae6017cae8e3f59672d621b0f82d1a926e'::bytea)
       <> 'NTgMDVd0mvVy8vmlkEW_oKe4qP7s1-DYaMWxT4XL-0k' THEN
    RAISE EXCEPTION 'known-answer pair 2 does not hold';
  END IF;
END
$kat$;
\echo 'PASS KAT: the verifier formula matches two pairs computed outside Postgres'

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
  -- The proof variable is never interpolated into a RAISE.
  IF f.prosrc ~* 'raise[^;]*v_proof' THEN
    RAISE EXCEPTION 'guard raises with the proof in its text';
  END IF;
  -- The per-account lock is taken before the first read of the table (no
  -- single-transaction file can run two rotations at once, so the order of the
  -- source is what is pinned here).
  IF position('pg_advisory_xact_lock' IN f.prosrc) = 0
     OR position('pg_advisory_xact_lock' IN f.prosrc) > position('from public.sync_recovery_wrappers' IN f.prosrc) THEN
    RAISE EXCEPTION 'guard reads the table before taking the per-account lock';
  END IF;
  -- Still the one row trigger, enabled, before INSERT OR UPDATE.
  IF (SELECT count(*) FROM pg_trigger t
       WHERE t.tgrelid = 'public.sync_recovery_wrappers'::regclass AND NOT t.tgisinternal
         AND t.tgfoid = f.oid AND t.tgenabled = 'O'
         AND pg_get_triggerdef(t.oid) LIKE '%BEFORE INSERT OR UPDATE%FOR EACH ROW%') <> 1 THEN
    RAISE EXCEPTION 'guard trigger missing, disabled or changed';
  END IF;
END
$catalog$;
\echo 'PASS CATALOG (D3): guard is invoker, empty search_path, EXECUTE closed, trigger in place'

-- -------------------------------------------------------------- FIXTURES
INSERT INTO auth.users(id) VALUES
  ('92130000-0000-0000-0000-0000000000a1'),
  ('92130000-0000-0000-0000-0000000000a2'),
  ('92130000-0000-0000-0000-0000000000a3');
INSERT INTO auth.sessions (id, user_id) SELECT u.id, u.id FROM auth.users u ON CONFLICT (id) DO NOTHING;
-- User C holds one generation written before LIFE-213: no verifier. The guard
-- (correctly) refuses to create such a row now, so the fixture is written with
-- triggers bypassed (superuser, rolled back at the end).
SET LOCAL session_replication_role = replica;
INSERT INTO public.sync_recovery_wrappers(user_id, generation, key_version, wrapper_version, locator_b64, wrapper_b64)
  VALUES ('92130000-0000-0000-0000-0000000000a3', 1, 1, 1, repeat('L', 22), 'eA==');
SET LOCAL session_replication_role = origin;

-- ------------------------------------------------- user A: K2, K4, order
SET LOCAL ROLE authenticated;
SELECT _sp_probe.login('92130000-0000-0000-0000-0000000000a1');
DO $user_a$
DECLARE
  n integer; s record; bad text; loc2 text;
  p2 text := _sp_probe.proof('a2');  -- right proof for generation 3
BEGIN
  -- K2 (no row yet): a proof means nothing for the first generation → 22023,
  -- well-formed or not, even the one matching the verifier being inserted.
  FOREACH bad IN ARRAY ARRAY[_sp_probe.proof('a0'), _sp_probe.proof('a1'), '', 'short', repeat('!', 43)] LOOP
    PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(1, _sp_probe.verifier('a1'), bad)), '22023', bad);
  END LOOP;
  SELECT count(*) INTO n FROM public.sync_recovery_wrappers;
  IF n <> 0 THEN RAISE EXCEPTION 'K2: a refused first generation left % row(s)', n; END IF;
  -- First generation without a proof: D4 asks for step-up (LS401 without it).
  PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(1, _sp_probe.verifier('a1'))), 'LS401');
  PERFORM _sp_probe.login(auth.uid(), true);
  PERFORM _sp_probe.ok(_sp_probe.ins(_sp_probe.tuple(1, _sp_probe.verifier('a1'))));
  PERFORM _sp_probe.login(auth.uid());

  -- K4, right proof: generation 2 proves generation 1.
  PERFORM _sp_probe.ok(_sp_probe.ins(_sp_probe.tuple(2, _sp_probe.verifier('a2'), _sp_probe.proof('a1'))));
  SELECT * INTO s FROM public.sync_recovery_wrappers WHERE generation = 2;
  IF s.rotation_proof_b64 IS NOT NULL OR s.rotation_verifier_b64 IS DISTINCT FROM _sp_probe.verifier('a2') THEN
    RAISE EXCEPTION 'K4: the proof is stored, or the verifier is not stored as sent';
  END IF;
  loc2 := s.locator_b64;

  -- K4, wrong proof (28000), each a well-formed 43-char value:
  --   a random one; the SPENT proof of generation 1; the new row's own proof
  --   value (a3); another account's (b2, and pair 2 that user B's chain starts
  --   with); the stored verifiers themselves (what a reader of the table has);
  --   the right proof in another letter case.
  FOREACH bad IN ARRAY ARRAY[
    _sp_probe.proof('zz'), _sp_probe.proof('a1'), _sp_probe.proof('a3'),
    _sp_probe.proof('b2'), 'Fr9QJRxQkZ_JPk3FbhZormAXyujj9ZZy1iGw-C0akm4',
    _sp_probe.verifier('a2'), _sp_probe.verifier('a1'), upper(p2)]
  LOOP
    PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(3, _sp_probe.verifier('a3'), bad)), '28000', bad);
  END LOOP;
  -- K4, malformed proof (28000, never a decode error): empty, blank, 42 and 44
  -- chars, the right value with '=' padding, with a trailing newline, with a
  -- leading blank, the standard-base64 letters '+' and '/', '=' in the middle, a
  -- non-ASCII letter, punctuation, a very long value.
  FOREACH bad IN ARRAY ARRAY[
    '', ' ', left(p2, 42), p2 || 'A', p2 || '=', p2 || E'\n', ' ' || left(p2, 42),
    left(p2, 42) || '+', left(p2, 42) || '/', left(p2, 21) || '=' || right(p2, 21),
    left(p2, 42) || 'é', repeat('!', 43), repeat('A', 4096)]
  LOOP
    PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(3, _sp_probe.verifier('a3'), bad)), '28000', bad);
  END LOOP;
  SELECT count(*) INTO n FROM public.sync_recovery_wrappers;
  IF n <> 2 THEN RAISE EXCEPTION 'K4: a refused proof left a row behind (% rows)', n; END IF;

  -- ORDER: verifier-required and the sequence rule answer before the proof (a
  -- wrong proof never turns their code into 28000). The third probe replays the
  -- accepted rotation of generation 2 with its once-right proof.
  PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(3, NULL, _sp_probe.proof('zz'))), '22023', _sp_probe.proof('zz'));
  PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(4, _sp_probe.verifier('a4'), _sp_probe.proof('zz'))), '55000');
  PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(2, _sp_probe.verifier('a2'), _sp_probe.proof('a1'))), '55000');
  -- The right proof followed by a rule that fails later: that rule's code, the
  -- proof in no error text (the 23514 detail prints the failing row), and the
  -- proof is NOT spent by the refused insert.
  PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(3, _sp_probe.verifier('a3'), p2, NULL, loc2)), '23505', p2);
  PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(3, _sp_probe.verifier('a3'), p2, NULL, NULL, 'not base64 !')), '23514', p2);
  PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(3, repeat('v', 42), p2)), '23514', p2);
  PERFORM _sp_probe.ok(_sp_probe.ins(_sp_probe.tuple(3, _sp_probe.verifier('a3'), p2)));

  -- Multi-row INSERT: each row is proved against the row before it, which for
  -- the second row is the first row of the same statement. A second row that
  -- proves generation 3 instead of 4 refuses the whole statement.
  PERFORM _sp_probe.denied(_sp_probe.ins(
    _sp_probe.tuple(4, _sp_probe.verifier('a4'), _sp_probe.proof('a3')),
    _sp_probe.tuple(5, _sp_probe.verifier('a5'), _sp_probe.proof('a3'))), '28000');
  SELECT count(*) INTO n FROM public.sync_recovery_wrappers;
  IF n <> 3 THEN RAISE EXCEPTION 'multi-row: a refused statement left rows behind (% rows)', n; END IF;
  PERFORM _sp_probe.ok(_sp_probe.ins(
    _sp_probe.tuple(4, _sp_probe.verifier('a4'), _sp_probe.proof('a3')),
    _sp_probe.tuple(5, _sp_probe.verifier('a5'), _sp_probe.proof('a4'))));

  -- A rotation WITHOUT a proof: D4 made this cell "step-up or LS401" (in D3
  -- alone it passed, the reason D3 never goes live alone).
  PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(6, _sp_probe.verifier('a6'))), 'LS401');
  PERFORM _sp_probe.login(auth.uid(), true);
  PERFORM _sp_probe.ok(_sp_probe.ins(_sp_probe.tuple(6, _sp_probe.verifier('a6'))));
  PERFORM _sp_probe.login(auth.uid());
  PERFORM _sp_probe.ok(_sp_probe.ins(_sp_probe.tuple(7, _sp_probe.verifier('a7'), _sp_probe.proof('a6'))));
  PERFORM _sp_probe.ok(_sp_probe.ins(_sp_probe.tuple(8, _sp_probe.verifier('a8'), _sp_probe.proof('a7'))));

  -- CAP LAST (8 rows): a wrong or malformed proof is 28000, a missing verifier
  -- 22023, a wrong generation 55000; only an insert that passed all of them
  -- learns that the table is full.
  PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(9, _sp_probe.verifier('a9'), _sp_probe.proof('zz'))), '28000');
  PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(9, _sp_probe.verifier('a9'), 'x')), '28000');
  PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(9, NULL, _sp_probe.proof('a8'))), '22023');
  PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(10, _sp_probe.verifier('a9'), _sp_probe.proof('a8'))), '55000');
  PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(9, _sp_probe.verifier('a9'), _sp_probe.proof('a8'))), '54000', _sp_probe.proof('a8'));
  SELECT count(*) INTO n FROM public.sync_recovery_wrappers;
  IF n <> 8 THEN RAISE EXCEPTION 'user A must hold 8 rows, holds %', n; END IF;
END
$user_a$;
RESET ROLE;
\echo 'PASS K2 + K4 (owner): first generation refuses a proof 22023; right proof accepted and not stored; wrong/spent/foreign/malformed 28000'
\echo 'PASS ORDER: 22023 and 55000 before the proof, 54000 after it; a refused insert does not spend the proof; multi-row chain'

-- ----------------------------------- user B: forged owner, own chain (pair 2)
SET LOCAL ROLE authenticated;
SELECT _sp_probe.login('92130000-0000-0000-0000-0000000000a2');
DO $user_b$
DECLARE
  n integer; s record;
  a uuid := '92130000-0000-0000-0000-0000000000a1';
  kat_proof text := 'Fr9QJRxQkZ_JPk3FbhZormAXyujj9ZZy1iGw-C0akm4';
  kat_verifier text := 'NTgMDVd0mvVy8vmlkEW_oKe4qP7s1-DYaMWxT4XL-0k';
BEGIN
  SELECT count(*) INTO n FROM public.sync_recovery_wrappers;
  IF n <> 0 THEN RAISE EXCEPTION 'cross-user SELECT leaked % row(s) (verifiers included)', n; END IF;
  -- Insert into ANOTHER user's chain. The guard runs as B under RLS and sees
  -- none of A's rows, so for it A's next generation is 1:
  --   no proof, generation 1            → LS401 without step-up (D4); with it
  --                                       only WITH CHECK can refuse: 42501
  --   A's real next generation + proof  → 55000 (sequence, before the proof)
  --   generation 1 + a proof            → 22023 (K2)
  -- None of them writes; A's right proof (a8) buys B nothing.
  PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(1, _sp_probe.verifier('x1'), NULL, a)), 'LS401');
  PERFORM _sp_probe.login(auth.uid(), true);
  PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(1, _sp_probe.verifier('x1'), NULL, a)), '42501');
  PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(9, _sp_probe.verifier('x9'), NULL, a)), '55000');
  PERFORM _sp_probe.login(auth.uid());
  PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(9, _sp_probe.verifier('x9'), _sp_probe.proof('a8'), a)), '55000', _sp_probe.proof('a8'));
  PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(1, _sp_probe.verifier('x1'), _sp_probe.proof('a8'), a)), '22023', _sp_probe.proof('a8'));

  -- B's own chain starts with known-answer pair 2 (computed outside Postgres):
  -- the guard itself, not only the helper, is held to the formula.
  PERFORM _sp_probe.login(auth.uid(), true);
  PERFORM _sp_probe.ok(_sp_probe.ins(_sp_probe.tuple(1, kat_verifier)));
  PERFORM _sp_probe.login(auth.uid());
  -- The same bytes in standard base64 letters ('+', '/') are malformed; A's
  -- newest proof and pair 1's proof are valid values of other chains: 28000.
  PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(2, _sp_probe.verifier('b2'), translate(kat_proof, '-_', '+/'))), '28000');
  PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(2, _sp_probe.verifier('b2'), _sp_probe.proof('a8'))), '28000');
  PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(2, _sp_probe.verifier('b2'), 'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8')), '28000');
  -- Generation 2 carries pair 1's verifier, so pair 1's proof proves it below.
  PERFORM _sp_probe.ok(_sp_probe.ins(_sp_probe.tuple(2, 'a-JzinMOVfsbIbYAeEGWtOQh0MMXw1ps3Q67Z8i_MK4', kat_proof)));
  SELECT * INTO s FROM public.sync_recovery_wrappers WHERE generation = 2;
  IF s.rotation_proof_b64 IS NOT NULL THEN RAISE EXCEPTION 'pair 2: the proof is stored'; END IF;
  -- Pinned behaviour: decode() ignores the two unused bits of the last
  -- character, so "...Hh9" spells the same 32 bytes as pair 1's "...Hh8" and is
  -- the same proof (a different value in that position, "...Hg8", is not).
  PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(3, _sp_probe.verifier('b3'), 'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHg8')), '28000');
  PERFORM _sp_probe.ok(_sp_probe.ins(_sp_probe.tuple(3, _sp_probe.verifier('b3'), 'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh9')));
END
$user_b$;
RESET ROLE;
\echo 'PASS FORGED OWNER + KAT through the guard: another account is refused (42501 / 55000 / 22023); pairs 1 and 2 accepted'

-- ------------------------------ user C: K3 (predecessor without a verifier)
SET LOCAL ROLE authenticated;
SELECT _sp_probe.login('92130000-0000-0000-0000-0000000000a3');
DO $user_c$
DECLARE n integer; bad text;
BEGIN
  -- Generation 1 was written before LIFE-213 (no verifier): no proof can be
  -- checked against it → 22023, well-formed or not.
  FOREACH bad IN ARRAY ARRAY[_sp_probe.proof('c1'), _sp_probe.proof('zz'), '', 'x', repeat('!', 43)] LOOP
    PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(2, _sp_probe.verifier('c2'), bad)), '22023', bad);
  END LOOP;
  SELECT count(*) INTO n FROM public.sync_recovery_wrappers;
  IF n <> 1 THEN RAISE EXCEPTION 'K3: a refused insert left a row behind (% rows)', n; END IF;
  -- Without a proof the chain starts here: D4 asks for step-up (LS401 without it).
  PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(2, _sp_probe.verifier('c2'))), 'LS401');
  PERFORM _sp_probe.login(auth.uid(), true);
  PERFORM _sp_probe.ok(_sp_probe.ins(_sp_probe.tuple(2, _sp_probe.verifier('c2'))));
  PERFORM _sp_probe.login(auth.uid());
  -- From now on the chain is proved: K4.
  PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(3, _sp_probe.verifier('c3'), _sp_probe.proof('c1'))), '28000');
  PERFORM _sp_probe.ok(_sp_probe.ins(_sp_probe.tuple(3, _sp_probe.verifier('c3'), _sp_probe.proof('c2'))));
  PERFORM _sp_probe.denied(_sp_probe.ins(_sp_probe.tuple(4, _sp_probe.verifier('c4'), _sp_probe.proof('c2'))), '28000');
END
$user_c$;
RESET ROLE;
\echo 'PASS K3 (legacy predecessor): any proof 22023; the chain starts without one and is proved from then on'

-- -------------------------------------------------------- ZERO KNOWLEDGE
-- Superuser view of the whole table: no row holds a proof; the three accounts
-- hold exactly what the blocks above wrote; the legacy row is untouched.
DO $zk$
DECLARE n integer;
BEGIN
  SELECT count(*) INTO n FROM public.sync_recovery_wrappers WHERE rotation_proof_b64 IS NOT NULL;
  IF n <> 0 THEN RAISE EXCEPTION '% row(s) store a proof', n; END IF;
  IF (SELECT array_agg(c ORDER BY u) FROM (
        SELECT user_id u, count(*) c FROM public.sync_recovery_wrappers
         WHERE user_id::text LIKE '92130000-%' GROUP BY user_id) t)
     IS DISTINCT FROM ARRAY[8, 3, 3]::bigint[] THEN
    RAISE EXCEPTION 'row counts of the three accounts are not 8, 3, 3';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.sync_recovery_wrappers
                  WHERE user_id = '92130000-0000-0000-0000-0000000000a3' AND generation = 1
                    AND rotation_verifier_b64 IS NULL) THEN
    RAISE EXCEPTION 'the legacy row was changed';
  END IF;
END
$zk$;
\echo 'PASS ZERO KNOWLEDGE: no stored row holds a proof; refused inserts wrote nothing'
ROLLBACK;
