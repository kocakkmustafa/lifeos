-- Synthetic fixtures only. Run on a disposable local database, never production.
-- Contract of 20261230110000: the type `record`, its erasure marker, and
-- public.erase_sync_records.
\set ON_ERROR_STOP on
BEGIN;
INSERT INTO auth.users(id) VALUES
 ('e2300000-0000-4000-8000-00000000000a'),
 ('e2300000-0000-4000-8000-00000000000b') ON CONFLICT (id) DO NOTHING;
INSERT INTO auth.sessions (id, user_id)
 SELECT u.id, u.id FROM auth.users u WHERE u.id::text LIKE 'e2300000-%' ON CONFLICT (id) DO NOTHING;

CREATE FUNCTION pg_temp.sign_in(p_user text) RETURNS void LANGUAGE sql AS $$
 SELECT set_config('request.jwt.claims',
  json_build_object('sub', p_user, 'role', 'authenticated', 'session_id', p_user)::text, true);
$$;
CREATE FUNCTION pg_temp.rec(n int) RETURNS uuid LANGUAGE sql IMMUTABLE AS $$
 SELECT ('e2300000-0000-4000-8000-1' || lpad(n::text, 11, '0'))::uuid;
$$;
CREATE FUNCTION pg_temp.put(n int, p_type text, p_format int) RETURNS void LANGUAGE sql AS $$
 INSERT INTO public.encrypted_sync_records(id, user_id, record_type, schema_version, key_version,
  nonce_b64, ciphertext_b64, content_hash, device_id, updated_at, deleted_at)
 VALUES (pg_temp.rec(n), auth.uid(), p_type, p_format, 1, 'nonce', 'synthetic-cipher', 'hash', 'device', now(),
  CASE WHEN p_type = 'tombstone' THEN now() END);
$$;
CREATE FUNCTION pg_temp.is(p_what text, p_have anyelement, p_want anyelement) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
 IF p_have IS DISTINCT FROM p_want THEN
  RAISE EXCEPTION '%: % instead of %', p_what, p_have, p_want;
 END IF;
END $$;
GRANT EXECUTE ON FUNCTION pg_temp.sign_in(text), pg_temp.rec(int), pg_temp.put(int, text, int),
 pg_temp.is(text, anyelement, anyelement) TO authenticated;

SET LOCAL ROLE authenticated;
SELECT pg_temp.sign_in('e2300000-0000-4000-8000-00000000000b');
SELECT pg_temp.put(1, 'record', 2);

SELECT pg_temp.sign_in('e2300000-0000-4000-8000-00000000000a');
SELECT pg_temp.put(1, 'record', 2), pg_temp.put(2, 'record', 2), pg_temp.put(3, 'record', 2),
 pg_temp.put(4, 'tracker', 1), pg_temp.put(5, 'entry', 1), pg_temp.put(6, 'plan', 1), pg_temp.put(9, 'record', 2);
INSERT INTO public.trackers(id, title) VALUES (pg_temp.rec(7), 'synthetic tracker');
INSERT INTO public.tracker_entries(id, tracker_id, occurred_at, note)
 VALUES (pg_temp.rec(8), pg_temp.rec(7), now(), 'synthetic entry');

-- 1. The lists of names: one more, and no other.
DO $$ BEGIN
 BEGIN
  PERFORM pg_temp.put(20, 'other', 2);
  RAISE EXCEPTION 'Unknown record type accepted';
 EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN
  INSERT INTO public.tracker_erasure_markers(user_id, id, entity_type) VALUES (auth.uid(), pg_temp.rec(20), 'other');
  RAISE EXCEPTION 'Unknown marker type accepted';
 EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN
  INSERT INTO public.tracker_erasure_markers(user_id, id, entity_type) VALUES (auth.uid(), pg_temp.rec(20), 'tombstone');
  RAISE EXCEPTION 'A marker never names a deletion';
 EXCEPTION WHEN check_violation THEN NULL; END;
END $$;

