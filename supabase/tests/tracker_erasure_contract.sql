-- Synthetic fixtures only. Run on a disposable local database, never production.
\set ON_ERROR_STOP on
BEGIN;
INSERT INTO auth.users(id) VALUES
 ('11111111-1111-1111-1111-111111111111'),
 ('22222222-2222-2222-2222-222222222222') ON CONFLICT (id) DO NOTHING;
INSERT INTO auth.sessions (id, user_id) SELECT u.id, u.id FROM auth.users u ON CONFLICT (id) DO NOTHING;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated","session_id":"11111111-1111-1111-1111-111111111111"}', true);
INSERT INTO public.trackers(id, title) VALUES
 ('10000000-0000-0000-0000-000000000001', 'synthetic erased tracker'),
 ('10000000-0000-0000-0000-000000000002', 'synthetic retained tracker');
INSERT INTO public.tracker_entries(id, tracker_id, occurred_at, note) VALUES
 ('11000000-0000-0000-0000-000000000001', '10000000-0000-0000-0000-000000000001', now(), 'synthetic known entry'),
 ('11000000-0000-0000-0000-000000000002', '10000000-0000-0000-0000-000000000001', now(), 'synthetic remote-only entry');
INSERT INTO public.encrypted_sync_records(id, user_id, record_type, schema_version,
 key_version, nonce_b64, ciphertext_b64, content_hash, device_id, updated_at) VALUES
 ('10000000-0000-0000-0000-000000000001', auth.uid(), 'tracker', 1, 1, 'nonce', 'synthetic-cipher', 'hash', 'device', now()),
 ('11000000-0000-0000-0000-000000000003', auth.uid(), 'entry', 1, 1, 'nonce', 'synthetic-cipher', 'hash', 'device', now()),
 ('12000000-0000-0000-0000-000000000001', auth.uid(), 'plan', 1, 1, 'nonce', 'synthetic-cipher', 'hash', 'device', now());

DO $$ BEGIN
 IF (SELECT count(*) FROM public.trackers) <> 2 THEN
  RAISE EXCEPTION 'Owner read control failed'; END IF;
END $$;

-- Another authenticated user may erase their own IDs, not another account.
SELECT set_config('request.jwt.claims', '{"sub":"22222222-2222-2222-2222-222222222222","role":"authenticated","session_id":"22222222-2222-2222-2222-222222222222"}', true);
SELECT public.erase_tracker_records(ARRAY['10000000-0000-0000-0000-000000000001']::uuid[]);
DO $$ BEGIN
 IF EXISTS (SELECT 1 FROM public.trackers) OR
    EXISTS (SELECT 1 FROM public.tracker_erasure_markers WHERE user_id <> auth.uid()) THEN
  RAISE EXCEPTION 'Cross-account read'; END IF;
 BEGIN
  INSERT INTO public.tracker_erasure_markers(user_id,id,entity_type)
   VALUES ('11111111-1111-1111-1111-111111111111','10000000-0000-0000-0000-000000000002','tracker');
  RAISE EXCEPTION 'Cross-account marker insertion accepted';
 EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $$;

SELECT set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated","session_id":"11111111-1111-1111-1111-111111111111"}', true);
DO $$ BEGIN
 IF (SELECT count(*) FROM public.trackers) <> 2 OR
    (SELECT count(*) FROM public.tracker_entries) <> 2 OR
    (SELECT count(*) FROM public.encrypted_sync_records) <> 3 THEN
  RAISE EXCEPTION 'Other account erased victim'; END IF;
END $$;

SELECT public.erase_tracker_records(
 ARRAY['10000000-0000-0000-0000-000000000001']::uuid[],
 ARRAY['11000000-0000-0000-0000-000000000003']::uuid[],
 ARRAY['12000000-0000-0000-0000-000000000001']::uuid[]);
SELECT public.erase_tracker_records(
 ARRAY['10000000-0000-0000-0000-000000000001']::uuid[],
 ARRAY['11000000-0000-0000-0000-000000000003']::uuid[],
 ARRAY['12000000-0000-0000-0000-000000000001']::uuid[]);
