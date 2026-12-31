-- Synthetic LOCAL disposable replay only. Never production.
-- Prerequisites: replay with automatic public Data API grants disabled,
-- candidate migration applied, and ACL-neutral seed. No self-grants here.
-- This checks SQL privileges and RLS under SET ROLE. HTTP/gateway/JWT-signature
-- validation and full migration replay are separate acceptance evidence.
\set ON_ERROR_STOP on
BEGIN;

DO $catalog$
DECLARE
  t text; p text; r text; c record; expected boolean; expected_columns text[];
  targets text[] := ARRAY['trackers','tracker_entries','subscriptions','webhook_events',
    'households','household_members','household_invitations','user_profiles',
    'weekly_insights','ai_memory_facts','device_health_kit'];
BEGIN
  FOREACH t IN ARRAY targets LOOP
    IF NOT (SELECT relrowsecurity FROM pg_class WHERE oid = ('public.'||t)::regclass) THEN
      RAISE EXCEPTION 'RLS missing on %',t;
    END IF;
    -- UUID defaults need no sequence grants. New sequence-backed columns need
    -- a separate privilege decision rather than broad sequence restoration.
    IF EXISTS (SELECT 1 FROM pg_attribute a JOIN pg_attrdef d
      ON d.adrelid=a.attrelid AND d.adnum=a.attnum
      WHERE a.attrelid=('public.'||t)::regclass
        AND (a.attidentity<>'' OR pg_get_expr(d.adbin,d.adrelid) ~* 'nextval')) THEN
      RAISE EXCEPTION 'sequence-backed target needs separate contract: %',t;
    END IF;
    -- Cutover changes DML defaults; TRUNCATE/REFERENCES/TRIGGER are checked
    -- for the client roles on every public relation further below.
    FOREACH r IN ARRAY ARRAY['anon','authenticated','service_role'] LOOP
      FOREACH p IN ARRAY ARRAY['SELECT','INSERT','UPDATE','DELETE'] LOOP
        -- REVOKED_JOB_ROLE (L2-110): the job role works through owner-rights RPCs.
        expected := r='authenticated' AND t IN ('trackers','tracker_entries');
        IF has_table_privilege(r,'public.'||t,p) IS DISTINCT FROM expected THEN
          RAISE EXCEPTION 'unexpected table privilege %.% % (expected %); check defaults/seed',r,t,p,expected;
        END IF;
      END LOOP;
      -- Check effective COLUMN privileges too; table-only ACL checks miss these.
      FOR c IN SELECT attname FROM pg_attribute
        WHERE attrelid=('public.'||t)::regclass AND attnum>0 AND NOT attisdropped LOOP
        FOREACH p IN ARRAY ARRAY['SELECT','INSERT','UPDATE'] LOOP
          expected := r='authenticated' AND t IN ('trackers','tracker_entries');
          IF r='authenticated' AND t='subscriptions' AND p='SELECT' THEN
            expected := c.attname = ANY(ARRAY['user_id','tier','status','expires_at',
              'grace_period_expires_at','product_id','latest_transaction_id',
              'original_transaction_id','last_notification_at']);
          ELSIF r='service_role' AND t='subscriptions' AND p='SELECT' THEN
            -- What ai_gateway_reserve reads to know the plan.
            expected := c.attname = ANY(ARRAY['user_id','tier','product_id','status',
              'environment','expires_at','grace_period_expires_at']);
          END IF;
          IF has_column_privilege(r,'public.'||t,c.attname,p) IS DISTINCT FROM expected THEN
            RAISE EXCEPTION 'unexpected column privilege %.%.% % (expected %)',r,t,c.attname,p,expected;
          END IF;
        END LOOP;
      END LOOP;
    END LOOP;
  END LOOP;
  IF EXISTS (SELECT 1 FROM pg_policy WHERE polrelid='public.webhook_events'::regclass) THEN
    RAISE EXCEPTION 'backend ledger unexpectedly has row policies';
  END IF;
  -- Existing views and RPCs are independent surfaces, not table grant aliases.
  FOREACH t IN ARRAY ARRAY['v_tracker_daily_agg','v_unattributed_purchases','v_webhook_dead_letters'] LOOP
    FOREACH r IN ARRAY ARRAY['anon','authenticated'] LOOP
      IF has_table_privilege(r,'public.'||t,'SELECT') OR has_any_column_privilege(r,'public.'||t,'SELECT') THEN
        RAISE EXCEPTION 'unexpected client view grant %.%',r,t;
      END IF;
    END LOOP;
  END LOOP;
  -- RLS cannot restrain these table-level privileges; derived from pg_class so
  -- a relation this file never names is covered too.
  FOR c IN SELECT oid, relname FROM pg_class
    WHERE relnamespace='public'::regnamespace AND relkind IN ('r','v','m','p','f') LOOP
    FOREACH r IN ARRAY ARRAY['anon','authenticated'] LOOP
      FOREACH p IN ARRAY ARRAY['TRUNCATE','REFERENCES','TRIGGER']
        || CASE WHEN current_setting('server_version_num')::int>=170000 THEN ARRAY['MAINTAIN'] ELSE ARRAY[]::text[] END LOOP
        IF has_table_privilege(r,c.oid,p) THEN
          RAISE EXCEPTION 'client role holds table-level privilege %.% %',r,c.relname,p;
        END IF;
      END LOOP;
    END LOOP;
  END LOOP;
  -- Future tables must not receive them either (the cutover leaves them in).
  IF EXISTS (SELECT 1 FROM pg_default_acl d, LATERAL aclexplode(d.defaclacl) a
    WHERE d.defaclrole='postgres'::regrole AND d.defaclnamespace='public'::regnamespace
      AND d.defaclobjtype='r' AND a.grantee IN ('anon'::regrole,'authenticated'::regrole)
      AND a.privilege_type IN ('TRUNCATE','REFERENCES','TRIGGER','MAINTAIN')) THEN
    RAISE EXCEPTION 'postgres default ACL still grants client roles TRUNCATE/REFERENCES/TRIGGER/MAINTAIN on new tables';
  END IF;
  IF has_function_privilege('anon','public.consume_household_invitation(text)','EXECUTE')
    OR has_function_privilege('anon','public.erase_tracker_records(uuid[],uuid[],uuid[])','EXECUTE')
    OR has_function_privilege('authenticated','public.consume_household_invitation(text)','EXECUTE')
    OR NOT has_function_privilege('service_role','public.consume_household_invitation(text)','EXECUTE')
    OR NOT has_function_privilege('authenticated','public.erase_tracker_records(uuid[],uuid[],uuid[])','EXECUTE') THEN
    RAISE EXCEPTION 'existing invitation/erasure RPC role boundary changed';
  END IF;
