-- LIFEOS-P0-05 — refuse a store notification that is older than what we have.
--
-- Apple and Google both RETRY notifications until acknowledged, and a retry can
-- arrive after a newer notification has already been processed. Both webhooks
-- upsert unconditionally on (store, original_transaction_id), so a redelivered
-- older event overwrites newer state:
--
--   EXPIRED processed  →  stale DID_RENEW retried  →  a cancelled account is
--                                                     premium again
--   DID_RENEW processed →  stale EXPIRED retried    →  a paying account loses
--                                                     access
--
-- Idempotency and ordering are different properties. google-rtdn already
-- de-duplicates by Pub/Sub messageId, which stops the SAME notification being
-- processed twice; neither function stopped an OLDER one landing last.
--
-- WHY store_event_at AND NOT last_notification_at:
-- last_notification_at is set to `new Date()` inside the function — our RECEIPT
-- time. A retry therefore carries a NEWER receipt time than the original it is
-- replaying, so ordering on it would prefer exactly the stale write we are
-- trying to reject. The store's own event time is the only clock that orders
-- these correctly: Apple's signedDate, Google's eventTimeMillis.
--
-- Enforced by a trigger rather than in each function, because there are two
-- writers today and the rule must hold for the third. A BEFORE UPDATE trigger
-- returning OLD discards the write atomically; no function can forget it and no
-- race between read-then-write can slip past it.
alter table public.subscriptions
  add column if not exists store_event_at timestamptz;

comment on column public.subscriptions.store_event_at is
  'Event time reported by the STORE (Apple signedDate / Google eventTimeMillis), not our receipt time. Orders retried notifications.';

create or replace function public.subscriptions_reject_stale_notification()
returns trigger
language plpgsql
set search_path = ''
as $fn$
begin
  -- Only rejects when BOTH sides carry a store event time. Rows written before
  -- this column existed have NULL, and a NULL must not block a legitimate
  -- update — otherwise deploying this would freeze every existing subscription.
  if old.store_event_at is not null
     and new.store_event_at is not null
     and new.store_event_at < old.store_event_at then
    raise log 'subscriptions: discarding stale notification for % (incoming % < stored %)',
      old.original_transaction_id, new.store_event_at, old.store_event_at;
    return old;
  end if;
  return new;
end
$fn$;

drop trigger if exists subscriptions_reject_stale_notification
  on public.subscriptions;
create trigger subscriptions_reject_stale_notification
  before update on public.subscriptions
  for each row
  execute function public.subscriptions_reject_stale_notification();