DO $$ BEGIN
 IF (SELECT count(*) FROM public.trackers) <> 1 OR
    EXISTS (SELECT 1 FROM public.tracker_entries) OR
    EXISTS (SELECT 1 FROM public.encrypted_sync_records) OR
    (SELECT count(*) FROM public.tracker_erasure_markers WHERE id IN (
      '10000000-0000-0000-0000-000000000001',
      '11000000-0000-0000-0000-000000000001',
      '11000000-0000-0000-0000-000000000002',
      '11000000-0000-0000-0000-000000000003',
      '12000000-0000-0000-0000-000000000001')) <> 5 THEN
  RAISE EXCEPTION 'Incomplete/idempotence erasure'; END IF;
 BEGIN
  INSERT INTO public.trackers(id,title) VALUES ('10000000-0000-0000-0000-000000000001','old client');
  RAISE EXCEPTION 'Old tracker resurrected';
 EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN
  INSERT INTO public.tracker_entries(id,tracker_id,occurred_at,note) VALUES
   ('11000000-0000-0000-0000-000000000004','10000000-0000-0000-0000-000000000001',now(),'new child of erased tracker');
  RAISE EXCEPTION 'Child resurrected';
 EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN
  INSERT INTO public.encrypted_sync_records(id,user_id,record_type,schema_version,key_version,
   nonce_b64,ciphertext_b64,content_hash,device_id,updated_at) VALUES
   ('11000000-0000-0000-0000-000000000003',auth.uid(),'entry',1,1,'nonce','old-cipher','hash','old',now());
  RAISE EXCEPTION 'Encrypted record resurrected';
 EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN
  UPDATE public.trackers SET id='10000000-0000-0000-0000-000000000001'
    WHERE id='10000000-0000-0000-0000-000000000002';
  RAISE EXCEPTION 'UPDATE bypassed erased ID';
 EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN
  DELETE FROM public.tracker_erasure_markers;
  RAISE EXCEPTION 'Immutable erasure marker deleted';
 EXCEPTION WHEN insufficient_privilege THEN NULL; END;
 BEGIN
  UPDATE public.tracker_erasure_markers SET entity_type='plan';
  RAISE EXCEPTION 'Immutable erasure marker edited';
 EXCEPTION WHEN insufficient_privilege THEN NULL; END;
 BEGIN
  PERFORM public.erase_tracker_records(NULL);
  RAISE EXCEPTION 'NULL batch accepted';
 EXCEPTION WHEN invalid_parameter_value THEN NULL; END;
 -- An ordinary unrelated record is still writable after erasure.
 UPDATE public.trackers SET title='legitimate edit' WHERE id='10000000-0000-0000-0000-000000000002';
 IF NOT EXISTS (SELECT 1 FROM public.trackers WHERE title='legitimate edit') THEN
  RAISE EXCEPTION 'Legitimate edit blocked'; END IF;
END $$;

RESET ROLE;
SET LOCAL ROLE anon;
SELECT set_config('request.jwt.claims', '{}', true);
DO $$ BEGIN
 BEGIN
  PERFORM public.erase_tracker_records('{}');
  RAISE EXCEPTION 'Anonymous RPC accepted';
 EXCEPTION WHEN insufficient_privilege THEN NULL; END;
 BEGIN
  PERFORM count(*) FROM public.tracker_erasure_markers;
  RAISE EXCEPTION 'Anonymous marker read accepted';
 EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $$;
RESET ROLE;
ROLLBACK;
\echo PASS: owner erasure, remote-only children, encrypted payloads, idempotence, old-client writes, isolation, immutable markers, anon denial, normal edit.

-- An old MVCC snapshot must fail closed, not bypass the post-lock lookup.
BEGIN ISOLATION LEVEL REPEATABLE READ;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated","session_id":"11111111-1111-1111-1111-111111111111"}', true);
DO $$ BEGIN
 BEGIN
  PERFORM public.erase_tracker_records('{}');
  RAISE EXCEPTION 'Repeatable-read RPC accepted';
 EXCEPTION WHEN serialization_failure THEN NULL; END;
 BEGIN
  INSERT INTO public.trackers(id,title) VALUES ('70000000-0000-0000-0000-000000000001','snapshot');
  RAISE EXCEPTION 'Repeatable-read write accepted';
 EXCEPTION WHEN serialization_failure THEN NULL; END;