-- 2. A deletion is written in the format of its record, never in a lower one.
DO $$ BEGIN
 BEGIN
  UPDATE public.encrypted_sync_records SET record_type = 'tombstone', schema_version = 1, deleted_at = now(), revision = 2
   WHERE id = pg_temp.rec(2);
  RAISE EXCEPTION 'Deletion in a lower format accepted';
 EXCEPTION WHEN SQLSTATE 'PT409' THEN NULL; END;
 UPDATE public.encrypted_sync_records SET record_type = 'tombstone', schema_version = 2, deleted_at = now(), revision = 2
  WHERE id = pg_temp.rec(2);
 PERFORM pg_temp.is('stored deletion', (SELECT record_type || schema_version FROM public.encrypted_sync_records
  WHERE id = pg_temp.rec(2)), 'tombstone2');
END $$;

-- 3. Batches that are refused change nothing.
DO $$ BEGIN
 BEGIN
  PERFORM public.erase_sync_records(array_fill(pg_temp.rec(1), ARRAY[5001]));
  RAISE EXCEPTION 'Oversized batch accepted';
 EXCEPTION WHEN invalid_parameter_value THEN NULL; END;
 BEGIN
  PERFORM public.erase_sync_records(NULL);
  RAISE EXCEPTION 'NULL batch accepted';
 EXCEPTION WHEN invalid_parameter_value THEN NULL; END;
 BEGIN
  PERFORM public.erase_sync_records(ARRAY[pg_temp.rec(1), NULL]);
  RAISE EXCEPTION 'NULL identifier accepted';
 EXCEPTION WHEN invalid_parameter_value THEN NULL; END;
 PERFORM pg_temp.is('markers after refused batches', (SELECT count(*) FROM public.tracker_erasure_markers), 0::bigint);
 PERFORM pg_temp.is('rows after refused batches', (SELECT count(*) FROM public.encrypted_sync_records), 7::bigint);
 PERFORM pg_temp.is('empty batch', public.erase_sync_records('{}'), true);
 PERFORM pg_temp.is('full batch', public.erase_sync_records(
  (SELECT array_agg(pg_temp.rec(100000 + g)) FROM generate_series(1, 5000) g)), true);
 PERFORM pg_temp.is('markers of a full batch', (SELECT count(*) FROM public.tracker_erasure_markers), 5000::bigint);
END $$;

-- 4. A record, a deletion and an id without a row are erased; twice is once.
DO $$ BEGIN
 FOR i IN 1..2 LOOP
  PERFORM pg_temp.is('erased', public.erase_sync_records(ARRAY[pg_temp.rec(1), pg_temp.rec(2), pg_temp.rec(30)]), true);
  PERFORM pg_temp.is('rows that stay', (SELECT string_agg(right(id::text, 1), '' ORDER BY id)
   FROM public.encrypted_sync_records), '34569');
  PERFORM pg_temp.is('markers', (SELECT count(*) FROM public.tracker_erasure_markers WHERE entity_type = 'record'
   AND id IN (pg_temp.rec(1), pg_temp.rec(2), pg_temp.rec(30))), 3::bigint);
 END LOOP;
END $$;

-- 5. An erased id neither comes back nor is taken over by another row.
DO $$
DECLARE n int; t text;
BEGIN
 FOREACH n IN ARRAY ARRAY[1, 2, 30] LOOP
  FOREACH t IN ARRAY ARRAY['record', 'tombstone', 'entry'] LOOP
   BEGIN
    PERFORM pg_temp.put(n, t, 2);
    RAISE EXCEPTION 'Erased record % came back as %', n, t;
   EXCEPTION WHEN check_violation THEN NULL; END;
  END LOOP;
  BEGIN
   UPDATE public.encrypted_sync_records SET id = pg_temp.rec(n), revision = 2 WHERE id = pg_temp.rec(3);
   RAISE EXCEPTION 'A row took the erased id %', n;
  EXCEPTION WHEN check_violation THEN NULL; END;
 END LOOP;
 BEGIN
  DELETE FROM public.tracker_erasure_markers;
  RAISE EXCEPTION 'Marker deleted';
 EXCEPTION WHEN insufficient_privilege THEN NULL; END;
 BEGIN
  UPDATE public.tracker_erasure_markers SET entity_type = 'plan';
  RAISE EXCEPTION 'Marker changed';
 EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $$;

