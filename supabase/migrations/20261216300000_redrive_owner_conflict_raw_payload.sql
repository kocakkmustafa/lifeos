-- YENİ-77 — an applied owner conflict must not copy the other account's raw
-- store payload onto the bound owner's row.
--
-- 20261211000000 applies an entitlement-removing status (expired / refunded /
-- revoked) from a payload that names a DIFFERENT owner, keeping the stored
-- user_id. But it also wrote raw_payload = excluded.raw_payload, and that raw
-- payload carries the other account's id (Apple appAccountToken, Google
-- obfuscatedExternalAccountId). subscriptions rows are readable by their owner.
-- The live path redacts on conflict (YENİ-75); the redrive only learns of the
-- conflict here, so it must not write that payload at all.
--
-- Rule: when both the stored row and the payload have an owner and they
-- differ, raw_payload keeps its stored value. Every other branch and column is
-- unchanged from 20261211000000. The event itself stays in
-- webhook_events.redrive_payload (operator-only).
--
-- Only the function body is replaced (same signature, same grants). No table,
-- column or existing row is changed. NOT APPLIED by this change.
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
  v_rows    int;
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
             coalesce((ev.redrive_payload ->> 'auto_renew')::boolean, true),
             ev.redrive_payload ->> 'last_notification_type',
             ev.redrive_payload ->> 'last_notification_subtype',
             (ev.redrive_payload ->> 'last_notification_at')::timestamptz,
             ev.redrive_payload -> 'raw_payload',
             v_clock
      on conflict (store, original_transaction_id) do update
        set user_id        = coalesce(subscriptions.user_id, excluded.user_id),
            product_id     = excluded.product_id,
            tier           = excluded.tier,
            period         = excluded.period,
            status         = excluded.status,
            store_event_at = excluded.store_event_at,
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
              -- YENİ-77: another account's payload never lands here.
              when subscriptions.user_id is not null
                   and excluded.user_id is not null
                   and subscriptions.user_id <> excluded.user_id
                then subscriptions.raw_payload
              when ev.redrive_payload ? 'raw_payload'
                then excluded.raw_payload
              else subscriptions.raw_payload end
        -- First owner wins: a DIFFERENT owner may only take entitlement away.
        where subscriptions.user_id is null
           or excluded.user_id is null
           or subscriptions.user_id = excluded.user_id
           or excluded.status in ('expired', 'refunded', 'revoked');
      get diagnostics v_rows = row_count;

      if v_rows = 0 then
        update public.webhook_events
           set outcome          = 'owner_conflict',
               redrive_attempts = ev.redrive_attempts + 1,
               redrive_last_at  = now(),
               redrive_last_error = null
         where id = ev.id;
      else
        update public.webhook_events
           set outcome          = 'applied_on_redrive',
               redrive_attempts = ev.redrive_attempts + 1,
               redrive_last_at  = now(),
               redrive_last_error = null
         where id = ev.id;
        applied := applied + 1;
      end if;

    exception when others then
      get stacked diagnostics v_state = returned_sqlstate,
                              v_msg   = message_text;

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
