-- LIFEOS-P0-05 — a retried, older store notification must not overwrite newer
-- subscription state.
--
-- Run with: bash tool/rls_contract_check.sh (runs every file in supabase/tests)
--
-- Apple and Google retry until acknowledged, and retries can arrive out of
-- order. Both webhooks upsert unconditionally, so without the trigger this is
-- how a cancelled account silently becomes premium again.
\set ON_ERROR_STOP on

BEGIN;

DO $ordering$
DECLARE
  uid  uuid := '77777777-7777-7777-7777-777777777777';
  otid text := 'otid-ordering-test';
  got  text;
  gotd timestamptz;
BEGIN
  INSERT INTO auth.users (id, instance_id, aud, role, email,
                          encrypted_password, created_at, updated_at)
  VALUES (uid, '00000000-0000-0000-0000-000000000000', 'authenticated',
          'authenticated', 'ordering@iap.test', 'x', now(), now())
  ON CONFLICT (id) DO NOTHING;

  -- T1: the subscription renews.
  INSERT INTO public.subscriptions (
    user_id, store, product_id, tier, period, status,
    original_transaction_id, store_event_at)
  VALUES (uid, 'apple', 'pro_monthly', 'pro', 'monthly', 'active',
          otid, '2026-08-20T10:00:00Z');

  -- T2: it expires. Newer event, applied normally.
  UPDATE public.subscriptions
     SET status = 'expired', store_event_at = '2026-08-20T11:00:00Z'
   WHERE original_transaction_id = otid;

  SELECT status INTO got FROM public.subscriptions
   WHERE original_transaction_id = otid;
  IF got <> 'expired' THEN
    RAISE EXCEPTION 'POSITIVE CONTROL FAILED: a NEWER notification did not apply (status=%). Every assertion below would then pass on a table that simply never updates.', got;
  END IF;

  -- T1 again: the store retries the older renewal AFTER the expiry landed.
  UPDATE public.subscriptions
     SET status = 'active', store_event_at = '2026-08-20T10:00:00Z'
   WHERE original_transaction_id = otid;

  SELECT status, store_event_at INTO got, gotd FROM public.subscriptions
   WHERE original_transaction_id = otid;
  IF got <> 'expired' THEN
    RAISE EXCEPTION 'STALE NOTIFICATION APPLIED: a retried older event set status=% — a cancelled account is premium again', got;
  END IF;
  IF gotd <> '2026-08-20T11:00:00Z'::timestamptz THEN
    RAISE EXCEPTION 'STALE NOTIFICATION APPLIED: store_event_at moved backwards to %', gotd;
  END IF;

  -- The mirror case, which costs a paying user their access.
  UPDATE public.subscriptions
     SET status = 'active', store_event_at = '2026-08-20T12:00:00Z'
   WHERE original_transaction_id = otid;
  UPDATE public.subscriptions
     SET status = 'expired', store_event_at = '2026-08-20T09:00:00Z'
   WHERE original_transaction_id = otid;

  SELECT status INTO got FROM public.subscriptions
   WHERE original_transaction_id = otid;
  IF got <> 'active' THEN
    RAISE EXCEPTION 'STALE NOTIFICATION APPLIED: a retried older expiry revoked a paying subscriber (status=%)', got;
  END IF;

  -- A row predating this column has NULL, and a NULL must never block a
  -- legitimate update — otherwise deploying the trigger would freeze every
  -- existing subscription in place.
  UPDATE public.subscriptions
     SET store_event_at = NULL WHERE original_transaction_id = otid;
  UPDATE public.subscriptions
     SET status = 'revoked', store_event_at = '2026-08-20T13:00:00Z'
   WHERE original_transaction_id = otid;

  SELECT status INTO got FROM public.subscriptions
   WHERE original_transaction_id = otid;
  IF got <> 'revoked' THEN
    RAISE EXCEPTION 'a row with a NULL store_event_at could not be updated (status=%) — the trigger froze legacy rows', got;
  END IF;

  -- ...but accepting that write must not COST us the ordering mark. The stored
  -- store_event_at is a high-water mark of the newest store event applied to
  -- this row, and a mark that any writer can reset to NULL is not a mark: once
  -- one notification arrives without a store clock, every stale retry after it
  -- would compare against NULL and be accepted forever.
  --
  -- Both webhooks read the store clock out of the payload, so a malformed,
  -- truncated, or schema-changed notification is exactly how a NULL gets in —
  -- and that is precisely the moment ordering must keep holding.
  UPDATE public.subscriptions
     SET status = 'active', store_event_at = NULL
   WHERE original_transaction_id = otid;

  SELECT store_event_at INTO gotd FROM public.subscriptions
   WHERE original_transaction_id = otid;
  IF gotd IS DISTINCT FROM '2026-08-20T13:00:00Z'::timestamptz THEN
    RAISE EXCEPTION 'ORDERING MARK LOST: a notification carrying no store clock reset store_event_at to % — every later stale retry now compares against nothing', gotd;
  END IF;

  -- The consequence, asserted on behaviour rather than on the column: an event
  -- OLDER than the mark must still be refused after the NULL write.
  UPDATE public.subscriptions
     SET status = 'expired', store_event_at = '2026-08-20T09:00:00Z'
   WHERE original_transaction_id = otid;

  SELECT status INTO got FROM public.subscriptions
   WHERE original_transaction_id = otid;
  IF got <> 'active' THEN
    RAISE EXCEPTION 'ORDERING PERMANENTLY DISABLED: after one NULL store_event_at a stale 09:00 event applied (status=%) — a paying subscriber lost access to a retry from four hours earlier', got;
  END IF;

  -- R2 round-3: the clock bound is BEFORE UPDATE only, and the live webhook's
  -- FIRST write for a new original_transaction_id is an INSERT. So an
  -- implausible clock can be planted where the trigger never runs, and from
  -- then on the row is frozen against everything — including the operator's own
  -- repair, because that repair is itself an UPDATE and now() < infinity.
  -- Reachable from Google's eventTimeMillis, which is new Date(Number(...))
  -- with no validation.
  INSERT INTO public.subscriptions (
    user_id, store, product_id, tier, period, status,
    original_transaction_id, store_event_at)
  VALUES (uid, 'apple', 'pro_monthly', 'pro', 'monthly', 'active',
          'otid-born-frozen', 'infinity');

  UPDATE public.subscriptions
     SET status = 'expired', store_event_at = '2026-08-21T10:00:00Z'
   WHERE original_transaction_id = 'otid-born-frozen';

  SELECT status INTO got FROM public.subscriptions
   WHERE original_transaction_id = 'otid-born-frozen';
  IF got <> 'expired' THEN
    RAISE EXCEPTION 'BORN FROZEN: a row INSERTed with an implausible clock discards every later notification (status=%) — it can never expire, never be refunded, and an operator cannot repair it either', got;
  END IF;

  -- Self-healing is the point: distrusting the STORED mark, not just the
  -- incoming one, is what rescues rows already in the field. A CHECK
  -- constraint or BEFORE INSERT would stop new ones and leave those stuck.
  SELECT store_event_at INTO gotd FROM public.subscriptions
   WHERE original_transaction_id = 'otid-born-frozen';
  IF gotd IS DISTINCT FROM '2026-08-21T10:00:00Z'::timestamptz THEN
    RAISE EXCEPTION 'the implausible mark survived the repair (store_event_at=%) — the row accepted one write but is still unordered', gotd;
  END IF;

  -- The two clamps are not redundant, and proving that needs its own case.
  -- The stored-side clamp alone makes an implausible mark TRANSIENT: the next
  -- write neutralises it, so the "born frozen" assertion above passes without
  -- the incoming-side clamp at all. What it does not do is stop the mark being
  -- set in the first place — and while it is set, the row is unordered, so the
  -- very next notification can be a stale one and it will be accepted.
  --
  -- So: an implausible clock must not disturb a mark the row already has.
  INSERT INTO public.subscriptions (
    user_id, store, product_id, tier, period, status,
    original_transaction_id, store_event_at)
  VALUES (uid, 'apple', 'pro_monthly', 'pro', 'monthly', 'active',
          'otid-transient', '2026-08-20T11:00:00Z');

  UPDATE public.subscriptions
     SET status = 'active', store_event_at = 'infinity'
   WHERE original_transaction_id = 'otid-transient';

  SELECT store_event_at INTO gotd FROM public.subscriptions
   WHERE original_transaction_id = 'otid-transient';
  IF gotd IS DISTINCT FROM '2026-08-20T11:00:00Z'::timestamptz THEN
    RAISE EXCEPTION 'ORDERING DISARMED BY A BAD CLOCK: the mark moved to % — until the next write the row has no ordering at all', gotd;
  END IF;

  -- The consequence, asserted on behaviour: a stale event arriving right after
  -- the bad clock must still be refused.
  UPDATE public.subscriptions
     SET status = 'expired', store_event_at = '2026-08-20T09:00:00Z'
   WHERE original_transaction_id = 'otid-transient';

  SELECT status INTO got FROM public.subscriptions
   WHERE original_transaction_id = 'otid-transient';
  IF got <> 'active' THEN
    RAISE EXCEPTION 'STALE EVENT ACCEPTED AFTER A BAD CLOCK: status=% — one implausible notification was enough to let an older one through', got;
  END IF;

  RAISE NOTICE 'WEBHOOK ORDERING CONTRACT PASSED';
END
$ordering$;

ROLLBACK;
