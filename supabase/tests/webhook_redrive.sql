-- LIFEOS-P0-05 — a store notification that fails to land must be re-driven,
-- and must eventually stop being re-driven.
--
-- Run with: bash tool/rls_contract_check.sh (runs every file in supabase/tests)
--
-- Roadmap §9 P0-05 asks for "retry/dead-letter". The independent review found
-- none: both webhook functions record outcome='error' and return 500, and the
-- only retry in the system belongs to Apple and Google. That is a real retry —
-- but it is THEIRS, it is bounded, and when their window closes the event is
-- gone. Recording the failure is visibility, not re-drive.
--
-- The failure being recovered from is a database upsert, so the recovery lives
-- in the database: no scheduler secret, no HTTP call back into an edge
-- function, and provable against a real Postgres rather than a mock.
\set ON_ERROR_STOP on

BEGIN;

DO $redrive$
DECLARE
  uid   uuid := '88888888-8888-8888-8888-888888888888';
  otid  text := 'otid-redrive-test';
  got   text;
  n     int;
  attempts_seen int;
BEGIN
  INSERT INTO auth.users (id, instance_id, aud, role, email,
                          encrypted_password, created_at, updated_at)
  VALUES (uid, '00000000-0000-0000-0000-000000000000', 'authenticated',
          'authenticated', 'redrive@iap.test', 'x', now(), now())
  ON CONFLICT (id) DO NOTHING;

  -- A webhook that could not write its row. This is what apple-asn-v2 /
  -- google-rtdn record when the upsert fails: the event, plus — and this is
  -- the part that did not exist — the row it was trying to write.
  INSERT INTO public.webhook_events (
    store, event_id, user_id, original_transaction_id,
    notification_type, outcome, redrive_payload)
  VALUES ('apple', 'evt-redrive-1', uid, otid, 'DID_RENEW', 'error',
          jsonb_build_object(
            'user_id', uid,
            'store', 'apple',
            'product_id', 'pro_monthly',
            'tier', 'pro',
            'period', 'monthly',
            'status', 'active',
            'original_transaction_id', otid,
            'store_event_at', '2026-08-20T10:00:00Z'));

  -- Nothing has been applied yet: the buyer paid and has no row.
  SELECT count(*) INTO n FROM public.subscriptions
   WHERE original_transaction_id = otid;
  IF n <> 0 THEN
    RAISE EXCEPTION 'POSITIVE CONTROL FAILED: the row already exists, so the assertions below prove nothing';
  END IF;

  PERFORM public.redrive_failed_subscription_writes();

  SELECT status INTO got FROM public.subscriptions
   WHERE original_transaction_id = otid;
  IF got IS DISTINCT FROM 'active' THEN
    RAISE EXCEPTION 'NO RE-DRIVE: a failed notification was never re-applied (status=%) — the buyer paid and the store''s own retry window has closed', got;
  END IF;

  SELECT outcome INTO got FROM public.webhook_events
   WHERE event_id = 'evt-redrive-1';
  IF got <> 'applied_on_redrive' THEN
    RAISE EXCEPTION 'the re-driven event still reads outcome=% — it will be re-driven forever', got;
  END IF;

  -- Re-driving must be idempotent: a second pass must not touch a settled row.
  PERFORM public.redrive_failed_subscription_writes();
  SELECT count(*) INTO n FROM public.subscriptions
   WHERE original_transaction_id = otid;
  IF n <> 1 THEN
    RAISE EXCEPTION 'a second re-drive pass produced % rows', n;
  END IF;

  -- A payload that can NEVER succeed must stop, or the queue grinds forever
  -- and hides the events that could still be recovered. Here: a user_id that
  -- does not exist, so the FK rejects it on every attempt.
  INSERT INTO public.webhook_events (
    store, event_id, original_transaction_id,
    notification_type, outcome, redrive_payload)
  VALUES ('apple', 'evt-redrive-poison', 'otid-poison', 'DID_RENEW', 'error',
          jsonb_build_object(
            'user_id', '00000000-0000-0000-0000-0000000000ff',
            'store', 'apple',
            'product_id', 'pro_monthly',
            'tier', 'pro',
            'period', 'monthly',
            'status', 'active',
            'original_transaction_id', 'otid-poison',
            'store_event_at', '2026-08-20T10:00:00Z'));

  FOR n IN 1..10 LOOP
    PERFORM public.redrive_failed_subscription_writes();
  END LOOP;

  SELECT outcome, redrive_attempts INTO got, attempts_seen
    FROM public.webhook_events WHERE event_id = 'evt-redrive-poison';
  IF got <> 'dead_letter' THEN
    RAISE EXCEPTION 'a permanently failing event is still outcome=% after ten passes — it will be retried forever', got;
  END IF;
  IF attempts_seen > 5 THEN
    RAISE EXCEPTION 'a dead-lettered event kept being attempted (% attempts) after it was given up on', attempts_seen;
  END IF;

  -- One poisoned event must not stop the queue: the next recoverable event
  -- still lands. A re-drive that aborts the whole batch on the first failure
  -- is how a single bad row costs everyone else their subscription.
  INSERT INTO public.webhook_events (
    store, event_id, user_id, original_transaction_id,
    notification_type, outcome, redrive_payload)
  VALUES ('apple', 'evt-redrive-2', uid, 'otid-redrive-2', 'DID_RENEW',
          'error',
          jsonb_build_object(
            'user_id', uid,
            'store', 'apple',
            'product_id', 'plus_monthly',
            'tier', 'plus',
            'period', 'monthly',
            'status', 'active',
            'original_transaction_id', 'otid-redrive-2',
            'store_event_at', '2026-08-20T10:00:00Z'));

  PERFORM public.redrive_failed_subscription_writes();

  SELECT status INTO got FROM public.subscriptions
   WHERE original_transaction_id = 'otid-redrive-2';
  IF got IS DISTINCT FROM 'active' THEN
    RAISE EXCEPTION 'a recoverable event was skipped because a poisoned one shared the batch (status=%)', got;
  END IF;

  -- The stale-notification trigger still governs a re-drive. A re-drive is a
  -- write like any other, and a queued OLD event landing after newer state is
  -- exactly the ordering hazard 20260820100000 exists to stop — arriving late
  -- is the whole nature of a re-drive.
  UPDATE public.subscriptions
     SET status = 'expired', store_event_at = '2026-08-20T12:00:00Z'
   WHERE original_transaction_id = otid;

  INSERT INTO public.webhook_events (
    store, event_id, user_id, original_transaction_id,
    notification_type, outcome, redrive_payload)
  VALUES ('apple', 'evt-redrive-stale', uid, otid, 'DID_RENEW', 'error',
          jsonb_build_object(
            'user_id', uid,
            'store', 'apple',
            'product_id', 'pro_monthly',
            'tier', 'pro',
            'period', 'monthly',
            'status', 'active',
            'original_transaction_id', otid,
            'store_event_at', '2026-08-20T09:00:00Z'));

  PERFORM public.redrive_failed_subscription_writes();

  SELECT status INTO got FROM public.subscriptions
   WHERE original_transaction_id = otid;
  IF got <> 'expired' THEN
    RAISE EXCEPTION 'a re-driven STALE event revived a cancelled subscription (status=%) — the re-drive bypassed the ordering trigger', got;
  END IF;

  -- An event with nothing to replay must never be picked up: the older
  -- error records, written before redrive_payload existed, carry no row.
  INSERT INTO public.webhook_events (store, event_id, outcome)
  VALUES ('apple', 'evt-redrive-nopayload', 'error');
  PERFORM public.redrive_failed_subscription_writes();
  SELECT outcome, redrive_attempts INTO got, attempts_seen
    FROM public.webhook_events WHERE event_id = 'evt-redrive-nopayload';
  -- Asserted on ATTEMPTS, not on outcome. Outcome alone proves nothing here:
  -- an unreplayable event that IS picked up fails its insert and is written
  -- back as 'error' anyway, so the outcome looks identical either way while
  -- the row is burning attempts and a batch slot on every pass until it
  -- dead-letters itself for no reason.
  IF attempts_seen <> 0 THEN
    RAISE EXCEPTION 'an event with no replayable payload was attempted % time(s) — it has nothing to replay and will dead-letter itself', attempts_seen;
  END IF;
  IF got <> 'error' THEN
    RAISE EXCEPTION 'an event with no replayable payload was consumed by the re-drive (outcome=%)', got;
  END IF;

  -- A drain that nothing calls drains nothing. This is the same defect the
  -- P0-05 review found in isEntitlementVerified — correct code, zero
  -- consumers — so the schedule is asserted, not assumed.
  --
  -- Conditional on pg_cron being installed rather than skipped outright: where
  -- the extension exists the job MUST exist, and an environment without it has
  -- nothing to assert. (An unconditional assertion would just be deleted the
  -- first time it failed on a bare CI image, which is how gates die.)
  IF EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'pg_cron') THEN
    IF NOT EXISTS (
      SELECT 1 FROM cron.job
       WHERE jobname = 'redrive-failed-subscription-writes' AND active
    ) THEN
      RAISE EXCEPTION 'the re-drive is not scheduled — failed store notifications queue up and nothing ever replays them';
    END IF;
  ELSE
    RAISE NOTICE 'pg_cron not installed here; re-drive SCHEDULE not asserted (the function itself was)';
  END IF;

  RAISE NOTICE 'WEBHOOK REDRIVE CONTRACT PASSED';
END
$redrive$;

ROLLBACK;
