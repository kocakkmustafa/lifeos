-- LIFEOS-P0-05 — turn the replay-dedup ledger into a receipt audit trail, and
-- make an unattributable purchase visible instead of silent.
--
-- Roadmap §9 P0-05 asks for idempotency, transaction lineage, user binding,
-- retry/dead-letter and a receipt audit record. All five are the same question
-- — "which store event produced which entitlement, and did it land?" — and
-- webhook_events was already the right place to answer it. It just recorded
-- store + event_id + received_at, which answers only "have I seen this id".
--
-- THREE MEASURED GAPS THIS CLOSES:
--
-- 1. Apple had no dedup ledger AT ALL. google-rtdn records its Pub/Sub
--    messageId and acknowledges a duplicate without reprocessing;
--    apple-asn-v2 referenced this table zero times, despite every ASN
--    carrying a notificationUUID that is exactly this key.
--
-- 2. An unattributable purchase was silent. subscriptions.user_id is nullable
--    and the webhook writes NULL when appAccountToken (iOS) /
--    obfuscatedExternalAccountId (Android) is absent — which happens whenever
--    the buyer was signed out. That is a deliberate product decision (the
--    purchase still completes), but the consequence was not visible:
--    PremiumService.reconcileFromServer filters `.eq('user_id', <uid>)`, so a
--    NULL row can never reach the person who paid. They stay on an unverified
--    optimistic grant, and after a reinstall they have nothing at all.
--    Nothing counted these rows, so nobody could know to back-fill them.
--
-- 3. No lineage. Given an entitlement there was no way back to the event that
--    produced it, and given a failure no record that it happened — so a store
--    retrying into a permanent error left no trace to act on.
alter table public.webhook_events
  add column if not exists user_id uuid references auth.users(id) on delete set null,
  add column if not exists original_transaction_id text,
  add column if not exists notification_type text,
  add column if not exists outcome text,
  add column if not exists detail jsonb;

comment on column public.webhook_events.user_id is
  'Resolved buyer, or NULL when the store sent no account token — an unattributable purchase. See v_unattributed_purchases.';
comment on column public.webhook_events.outcome is
  'What the function did with this event: applied | duplicate | unattributed | rejected_stale | error.';

-- ON DELETE SET NULL, not CASCADE: deleting a user must not erase the record
-- that money changed hands. The account_deletion path already removes the
-- personal data; this ledger keeps only a store event id and an outcome, which
-- is the evidence a refund or chargeback dispute is settled with.

create index if not exists idx_webhook_events_user
  on public.webhook_events (user_id);
create index if not exists idx_webhook_events_otid
  on public.webhook_events (original_transaction_id);

-- A purchase nobody can be given. Surfaced as a view so it is one query away
-- rather than something you have to know to look for.
create or replace view public.v_unattributed_purchases as
  select s.store,
         s.original_transaction_id,
         s.product_id,
         s.status,
         s.store_event_at,
         s.created_at
    from public.subscriptions s
   where s.user_id is null;

comment on view public.v_unattributed_purchases is
  'Subscriptions with no buyer attached. Each row is someone who paid and cannot receive what they bought, because reconcileFromServer matches on user_id. Expected to be empty; a non-empty result is a back-fill task, not a bug in this view.';

-- security_invoker so the view resolves with the CALLER's permissions rather
-- than the definer's — the rule the RLS contract asserts for every view, and
-- the reason 20260520_advisor_fixes.sql exists.
alter view public.v_unattributed_purchases set (security_invoker = true);

revoke all on public.v_unattributed_purchases from anon, authenticated;
