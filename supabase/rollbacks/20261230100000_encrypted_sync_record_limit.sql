-- Way back of 20261230100000_encrypted_sync_record_limit.sql: 200,000 records
-- again. No record is touched and `enforce` stays as it is. If it is on, an
-- account that already holds more keeps everything, can still change and delete,
-- and adds nothing new until it is below the number again.
begin;
set local lock_timeout = '10s';
alter table ops_private.encrypted_sync_quota alter column max_records set default 200000;
update ops_private.encrypted_sync_quota set max_records = 200000 where singleton;
commit;
