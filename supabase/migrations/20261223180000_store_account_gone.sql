-- L2-181: may a store purchase that names an account be bound again? Only when
-- that account no longer exists. apple-asn-v2 and google-rtdn ask here.
--
-- Function only: one new function, its comment and its EXECUTE privileges. No
-- table, column, policy, trigger or table privilege changes and no row changes.
-- Apply the migration FIRST, then deploy the two functions: before it the RPC is
-- missing, and both treat that as "not known" and bind nothing.
--
-- true  = no account with this id. An id is never given out twice, so this
--         answer stays true.
-- false = the account exists, also while its deletion is still running and when
--         it is only marked as deleted.
-- error = not known. p_witness is an account the caller knows to exist (the
--         signed-in user, or the owner of the stored row). If it cannot be seen
--         here, "not found" would prove nothing about p_user either, so the
--         function raises instead of answering true.
--
-- Security shape (same as store_subscription_bind_owner, 20261216700000):
-- definer, empty search_path, schema-qualified names, no dynamic SQL, EXECUTE
-- only for service_role. It returns one boolean and nothing about the account.
-- supabase/tests/store_account_gone_contract.sql and
-- supabase/functions/_shared/store_account_gone_test.ts guard it.

create function public.store_account_gone(p_user uuid, p_witness uuid)
returns boolean
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if p_user is null or p_witness is null then
    raise exception 'store_account_gone: no account or no witness'
      using errcode = '22023';
  end if;
  if not exists (select 1 from auth.users w where w.id = p_witness) then
    raise exception 'store_account_gone: the witness account is not visible'
      using errcode = '55000';
  end if;
  return not exists (select 1 from auth.users u where u.id = p_user);
end;
$$;

comment on function public.store_account_gone(uuid, uuid) is
  'L2-181: true only when no account with this id exists. Service role only.';

revoke all on function public.store_account_gone(uuid, uuid) from public, anon, authenticated;
grant execute on function public.store_account_gone(uuid, uuid) to service_role;
