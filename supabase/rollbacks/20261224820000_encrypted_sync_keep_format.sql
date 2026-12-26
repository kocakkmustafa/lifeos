-- Way back of 20261224820000_encrypted_sync_keep_format.sql. The app keeps its
-- own check. No record is touched.
begin;
set local lock_timeout = '10s';
drop trigger if exists trg_encrypted_sync_records_keep_format on public.encrypted_sync_records;
drop function if exists public.encrypted_sync_records_keep_format();
commit;
