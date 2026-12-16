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
  uid2  uuid := '99999999-9999-9999-9999-999999999999';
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

  -- A REAL second account. Using a non-existent uuid here would make the
  -- re-attribution attempt fail on the foreign key instead of being rejected
  -- on its merits, and the test would pass for the wrong reason.
  INSERT INTO auth.users (id, instance_id, aud, role, email,
                          encrypted_password, created_at, updated_at)
  VALUES (uid2, '00000000-0000-0000-0000-000000000000', 'authenticated',
          'authenticated', 'redrive2@iap.test', 'x', now(), now())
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

  -- ── R2 review 2026-08-21, reproduced P0/P1 findings ───────────────────────

  -- P0: a payload with NO store clock BYPASSES the ordering trigger entirely.
  -- 20260820120000 makes a clockless write INHERIT the mark, so it compares
  -- EQUAL, and the trigger only rejects strictly-older — so it applies. The
  -- re-drive's whole ordering guarantee is void for exactly the input class
  -- that migration calls realistic ("malformed, truncated, or schema-changed").
  -- Measured by the reviewer: an active Plus subscriber was overwritten with
  -- tier=free status=expired AND moved to a different account.
  INSERT INTO public.subscriptions (
    user_id, store, product_id, tier, period, status,
    original_transaction_id, store_event_at)
  VALUES (uid, 'apple', 'plus_monthly', 'plus', 'monthly', 'active',
          'otid-clockless', '2026-08-20T11:00:00Z');

  INSERT INTO public.webhook_events (
    store, event_id, user_id, original_transaction_id,
    notification_type, outcome, redrive_payload)
  VALUES ('apple', 'evt-clockless', uid, 'otid-clockless', 'EXPIRED', 'error',
          jsonb_build_object(
            'user_id', uid2,
            'store', 'apple',
            'product_id', 'plus_monthly',
            'tier', 'free',
            'period', 'monthly',
            'status', 'expired',
            'original_transaction_id', 'otid-clockless'));

  PERFORM public.redrive_failed_subscription_writes();

  SELECT status INTO got FROM public.subscriptions
   WHERE original_transaction_id = 'otid-clockless';
  IF got <> 'active' THEN
    RAISE EXCEPTION 'CLOCKLESS REPLAY APPLIED: a re-driven payload with no store_event_at overwrote a live subscription (status=%) — it inherited the ordering mark, compared EQUAL, and sailed past the trigger', got;
  END IF;

  SELECT outcome INTO got FROM public.webhook_events
   WHERE event_id = 'evt-clockless';
  IF got <> 'dead_letter' THEN
    RAISE EXCEPTION 'a payload with no store clock is still queued (outcome=%) — it can never be ordered, so retrying it can only ever be a coin flip', got;
  END IF;

  -- P0: a re-drive must never MOVE a subscription to another account.
  SELECT user_id::text INTO got FROM public.subscriptions
   WHERE original_transaction_id = 'otid-clockless';
  IF got <> uid::text THEN
    RAISE EXCEPTION 'RE-ATTRIBUTED: the re-drive moved a live subscription from % to % — user_id comes from a client-supplied account token', uid, got;
  END IF;

  -- ...but attributing a row that has NO owner yet is the point of the
  -- backfill, so that direction must still work (positive control).
  INSERT INTO public.subscriptions (
    store, product_id, tier, period, status,
    original_transaction_id, store_event_at)
  VALUES ('apple', 'pro_monthly', 'pro', 'monthly', 'active',
          'otid-orphan', '2026-08-20T10:00:00Z');
  INSERT INTO public.webhook_events (
    store, event_id, user_id, original_transaction_id,
    notification_type, outcome, redrive_payload)
  VALUES ('apple', 'evt-orphan', uid, 'otid-orphan', 'DID_RENEW', 'error',
          jsonb_build_object(
            'user_id', uid, 'store', 'apple', 'product_id', 'pro_monthly',
            'tier', 'pro', 'period', 'monthly', 'status', 'active',
            'original_transaction_id', 'otid-orphan',
            'store_event_at', '2026-08-20T11:00:00Z'));
  PERFORM public.redrive_failed_subscription_writes();
  SELECT user_id::text INTO got FROM public.subscriptions
   WHERE original_transaction_id = 'otid-orphan';
  IF got IS DISTINCT FROM uid::text THEN
    RAISE EXCEPTION 'an unattributed purchase was not claimed by its buyer on re-drive (user_id=%) — that is the backfill this exists for', got;
  END IF;

  -- P1: the replay was LOSSY. It wrote 9 of the 17 columns the webhook writes,
  -- so a re-driven cancellation silently reported auto_renew=true (the column
  -- default) — the OPPOSITE of what the store said — and dropped environment,
  -- latest_transaction_id, grace_period_expires_at and raw_payload, while
  -- still recording outcome='applied_on_redrive'.
  INSERT INTO public.webhook_events (
    store, event_id, user_id, original_transaction_id,
    notification_type, outcome, redrive_payload)
  VALUES ('apple', 'evt-fullrow', uid, 'otid-fullrow', 'DID_CHANGE_RENEWAL_STATUS',
          'error',
          jsonb_build_object(
            'user_id', uid, 'store', 'apple', 'product_id', 'pro_monthly',
            'tier', 'pro', 'period', 'monthly', 'status', 'active',
            'original_transaction_id', 'otid-fullrow',
            'store_event_at', '2026-08-20T10:00:00Z',
            'auto_renew', false,
            'environment', 'Production',
            'latest_transaction_id', 'ltx-999',
            'grace_period_expires_at', '2026-09-01T00:00:00Z',
            'last_notification_type', 'DID_CHANGE_RENEWAL_STATUS',
            'expires_at', '2026-09-20T00:00:00Z'));

  PERFORM public.redrive_failed_subscription_writes();

  DECLARE
    r public.subscriptions%ROWTYPE;
  BEGIN
    SELECT * INTO r FROM public.subscriptions
     WHERE original_transaction_id = 'otid-fullrow';
    IF r.auto_renew IS DISTINCT FROM false THEN
      RAISE EXCEPTION 'LOSSY REPLAY: auto_renew came back % but the store said false — the replay skipped the column and the NOT NULL DEFAULT true asserted the opposite of the truth', r.auto_renew;
    END IF;
    IF r.environment IS DISTINCT FROM 'Production'
       OR r.latest_transaction_id IS DISTINCT FROM 'ltx-999'
       OR r.grace_period_expires_at IS NULL
       OR r.last_notification_type IS DISTINCT FROM 'DID_CHANGE_RENEWAL_STATUS'
       OR r.expires_at IS NULL THEN
      RAISE EXCEPTION 'LOSSY REPLAY: columns dropped (environment=% latest_txn=% grace=% notif_type=% expires=%) while the ledger still recorded applied_on_redrive',
        r.environment, r.latest_transaction_id, r.grace_period_expires_at,
        r.last_notification_type, r.expires_at;
    END IF;
  END;

  -- P1: a TRANSIENT failure must not burn the dead-letter budget. Five
  -- deadlocks at the */5 cadence is 25 minutes of a bad afternoon, and the
  -- entitlement was destroyed permanently — while the commit's own motivating
  -- scenario is "a renewal that fell into a five-minute database blip".
  CREATE OR REPLACE FUNCTION pg_temp.force_transient()
  RETURNS trigger LANGUAGE plpgsql AS $t$
  BEGIN
    RAISE EXCEPTION 'simulated' USING ERRCODE = '40P01';  -- deadlock_detected
  END $t$;
  CREATE TRIGGER zz_force_transient BEFORE INSERT ON public.subscriptions
    FOR EACH ROW EXECUTE FUNCTION pg_temp.force_transient();

  INSERT INTO public.webhook_events (
    store, event_id, user_id, original_transaction_id,
    notification_type, outcome, redrive_payload)
  VALUES ('apple', 'evt-transient', uid, 'otid-transient', 'DID_RENEW', 'error',
          jsonb_build_object(
            'user_id', uid, 'store', 'apple', 'product_id', 'pro_monthly',
            'tier', 'pro', 'period', 'monthly', 'status', 'active',
            'original_transaction_id', 'otid-transient',
            'store_event_at', '2026-08-20T10:00:00Z'));

  FOR n IN 1..8 LOOP
    PERFORM public.redrive_failed_subscription_writes();
  END LOOP;

  DROP TRIGGER zz_force_transient ON public.subscriptions;

  SELECT outcome INTO got FROM public.webhook_events
   WHERE event_id = 'evt-transient';
  IF got = 'dead_letter' THEN
    RAISE EXCEPTION 'TRANSIENT FAILURE DEAD-LETTERED: eight deadlocks permanently destroyed a recoverable entitlement — a deadlock is not a poisoned payload';
  END IF;

  -- ...and once the database is healthy it must actually recover.
  PERFORM public.redrive_failed_subscription_writes();
  SELECT status INTO got FROM public.subscriptions
   WHERE original_transaction_id = 'otid-transient';
  IF got IS DISTINCT FROM 'active' THEN
    RAISE EXCEPTION 'the event survived the outage but was never replayed afterwards (status=%)', got;
  END IF;

  -- ── R2 round-2 findings ───────────────────────────────────────────────────

  -- P2-D: one-way attribution was BEHAVIOURALLY correct and completely
  -- unpinned. The re-attribution case above never reaches the upsert any more
  -- — it is dead-lettered on the clock guard first — so replacing
  -- coalesce(subscriptions.user_id, excluded.user_id) with excluded.user_id
  -- left the contract green. It matters on its own: a CLOCKED, newer payload
  -- naming another account is a live path, and only the coalesce stops it.
  INSERT INTO public.subscriptions (
    user_id, store, product_id, tier, period, status,
    original_transaction_id, store_event_at)
  VALUES (uid, 'apple', 'pro_monthly', 'pro', 'monthly', 'active',
          'otid-owned', '2026-08-20T10:00:00Z');

  INSERT INTO public.webhook_events (
    store, event_id, user_id, original_transaction_id,
    notification_type, outcome, redrive_payload)
  VALUES ('apple', 'evt-steal', uid2, 'otid-owned', 'DID_RENEW', 'error',
          jsonb_build_object(
            'user_id', uid2, 'store', 'apple', 'product_id', 'pro_monthly',
            'tier', 'pro', 'period', 'monthly', 'status', 'active',
            'original_transaction_id', 'otid-owned',
            -- NEWER than the stored mark, so the ordering trigger applies it.
            'store_event_at', '2026-08-20T18:00:00Z'));

  PERFORM public.redrive_failed_subscription_writes();

  SELECT user_id::text INTO got FROM public.subscriptions
   WHERE original_transaction_id = 'otid-owned';
  IF got <> uid::text THEN
    RAISE EXCEPTION 'RE-ATTRIBUTED BY A CLOCKED PAYLOAD: an owned subscription moved from % to % — user_id comes from a client-supplied account token', uid, got;
  END IF;

  -- P1-D: the column LIST was complete; the SEMANTICS were not. A newer
  -- payload that OMITS the optional keys was overwriting stored values with
  -- nulls, and coalesce(..., true) manufactured auto_renew=true over a stored
  -- false — the exact thing the comment beside it says must never happen.
  UPDATE public.subscriptions
     SET auto_renew = false, environment = 'Production',
         latest_transaction_id = 'TXN-KEEP',
         grace_period_expires_at = '2026-09-01T00:00:00Z',
         raw_payload = '{"kept": true}'::jsonb
   WHERE original_transaction_id = 'otid-owned';

  INSERT INTO public.webhook_events (
    store, event_id, user_id, original_transaction_id,
    notification_type, outcome, redrive_payload)
  VALUES ('apple', 'evt-sparse', uid, 'otid-owned', 'DID_RENEW', 'error',
          jsonb_build_object(
            'user_id', uid, 'store', 'apple', 'product_id', 'pro_monthly',
            'tier', 'pro', 'period', 'monthly', 'status', 'active',
            'original_transaction_id', 'otid-owned',
            'store_event_at', '2026-08-20T19:00:00Z'));

  PERFORM public.redrive_failed_subscription_writes();

  DECLARE
    r public.subscriptions%ROWTYPE;
  BEGIN
    SELECT * INTO r FROM public.subscriptions
     WHERE original_transaction_id = 'otid-owned';
    IF r.auto_renew IS DISTINCT FROM false THEN
      RAISE EXCEPTION 'OMITTED KEY DESTROYED STATE: auto_renew flipped to % — absence was manufactured into the column default and written over a stored false', r.auto_renew;
    END IF;
    IF r.environment IS DISTINCT FROM 'Production'
       OR r.latest_transaction_id IS DISTINCT FROM 'TXN-KEEP'
       OR r.grace_period_expires_at IS NULL
       OR r.raw_payload IS NULL THEN
      RAISE EXCEPTION 'OMITTED KEY DESTROYED STATE: env=% latest=% grace=% raw=% — a payload that said nothing about these columns nulled them', r.environment, r.latest_transaction_id, r.grace_period_expires_at, r.raw_payload;
    END IF;
  END;

  -- ...but an EXPLICIT null must still be honoured: a grace period that has
  -- ended is the store telling us to clear it, not omitting it.
  INSERT INTO public.webhook_events (
    store, event_id, user_id, original_transaction_id,
    notification_type, outcome, redrive_payload)
  VALUES ('apple', 'evt-explicit-null', uid, 'otid-owned', 'DID_RENEW', 'error',
          jsonb_build_object(
            'user_id', uid, 'store', 'apple', 'product_id', 'pro_monthly',
            'tier', 'pro', 'period', 'monthly', 'status', 'active',
            'original_transaction_id', 'otid-owned',
            'store_event_at', '2026-08-20T20:00:00Z',
            'grace_period_expires_at', null));

  PERFORM public.redrive_failed_subscription_writes();
  IF (SELECT grace_period_expires_at FROM public.subscriptions
       WHERE original_transaction_id = 'otid-owned') IS NOT NULL THEN
    RAISE EXCEPTION 'an EXPLICIT null was ignored — "keep what the payload omits" must not become "never clear anything"';
  END IF;

  -- P1-E: a far-future store_event_at becomes an unbeatable high-water mark
  -- and silently freezes the row forever — including against the EXPIRED that
  -- would end it. 'infinity' is a valid timestamptz, and the live path can
  -- reach the same state with a merely large eventTimeMillis.
  INSERT INTO public.subscriptions (
    user_id, store, product_id, tier, period, status,
    original_transaction_id, store_event_at)
  VALUES (uid, 'apple', 'pro_monthly', 'pro', 'monthly', 'active',
          'otid-frozen', '2026-08-20T10:00:00Z');

  UPDATE public.subscriptions
     SET status = 'active', store_event_at = 'infinity'
   WHERE original_transaction_id = 'otid-frozen';

  UPDATE public.subscriptions
     SET status = 'expired', store_event_at = '2026-08-21T10:00:00Z'
   WHERE original_transaction_id = 'otid-frozen';

  SELECT status INTO got FROM public.subscriptions
   WHERE original_transaction_id = 'otid-frozen';
  IF got <> 'expired' THEN
    RAISE EXCEPTION 'ROW FROZEN: a far-future store_event_at became an unbeatable mark, so every later notification is discarded (status=%) — the subscription can never end and nothing reports it', got;
  END IF;

  -- R2 round-3 sabotage survivor: the redrive's OWN clock guard was unpinned.
  -- The "row frozen" assertion above is satisfied by the TRIGGER bound alone,
  -- so deleting the redrive's dead-letter branch changed nothing observable —
  -- proven by the reviewer, who reverted exactly that half and watched the
  -- contract stay green.
  --
  -- The two halves do different jobs. The trigger stops an implausible clock
  -- becoming an unbeatable mark; the redrive stops us REPLAYING such an event
  -- at all. Without the second, the payload is still applied — writing its
  -- content over a live row and recording applied_on_redrive — it merely fails
  -- to freeze anything. An event whose clock we do not believe should reach a
  -- human, not the table.
  INSERT INTO public.subscriptions (
    user_id, store, product_id, tier, period, status,
    original_transaction_id, store_event_at)
  VALUES (uid, 'apple', 'pro_monthly', 'pro', 'monthly', 'active',
          'otid-future', '2026-08-20T10:00:00Z');

  INSERT INTO public.webhook_events (
    store, event_id, user_id, original_transaction_id,
    notification_type, outcome, redrive_payload)
  VALUES ('apple', 'evt-future', uid, 'otid-future', 'EXPIRED', 'error',
          jsonb_build_object(
            'user_id', uid, 'store', 'apple', 'product_id', 'pro_monthly',
            'tier', 'free', 'period', 'monthly', 'status', 'expired',
            'original_transaction_id', 'otid-future',
            'store_event_at', 'infinity'));

  PERFORM public.redrive_failed_subscription_writes();

  SELECT outcome INTO got FROM public.webhook_events
   WHERE event_id = 'evt-future';
  IF got <> 'dead_letter' THEN
    RAISE EXCEPTION 'IMPLAUSIBLE CLOCK REPLAYED: an event dated at infinity was left queued (outcome=%) instead of being handed to a human — we cannot order it, so replaying it is a guess', got;
  END IF;

  SELECT status INTO got FROM public.subscriptions
   WHERE original_transaction_id = 'otid-future';
  IF got <> 'active' THEN
    RAISE EXCEPTION 'IMPLAUSIBLE CLOCK APPLIED: a payload we refuse to trust the timing of still overwrote a live subscription (status=%)', got;
  END IF;

  -- YENİ-77: an owner conflict that is APPLIED (an entitlement-removing
  -- status from another account) must not copy that account's raw store
  -- payload onto the bound owner's row. The row is readable by its owner, and
  -- the payload carries the other account's id (Apple appAccountToken, Google
  -- obfuscatedExternalAccountId). The live path redacts on conflict; the
  -- redrive only learns of the conflict here, in SQL. Reachable when the first
  -- write failed transiently while the row was unowned and A bound it before
  -- the replay.
  INSERT INTO public.subscriptions (
    user_id, store, product_id, tier, period, status,
    original_transaction_id, store_event_at, raw_payload)
  VALUES (uid, 'apple', 'pro_monthly', 'pro', 'monthly', 'active',
          'otid-conflict-raw', '2026-08-20T10:00:00Z',
          '{"owner": "kept"}'::jsonb);

  INSERT INTO public.webhook_events (
    store, event_id, user_id, original_transaction_id,
    notification_type, outcome, redrive_payload)
  VALUES ('apple', 'evt-conflict-raw', NULL, 'otid-conflict-raw', 'EXPIRED',
          'error',
          jsonb_build_object(
            'user_id', uid2, 'store', 'apple', 'product_id', 'pro_monthly',
            'tier', 'free', 'period', 'monthly', 'status', 'expired',
            'original_transaction_id', 'otid-conflict-raw',
            'store_event_at', '2026-08-20T18:00:00Z',
            'raw_payload', jsonb_build_object(
              'transactionInfo', jsonb_build_object(
                'appAccountToken', upper(uid2::text)),
              'renewalInfo', jsonb_build_object(
                'appAccountToken', uid2::text))));

  PERFORM public.redrive_failed_subscription_writes();

  DECLARE
    r public.subscriptions%ROWTYPE;
  BEGIN
    SELECT * INTO r FROM public.subscriptions
     WHERE original_transaction_id = 'otid-conflict-raw';
    -- The removal itself must still land (positive half of the 20261211 rule).
    IF r.status IS DISTINCT FROM 'expired' OR r.user_id IS DISTINCT FROM uid THEN
      RAISE EXCEPTION 'an entitlement-removing redrive under an owner conflict did not apply to the bound owner (status=% user_id=%)', r.status, r.user_id;
    END IF;
    IF position(lower(uid2::text) IN lower(r.raw_payload::text)) > 0 THEN
      RAISE EXCEPTION 'OTHER ACCOUNT ID LEAKED: the redrive copied another account''s raw store payload onto the bound owner''s row under an owner conflict (raw_payload=%)', r.raw_payload;
    END IF;
    IF r.raw_payload IS DISTINCT FROM '{"owner": "kept"}'::jsonb THEN
      RAISE EXCEPTION 'under an owner conflict the bound owner''s raw_payload must be kept as it was (raw_payload=%)', r.raw_payload;
    END IF;
  END;

  -- ...and the SAME owner's replay still refreshes raw_payload (positive
  -- control: the fix must not degrade into "never write raw_payload").
  INSERT INTO public.webhook_events (
    store, event_id, user_id, original_transaction_id,
    notification_type, outcome, redrive_payload)
  VALUES ('apple', 'evt-same-owner-raw', uid, 'otid-conflict-raw', 'DID_RENEW',
          'error',
          jsonb_build_object(
            'user_id', uid, 'store', 'apple', 'product_id', 'pro_monthly',
            'tier', 'pro', 'period', 'monthly', 'status', 'active',
            'original_transaction_id', 'otid-conflict-raw',
            'store_event_at', '2026-08-20T19:00:00Z',
            'raw_payload', '{"owner": "refreshed"}'::jsonb));

  PERFORM public.redrive_failed_subscription_writes();

  IF (SELECT raw_payload FROM public.subscriptions
       WHERE original_transaction_id = 'otid-conflict-raw')
     IS DISTINCT FROM '{"owner": "refreshed"}'::jsonb THEN
    RAISE EXCEPTION 'a same-owner redrive no longer refreshes raw_payload — the owner-conflict guard swallowed the normal path';
  END IF;

  -- ...and an UNOWNED row claimed on redrive takes the claimant's payload:
  -- there is no other owner to protect (pins the guard to "both owners set",
  -- not "owners differ" with a null side).
  INSERT INTO public.subscriptions (
    store, product_id, tier, period, status,
    original_transaction_id, store_event_at, raw_payload)
  VALUES ('apple', 'pro_monthly', 'pro', 'monthly', 'active',
          'otid-orphan-raw', '2026-08-20T10:00:00Z',
          '{"owner": "none"}'::jsonb);
  INSERT INTO public.webhook_events (
    store, event_id, user_id, original_transaction_id,
    notification_type, outcome, redrive_payload)
  VALUES ('apple', 'evt-orphan-raw', uid2, 'otid-orphan-raw', 'DID_RENEW',
          'error',
          jsonb_build_object(
            'user_id', uid2, 'store', 'apple', 'product_id', 'pro_monthly',
            'tier', 'pro', 'period', 'monthly', 'status', 'active',
            'original_transaction_id', 'otid-orphan-raw',
            'store_event_at', '2026-08-20T11:00:00Z',
            'raw_payload', '{"owner": "claimant"}'::jsonb));

  PERFORM public.redrive_failed_subscription_writes();

  IF (SELECT raw_payload FROM public.subscriptions
       WHERE original_transaction_id = 'otid-orphan-raw')
     IS DISTINCT FROM '{"owner": "claimant"}'::jsonb THEN
    RAISE EXCEPTION 'an unowned row claimed on redrive kept its old raw_payload — the owner-conflict guard fired with no owner to protect';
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

  -- The replay was lossy once already, and it will be again the day someone
  -- adds a column to subscriptions and does not think about the re-drive.
  -- Nothing else would notice: the insert still succeeds, the ledger still
  -- says applied_on_redrive, and the new column silently carries its default.
  --
  -- So the invariant is a gate rather than a habit: every writable column of
  -- subscriptions must be named in the function. id/created_at/updated_at are
  -- excluded because they are the row's own bookkeeping, never the store's.
  DECLARE
    fndef  text := pg_get_functiondef(
                     'public.redrive_failed_subscription_writes(int,int)'::regprocedure);
    missing_cols text;
  BEGIN
    SELECT string_agg(c.column_name, ', ' ORDER BY c.column_name)
      INTO missing_cols
      FROM information_schema.columns c
     WHERE c.table_schema = 'public'
       AND c.table_name = 'subscriptions'
       AND c.column_name NOT IN ('id', 'created_at', 'updated_at')
       AND position(c.column_name IN fndef) = 0;
    IF missing_cols IS NOT NULL THEN
      RAISE EXCEPTION 'the re-drive does not replay these subscriptions columns: %. A replay that drops a column writes a row the store never sent, and still reports applied_on_redrive.', missing_cols;
    END IF;
  END;

  RAISE NOTICE 'WEBHOOK REDRIVE CONTRACT PASSED';
END
$redrive$;

ROLLBACK;