END
$catalog$;
\echo 'PASS SQL catalog: exact per-role table/column privileges, no client TRUNCATE/REFERENCES/TRIGGER, RLS, independent view/RPC boundaries'

INSERT INTO auth.users(id) VALUES
 ('91100000-0000-0000-0000-000000000001'),('91100000-0000-0000-0000-000000000002');
-- The sign-in of the first owner: the tracker tables ask for one.
INSERT INTO auth.sessions(id,user_id) VALUES
 ('91100000-0000-0000-0000-000000000001','91100000-0000-0000-0000-000000000001');
INSERT INTO public.trackers(id,user_id,title) VALUES
 ('91100000-0000-0000-0000-000000000101','91100000-0000-0000-0000-000000000001','owner A'),
 ('91100000-0000-0000-0000-000000000102','91100000-0000-0000-0000-000000000002','owner B');
INSERT INTO public.tracker_entries(id,user_id,tracker_id,occurred_at,value_text) VALUES
 ('91100000-0000-0000-0000-000000000201','91100000-0000-0000-0000-000000000001','91100000-0000-0000-0000-000000000101',now(),'A'),
 ('91100000-0000-0000-0000-000000000202','91100000-0000-0000-0000-000000000002','91100000-0000-0000-0000-000000000102',now(),'B');
