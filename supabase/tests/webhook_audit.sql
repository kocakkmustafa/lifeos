-- LIFEOS-P0-05 — the webhook ledger must dedup, record lineage, and make an
-- unattributable purchase visible.
--
-- Run with: bash tool/rls_contract_check.sh
--
-- These are the three properties roadmap §9 P0-05 asks for under "idempotency,
-- transaction lineage, user binding, retry/dead-letter, receipt audit". They
-- are asserted at the DATABASE, because that is where they have to hold for
-- BOTH webhooks and for whichever one is written next — the same reason the
-- stale-notification rule is a trigger rather than a check inside each
-- function.
\set ON_ERROR_STOP on

BEGIN;

DO $audit$
DECLARE
  uid  uuid := '66666666-6666-6666-6666-666666666666';
  n    bigint;
  dup  boolean := false;
BEGIN
  INSERT INTO auth.users (id, instance_id, aud, role, email,
                          encrypted_password, created_at, updated_at)
  VALUES (uid, '00000000-0000-0000-0000-000000000000', 'authenticated',
          'authenticated', 'audit@iap.test', 'x', now(), now())
  ON CONFLICT (id) DO NOTHING;

  -- 1) DEDUP ---------------------------------------------------------------
  INSERT INTO public.webhook_events (store, event_id, user_id, outcome)
  VALUES ('apple', 'evt-1', uid, 'applied');

  BEGIN
    -- Apple retries the same notificationUUID.
    INSERT INTO public.webhook_events (store, event_id, user_id, outcome)
    VALUES ('apple', 'evt-1', uid, 'applied');
  EXCEPTION WHEN unique_violation THEN
    dup := true;
  END;

  IF NOT dup THEN
    RAISE EXCEPTION 'DEDUP MISSING: the same store event id was recorded twice, so a retried notification would be reprocessed as if it were new';
  END IF;

  -- POSITIVE CONTROL: a genuinely different event must still be recordable.
  -- Without this, a table that rejected EVERY insert would satisfy the check
  -- above.
  INSERT INTO public.webhook_events (store, event_id, user_id, outcome)
  VALUES ('apple', 'evt-2', uid, 'applied');
  SELECT count(*) INTO n FROM public.webhook_events
   WHERE store = 'apple' AND event_id IN ('evt-1', 'evt-2');
  IF n <> 2 THEN
    RAISE EXCEPTION 'POSITIVE CONTROL FAILED: distinct events are not both recorded (got %)', n;
  END IF;

  -- The same id from the OTHER store is a different event. Apple's
  -- notificationUUID and Google's messageId are independent namespaces;
  -- deduping across them would silently drop one store's notification.
  INSERT INTO public.webhook_events (store, event_id, user_id, outcome)
  VALUES ('google', 'evt-1', uid, 'applied');

  -- 2) LINEAGE -------------------------------------------------------------
  -- An entitlement must be traceable back to the event that produced it.
  SELECT count(*) INTO n
    FROM public.webhook_events
   WHERE user_id = uid AND outcome = 'applied';
  IF n < 3 THEN
    RAISE EXCEPTION 'LINEAGE MISSING: applied events are not attributable to a user (got %)', n;
  END IF;

  -- 3) UNATTRIBUTED PURCHASES ARE VISIBLE -----------------------------------
  -- A purchase whose buyer is unknown must be countable. It is not an error
  -- state in the database — the store legitimately sends no account token when
  -- the buyer was signed out — but reconcileFromServer matches on user_id, so
  -- nobody can ever receive it.
  INSERT INTO public.subscriptions (
    user_id, store, product_id, tier, period, status,
    original_transaction_id, store_event_at)
  VALUES (NULL, 'apple', 'pro_monthly', 'pro', 'monthly', 'active',
          'otid-orphan', now());

  SELECT count(*) INTO n FROM public.v_unattributed_purchases
   WHERE original_transaction_id = 'otid-orphan';
  IF n <> 1 THEN
    RAISE EXCEPTION 'UNATTRIBUTED PURCHASE INVISIBLE: a subscription with no buyer does not appear in v_unattributed_purchases (got %)', n;
  END IF;

  -- POSITIVE CONTROL: an ATTRIBUTED purchase must NOT appear, or the view
  -- would "work" by listing everything.
  INSERT INTO public.subscriptions (
    user_id, store, product_id, tier, period, status,
    original_transaction_id, store_event_at)
  VALUES (uid, 'apple', 'pro_monthly', 'pro', 'monthly', 'active',
          'otid-owned', now());

  SELECT count(*) INTO n FROM public.v_unattributed_purchases
   WHERE original_transaction_id = 'otid-owned';
  IF n <> 0 THEN
    RAISE EXCEPTION 'v_unattributed_purchases lists an ATTRIBUTED purchase — the view is not selective';
  END IF;

  -- 4) THE LEDGER OUTLIVES THE USER ----------------------------------------
  -- ON DELETE SET NULL, not CASCADE. Deleting an account must remove personal
  -- data, but not the evidence that money changed hands — that record is what
  -- a refund or chargeback dispute is settled with.
  DELETE FROM auth.users WHERE id = uid;

  SELECT count(*) INTO n FROM public.webhook_events WHERE event_id = 'evt-1';
  IF n < 1 THEN
    RAISE EXCEPTION 'the payment ledger was deleted along with the user; a refund dispute now has no evidence';
  END IF;

  RAISE NOTICE 'WEBHOOK AUDIT CONTRACT PASSED';
END
$audit$;

ROLLBACK;
