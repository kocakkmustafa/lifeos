-- Synthetic fixtures only: run on a disposable LOCAL database, never production.
-- Discovered by tool/rls_contract_check.sh. The transaction leaves no fixtures.
-- JWT signature/gateway validation and household RLS redesign are out of scope.
\set ON_ERROR_STOP on
BEGIN;

DO $catalog$
DECLARE
  function_id oid := 'public.consume_household_invitation(text)'::regprocedure;
  table_id oid := 'public.webhook_events'::regclass;
  client_role text;
  privilege_name text;
BEGIN
  IF has_function_privilege('anon', function_id, 'EXECUTE') OR EXISTS (
    SELECT 1 FROM pg_proc p,
      LATERAL aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
    WHERE p.oid = function_id AND a.grantee = 0 AND a.privilege_type = 'EXECUTE'
  ) THEN
    RAISE EXCEPTION 'invitation RPC must not grant anon/PUBLIC EXECUTE';
  END IF;
  IF has_function_privilege('authenticated', function_id, 'EXECUTE') THEN
    RAISE EXCEPTION 'invitation RPC must not grant authenticated EXECUTE (no screen calls it)';
  END IF;
  IF NOT has_function_privilege('service_role', function_id, 'EXECUTE') OR
     NOT (SELECT prosecdef FROM pg_proc WHERE oid = function_id) THEN
    RAISE EXCEPTION 'legitimate invitation RPC privileges/definer contract lost';
  END IF;

  FOREACH client_role IN ARRAY ARRAY['anon', 'authenticated'] LOOP
    FOREACH privilege_name IN ARRAY ARRAY[
      'SELECT', 'INSERT', 'UPDATE', 'DELETE', 'TRUNCATE', 'REFERENCES', 'TRIGGER', 'MAINTAIN'
    ] LOOP
      IF has_table_privilege(client_role, table_id, privilege_name) THEN
        RAISE EXCEPTION 'webhook_events client table privilege: % %', client_role, privilege_name;
      END IF;
    END LOOP;
    FOREACH privilege_name IN ARRAY ARRAY['SELECT', 'INSERT', 'UPDATE', 'REFERENCES'] LOOP
      IF has_any_column_privilege(client_role, table_id, privilege_name) THEN
        RAISE EXCEPTION 'webhook_events client column privilege: % %', client_role, privilege_name;
      END IF;
    END LOOP;
  END LOOP;
  IF NOT (SELECT relrowsecurity FROM pg_class WHERE oid = table_id) OR
     EXISTS (SELECT 1 FROM pg_policy WHERE polrelid = table_id) THEN
    RAISE EXCEPTION 'webhook_events must retain RLS with no client policies';
  END IF;
  -- L2-110: the job role reaches the ledger only through webhook_event_*.
  FOREACH privilege_name IN ARRAY ARRAY['SELECT', 'INSERT', 'UPDATE', 'DELETE'] LOOP
    IF has_table_privilege('service_role', table_id, privilege_name) THEN
      RAISE EXCEPTION 'service webhook ledger table privilege: %', privilege_name;
    END IF;
  END LOOP;
END
$catalog$;
\echo 'PASS catalog: client grants denied, service/authenticated controls retained'

INSERT INTO auth.users(id) VALUES
  ('91000000-0000-0000-0000-000000000001'),
  ('91000000-0000-0000-0000-000000000002');
INSERT INTO public.households(id, owner_id, name) VALUES
  ('91000000-0000-0000-0000-000000000100',
   '91000000-0000-0000-0000-000000000001', 'Synthetic ACL household');
INSERT INTO public.household_invitations(id, household_id, code, invited_by, expires_at) VALUES
  ('91000000-0000-0000-0000-000000000101',
   '91000000-0000-0000-0000-000000000100', 'synthetic-acl-valid',
   '91000000-0000-0000-0000-000000000001', now() + interval '1 hour'),
  ('91000000-0000-0000-0000-000000000102',
   '91000000-0000-0000-0000-000000000100', 'synthetic-acl-expired',
   '91000000-0000-0000-0000-000000000001', now() - interval '1 hour');

SET LOCAL ROLE anon;
SELECT set_config('request.jwt.claims', '{}', true);
DO $anonymous$
DECLARE candidate_code text;
BEGIN
  FOREACH candidate_code IN ARRAY ARRAY[
    'synthetic-acl-valid', 'synthetic-acl-unknown', NULL
  ]::text[] LOOP
    BEGIN
      PERFORM public.consume_household_invitation(candidate_code);
      RAISE EXCEPTION USING ERRCODE = 'P0002', MESSAGE = 'anonymous invocation accepted';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;
  END LOOP;
  BEGIN
    PERFORM 1 FROM public.webhook_events;
    RAISE EXCEPTION USING ERRCODE = 'P0002', MESSAGE = 'anonymous ledger read accepted';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
  BEGIN
    INSERT INTO public.webhook_events(store, event_id) VALUES ('apple', 'synthetic-anon-event');
    RAISE EXCEPTION USING ERRCODE = 'P0002', MESSAGE = 'anonymous ledger insert accepted';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
