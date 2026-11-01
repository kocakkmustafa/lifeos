-- LIFEOS-P0-05 — three defects found by the independent R2 review of
-- 20260820130000, two of them reproduced against a live database.
--
-- P0 — A CLOCKLESS PAYLOAD BYPASSED THE ORDERING TRIGGER ENTIRELY.
-- 20260820120000 makes a write with no store_event_at INHERIT the stored mark
-- so it cannot erase it. Correct for the live webhook path. But it means the
-- incoming and stored values compare EQUAL, and the trigger rejects only
-- strictly-older — so a clockless re-drive is applied. The claim in
-- 20260820130000 that "the stale-notification trigger still governs it" was
-- therefore false for exactly the input class 20260820120000 itself calls
-- realistic: a malformed, truncated or schema-changed notification.
-- Measured: an active Plus subscriber was overwritten with tier=free
-- status=expired, and moved to a different account.
--
-- An event with no store clock can never be ordered, so replaying it is a coin
-- flip on whether it corrupts live state. It is dead-lettered on sight instead
-- — visible in v_webhook_dead_letters, decided by a human, never guessed at.
--
-- P0 — RE-ATTRIBUTION. `set user_id = excluded.user_id` let a stale payload
-- move a live subscription to another account, and user_id originates in the
-- client-supplied appAccountToken. Attribution is now one-way: an orphaned row
-- can be CLAIMED by its buyer (that is the backfill this exists for), but a row
-- that already has an owner keeps them.
--
-- P1 — THE REPLAY WAS LOSSY AND SAID OTHERWISE. It wrote 9 of the 17 columns
-- the webhook writes. Because auto_renew is NOT NULL DEFAULT true, a re-driven
-- cancellation recorded auto_renew=true — the OPPOSITE of what the store
-- reported — while the ledger recorded 'applied_on_redrive'. environment,
-- latest_transaction_id, grace_period_expires_at, raw_payload and the
-- notification fields were dropped or left stale. All 17 are replayed now, and
-- the contract asserts the list stays complete as columns are added.
--
-- P1 — A TRANSIENT FAILURE BURNED THE DEAD-LETTER BUDGET. `when others` could
-- not tell a poisoned payload from a deadlock, so five deadlocks at the */5
-- cadence — twenty-five minutes — permanently destroyed a recoverable
-- entitlement. The motivating scenario for this whole mechanism is a database
-- blip; a longer blip must not be the thing that loses the money. Transient
-- SQLSTATEs no longer count against the cap.
create or replace function public.redrive_failed_subscription_writes(
  max_attempts int default 5,
  batch_size   int default 50
)
returns table (attempted int, applied int, dead_lettered int)
language plpgsql
security definer
set search_path = ''
as $fn$
declare
  ev        record;
  v_state   text;
  v_msg     text;
  v_transient boolean;