INSERT INTO public.subscriptions(user_id,store,product_id,tier,period,status,original_transaction_id,store_event_at) VALUES
 ('91100000-0000-0000-0000-000000000001','apple','p1','plus','monthly','active','grant-owner-a',now()),
 ('91100000-0000-0000-0000-000000000002','apple','p2','plus','monthly','active','grant-owner-b',now());

SET LOCAL ROLE anon;
SELECT set_config('request.jwt.claims','{}',true);
DO $anon$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['trackers','tracker_entries','subscriptions','webhook_events'] LOOP
    BEGIN
      EXECUTE format('SELECT 1 FROM public.%I',t);
      RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='anonymous table access accepted';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;
  END LOOP;
END
$anon$;
RESET ROLE;
\echo 'PASS SQL anon: permission denied (not misreported as RLS-empty)'

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims','{"sub":"91100000-0000-0000-0000-000000000001","role":"authenticated","session_id":"91100000-0000-0000-0000-000000000001"}',true);
DO $owner$
DECLARE t text; n integer;
BEGIN
  FOREACH t IN ARRAY ARRAY['trackers','tracker_entries'] LOOP
    EXECUTE format('SELECT count(*) FROM public.%I',t) INTO n;
    IF n<>1 THEN RAISE EXCEPTION 'owner SELECT positive failed %: %',t,n; END IF;
    -- A real grant exists above; zero rows now measures row-policy exclusion.
    EXECUTE format('UPDATE public.%I SET updated_at=now() WHERE user_id=$1',t)
      USING '91100000-0000-0000-0000-000000000002'::uuid;
    GET DIAGNOSTICS n=ROW_COUNT;
    IF n<>0 THEN RAISE EXCEPTION 'cross-user UPDATE accepted %',t; END IF;
    EXECUTE format('DELETE FROM public.%I WHERE user_id=$1',t)
      USING '91100000-0000-0000-0000-000000000002'::uuid;
    GET DIAGNOSTICS n=ROW_COUNT;
    IF n<>0 THEN RAISE EXCEPTION 'cross-user DELETE accepted %',t; END IF;
    BEGIN
      EXECUTE format('UPDATE public.%I SET user_id=$1 WHERE user_id=$2',t)
        USING '91100000-0000-0000-0000-000000000002'::uuid,'91100000-0000-0000-0000-000000000001'::uuid;
      RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='owner reassignment accepted';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;
  END LOOP;
  BEGIN
    INSERT INTO public.trackers(user_id,title) VALUES('91100000-0000-0000-0000-000000000002','forged');
    RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='forged tracker owner accepted';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
  BEGIN
    INSERT INTO public.tracker_entries(user_id,occurred_at) VALUES('91100000-0000-0000-0000-000000000002',now());
    RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='forged entry owner accepted';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
  INSERT INTO public.trackers(id,user_id,title) VALUES
    ('91100000-0000-0000-0000-000000000103',auth.uid(),'new owner row');
  INSERT INTO public.tracker_entries(id,user_id,tracker_id,occurred_at) VALUES
    ('91100000-0000-0000-0000-000000000203',auth.uid(),'91100000-0000-0000-0000-000000000103',now());
  UPDATE public.trackers SET title='changed' WHERE id='91100000-0000-0000-0000-000000000103';
  GET DIAGNOSTICS n=ROW_COUNT;
  IF n<>1 THEN RAISE EXCEPTION 'own tracker UPDATE failed'; END IF;
  UPDATE public.tracker_entries SET value_text='changed' WHERE id='91100000-0000-0000-0000-000000000203';
  GET DIAGNOSTICS n=ROW_COUNT;
  IF n<>1 THEN RAISE EXCEPTION 'own entry UPDATE failed'; END IF;
  DELETE FROM public.tracker_entries WHERE id='91100000-0000-0000-0000-000000000203';
  GET DIAGNOSTICS n=ROW_COUNT;
  IF n<>1 THEN RAISE EXCEPTION 'own entry DELETE failed'; END IF;
  DELETE FROM public.trackers WHERE id='91100000-0000-0000-0000-000000000103';
  GET DIAGNOSTICS n=ROW_COUNT;
  IF n<>1 THEN RAISE EXCEPTION 'own tracker DELETE failed'; END IF;
  -- Mirror PremiumService's columns, ownership filter and order.
  SELECT count(*) INTO n FROM (SELECT tier,status,expires_at,grace_period_expires_at,
    product_id,latest_transaction_id,original_transaction_id,last_notification_at
    FROM public.subscriptions WHERE user_id=auth.uid()
    ORDER BY last_notification_at DESC NULLS LAST LIMIT 1) s;
  IF n<>1 THEN RAISE EXCEPTION 'subscription owner SELECT positive failed'; END IF;
  SELECT count(*) INTO n FROM public.subscriptions WHERE user_id='91100000-0000-0000-0000-000000000002';
  IF n<>0 THEN RAISE EXCEPTION 'subscription cross-owner SELECT accepted'; END IF;
  BEGIN
    PERFORM raw_payload FROM public.subscriptions;
    RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='client raw subscription payload read accepted';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
  BEGIN
    UPDATE public.subscriptions SET tier='pro' WHERE user_id=auth.uid();
    RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='client entitlement write accepted';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
  BEGIN
    INSERT INTO public.webhook_events(store,event_id) VALUES('apple','client-forged-event');
    RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='client ledger write accepted';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