END
$anonymous$;
RESET ROLE;
DO $unchanged$
BEGIN
  IF EXISTS (SELECT 1 FROM public.household_members
              WHERE household_id = '91000000-0000-0000-0000-000000000100') OR
     EXISTS (SELECT 1 FROM public.household_invitations
              WHERE id = '91000000-0000-0000-0000-000000000101'
                AND (consumed_at IS NOT NULL OR consumed_by IS NOT NULL)) THEN
    RAISE EXCEPTION 'denied anon call changed invitation/membership';
  END IF;
END
$unchanged$;
\echo 'PASS anonymous: valid/invalid/NULL denied before invocation; no side effects'

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims',
  '{"sub":"91000000-0000-0000-0000-000000000002","role":"authenticated"}', true);
DO $authenticated$
BEGIN
  BEGIN
    PERFORM public.consume_household_invitation('synthetic-acl-valid');
    RAISE EXCEPTION USING ERRCODE = 'P0002', MESSAGE = 'signed-in invocation accepted';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
  BEGIN
    PERFORM 1 FROM public.webhook_events;
    RAISE EXCEPTION USING ERRCODE = 'P0002', MESSAGE = 'authenticated ledger read accepted';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
  BEGIN
    INSERT INTO public.webhook_events(store, event_id) VALUES ('apple', 'synthetic-client-event');
    RAISE EXCEPTION USING ERRCODE = 'P0002', MESSAGE = 'authenticated ledger insert accepted';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
END
$authenticated$;
RESET ROLE;

-- The server role keeps the function; the invitee is still the caller named in
-- the claims, so the body's own binding is what is tested here.
SET LOCAL ROLE service_role;
SELECT set_config('request.jwt.claims',
  '{"sub":"91000000-0000-0000-0000-000000000002","role":"authenticated"}', true);
DO $invitee$
DECLARE candidate_code text;
BEGIN
  IF public.consume_household_invitation('synthetic-acl-valid') IS NULL THEN
    RAISE EXCEPTION 'legitimate invitation did not return membership';
  END IF;
  FOREACH candidate_code IN ARRAY ARRAY[
    'synthetic-acl-valid', 'synthetic-acl-expired', 'synthetic-acl-unknown'
  ] LOOP
    BEGIN
      PERFORM public.consume_household_invitation(candidate_code);
      RAISE EXCEPTION USING ERRCODE = 'P0002', MESSAGE = 'invalid/replayed invite accepted';
    EXCEPTION WHEN raise_exception THEN
      IF SQLERRM <> 'invalid_or_expired_invitation' THEN RAISE; END IF;
    END;
  END LOOP;
END
$invitee$;
RESET ROLE;
DO $identity$
BEGIN
  IF (SELECT count(*) FROM public.household_members
       WHERE household_id = '91000000-0000-0000-0000-000000000100'
         AND user_id = '91000000-0000-0000-0000-000000000002' AND role = 'partner') <> 1 OR
     NOT EXISTS (SELECT 1 FROM public.household_invitations
       WHERE id = '91000000-0000-0000-0000-000000000101' AND consumed_at IS NOT NULL
         AND consumed_by = '91000000-0000-0000-0000-000000000002') OR
     EXISTS (SELECT 1 FROM public.household_invitations
       WHERE id = '91000000-0000-0000-0000-000000000102' AND consumed_at IS NOT NULL) THEN
    RAISE EXCEPTION 'invitation caller identity, intended role or expiry contract changed';
  END IF;
END
$identity$;
\echo 'PASS authenticated refused; server role: caller-bound membership, intended role, expiry and replay'

SET LOCAL ROLE service_role;
SELECT set_config('request.jwt.claims', '{}', true);
DO $service$
BEGIN
  BEGIN
    INSERT INTO public.webhook_events(store, event_id) VALUES ('apple', 'synthetic-service-event');
    RAISE EXCEPTION USING ERRCODE = 'P0002', MESSAGE = 'direct service ledger write accepted';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
  BEGIN
    PERFORM 1 FROM public.webhook_events;
    RAISE EXCEPTION USING ERRCODE = 'P0002', MESSAGE = 'direct service ledger read accepted';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
  PERFORM public.webhook_event_insert('apple', 'synthetic-service-event', null, null, null, 'received', null, null, null);
  PERFORM public.webhook_event_settle('apple', 'synthetic-service-event', 'applied');
  IF public.webhook_event_outcome('apple', 'synthetic-service-event') IS DISTINCT FROM 'applied' THEN
    RAISE EXCEPTION 'service webhook insert/settle/read control failed';
  END IF;
  PERFORM public.webhook_event_release('apple', 'synthetic-service-event');
  IF public.webhook_event_outcome('apple', 'synthetic-service-event') IS NOT NULL THEN
    RAISE EXCEPTION 'service webhook retry-delete control failed';
  END IF;
END
$service$;
RESET ROLE;
\echo 'PASS service: webhook ledger only through its RPCs, no direct table access'
ROLLBACK;
