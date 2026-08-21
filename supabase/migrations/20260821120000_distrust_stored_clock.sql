-- LIFEOS-P0-05 — R2 round-3. The clock bound guarded the wrong side.
--
-- 20260821110000 refuses to let an implausible INCOMING clock advance the mark.
-- But the trigger is BEFORE UPDATE only, and the live webhook's FIRST write for
-- a new original_transaction_id is an INSERT — where the trigger never runs. So
-- an implausible clock can be planted at birth, and from that moment the row
-- discards everything: it can never expire, never be refunded, never be
-- revoked. Measured at HEAD, including the part that makes it worse than a
-- freeze — an operator's own repair is also an UPDATE, and now() < infinity, so
-- the trigger discards the repair too. There is no escape hatch. The webhook
-- sees 200 every time and v_webhook_dead_letters never sees it at all.
--
-- Reachable from Google's eventTimeMillis, which is new Date(Number(...)) with
-- no validation — the same "malformed or schema-changed notification" argument
-- 20260820120000 makes for the null case.
--
-- The fix distrusts the STORED mark rather than only the incoming one. A mark
-- from the future is not a mark; treating it as absent restores ordering from
-- the next real notification onward.
--
-- Chosen over a CHECK constraint or BEFORE INSERT OR UPDATE deliberately: both
-- would stop NEW bad rows and leave every already-frozen row stuck forever,
-- needing a manual data fix that the trigger would then discard. This one
-- self-heals rows already in the field on their next notification.
--
-- THE HEALING WRITE IS DELIBERATELY UNORDERED, and that is not the bug this
-- fixes coming back. Once the stored mark is treated as absent there is nothing
-- to compare against, so exactly ONE write gets in unchecked — including a
-- stale one. Measured: a frozen row healed by a stale 2020 notification accepts
-- it, and from the very next write ordering is fully restored (an older 2019
-- event bounces, a newer 2026 event applies). The alternative to accepting one
-- stale write is staying frozen forever, so the end state strictly dominates.
-- The window is one write wide, by construction.
create or replace function public.subscriptions_reject_stale_notification()
returns trigger
language plpgsql
set search_path = ''
as $fn$
declare
  -- A day of slack: store clocks and ours differ, and a notification is
  -- allowed to look slightly ahead. Anything beyond that is not a clock.
  max_plausible constant timestamptz := now() + interval '1 day';
  v_old timestamptz := old.store_event_at;
begin
  -- Distrust what is STORED, not just what is arriving. This is the half that
  -- rescues a row whose mark was planted by an INSERT, where this trigger does
  -- not run at all.
  if v_old is not null and v_old > max_plausible then
    raise log 'subscriptions: stored store_event_at % for % is implausible, treating the row as unordered',
      v_old, old.original_transaction_id;
    v_old := null;
  end if;

  -- An implausible INCOMING clock does not advance the mark. Rejecting the
  -- write outright would discard real state; only the ordering is untrusted.
  if new.store_event_at is not null and new.store_event_at > max_plausible then
    raise log 'subscriptions: implausible store_event_at % for %, not advancing the ordering mark',
      new.store_event_at, old.original_transaction_id;
    new.store_event_at := v_old;
  end if;

  -- A write with no store clock keeps the mark we already hold.
  new.store_event_at := coalesce(new.store_event_at, v_old);

  if v_old is not null and new.store_event_at < v_old then
    raise log 'subscriptions: discarding stale notification for % (incoming % < stored %)',
      old.original_transaction_id, new.store_event_at, v_old;
    return old;
  end if;
  return new;
end
$fn$;

-- Operational note for whoever reads this next, so it does not have to be
-- rediscovered: a payload that ALWAYS raises an uncatchable state (a
-- statement_timeout cancel, SQLSTATE 57014) aborts the whole re-drive pass.
-- That is not data loss — the transaction rolls back, no attempt is counted,
-- the next pass retries — but the rollback also discards the bookkeeping, so
-- redrive_attempts stays 0 and redrive_last_at never advances. Since the batch
-- is ordered by `redrive_last_at nulls first`, such an event sorts FIRST every
-- pass and head-of-line blocks everything behind it, indefinitely and
-- invisibly: v_webhook_dead_letters shows it with attempts 0, which reads as
-- healthy. Livelock, not loss. Left unmitigated on purpose — no such payload is
-- known, and the cure (per-event timeouts, or a separate poison lane) is more
-- machinery than the risk justifies today.
