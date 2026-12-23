-- Way back of 20261223160000_encrypted_sync_revision_and_order.sql: the table is
-- as before. No record is touched, only the two numbers of the server go. An app
-- that reads by them stops with an error and changes nothing, so switch the
-- encrypted sync off first.
begin;
set local lock_timeout = '10s';
drop trigger if exists trg_encrypted_sync_records_number_change on public.encrypted_sync_records;
drop index if exists public.encrypted_sync_records_user_change;
alter table public.encrypted_sync_records
  drop column if exists change_seq,
  drop column if exists revision;
drop function if exists public.encrypted_sync_records_number_change();
commit;
