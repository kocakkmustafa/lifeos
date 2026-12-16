-- LIFE-192 slice 3b: the store notification functions (apple-asn-v2 and
-- google-rtdn, webhook and /verify) write a public.subscriptions row through
-- one narrow SECURITY DEFINER RPC instead of a PostgREST upsert + update held
-- by the service_role key.
--
-- Function only: one new function, its comment and its EXECUTE privileges.
-- No table, column, policy, trigger or table privilege changes; the migration
-- itself changes no row. Apply the migration FIRST, then deploy apple-asn-v2
-- and google-rtdn: if the new function code runs before the migration the RPC
-- is missing (PGRST202) and every subscription write fails (500, the store
-- retries) until it is applied.
--
-- Meaning: the SQL twin of today's two PostgREST requests (writeSubscription
-- in apple-asn-v2/index.ts and google-rtdn/subscription_write.ts, LIFE-170 and
-- YENI-74), both in this one call:
--   1. INSERT ... ON CONFLICT (store, original_transaction_id) DO NOTHING with
--      the keys of p_row. A key that is absent gets the column default, as a
--      PostgREST insert does: NULL for every listed column except auto_renew,
--      whose default (true) is repeated here (the contract test pins it to the
--      column default). id, created_at and updated_at always take their
--      defaults (never read from p_row).
--   2. If the row already existed, a conditional UPDATE in which a key that is
--      PRESENT is written (an explicit JSON null writes NULL) and a key that is
--      ABSENT keeps the stored value, as PostgREST's update(row) does.
--      user_id is not part of that rule: it is written only when p_row carries
--      a non-null owner, and then the WHERE matches only an unowned row or one
--      already owned by that same user (first verified owner stays; another
--      owner matches 0 rows = 'owner_conflict'). Without an owner the column is
--      left alone and nothing filters on it.
-- Answer: 'written' (a row was inserted or updated; an update the stale-row
-- trigger turns back into the stored row still counts, as today's RETURNING
-- did), 'owner_conflict' (owner given, row bound to another user) or
-- 'row_vanished' (no owner given, the row was gone before the update).
-- The entitlement-removing exception (expired / refunded / revoked land on the
-- bound owner) stays in the handlers, which retry without an owner.
--
-- Values are typed with jsonb_populate_record(null::public.subscriptions, ...),
-- the same conversion PostgREST uses (a JSON null is SQL NULL for every column,
-- raw_payload included). Table constraints answer as before: 23502 for a
-- missing or null required column, 23514 for a CHECK, 23503 for an owner that
-- is not in auth.users, 22P02 for a value of the wrong type. There is no
-- EXCEPTION block; the SQLSTATE passes through (the handlers map 23503).
--
-- Security shape (same as store_subscription_lookup, 20261216400000, and
-- store_subscription_bind_owner, 20261216700000):
--   * Definer: every name schema-qualified, column references table-qualified,
--     search_path pinned to the empty string, no dynamic SQL.
--   * Only service_role may call it (EXECUTE revoked from public, anon and
--     authenticated explicitly; Supabase's default ACL would grant it).
--   * p_row must be a JSON object whose keys are all in the fixed column list
--     below, else 22023 (PostgREST refused an unknown column too).
-- supabase/tests/store_subscription_write_contract.sql and
-- supabase/functions/_shared/store_subscription_write_rpc_test.ts guard it.

create function public.store_subscription_write(p_row jsonb)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  r public.subscriptions;
begin
  if p_row is null or jsonb_typeof(p_row) <> 'object' or exists (
    select 1 from jsonb_object_keys(p_row) as k(key)
     where k.key not in ('user_id', 'store', 'product_id', 'tier', 'period', 'status',
       'original_transaction_id', 'latest_transaction_id', 'environment', 'expires_at',
       'grace_period_expires_at', 'auto_renew', 'last_notification_type',
       'last_notification_subtype', 'last_notification_at', 'store_event_at', 'raw_payload')
  ) then
    raise exception 'store_subscription_write: p_row is not an object of subscription columns'
      using errcode = '22023';
  end if;

  r := jsonb_populate_record(null::public.subscriptions, p_row);

  insert into public.subscriptions as s (user_id, store, product_id, tier, period, status,
      original_transaction_id, latest_transaction_id, environment, expires_at,
      grace_period_expires_at, auto_renew, last_notification_type,
      last_notification_subtype, last_notification_at, store_event_at, raw_payload)
    values (r.user_id, r.store, r.product_id, r.tier, r.period, r.status,
      r.original_transaction_id, r.latest_transaction_id, r.environment, r.expires_at,
      r.grace_period_expires_at, case when p_row ? 'auto_renew' then r.auto_renew else true end,
      r.last_notification_type, r.last_notification_subtype, r.last_notification_at,
      r.store_event_at, r.raw_payload)
    on conflict (store, original_transaction_id) do nothing;
  if found then
    return 'written';
  end if;

  update public.subscriptions s set
      user_id = coalesce(r.user_id, s.user_id),
      product_id = case when p_row ? 'product_id' then r.product_id else s.product_id end,
      tier = case when p_row ? 'tier' then r.tier else s.tier end,
      period = case when p_row ? 'period' then r.period else s.period end,
      status = case when p_row ? 'status' then r.status else s.status end,
      latest_transaction_id = case when p_row ? 'latest_transaction_id' then r.latest_transaction_id else s.latest_transaction_id end,
      environment = case when p_row ? 'environment' then r.environment else s.environment end,
      expires_at = case when p_row ? 'expires_at' then r.expires_at else s.expires_at end,
      grace_period_expires_at = case when p_row ? 'grace_period_expires_at' then r.grace_period_expires_at else s.grace_period_expires_at end,
      auto_renew = case when p_row ? 'auto_renew' then r.auto_renew else s.auto_renew end,
      last_notification_type = case when p_row ? 'last_notification_type' then r.last_notification_type else s.last_notification_type end,
      last_notification_subtype = case when p_row ? 'last_notification_subtype' then r.last_notification_subtype else s.last_notification_subtype end,
      last_notification_at = case when p_row ? 'last_notification_at' then r.last_notification_at else s.last_notification_at end,
      store_event_at = case when p_row ? 'store_event_at' then r.store_event_at else s.store_event_at end,
      raw_payload = case when p_row ? 'raw_payload' then r.raw_payload else s.raw_payload end
    where s.store = r.store and s.original_transaction_id = r.original_transaction_id
      and (r.user_id is null or s.user_id is null or s.user_id = r.user_id);
  if found then
    return 'written';
  end if;
  return case when r.user_id is not null then 'owner_conflict' else 'row_vanished' end;
end;
$$;

comment on function public.store_subscription_write(jsonb) is
  'LIFE-192: write a store subscription row (insert if absent, else update the given keys; first owner stays). Service role only.';

revoke all on function public.store_subscription_write(jsonb) from public, anon, authenticated;
grant execute on function public.store_subscription_write(jsonb) to service_role;
