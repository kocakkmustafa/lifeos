-- L2-128: two accounts keep the same record id in encrypted_sync_records and
-- never touch each other (migration 20261223020000). The statements are the
-- ones the clients send. Synthetic rows only, ends in ROLLBACK.
\set ON_ERROR_STOP on
BEGIN;
-- The helpers below live in pg_temp and are called under client roles. New
-- functions are closed by default (20261223210000): open them for this
-- transaction only.
ALTER DEFAULT PRIVILEGES FOR ROLE postgres GRANT EXECUTE ON FUNCTIONS TO PUBLIC;

INSERT INTO auth.users (id, created_at) VALUES
  ('a1280000-0000-4000-8000-000000000001', now()), ('a1280000-0000-4000-8000-000000000002', now());
INSERT INTO auth.sessions (id, user_id) SELECT u.id, u.id FROM auth.users u ON CONFLICT (id) DO NOTHING;

CREATE FUNCTION pg_temp.act_as(owner uuid) RETURNS void LANGUAGE sql AS $f$
  SELECT set_config('request.jwt.claims', json_build_object('sub', owner, 'role', 'authenticated', 'session_id', owner)::text, true),
         set_config('request.jwt.claim.sub', owner::text, true)
$f$;
CREATE FUNCTION pg_temp.put(owner uuid, record uuid, content text) RETURNS void LANGUAGE sql AS $f$
  INSERT INTO public.encrypted_sync_records (id, user_id, record_type, schema_version, key_version,
      nonce_b64, ciphertext_b64, content_hash, device_id, updated_at)
    VALUES (record, owner, 'entry', 1, 1, 'n', content, content, 'device', '2026-01-01T00:00:00Z')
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
DO $two_accounts$
DECLARE
  a uuid := 'a1280000-0000-4000-8000-000000000001';
  b uuid := 'a1280000-0000-4000-8000-000000000002';
  same uuid := 'a1280000-0000-4000-8000-0000000000ff';
  other uuid := 'a1280000-0000-4000-8000-0000000000fe';
  n integer;
  content text;
BEGIN
  PERFORM pg_temp.act_as(a);
  PERFORM pg_temp.put(a, same, 'of A');

  -- B sees nothing of A and stores its own row under the same id.
  PERFORM pg_temp.act_as(b);
  IF EXISTS (SELECT 1 FROM public.encrypted_sync_records WHERE id = same) THEN
    RAISE EXCEPTION 'B sees the row of A';
  END IF;
  PERFORM pg_temp.put(b, same, 'of B');
  -- The same record twice in one account is still a duplicate: the client's
  -- compare-and-swap depends on this very code.
  PERFORM pg_temp.refused(format('SELECT pg_temp.put(%L, %L, %L)', b, same, 'again'), '23505');
  PERFORM pg_temp.refused(format('SELECT pg_temp.put(%L, %L, %L)', a, gen_random_uuid(), 'forged'), '42501');

  -- An older reader that filters by the id alone gets exactly its own row.
  SELECT ciphertext_b64 INTO STRICT content FROM public.encrypted_sync_records WHERE id = same;
  IF content <> 'of B' THEN RAISE EXCEPTION 'B reads %', content; END IF;

  -- Replace as the client does, then blindly by id, then as an upsert.
  UPDATE public.encrypted_sync_records SET ciphertext_b64 = 'B2', content_hash = 'B2', revision = 2
   WHERE user_id = b AND id = same AND content_hash = 'of B';
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 1 THEN RAISE EXCEPTION 'B replaced % rows', n; END IF;
  UPDATE public.encrypted_sync_records SET ciphertext_b64 = 'B3', revision = 3 WHERE id = same;
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 1 THEN RAISE EXCEPTION 'an update by id reached % rows', n; END IF;
  INSERT INTO public.encrypted_sync_records SELECT * FROM public.encrypted_sync_records WHERE id = same
    ON CONFLICT (user_id, id) DO UPDATE SET ciphertext_b64 = 'B4', revision = 4;

  PERFORM pg_temp.act_as(a);
  SELECT ciphertext_b64 INTO STRICT content FROM public.encrypted_sync_records WHERE id = same;
  IF content <> 'of A' THEN RAISE EXCEPTION 'A reads %', content; END IF;

  -- B erases its record for good: the row and the marker are B's alone.
  PERFORM pg_temp.act_as(b);
  PERFORM public.erase_tracker_records('{}', ARRAY[same]);
  PERFORM pg_temp.refused(format('SELECT pg_temp.put(%L, %L, %L)', b, same, 'back'), '23514');
  PERFORM pg_temp.act_as(a);
  UPDATE public.encrypted_sync_records SET ciphertext_b64 = 'A2', revision = 2 WHERE user_id = a AND id = same;
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 1 THEN RAISE EXCEPTION 'A lost its row or its right to it when B erased'; END IF;

  -- B cannot hand a row to A, and a delete without any filter stays with B.
  PERFORM pg_temp.act_as(b);
  PERFORM pg_temp.put(b, other, 'of B');
  -- Without a filter: with one, the read rule alone would refuse it.
  PERFORM pg_temp.refused(format('UPDATE public.encrypted_sync_records SET user_id = %L', a), '42501');
  DELETE FROM public.encrypted_sync_records;
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 1 THEN RAISE EXCEPTION 'a delete without a filter reached % rows', n; END IF;
  PERFORM pg_temp.act_as(a);
  IF NOT EXISTS (SELECT 1 FROM public.encrypted_sync_records WHERE id = same) THEN
    RAISE EXCEPTION 'B deleted the row of A';
  END IF;
END
$two_accounts$;
\echo 'PASS two accounts hold one record id: read, replace and erase stay with their owner'

-- Paging by id inside one account stays complete and in order.
DO $paging$
DECLARE
  a uuid := 'a1280000-0000-4000-8000-000000000001';
  last uuid;
  page uuid[];
  seen integer := 0;
BEGIN
  PERFORM pg_temp.put(a, gen_random_uuid(), 'x') FROM generate_series(1, 7);
  LOOP
    SELECT array_agg(id ORDER BY id) INTO page FROM (
      SELECT id FROM public.encrypted_sync_records
       WHERE user_id = a AND (last IS NULL OR id > last) ORDER BY id LIMIT 3) p;
    EXIT WHEN page IS NULL;
    seen := seen + cardinality(page);
    last := page[cardinality(page)];
  END LOOP;
  IF seen <> 8 THEN RAISE EXCEPTION 'paging saw % of 8 rows', seen; END IF;
END
$paging$;
\echo 'PASS paging by id reads every row of the account once'

-- The account of B goes, the same id of A stays.
RESET ROLE;
DO $account$
DECLARE
  b uuid := 'a1280000-0000-4000-8000-000000000002';
BEGIN
  DELETE FROM public.tracker_erasure_markers WHERE user_id = b;
  PERFORM pg_temp.put(b, 'a1280000-0000-4000-8000-0000000000ff', 'of B');
  DELETE FROM auth.users WHERE id = b;
  IF EXISTS (SELECT 1 FROM public.encrypted_sync_records WHERE user_id = b) OR NOT EXISTS (
    SELECT 1 FROM public.encrypted_sync_records WHERE id = 'a1280000-0000-4000-8000-0000000000ff') THEN
    RAISE EXCEPTION 'removing one account reached the other';
  END IF;
END
$account$;
\echo 'PASS removing one account leaves the same id of the other'
ROLLBACK;
