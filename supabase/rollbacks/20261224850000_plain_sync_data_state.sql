-- Way back of 20261224850000_plain_sync_data_state.sql. No record is touched.
begin;
drop function if exists ops_private.plain_sync_remove(bigint, uuid, interval);
drop function if exists ops_private.plain_sync_writes_closed();
drop function if exists ops_private.plain_sync_state();
drop view if exists ops_private.plain_sync_rows;
commit;
