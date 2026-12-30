-- L2-130: an account may hold 500,000 records in encrypted_sync_records. The
-- first value, 200,000, was a starting value (20261224840000).
--
-- Only this number changes, in the one row and for a row made later. The bytes
-- of an account (268435456, 256 MB) and of one record (262144, 256 KB) stay as
-- they are, and so does `enforce`: this file switches nothing on or off. No
-- record and no count is read or written. A missing row stays missing: that
-- counts as switched off.
-- Way back: supabase/rollbacks/20261230100000_encrypted_sync_record_limit.sql.
set local lock_timeout = '10s';
alter table ops_private.encrypted_sync_quota alter column max_records set default 500000;
update ops_private.encrypted_sync_quota set max_records = 500000 where singleton;
