-- Way back of 20261224840000_encrypted_sync_usage_quota.sql. The counts and the
-- setting go; no record is touched. To stop only the refusals, this is enough:
--   update ops_private.encrypted_sync_quota set enforce = false where singleton;
begin;
set local lock_timeout = '10s';
drop trigger if exists trg_encrypted_sync_records_usage_insert on public.encrypted_sync_records;
drop trigger if exists trg_encrypted_sync_records_usage_update on public.encrypted_sync_records;
drop trigger if exists trg_encrypted_sync_records_usage_delete on public.encrypted_sync_records;
drop function if exists ops_private.encrypted_sync_count_usage();
drop function if exists ops_private.encrypted_sync_usage_add(uuid, bigint, bigint, bigint, bigint, bigint, bigint);
drop function if exists ops_private.encrypted_sync_recount();
drop table if exists ops_private.encrypted_sync_usage;
drop table if exists ops_private.encrypted_sync_quota;
commit;