-- 6. A tracker, an entry and a plan are left out; the record beside them goes.
DO $$ BEGIN
 PERFORM pg_temp.is('answer with other kinds', public.erase_sync_records(ARRAY[pg_temp.rec(3), pg_temp.rec(4),
  pg_temp.rec(5), pg_temp.rec(6), pg_temp.rec(7), pg_temp.rec(8)]), false);
 PERFORM pg_temp.is('rows of other kinds', (SELECT string_agg(record_type, ',' ORDER BY id)
  FROM public.encrypted_sync_records), 'tracker,entry,plan,record');
 PERFORM pg_temp.is('plain rows', (SELECT count(*) FROM public.trackers) + (SELECT count(*) FROM public.tracker_entries),
  2::bigint);
 PERFORM pg_temp.is('markers of other kinds', (SELECT string_agg(right(id::text, 1), '') FROM public.tracker_erasure_markers
  WHERE id BETWEEN pg_temp.rec(3) AND pg_temp.rec(8)), '3');
 -- They can still be written.
 UPDATE public.encrypted_sync_records SET ciphertext_b64 = 'edited', revision = 2 WHERE record_type <> 'record';
 UPDATE public.trackers SET title = 'edited' WHERE id = pg_temp.rec(7);
 UPDATE public.tracker_entries SET note = 'edited' WHERE id = pg_temp.rec(8);
 PERFORM pg_temp.is('written again', (SELECT count(*) FROM public.encrypted_sync_records WHERE ciphertext_b64 = 'edited')
  + (SELECT count(*) FROM public.trackers WHERE title = 'edited')
  + (SELECT count(*) FROM public.tracker_entries WHERE note = 'edited'), 5::bigint);
END $$;

-- 7. The other account holds the same id and keeps it.
SELECT pg_temp.sign_in('e2300000-0000-4000-8000-00000000000b');
DO $$ BEGIN
 PERFORM pg_temp.is('row of the other account', (SELECT count(*) FROM public.encrypted_sync_records), 1::bigint);
 PERFORM pg_temp.is('markers of the other account', (SELECT count(*) FROM public.tracker_erasure_markers), 0::bigint);
 PERFORM public.erase_sync_records(ARRAY[pg_temp.rec(9)]);
 UPDATE public.encrypted_sync_records SET ciphertext_b64 = 'edited', revision = 2 WHERE id = pg_temp.rec(1);
 PERFORM pg_temp.is('edit of the other account', (SELECT ciphertext_b64 FROM public.encrypted_sync_records), 'edited');
END $$;
SELECT pg_temp.sign_in('e2300000-0000-4000-8000-00000000000a');
SELECT pg_temp.is('row erased by another account', (SELECT count(*) FROM public.encrypted_sync_records
 WHERE id = pg_temp.rec(9)), 1::bigint);

-- 8. Without an account: no call, and none with a role that has no account.
SELECT set_config('request.jwt.claims', '{}', true);
DO $$ BEGIN
 PERFORM public.erase_sync_records('{}');
 RAISE EXCEPTION 'Call without an account accepted';
EXCEPTION WHEN insufficient_privilege THEN NULL; END $$;
RESET ROLE;
SET LOCAL ROLE anon;
DO $$ BEGIN
 PERFORM public.erase_sync_records('{}');
 RAISE EXCEPTION 'Anonymous call accepted';
EXCEPTION WHEN insufficient_privilege THEN NULL; END $$;
RESET ROLE;
DO $$ BEGIN
 IF (SELECT prosecdef OR NOT ('search_path=""' = ANY (proconfig)) FROM pg_proc
     WHERE oid = 'public.erase_sync_records(uuid[])'::regprocedure)
  OR has_function_privilege('service_role', 'public.erase_sync_records(uuid[])', 'EXECUTE') THEN
  RAISE EXCEPTION 'Erase function: rights or search path';
 END IF;
END $$;
ROLLBACK;

-- An old snapshot could miss a write that committed meanwhile.
BEGIN ISOLATION LEVEL REPEATABLE READ;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims', '{"sub":"e2300000-0000-4000-8000-00000000000a","role":"authenticated"}', true);
DO $$ BEGIN
 PERFORM public.erase_sync_records('{}');
 RAISE EXCEPTION 'Repeatable-read call accepted';
EXCEPTION WHEN serialization_failure THEN NULL; END $$;
ROLLBACK;
\echo PASS: record type and marker, unknown types, format of a deletion, erasure, other kinds, other account, batch limits, rights.