begin
  attempted := 0; applied := 0; dead_lettered := 0;

  for ev in
    select id, redrive_payload, redrive_attempts
      from public.webhook_events
     where outcome = 'error'
       and redrive_payload is not null
       and redrive_attempts < max_attempts
     order by redrive_last_at nulls first, received_at
     limit batch_size
     for update skip locked
  loop
    attempted := attempted + 1;

    -- Unorderable events are given up on immediately rather than replayed.
    -- Retrying one cannot become safe on a later pass: the reason it is unsafe
    -- is that we do not know when it happened.
    if ev.redrive_payload ->> 'store_event_at' is null then
      update public.webhook_events
         set outcome = 'dead_letter',
             redrive_attempts = ev.redrive_attempts + 1,
             redrive_last_at = now(),
             redrive_last_error =
               'no store_event_at: unorderable, cannot be replayed safely'
       where id = ev.id;
      dead_lettered := dead_lettered + 1;
      continue;
    end if;

    begin
      -- Per-event subtransaction. Without it, ONE poisoned payload aborts the
      -- whole pass and every recoverable event behind it stays stuck.
      insert into public.subscriptions (
        user_id, store, product_id, tier, period, status,
        original_transaction_id, latest_transaction_id, environment,
        expires_at, grace_period_expires_at, auto_renew,
        last_notification_type, last_notification_subtype, last_notification_at,
        raw_payload, store_event_at)
      select (ev.redrive_payload ->> 'user_id')::uuid,
             ev.redrive_payload ->> 'store',
             ev.redrive_payload ->> 'product_id',
             ev.redrive_payload ->> 'tier',
             ev.redrive_payload ->> 'period',
             ev.redrive_payload ->> 'status',
             ev.redrive_payload ->> 'original_transaction_id',
             ev.redrive_payload ->> 'latest_transaction_id',
             ev.redrive_payload ->> 'environment',
             (ev.redrive_payload ->> 'expires_at')::timestamptz,
             (ev.redrive_payload ->> 'grace_period_expires_at')::timestamptz,
             -- Absent means "the store did not say", which must not become the
             -- column default asserting the opposite of a cancellation.
             coalesce((ev.redrive_payload ->> 'auto_renew')::boolean, true),
             ev.redrive_payload ->> 'last_notification_type',
             ev.redrive_payload ->> 'last_notification_subtype',
             (ev.redrive_payload ->> 'last_notification_at')::timestamptz,
             ev.redrive_payload -> 'raw_payload',
             (ev.redrive_payload ->> 'store_event_at')::timestamptz
      on conflict (store, original_transaction_id) do update
        set -- One-way attribution: claim an orphan, never move an owned row.
            user_id        = coalesce(subscriptions.user_id, excluded.user_id),
            product_id     = excluded.product_id,
            tier           = excluded.tier,
            period         = excluded.period,
            status         = excluded.status,
            latest_transaction_id = excluded.latest_transaction_id,
            environment    = excluded.environment,
            expires_at     = excluded.expires_at,
            grace_period_expires_at = excluded.grace_period_expires_at,
            auto_renew     = excluded.auto_renew,
            last_notification_type = excluded.last_notification_type,
            last_notification_subtype = excluded.last_notification_subtype,
            last_notification_at = excluded.last_notification_at,
            raw_payload    = excluded.raw_payload,
            store_event_at = excluded.store_event_at;
      -- The stale-notification trigger governs this write, and now genuinely
      -- does: every payload reaching here carries a store clock, so an older
      -- one is compared and discarded. "Applied" means "replayed without
      -- error", not "overwrote".

      update public.webhook_events
         set outcome          = 'applied_on_redrive',
             redrive_attempts = ev.redrive_attempts + 1,
             redrive_last_at  = now(),
             redrive_last_error = null
       where id = ev.id;
      applied := applied + 1;

    exception when others then
      get stacked diagnostics v_state = returned_sqlstate,
                              v_msg   = message_text;

      -- A deadlock, a serialization failure, a lost connection or an exhausted
      -- resource says nothing about the payload — the same event will succeed
      -- on a healthy database. Counting those against the cap turns an outage
      -- into permanent data loss, which is the failure this mechanism exists
      -- to prevent. They stay queued and stay visible in
      -- v_webhook_dead_letters; only payload-shaped failures are given up on.
      v_transient := v_state in ('40001','40P01','55P03','57014','57P01',
                                 '57P02','57P03','58030')
                     or left(v_state, 2) in ('08','53');

      update public.webhook_events
         set redrive_attempts = case when v_transient
                                     then ev.redrive_attempts
                                     else ev.redrive_attempts + 1 end,
             redrive_last_at  = now(),
             redrive_last_error = left(v_state || ': ' || v_msg, 500),
             outcome = case
                         when not v_transient
                              and ev.redrive_attempts + 1 >= max_attempts
                           then 'dead_letter'
                         else 'error'
                       end
       where id = ev.id;
      if not v_transient and ev.redrive_attempts + 1 >= max_attempts then
        dead_lettered := dead_lettered + 1;
      end if;
    end;
  end loop;

  return next;
end
$fn$;

revoke all on function public.redrive_failed_subscription_writes(int, int)
  from public, anon, authenticated;

-- CONSIDERED AND DELIBERATELY NOT DONE: revoking authenticated's INSERT/UPDATE
-- /DELETE on public.subscriptions.
--
-- The R2 review flagged that `authenticated` still holds those privileges and
-- that 20260819200000's convention is "a privilege nobody needs is not held".
-- Correct in general, wrong for this table. Measured: subscriptions has ONE
-- policy, subscriptions_self_select (SELECT). With no INSERT/UPDATE/DELETE
-- policy, RLS already refuses every such statement, so the grant confers
-- nothing.
--
-- And the grant is load-bearing for the proof. rls_contract.sql line 15 spells
-- out the hazard it was built around (DEFTER L-147): a statement that fails
-- with "permission denied" has proven NOTHING about the policies. Its
-- cross-user UPDATE/DELETE assertions run as authenticated and check
-- ROW_COUNT = 0; revoke the grant and they abort with a privilege error
-- instead — the contract stops testing the policy layer exactly where that
-- layer is the only thing standing between one subscriber and another's row.
--
-- Trading a real test for a redundant privilege is the wrong direction. Left
-- as-is, recorded rather than silently skipped.
