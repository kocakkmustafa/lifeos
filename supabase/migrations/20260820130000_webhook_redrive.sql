-- LIFEOS-P0-05 — retry and dead-letter for store notifications that failed to
-- land.
--
-- Roadmap §9 P0-05 asks for "retry/dead-letter". The independent review found
-- none, and was right twice over: there was no re-drive, AND the error record
-- could not have supported one. 20260820110000 saved outcome='error' plus the
-- exception message, which says a write failed but not WHAT it was writing.
-- Nothing could have replayed it even if something had tried.
--
-- The retry that does exist belongs to Apple and Google. It is real, and it is
-- the reason this was survivable — but it is bounded by THEIR window, and when
-- that closes the event is gone. A subscriber whose renewal fell into a
-- five-minute database outage silently loses the entitlement they paid for.
--
-- WHY IN SQL: the operation being recovered is a subscriptions upsert. Driving
-- it from the database needs no scheduler credential, makes no HTTP call back
-- into an edge function, and is provable against a real Postgres instead of a
-- mock of one.
alter table public.webhook_events
  add column if not exists redrive_payload jsonb,
  add column if not exists redrive_attempts int not null default 0,
  add column if not exists redrive_last_error text,
  add column if not exists redrive_last_at timestamptz;

comment on column public.webhook_events.redrive_payload is
  'The subscriptions row this event was trying to write, kept so a failed write can be replayed. NULL for events that never attempted one (and for error rows written before this column existed, which are therefore not replayable).';
comment on column public.webhook_events.redrive_attempts is
  'Replay attempts made. At the cap the event becomes outcome=dead_letter and is never attempted again.';

-- Partial index: the queue is expected to be empty almost always, so this
-- keeps the scan proportional to the backlog rather than to the ledger.
create index if not exists idx_webhook_events_redrive_queue
  on public.webhook_events (redrive_last_at)
  where outcome = 'error' and redrive_payload is not null;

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
  ev record;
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
     -- SKIP LOCKED so two concurrent passes divide the queue instead of one
     -- blocking on the other and timing out with nothing done.
     for update skip locked
  loop
    attempted := attempted + 1;
    begin
      -- Per-event subtransaction. Without it, ONE poisoned payload aborts the
      -- whole pass and every recoverable event behind it stays stuck — a
      -- single bad row costing every other subscriber their entitlement.
      insert into public.subscriptions (
        user_id, store, product_id, tier, period, status,
        original_transaction_id, store_event_at, expires_at)
      select (ev.redrive_payload ->> 'user_id')::uuid,
             ev.redrive_payload ->> 'store',
             ev.redrive_payload ->> 'product_id',
             ev.redrive_payload ->> 'tier',
             ev.redrive_payload ->> 'period',
             ev.redrive_payload ->> 'status',
             ev.redrive_payload ->> 'original_transaction_id',
             (ev.redrive_payload ->> 'store_event_at')::timestamptz,
             (ev.redrive_payload ->> 'expires_at')::timestamptz
      on conflict (store, original_transaction_id) do update
        set user_id        = excluded.user_id,
            product_id     = excluded.product_id,
            tier           = excluded.tier,
            period         = excluded.period,
            status         = excluded.status,
            store_event_at = excluded.store_event_at,
            expires_at     = excluded.expires_at;
      -- The stale-notification trigger still applies: arriving late is the
      -- nature of a re-drive, so an event older than what is already stored is
      -- silently discarded by the trigger and the event is settled either way.
      -- "Applied" here means "replayed without error", not "overwrote".

      update public.webhook_events
         set outcome          = 'applied_on_redrive',
             redrive_attempts = ev.redrive_attempts + 1,
             redrive_last_at  = now(),
             redrive_last_error = null
       where id = ev.id;
      applied := applied + 1;

    exception when others then
      update public.webhook_events
         set redrive_attempts = ev.redrive_attempts + 1,
             redrive_last_at  = now(),
             redrive_last_error = left(sqlerrm, 500),
             -- Given up on at the cap. A queue that retries a permanently
             -- broken payload forever buries the events that could still be
             -- recovered, which is the failure mode a dead letter exists to
             -- prevent.
             outcome = case
                         when ev.redrive_attempts + 1 >= max_attempts
                           then 'dead_letter'
                         else 'error'
                       end
       where id = ev.id;
      if ev.redrive_attempts + 1 >= max_attempts then
        dead_lettered := dead_lettered + 1;
      end if;
    end;
  end loop;

  return next;
end
$fn$;

-- SECURITY DEFINER because the caller is a scheduler, not a person, and the
-- ledger is otherwise unreachable. search_path is pinned to '' per the
-- convention 20260520 established and 20260819210000 enforces — the RLS
-- contract asserts it for every SECDEF function in public.
revoke all on function public.redrive_failed_subscription_writes(int, int)
  from public, anon, authenticated;

comment on function public.redrive_failed_subscription_writes(int, int) is
  'Replays subscriptions writes that failed, up to max_attempts, then dead-letters them. Intended to be called on a schedule; safe to run concurrently (SKIP LOCKED) and idempotent per event.';