END $$;
ROLLBACK;

-- Force a failure after marker insertion. The RPC must roll back intent AND
-- content changes, not leave a partial server-side erasure acknowledged.
BEGIN;
INSERT INTO auth.users(id) VALUES ('11111111-1111-1111-1111-111111111111') ON CONFLICT (id) DO NOTHING;
INSERT INTO auth.sessions (id, user_id) SELECT u.id, u.id FROM auth.users u ON CONFLICT (id) DO NOTHING;
CREATE FUNCTION public.lifeos_erasure_fixture_fail_delete() RETURNS trigger
LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
BEGIN RAISE EXCEPTION 'Synthetic delete failure'; END;
$$;
CREATE TRIGGER lifeos_erasure_fixture_failure BEFORE DELETE ON public.tracker_entries
 FOR EACH ROW EXECUTE FUNCTION public.lifeos_erasure_fixture_fail_delete();
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated","session_id":"11111111-1111-1111-1111-111111111111"}', true);
INSERT INTO public.trackers(id,title) VALUES ('70000000-0000-0000-0000-000000000001','synthetic rollback');
INSERT INTO public.tracker_entries(id,tracker_id,occurred_at,note) VALUES
 ('71000000-0000-0000-0000-000000000001','70000000-0000-0000-0000-000000000001',now(),'synthetic rollback');
DO $$ DECLARE failed boolean := false; BEGIN
 BEGIN
  PERFORM public.erase_tracker_records(ARRAY['70000000-0000-0000-0000-000000000001']::uuid[]);
 EXCEPTION WHEN raise_exception THEN failed := true; END;
 IF NOT failed OR
    EXISTS (SELECT 1 FROM public.tracker_erasure_markers WHERE id IN
      ('70000000-0000-0000-0000-000000000001','71000000-0000-0000-0000-000000000001')) OR
    NOT EXISTS (SELECT 1 FROM public.trackers WHERE id='70000000-0000-0000-0000-000000000001') OR
    NOT EXISTS (SELECT 1 FROM public.tracker_entries WHERE id='71000000-0000-0000-0000-000000000001') THEN
  RAISE EXCEPTION 'Erasure was not atomic on failure';
 END IF;
 BEGIN
  PERFORM public.erase_tracker_records(array_fill('70000000-0000-0000-0000-000000000001'::uuid, ARRAY[5001]));
  RAISE EXCEPTION 'Oversized erasure accepted';
 EXCEPTION WHEN invalid_parameter_value THEN NULL; END;
 BEGIN
  PERFORM public.erase_tracker_records(ARRAY[NULL]::uuid[]);
  RAISE EXCEPTION 'NULL identifier accepted';
 EXCEPTION WHEN invalid_parameter_value THEN NULL; END;
END $$;
RESET ROLE;
DO $$ BEGIN
 IF EXISTS (SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
            WHERE n.nspname='public' AND p.proname IN
              ('erase_tracker_records','lifeos_guard_erased_tracker_record') AND
              (p.prosecdef OR NOT ('search_path=""'=ANY(p.proconfig)))) THEN
  RAISE EXCEPTION 'Erasure function privilege/search path drift';
 END IF;
 IF has_table_privilege('authenticated','public.tracker_erasure_markers','TRUNCATE') OR
    has_table_privilege('authenticated','public.tracker_erasure_markers','UPDATE') OR
    has_table_privilege('authenticated','public.tracker_erasure_markers','DELETE') OR
    has_table_privilege('service_role','public.tracker_erasure_markers','INSERT') THEN
  RAISE EXCEPTION 'Unexpected marker privileges';
 END IF;
END $$;
ROLLBACK;
\echo PASS: snapshot rejection, atomic rollback, input bounds, least privileges, fixed search path.
