-- LIFEOS-P0-05 — the ordering mark must survive a notification that carries no
-- store clock.
--
-- 20260820100000 compares new.store_event_at against old.store_event_at and
-- rejects a backwards move, but it still LETS the incoming row write its own
-- store_event_at — including NULL. That makes the comparison self-disarming:
--
--   1. stale 10:00 after 11:00  → rejected                        ✓
--   2. a notification with no store clock arrives → applied, and
--      store_event_at is now NULL                                 ✗ mark lost
--   3. stale 09:00 arrives      → old side is NULL, so the guard
--      never fires → applied                                      ✗
--
-- After step 2 the row is unordered forever, which is the state the trigger
-- exists to prevent. Both webhooks read the clock out of the store payload
-- (Apple signedDate, Google eventTimeMillis), so a malformed, truncated, or
-- schema-changed notification is exactly how a NULL gets in — and that is
-- precisely the moment ordering still has to hold.
--
-- The fix treats store_event_at as what it always was: a HIGH-WATER MARK of the
-- newest store event applied to this row. A writer with no clock of its own
-- inherits the mark instead of clearing it. It does not claim the notification
-- had that time; it records that nothing newer has been seen.
--
-- This is NOT a regression of 20260820100000 — before it there was no ordering
-- at all. It is a gap in a new guard, closed before it could be relied on.
create or replace function public.subscriptions_reject_stale_notification()
returns trigger
language plpgsql
set search_path = ''
as $fn$
begin
  -- A write with no store clock keeps the mark we already hold. Rows predating
  -- the column have NULL on BOTH sides, so they stay updatable and simply have
  -- no ordering until their first clocked notification establishes one.
  new.store_event_at := coalesce(new.store_event_at, old.store_event_at);

  if old.store_event_at is not null
     and new.store_event_at < old.store_event_at then
    raise log 'subscriptions: discarding stale notification for % (incoming % < stored %)',
      old.original_transaction_id, new.store_event_at, old.store_event_at;
    return old;
  end if;
  return new;
end
$fn$;
