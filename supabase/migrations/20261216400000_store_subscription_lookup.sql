-- LIFE-192 slice 2: the store webhooks read one public.subscriptions row
-- through a narrow SECURITY DEFINER RPC instead of a table SELECT held by the
-- service_role key.
--
-- Veri degistirmez; canliya H1: once goc, sonra islevler. (This migration only
-- creates one read-only function and grants EXECUTE; it changes no row, no
-- table, no policy and no table privilege. Apply the migration first, then
-- deploy apple-asn-v2 and google-rtdn. If the functions are still the old
-- version, the old table read keeps working. Revoking the table grants is a
-- later, separately verified slice.)
--
-- Security shape (same as the ledger RPCs, 20261216100000):
--   * Definer: body runs as the migration role; every name is schema-qualified
--     and column references are table-qualified, search_path is pinned to the
--     empty string, no dynamic SQL. STABLE: it only reads.
--   * Only service_role may call it: EXECUTE is revoked from public, anon and
--     authenticated explicitly (Supabase default ACL would grant it).
--   * p_store is 'apple' or 'google'; anything else (null included) and an
--     empty or null otid is 22023, never a silent empty result.
--   * The body is the former PostgREST read: (store, original_transaction_id)
--     is unique, so 0 or 1 row. The result columns are the union of what
--     apple-asn-v2 findExisting and google-rtdn findOwner selected, typed as in
--     public.subscriptions (store_subscription_lookup_contract.sql checks it).
-- supabase/functions/_shared/store_subscription_lookup_rpc_test.ts guards the
-- callers against this file.

create function public.store_subscription_lookup(p_store text, p_otid text)
returns table (user_id uuid, store_event_at timestamptz, last_notification_at timestamptz, last_notification_type text, status text, tier text, period text, product_id text, expires_at timestamptz)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if coalesce(p_store, '') not in ('apple', 'google') or coalesce(p_otid, '') = '' then
    raise exception 'store_subscription_lookup: unknown store or empty original transaction id'
      using errcode = '22023';
  end if;

  return query select s.user_id, s.store_event_at, s.last_notification_at, s.last_notification_type, s.status, s.tier, s.period, s.product_id, s.expires_at from public.subscriptions s where s.store = p_store and s.original_transaction_id = p_otid;
end;
$$;

comment on function public.store_subscription_lookup(text, text) is
  'LIFE-192: read one store subscription row for apple-asn-v2 / google-rtdn. Service role only.';

revoke all on function public.store_subscription_lookup(text, text) from public, anon, authenticated;
grant execute on function public.store_subscription_lookup(text, text) to service_role;
