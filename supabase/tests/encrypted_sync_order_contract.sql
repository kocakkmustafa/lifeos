-- L2-129: the server numbers versions and changes of encrypted_sync_records
-- (migration 20261223160000). Requests that really run side by side are in
-- tool/tests/test_encrypted_sync_order.py. Synthetic rows only, ends in ROLLBACK.
\set ON_ERROR_STOP on
BEGIN;
-- The helpers below live in pg_temp and are called under client roles. New
-- functions are closed by default (20261223210000): open them for this
-- transaction only.
ALTER DEFAULT PRIVILEGES FOR ROLE postgres GRANT EXECUTE ON FUNCTIONS TO PUBLIC;

INSERT INTO auth.users (id, created_at) VALUES
  ('a1290000-0000-4000-8000-000000000001', now()), ('a1290000-0000-4000-8000-000000000002', now());
INSERT INTO auth.sessions (id, user_id) SELECT u.id, u.id FROM auth.users u ON CONFLICT (id) DO NOTHING;

CREATE FUNCTION pg_temp.act_as(owner uuid) RETURNS void LANGUAGE sql AS $f$
  SELECT set_config('request.jwt.claims', json_build_object('sub', owner, 'role', 'authenticated', 'session_id', owner)::text, true),
         set_config('request.jwt.claim.sub', owner::text, true)
$f$;
CREATE FUNCTION pg_temp.put(owner uuid, record uuid) RETURNS void LANGUAGE sql AS $f$
  INSERT INTO public.encrypted_sync_records (id, user_id, record_type, schema_version, key_version,
      nonce_b64, ciphertext_b64, content_hash, device_id, updated_at, revision, change_seq)
    VALUES (record, owner, 'entry', 1, 1, 'n', 'first', 'first', 'device', '2026-01-01T00:00:00Z', 7, 1)
$f$;
CREATE FUNCTION pg_temp.refused(statement text, code text) RETURNS void LANGUAGE plpgsql AS $f$
BEGIN
  BEGIN
    EXECUTE statement;
  EXCEPTION WHEN OTHERS THEN
    IF SQLSTATE = code THEN RETURN; END IF;
    RAISE;
  END;
  RAISE EXCEPTION 'accepted: %', statement;
END
$f$;

SET LOCAL ROLE authenticated;
DO $versions$
DECLARE
  a uuid := 'a1290000-0000-4000-8000-000000000001';
  b uuid := 'a1290000-0000-4000-8000-000000000002';
  r1 uuid := 'a1290000-0000-4000-8000-0000000000f1';
  r2 uuid := 'a1290000-0000-4000-8000-0000000000f2';
  n integer;
  first_seq bigint;
  row public.encrypted_sync_records;
BEGIN
  PERFORM pg_temp.act_as(a);
  PERFORM pg_temp.put(a, r1);
  PERFORM pg_temp.put(a, r2);
  SELECT * INTO STRICT row FROM public.encrypted_sync_records WHERE id = r1;
  first_seq := row.change_seq;
  IF row.revision <> 1 OR first_seq < extract(epoch FROM now()) * 1000000 THEN
    RAISE EXCEPTION 'the numbers of the client were kept: % %', row.revision, first_seq;
  END IF;

  -- Naming no version, an old one or one too far ahead: refused, nothing stored.
  PERFORM pg_temp.refused(format('UPDATE public.encrypted_sync_records SET ciphertext_b64 = %L%s WHERE id = %L',
                                 'x', set_to, r1), 'PT409')
     FROM unnest(ARRAY['', ', revision = 1', ', revision = 3', ', revision = NULL']) set_to;
  UPDATE public.encrypted_sync_records SET ciphertext_b64 = 'second', revision = 2, change_seq = 1
   WHERE user_id = a AND id = r1 AND revision = 1;
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 1 THEN RAISE EXCEPTION 'the write from version 1 reached % rows', n; END IF;
  UPDATE public.encrypted_sync_records SET ciphertext_b64 = 'late', revision = 2
   WHERE user_id = a AND id = r1 AND revision = 1;
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 0 THEN RAISE EXCEPTION 'a second write from version 1 was stored'; END IF;

  -- The changed row now stands behind the one written after it.
  IF (SELECT array_agg(id ORDER BY change_seq) FROM public.encrypted_sync_records) <> ARRAY[r2, r1] THEN
    RAISE EXCEPTION 'the change did not move to the end';
  END IF;

  -- Another account: own numbers, no way to those of A.
  PERFORM pg_temp.act_as(b);
  PERFORM pg_temp.put(b, r1);
  UPDATE public.encrypted_sync_records SET revision = revision + 1;
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 1 THEN RAISE EXCEPTION 'B reached % rows', n; END IF;
  PERFORM pg_temp.refused(format('SELECT pg_temp.put(%L, %L)', a, gen_random_uuid()), '42501');
  PERFORM pg_temp.refused('ALTER TABLE public.encrypted_sync_records DISABLE TRIGGER USER', '42501');
  PERFORM pg_temp.act_as(a);
  SELECT * INTO STRICT row FROM public.encrypted_sync_records WHERE id = r1;
  IF row.ciphertext_b64 <> 'second' OR row.revision <> 2 THEN
    RAISE EXCEPTION 'A reads % at version %', row.ciphertext_b64, row.revision;
  END IF;
END
$versions$;
\echo 'PASS one write per version, the order comes from the server, accounts stay apart'
ROLLBACK;
