-- L2-123: one root key per account, decided by the server in one step.
--
-- The sync root key is made on a device and never leaves it in the open
-- (20261203100000_sync_recovery_registry.sql). Two new devices of one account
-- that both find nothing on the server would each make their own key, and the
-- data of one could never be read by the other. This table holds the one claim
-- of the account: a check value of the root key (HMAC-SHA256 under the key over
-- account and version, lib/core/sync/sync_root_gate.dart). It tells whether two
-- keys are the same and nothing about the key.
--
--  * The primary key lets exactly one claim in, also when many devices send one
--    at the same moment. The loser reads the claim and asks for pairing.
--  * `origin = 'new'` (a key made just now) is refused with SQLSTATE LR001 while
--    the account has an encrypted record or a recovery wrapper: data under an
--    unknown key exists, so a new key would be a second root.
--  * `origin = 'kept'` names a key a device already held before this table
--    existed. It is allowed once like any claim, so that later devices can check
--    a received key against it. A client that lies here harms only the sync of
--    its own account; it can neither read nor replace data.
--  * Rows are immutable and clients cannot delete them; the account deletion
--    cascade removes them. Version 1 only: a later root (new generation after a
--    code was seen) is the work of L2-124 and changes this rule.
--
-- No SECURITY DEFINER (rls_contract.sql keeps public free of them): column
-- grants, owner policies and an invoker trigger.

create table public.sync_root_claims (
  user_id uuid not null references auth.users(id) on delete cascade,
  key_version integer not null check (key_version = 1),
  key_check_b64 text not null check (
    length(key_check_b64) = 43 and key_check_b64 ~ '^[A-Za-z0-9_-]+$'
  ),
  origin text not null check (origin in ('new', 'kept')),
  created_at timestamptz not null default now(),
  primary key (user_id, key_version)
);

comment on table public.sync_root_claims is
  'The one sync root key of an account: a check value only, the key never '
  'leaves the device. L2-123, 2026-12-23.';

alter table public.sync_root_claims enable row level security;

create policy sync_root_claims_select_own on public.sync_root_claims
  for select using (auth.uid() = user_id);
create policy sync_root_claims_insert_own on public.sync_root_claims
  for insert with check (auth.uid() = user_id);
-- No UPDATE and no DELETE policy: a claim is never changed by a client.

create function public.sync_root_claims_guard()
returns trigger language plpgsql security invoker set search_path = '' as $$
begin
  if tg_op <> 'INSERT' then
    raise exception 'sync_root_claims rows are immutable' using errcode = '55000';
  end if;
  -- One decision per account at a time: a claim waits for another one.
  perform pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended('sync_root_claims:' || new.user_id::text, 0));
  if new.origin = 'new' and (
       exists (select 1 from public.encrypted_sync_records r where r.user_id = new.user_id)
       or exists (select 1 from public.sync_recovery_wrappers w where w.user_id = new.user_id)) then
    raise exception 'this account already has encrypted data; pair this device instead'
      using errcode = 'LR001';
  end if;
  new.created_at := pg_catalog.now();
  return new;
end;
$$;

revoke all on function public.sync_root_claims_guard()
  from public, anon, authenticated, service_role;

create trigger trg_sync_root_claims_guard
  before insert or update on public.sync_root_claims
  for each row execute function public.sync_root_claims_guard();

revoke all on public.sync_root_claims from public, anon, authenticated, service_role;
grant select on public.sync_root_claims to authenticated;
grant insert (user_id, key_version, key_check_b64, origin)
  on public.sync_root_claims to authenticated;
