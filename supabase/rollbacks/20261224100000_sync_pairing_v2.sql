-- Way back of 20261224100000_sync_pairing_v2.sql: pairing version 1 again.
-- Meant only while the encrypted sync is switched off. A request of version 2
-- that is still live stops the way back (it would be cut in the middle); ended
-- requests of version 2 are ten-minute meeting points without any key in them
-- that the old form cannot hold, so they go. No record, wrapper or claim is
-- touched.
begin;
set local lock_timeout = '10s';
lock table public.sync_pairing_sessions in exclusive mode;
do $$
begin
  if exists (select 1 from public.sync_pairing_sessions
              where pairing_version = 2 and consumed_at is null
                and expires_at > pg_catalog.now()) then
    raise exception 'a pairing of version 2 is live; wait until it ended'
      using errcode = '55006';
  end if;
end
$$;
delete from public.sync_pairing_sessions where pairing_version = 2;

drop policy if exists sync_stop on public.sync_root_claims;

revoke update (requester_public_key_b64, requester_key_digest_b64)
  on public.sync_pairing_sessions from authenticated;
revoke insert (requester_commitment_b64) on public.sync_pairing_sessions from authenticated;
grant insert (requester_public_key_b64, requester_key_digest_b64)
  on public.sync_pairing_sessions to authenticated;

create or replace function public.sync_pairing_sessions_guard()
returns trigger language plpgsql security invoker set search_path = '' as $fn$
begin
  if tg_op = 'INSERT' then
    if new.approver_device_id is not null or new.approver_public_key_b64 is not null
       or new.approved_wrapper_b64 is not null or new.approved_at is not null
       or new.consumed_at is not null then
      raise exception 'a pairing session starts without approval or consumption data'
        using errcode = '55000';
    end if;
    perform pg_catalog.pg_advisory_xact_lock(
      pg_catalog.hashtextextended('sync_pairing_sessions:' || new.user_id::text, 0));
    if (select count(*) from public.sync_pairing_sessions s
         where s.user_id = new.user_id
           and s.consumed_at is null and s.expires_at > pg_catalog.now()) >= 5
       or (select count(*) from public.sync_pairing_sessions s
            where s.user_id = new.user_id
              and s.created_at > pg_catalog.now() - interval '24 hours') >= 50 then
      raise exception 'sync_pairing_sessions limit reached for this account'
        using errcode = '54000';
    end if;
    return new;
  end if;

  if new.id is distinct from old.id
     or new.user_id is distinct from old.user_id
     or new.requester_device_id is distinct from old.requester_device_id
     or new.requester_public_key_b64 is distinct from old.requester_public_key_b64
     or new.requester_key_digest_b64 is distinct from old.requester_key_digest_b64
     or new.created_at is distinct from old.created_at
     or new.expires_at is distinct from old.expires_at
     or new.approved_at is distinct from old.approved_at then
    raise exception 'pairing session identity, lifetime and approval stamp are immutable'
      using errcode = '55000';
  end if;
  if old.consumed_at is not null then
    raise exception 'pairing session already consumed' using errcode = '55000';
  end if;
  if old.expires_at <= pg_catalog.now() then
    raise exception 'pairing session expired' using errcode = '55000';
  end if;

  if old.approved_at is null then
    if new.approver_device_id is null or new.approver_public_key_b64 is null
       or new.approved_wrapper_b64 is null or new.consumed_at is not null then
      raise exception 'approval needs approver device, public key and sealed payload'
        using errcode = '55000';
    end if;
    new.approved_at := pg_catalog.now();
  else
    if new.consumed_at is null
       or new.approver_device_id is distinct from old.approver_device_id
       or new.approver_public_key_b64 is distinct from old.approver_public_key_b64
       or new.approved_wrapper_b64 is distinct from old.approved_wrapper_b64 then
      raise exception 'an approved session can only be consumed' using errcode = '55000';
    end if;
    new.consumed_at := pg_catalog.now();
    new.approved_wrapper_b64 := null;
  end if;
  return new;
end;
$fn$;

comment on function public.sync_pairing_sessions_guard() is null;
revoke all on function public.sync_pairing_sessions_guard()
  from public, anon, authenticated, service_role;

alter table public.sync_pairing_sessions drop constraint sync_pairing_sessions_steps;
alter table public.sync_pairing_sessions
  add constraint sync_pairing_sessions_approval_complete check (
    (approved_at is null) = (approver_device_id is null)
    and (approved_at is null) = (approver_public_key_b64 is null)
    and (approved_wrapper_b64 is null or approved_at is not null)
  ),
  drop constraint sync_pairing_sessions_version,
  alter column requester_public_key_b64 set not null,
  alter column requester_key_digest_b64 set not null,
  drop column answered_at,
  drop column requester_commitment_b64,
  drop column pairing_version;
commit;
