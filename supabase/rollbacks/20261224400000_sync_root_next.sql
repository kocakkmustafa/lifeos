-- Way back of 20261224400000_sync_root_next.sql. Meant for a time when no phone
-- uses the encrypted sync. Claims of a version above 1 stop the way back: their
-- records could no longer be written, so they are never removed here. Without
-- them, the claim table goes back to one claim of version 1; the verifiers of
-- the claims go with their column. No record or wrapper is touched.
begin;
set local lock_timeout = '10s';

do $$
begin
  if exists (select 1 from public.sync_root_claims where key_version > 1) then
    raise exception 'an account has a root after the first one; no way back'
      using errcode = '55000';
  end if;
end
$$;

drop trigger if exists trg_sync_recovery_wrappers_current_root on public.sync_recovery_wrappers;
drop function if exists public.sync_recovery_wrappers_current_root();

create or replace function public.sync_root_claims_guard()
returns trigger language plpgsql security invoker set search_path = '' as $$
begin
  if tg_op <> 'INSERT' then
    raise exception 'sync_root_claims rows are immutable' using errcode = '55000';
  end if;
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

alter table public.sync_root_claims
  drop column if exists prev_proof_b64,
  drop column if exists next_verifier_b64,
  drop constraint sync_root_claims_origin_check,
  add constraint sync_root_claims_origin_check check (origin in ('new', 'kept')),
  drop constraint sync_root_claims_key_version_check,
  add constraint sync_root_claims_key_version_check check (key_version = 1);
commit;
