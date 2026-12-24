-- L2-142 — a replayed store write never brings back the id of a removed account.
--
-- A failed write that names an account which no longer exists is given up at
-- the replay ('dead_letter', 'account deleted'), is never written without an
-- owner, and the id leaves every field of its ledger row. A write of a living
-- account in the same run is still applied.
--
-- Run with: python3 -I supabase/local/ci_rights_run.py supabase/tests/redrive_gone_owner_contract.sql
\set ON_ERROR_STOP on

BEGIN;

DO $gone$
DECLARE
  gone   uuid := 'a1a1a1a1-0000-4000-8000-00000000a142';
  later  uuid := 'b2b2b2b2-0000-4000-8000-00000000b142';
  alive  uuid := 'c3c3c3c3-0000-4000-8000-00000000c142';
  moved  uuid := 'd4d4d4d4-0000-4000-8000-00000000d142';
  row_text text;
  n int;
  r record;
BEGIN
  INSERT INTO auth.users (id, instance_id, aud, role, email,
                          encrypted_password, created_at, updated_at)
  SELECT u, '00000000-0000-0000-0000-000000000000', 'authenticated',
         'authenticated', u::text || '@redrive.test', 'x', now(), now()
    FROM unnest(array[gone, later, alive, moved]) AS u
  ON CONFLICT (id) DO NOTHING;

  -- (1) Stored while the account still existed; the account goes afterwards
  -- by another way than the deletion step. Upper-case copy of the id in the
  -- store's own payload, as a store may send it.
  INSERT INTO public.webhook_events (
    store, event_id, user_id, original_transaction_id,
    notification_type, outcome, detail, redrive_payload)
  VALUES ('apple', 'evt-gone-1', gone, 'otid-gone-1', 'DID_RENEW', 'error',
          jsonb_build_object('note', 'owner ' || gone::text),
          jsonb_build_object(
            'user_id', gone, 'store', 'apple', 'product_id', 'pro_monthly',
            'tier', 'pro', 'period', 'monthly', 'status', 'active',
            'original_transaction_id', 'otid-gone-1',
            'store_event_at', '2026-12-20T10:00:00Z',
            'raw_payload', jsonb_build_object('appAccountToken', upper(gone::text))));
  DELETE FROM auth.users WHERE id = gone;

  -- (2) Stored after the account was removed (a late failure): user_id is
  -- already empty, only the payload names it.
  DELETE FROM auth.users WHERE id = later;
  INSERT INTO public.webhook_events (
    store, event_id, user_id, original_transaction_id,
    notification_type, outcome, redrive_payload)
  VALUES ('google', 'evt-gone-2', null, 'otid-gone-2', 'SUBSCRIPTION_RENEWED',
          'error',
          jsonb_build_object(
            'user_id', later, 'store', 'google', 'product_id', 'pro_monthly',
            'tier', 'pro', 'period', 'monthly', 'status', 'active',
            'original_transaction_id', 'otid-gone-2',
            'store_event_at', '2026-12-20T11:00:00Z',
            'raw_payload', jsonb_build_object('obfuscatedExternalAccountId', later::text)));

  -- (3) Control: a living account's failed write in the same run.
  INSERT INTO public.webhook_events (
    store, event_id, user_id, original_transaction_id,
    notification_type, outcome, redrive_payload)
  VALUES ('apple', 'evt-alive-3', alive, 'otid-alive-3', 'DID_RENEW', 'error',
          jsonb_build_object(
            'user_id', alive, 'store', 'apple', 'product_id', 'pro_monthly',
            'tier', 'pro', 'period', 'monthly', 'status', 'active',
            'original_transaction_id', 'otid-alive-3',
            'store_event_at', '2026-12-20T12:00:00Z'));

  PERFORM public.redrive_failed_subscription_writes();
  -- A second run finds nothing more to do with them.
  PERFORM public.redrive_failed_subscription_writes();

  SELECT count(*) INTO n FROM public.webhook_events
   WHERE event_id IN ('evt-gone-1', 'evt-gone-2');
  IF n <> 2 THEN
    RAISE EXCEPTION 'both ledger rows must still be there, found %', n;
  END IF;

  FOR r IN
    SELECT event_id, outcome, redrive_last_error, redrive_attempts,
           user_id, redrive_payload
      FROM public.webhook_events
     WHERE event_id IN ('evt-gone-1', 'evt-gone-2')
  LOOP
    IF r.outcome <> 'dead_letter' OR r.redrive_last_error <> 'account deleted' THEN
      RAISE EXCEPTION '%: a write of a removed account must be given up, got % / %',
        r.event_id, r.outcome, r.redrive_last_error;
    END IF;
    IF r.redrive_attempts <> 1 THEN
      RAISE EXCEPTION '%: given up at the first replay, attempts %', r.event_id, r.redrive_attempts;
    END IF;
    IF r.user_id IS NOT NULL OR r.redrive_payload -> 'user_id' <> 'null'::jsonb THEN
      RAISE EXCEPTION '%: the owner fields must be empty', r.event_id;
    END IF;
  END LOOP;

  SELECT string_agg(to_jsonb(w)::text, ' ') INTO row_text
    FROM public.webhook_events w
   WHERE event_id IN ('evt-gone-1', 'evt-gone-2');
  IF row_text IS NULL
     OR position(gone::text IN lower(row_text)) > 0
     OR position(later::text IN lower(row_text)) > 0 THEN
    RAISE EXCEPTION 'a removed account''s id is still in its ledger row';
  END IF;

  SELECT count(*) INTO n FROM public.subscriptions
   WHERE original_transaction_id IN ('otid-gone-1', 'otid-gone-2');
  IF n <> 0 THEN
    RAISE EXCEPTION 'a write of a removed account was replayed (% rows)', n;
  END IF;

  SELECT count(*) INTO n FROM public.subscriptions
   WHERE original_transaction_id = 'otid-alive-3' AND user_id = alive;
  IF n <> 1 THEN
    RAISE EXCEPTION 'the living account''s write must still be applied';
  END IF;
  SELECT count(*) INTO n FROM public.webhook_events
   WHERE event_id = 'evt-alive-3' AND outcome = 'applied_on_redrive';
  IF n <> 1 THEN
    RAISE EXCEPTION 'the living account''s ledger row must read applied_on_redrive';
  END IF;

  -- (4) The purchase of a removed account was restored into a living one
  -- (alive owns otid-alive-3 now). A refund that names the removed account
  -- still reaches the living owner's row, without the removed id.
  DELETE FROM auth.users WHERE id = moved;
  INSERT INTO public.webhook_events (
    store, event_id, user_id, original_transaction_id,
    notification_type, outcome, detail, redrive_payload)
  VALUES ('apple', 'evt-moved-4', null, 'otid-alive-3', 'REFUND', 'error',
          jsonb_build_object('note', 'buyer ' || moved::text),
          jsonb_build_object(
            'user_id', moved, 'store', 'apple', 'product_id', 'pro_monthly',
            'tier', 'pro', 'period', 'monthly', 'status', 'refunded',
            'original_transaction_id', 'otid-alive-3',
            'store_event_at', '2026-12-20T13:00:00Z',
            'raw_payload', jsonb_build_object('appAccountToken', moved::text)));
  PERFORM public.redrive_failed_subscription_writes();

  SELECT count(*) INTO n FROM public.subscriptions
   WHERE original_transaction_id = 'otid-alive-3' AND user_id = alive
     AND status = 'refunded';
  IF n <> 1 THEN
    RAISE EXCEPTION 'a refund for a restored purchase must reach its living owner';
  END IF;
  SELECT count(*) INTO n FROM public.webhook_events
   WHERE event_id = 'evt-moved-4' AND outcome = 'applied_on_redrive';
  IF n <> 1 THEN
    RAISE EXCEPTION 'the restored purchase''s refund must read applied_on_redrive';
  END IF;
  SELECT to_jsonb(w)::text || ' ' || to_jsonb(s)::text INTO row_text
    FROM public.webhook_events w, public.subscriptions s
   WHERE w.event_id = 'evt-moved-4' AND s.original_transaction_id = 'otid-alive-3';
  IF row_text IS NULL OR position(moved::text IN lower(row_text)) > 0 THEN
    RAISE EXCEPTION 'the removed id is back after the refund was replayed';
  END IF;

  -- The deletion receipt and the store ledger stay apart: the receipt holds
  -- no store identifier, the ledger no deletion key. A new column on either
  -- side is a decision, not a side effect.
  SELECT string_agg(column_name, ',' ORDER BY column_name) INTO row_text
    FROM information_schema.columns
   WHERE table_schema = 'public' AND table_name = 'account_deletion_receipts';
  IF row_text <> 'completed_at,idempotency_key,requested_at,tables_processed,user_id,warnings' THEN
    RAISE EXCEPTION 'the deletion receipt changed its columns: %', row_text;
  END IF;
  SELECT count(*) INTO n
    FROM information_schema.columns
   WHERE table_schema = 'public' AND table_name = 'webhook_events'
     AND column_name IN ('idempotency_key', 'tables_processed', 'completed_at');
  IF n <> 0 THEN
    RAISE EXCEPTION 'the store ledger carries a deletion receipt column';
  END IF;

  RAISE NOTICE 'REDRIVE GONE OWNER CONTRACT PASSED';
END
$gone$;

ROLLBACK;