END
$owner$;
RESET ROLE;
\echo 'PASS SQL authenticated: own CRUD, cross-owner invisibility, reassignment/forgery denial, entitlement read-only'

-- Backend cleanup fixtures include another household's consumed invitation;
-- its link is nulled while the invitation and other owner's data must survive.
INSERT INTO public.households(id,owner_id,name) VALUES
 ('91100000-0000-0000-0000-000000000301','91100000-0000-0000-0000-000000000001','A household'),
 ('91100000-0000-0000-0000-000000000302','91100000-0000-0000-0000-000000000002','B household');
INSERT INTO public.household_members(household_id,user_id,role) VALUES
 ('91100000-0000-0000-0000-000000000302','91100000-0000-0000-0000-000000000001','partner'),
 ('91100000-0000-0000-0000-000000000302','91100000-0000-0000-0000-000000000002','owner');
INSERT INTO public.household_invitations(household_id,code,invited_by,consumed_by,consumed_at) VALUES
 ('91100000-0000-0000-0000-000000000302','grant-surviving-invite','91100000-0000-0000-0000-000000000002','91100000-0000-0000-0000-000000000001',now()),
 ('91100000-0000-0000-0000-000000000302','grant-deleted-invite','91100000-0000-0000-0000-000000000001',null,null);
DO $fixtures$
DECLARE t text;
BEGIN
 FOREACH t IN ARRAY ARRAY['user_profiles','weekly_insights','ai_memory_facts','device_health_kit'] LOOP
  EXECUTE format('INSERT INTO public.%I(user_id) VALUES($1),($2)',t)
    USING '91100000-0000-0000-0000-000000000001'::uuid,'91100000-0000-0000-0000-000000000002'::uuid;
 END LOOP;
END
$fixtures$;

