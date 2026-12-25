-- L2-124: a root claim sent by a signed-in person names that person's own
-- account, checked by the database itself.
--
-- The row rule sync_root_claims_insert_own (20261223234500) already refuses a
-- claim for another account. The guard of the claims (20261224800000) acts on
-- the account of the claim (its lock, its versions) but ends the other
-- sign-ins of the account that signs in: the two must be the same account
-- even if a later change of the row rules let another one through. This
-- trigger runs before the guard (triggers of one kind run by name) and is
-- closed to every role. A job of the server (another role) is not touched.

create function public.sync_root_claims_owner()
returns trigger language plpgsql security invoker set search_path = '' as $$
begin
  if current_user = 'authenticated'
     and new.user_id is distinct from auth.uid() then
    raise exception 'a root claim names the account that sends it'
      using errcode = '42501';
  end if;
  return new;
end;
$$;

comment on function public.sync_root_claims_owner() is
  'L2-124: a claim sent with the rights of a signed-in person names that '
  'person''s account (42501 otherwise); runs before trg_sync_root_claims_guard.';

revoke all on function public.sync_root_claims_owner()
  from public, anon, authenticated, service_role;

create trigger trg_sync_root_claims_a_owner
  before insert on public.sync_root_claims
  for each row execute function public.sync_root_claims_owner();
