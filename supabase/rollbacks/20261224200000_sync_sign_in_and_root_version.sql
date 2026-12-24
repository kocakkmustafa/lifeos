-- Way back of 20261224200000_sync_sign_in_and_root_version.sql. Meant for a time
-- when no phone uses the encrypted sync. Ended sign-ins are let in again and
-- records may again be written under any root version; no record, wrapper,
-- claim or pairing request is touched. The rows of sync_access only say which
-- sign-ins were ended; they go with their table.
begin;
set local lock_timeout = '10s';

drop trigger if exists trg_encrypted_sync_records_current_root on public.encrypted_sync_records;
drop function if exists public.encrypted_sync_records_current_root();

drop policy if exists sync_sign_in on public.encrypted_sync_records;
drop policy if exists sync_sign_in on public.sync_pairing_sessions;
drop policy if exists sync_sign_in on public.sync_root_claims;
drop policy if exists sync_sign_in on public.sync_recovery_wrappers;

drop function if exists public.sync_end_other_sign_ins();
drop table if exists public.sync_access;
drop function if exists public.sync_sign_in_ok();
commit;