SET LOCAL ROLE service_role;
SELECT set_config('request.jwt.claims','{"role":"service_role"}',true);
DO $backend$
DECLARE t text; op text; step text; a constant uuid := '91100000-0000-0000-0000-000000000001';
BEGIN
  -- No direct write or whole-row read on any of these tables.
  FOREACH t IN ARRAY ARRAY['trackers','tracker_entries','subscriptions','webhook_events',
    'households','household_members','household_invitations','user_profiles',
    'weekly_insights','ai_memory_facts','device_health_kit'] LOOP
    FOREACH op IN ARRAY ARRAY['SELECT * FROM public.%I','DELETE FROM public.%I',
      'INSERT INTO public.%I DEFAULT VALUES'] LOOP
      BEGIN
        EXECUTE format(op,t);
        RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE=format('job role: accepted '||op,t);
      EXCEPTION WHEN insufficient_privilege THEN NULL;
      END;
    END LOOP;
  END LOOP;
  BEGIN
    UPDATE public.subscriptions SET tier='pro' WHERE user_id=a;
    RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='job role changed a plan directly';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
  BEGIN
    UPDATE public.household_invitations SET consumed_by=null WHERE consumed_by=a;
    RAISE EXCEPTION USING ERRCODE='P0002',MESSAGE='job role changed an invitation directly';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
  -- The same work through the RPCs: a store write, the ledger, the clean-up.
  PERFORM public.store_subscription_write(jsonb_build_object('user_id',a,'store','apple','product_id','p1',
    'tier','pro','period','monthly','status','active','original_transaction_id','grant-owner-a',
    'store_event_at',now()+interval '1 minute'));
  IF NOT EXISTS(SELECT 1 FROM public.subscriptions WHERE user_id=a AND tier='pro') THEN
    RAISE EXCEPTION 'service subscription write through the RPC failed';
  END IF;
  PERFORM public.webhook_event_insert('google','grant-service-event',null,null,null,'applied',null,null,null);
  PERFORM public.webhook_event_settle('google','grant-service-event','duplicate');
  IF public.webhook_event_outcome('google','grant-service-event') IS DISTINCT FROM 'duplicate' THEN
    RAISE EXCEPTION 'service ledger through the RPCs failed';
  END IF;
  PERFORM public.webhook_event_release('google','grant-service-event');
  IF public.webhook_event_outcome('google','grant-service-event') IS NOT NULL THEN
    RAISE EXCEPTION 'service ledger release failed';
  END IF;
  FOREACH step IN ARRAY ARRAY['invitation-consumer','invitation-inviter','household-membership','owned-household',
    'tracker-entries','trackers','profile','weekly-insights',
    'ai-memory','subscriptions','device-health-kit','webhook-ledger-identity'] LOOP
    PERFORM public.delete_account_cleanup_step(a,step);
  END LOOP;
END
$backend$;
RESET ROLE;
DO $survivors$
DECLARE n integer; t text;
BEGIN
 FOREACH t IN ARRAY ARRAY['tracker_entries','trackers','user_profiles','weekly_insights','ai_memory_facts','subscriptions','device_health_kit','household_members'] LOOP
  EXECUTE format('SELECT count(*) FROM public.%I WHERE user_id=$1',t) INTO n USING '91100000-0000-0000-0000-000000000001'::uuid;
  IF n<>0 THEN RAISE EXCEPTION 'rows of the deleted account left in %: %',t,n; END IF;
 END LOOP;
 IF EXISTS(SELECT 1 FROM public.households WHERE owner_id='91100000-0000-0000-0000-000000000001')
   OR EXISTS(SELECT 1 FROM public.household_invitations WHERE invited_by='91100000-0000-0000-0000-000000000001') THEN
  RAISE EXCEPTION 'household rows of the deleted account left';
 END IF;
 FOREACH t IN ARRAY ARRAY['tracker_entries','trackers','user_profiles','weekly_insights','ai_memory_facts','subscriptions','device_health_kit'] LOOP
  EXECUTE format('SELECT count(*) FROM public.%I WHERE user_id=$1',t) INTO n USING '91100000-0000-0000-0000-000000000002'::uuid;
  IF n<>1 THEN RAISE EXCEPTION 'other owner did not survive cleanup %: %',t,n; END IF;
 END LOOP;
 IF NOT EXISTS(SELECT 1 FROM public.household_invitations WHERE code='grant-surviving-invite'
   AND consumed_by IS NULL AND consumed_at IS NOT NULL)
   OR NOT EXISTS(SELECT 1 FROM public.households WHERE id='91100000-0000-0000-0000-000000000302')
   OR NOT EXISTS(SELECT 1 FROM public.household_members WHERE household_id='91100000-0000-0000-0000-000000000302'
     AND user_id='91100000-0000-0000-0000-000000000002') THEN
  RAISE EXCEPTION 'other owner household/invitation was damaged';
 END IF;
END
$survivors$;
\echo 'PASS SQL service: no direct table access, store write, ledger and every deletion step through RPCs, unrelated owner preserved'
ROLLBACK;
