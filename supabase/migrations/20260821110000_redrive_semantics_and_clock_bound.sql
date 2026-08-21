-- LIFEOS-P0-05 — R2 round-2. Three defects, all reproduced against a live
-- database.
--
-- P1-D — AN OMITTED KEY DESTROYED STORED STATE. 20260821100000 replays all 17
-- columns, so the column LIST is complete — but a payload that says nothing
-- about a column was writing NULL over what was stored, and
-- coalesce(payload->>'auto_renew', true) manufactured `true` from absence and
-- wrote it over a stored `false`. Measured: auto_renew false→TRUE,
-- environment/latest_transaction_id/grace/raw_payload all nulled, ledger still
-- reporting applied_on_redrive. That is the exact outcome the comment beside
-- that coalesce says must not happen.
--
-- The distinction that was missing is ABSENT vs EXPLICITLY NULL. `->>` cannot
-- tell them apart; `payload ? 'key'` can. Absent now means "the store said
-- nothing, keep what we have"; an explicit null still clears, because a grace
-- period that has ended is the store telling us so.
--
-- P1-E — A FAR-FUTURE CLOCK FROZE A ROW FOREVER. 'infinity' is a valid
-- timestamptz, passes the null guard, and becomes an unbeatable high-water
-- mark — after which the trigger discards EVERY later notification for that
-- row, including the EXPIRED that would end the subscription. The webhook sees
-- success (the trigger returns OLD and PostgREST reports 200) and nothing
-- surfaces it. Reachable from the LIVE path too, with a merely large
-- eventTimeMillis, so the bound belongs in the trigger rather than only in the
-- re-drive.
--
-- The bound does not reject the write. Refusing a notification because its
-- clock looks wrong would discard real state; instead an implausible clock
-- simply does not ADVANCE the mark. The row still updates, and ordering keeps
-- whatever trustworthy mark it had.
--
-- P1-B — '57014' WAS DEAD CODE THAT READ AS PROTECTION. PL/pgSQL's OTHERS
-- handler cannot catch QUERY_CANCELED, so listing it never classified
-- anything; the whole function aborts instead. Same for 57P01/57P02/57P03 and
-- class 08, which sever or kill the session — no handler can run. Removed
-- rather than left looking like coverage. The abort is survivable (the
-- transaction rolls back, no attempt is counted, the next pass retries) but it
-- costs the pass, and pretending otherwise is worse than saying so.
create or replace function public.subscriptions_reject_stale_notification()
returns trigger
language plpgsql
set search_path = ''
as $fn$
declare
  -- A day of slack: store clocks and ours differ, and a notification is
  -- allowed to look slightly ahead. Anything beyond that is not a clock.
  max_plausible constant timestamptz := now() + interval '1 day';
