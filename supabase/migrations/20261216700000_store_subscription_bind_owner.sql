-- LIFE-192 slice 3a: apple-asn-v2 /verify binds the owner of an unowned
-- public.subscriptions row through a narrow SECURITY DEFINER RPC instead of a
-- table UPDATE held by the service_role key.
--
-- Function only: one new function, its comment and its EXECUTE privileges.
-- No table, column, policy, trigger or table privilege changes; the migration
-- itself changes no row. Apply the migration FIRST, then deploy apple-asn-v2:
-- if the new function code runs before the migration the RPC is missing,
-- /verify answers 500 (owner_bind_failed) for this case until it is applied.
--
-- Rule (first verified owner stays, same as writeSubscription, YENI-74 and
-- the redrive SQL): the UPDATE writes user_id only on an unowned row or one
-- already owned by the same user; another owner matches 0 rows (false =
-- owner_conflict). Nothing but user_id is written. The stale-row trigger
-- (20260821120000) runs as for any update: a stored mark more than a day in the
-- future is cleared to NULL, as with today's PostgREST update.
--
-- Security shape (same as store_subscription_lookup, 20261216400000):
--   * Definer: every name schema-qualified, column references table-qualified,
--     search_path pinned to the empty string, no dynamic SQL.
--   * Only service_role may call it (EXECUTE revoked from public, anon and
--     authenticated explicitly; Supabase's default ACL would grant it).
--   * p_store is 'apple' or 'google', p_otid non-empty, p_user non-null, else
--     22023. Errors (23503 for an unknown user) pass through unchanged.
-- supabase/tests/store_subscription_bind_owner_contract.sql and
-- supabase/functions/_shared/store_subscription_bind_owner_rpc_test.ts guard it.

create function public.store_subscription_bind_owner(p_store text, p_otid text, p_user uuid)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
begin
  if coalesce(p_store, '') not in ('apple', 'google') or coalesce(p_otid, '') = '' or p_user is null then
    raise exception 'store_subscription_bind_owner: unknown store, empty original transaction id or no user'
      using errcode = '22023';
  end if;

  update public.subscriptions s set user_id = p_user where s.store = p_store and s.original_transaction_id = p_otid and (s.user_id is null or s.user_id = p_user);
  return found;
end;
$$;

comment on function public.store_subscription_bind_owner(text, text, uuid) is
  'LIFE-192: bind the owner of an unowned store subscription row (first owner stays). Service role only.';

revoke all on function public.store_subscription_bind_owner(text, text, uuid) from public, anon, authenticated;
grant execute on function public.store_subscription_bind_owner(text, text, uuid) to service_role;