begin
  -- An implausible clock does not advance the mark. Treating it as authoritative
  -- is what freezes a row against every future notification, permanently and
  -- silently.
  if new.store_event_at is not null and new.store_event_at > max_plausible then
    raise log 'subscriptions: implausible store_event_at % for %, not advancing the ordering mark',
      new.store_event_at, old.original_transaction_id;
    new.store_event_at := old.store_event_at;
  end if;

  -- A write with no store clock keeps the mark we already hold.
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
  v_clock   timestamptz;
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

    -- Unorderable, or claiming a clock we cannot believe. Neither can become
    -- safe on a later pass: the reason they are unsafe is that we do not know
    -- when they happened.
    begin
      v_clock := (ev.redrive_payload ->> 'store_event_at')::timestamptz;
    exception when others then
      v_clock := null;
    end;

    if v_clock is null or v_clock > now() + interval '1 day' then
      update public.webhook_events
         set outcome = 'dead_letter',
             redrive_attempts = ev.redrive_attempts + 1,
             redrive_last_at = now(),
             redrive_last_error = case
               when v_clock is null
                 then 'no usable store_event_at: unorderable, cannot be replayed safely'
               else 'implausible store_event_at: refusing to replay a clock from the future'
             end
       where id = ev.id;
      dead_lettered := dead_lettered + 1;
      continue;
    end if;

    begin
      -- Per-event subtransaction, so ONE poisoned payload cannot abort the
      -- pass and strand every recoverable event behind it.
      --
      -- `payload ? 'key'` throughout, never a bare `->>`: absence and an
      -- explicit null are different instructions from the store, and `->>`
      -- reports both as null.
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
             -- On INSERT there is nothing to preserve, so absence falls to the
             -- column's own default rather than to a value we invented.
             coalesce((ev.redrive_payload ->> 'auto_renew')::boolean, true),
             ev.redrive_payload ->> 'last_notification_type',
             ev.redrive_payload ->> 'last_notification_subtype',
             (ev.redrive_payload ->> 'last_notification_at')::timestamptz,
             ev.redrive_payload -> 'raw_payload',
             v_clock
      on conflict (store, original_transaction_id) do update
        set -- One-way attribution: claim an orphan, never move an owned row.
            user_id        = coalesce(subscriptions.user_id, excluded.user_id),
            -- Required columns: the payload always carries these.
            product_id     = excluded.product_id,
            tier           = excluded.tier,
            period         = excluded.period,
            status         = excluded.status,
            store_event_at = excluded.store_event_at,
            -- Optional columns: keep what is stored when the payload is SILENT,
            -- honour an explicit null when it speaks.
            latest_transaction_id = case
              when ev.redrive_payload ? 'latest_transaction_id'
                then excluded.latest_transaction_id
              else subscriptions.latest_transaction_id end,
            environment = case
              when ev.redrive_payload ? 'environment'
                then excluded.environment
              else subscriptions.environment end,
            expires_at = case
              when ev.redrive_payload ? 'expires_at'
                then excluded.expires_at
              else subscriptions.expires_at end,
            grace_period_expires_at = case
              when ev.redrive_payload ? 'grace_period_expires_at'
                then excluded.grace_period_expires_at
              else subscriptions.grace_period_expires_at end,
            auto_renew = case
              when ev.redrive_payload ? 'auto_renew'
                then excluded.auto_renew
              else subscriptions.auto_renew end,
            last_notification_type = case
              when ev.redrive_payload ? 'last_notification_type'
                then excluded.last_notification_type
              else subscriptions.last_notification_type end,
            last_notification_subtype = case
              when ev.redrive_payload ? 'last_notification_subtype'
                then excluded.last_notification_subtype
              else subscriptions.last_notification_subtype end,
            last_notification_at = case
              when ev.redrive_payload ? 'last_notification_at'
                then excluded.last_notification_at
              else subscriptions.last_notification_at end,
            raw_payload = case
              when ev.redrive_payload ? 'raw_payload'
                then excluded.raw_payload
              else subscriptions.raw_payload end;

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

      -- Only states an OTHERS handler can actually observe. QUERY_CANCELED
      -- (57014) is NOT one — PL/pgSQL does not catch it, so listing it was
      -- dead code that read as coverage; the pass aborts instead, rolls back,
      -- counts no attempt, and the next run retries. 57P0x and class 08 sever
      -- the session, so no handler runs for those either.
      v_transient := v_state in ('40001','40P01','55P03')
                     or left(v_state, 2) = '53';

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

comment on column public.webhook_events.outcome is
  'What happened to this event: received (gate row, write not attempted yet) | applied | applied_on_redrive | duplicate | unattributed | rejected_stale | error (queued for re-drive) | dead_letter (given up on).';

-- P3 — a 'received' row that never settles was invisible.
--
-- apple-asn-v2 writes the replay-gate row as 'received' and settles it to
-- applied/unattributed after the upsert. If that settle call fails it is only
-- logged, so the event stays 'received' forever: the write DID happen, but the
-- ledger cannot say so, and neither v_webhook_dead_letters nor anything else
-- reported the state. Lineage that silently loses its ending is not lineage.
--
-- Stale is an hour: settling happens milliseconds after the upsert, so
-- anything older is a failure, not work in progress.
-- DROP first: CREATE OR REPLACE VIEW cannot insert a column into the middle of
-- the list (42P16), and `outcome` belongs next to the fields it explains.
-- Dropping also discards the view's grants, which is why the revoke below is
-- re-applied rather than assumed — the RLS contract asserts it either way.
drop view if exists public.v_webhook_dead_letters;
create view public.v_webhook_dead_letters as
  select store,
         event_id,
         user_id,
         original_transaction_id,
         notification_type,
         outcome,
         redrive_attempts,
         redrive_last_error,
         redrive_last_at,
         received_at
    from public.webhook_events
   where outcome = 'dead_letter'
      or (outcome = 'error' and redrive_payload is not null)
      or (outcome = 'received' and received_at < now() - interval '1 hour');

comment on view public.v_webhook_dead_letters is
  'Store events needing attention: given up on (dead_letter), queued for re-drive (error with a payload), or stuck unsettled (received for over an hour — the write may well have succeeded, but the ledger never recorded its outcome). Expected to be empty; a non-empty result is an incident, not a bug in this view.';

alter view public.v_webhook_dead_letters set (security_invoker = true);
revoke all on public.v_webhook_dead_letters from anon, authenticated;
