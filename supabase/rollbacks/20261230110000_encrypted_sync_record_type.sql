-- Way back of 20261230110000_encrypted_sync_record_type.sql: the type `record`
-- is refused again and its erase function goes. It deletes nothing. While a row
-- or an erasure marker of type `record` exists it stops before any change and
-- names both numbers; the way on is then a new migration. Deletions (type
-- `tombstone`) stay stored in whatever format they have.
begin;
set local lock_timeout = '10s';
lock table public.encrypted_sync_records, public.tracker_erasure_markers in access exclusive mode;

do $$
declare
  stored bigint;
  erased bigint;
begin
  select count(*) into stored from public.encrypted_sync_records where record_type = 'record';
  select count(*) into erased from public.tracker_erasure_markers where entity_type = 'record';
  if stored > 0 or erased > 0 then
    raise exception 'nothing changed: % rows and % erasure markers of type record exist', stored, erased
      using errcode = '23514';
  end if;
end $$;

drop function if exists public.erase_sync_records(uuid[]);
alter table public.encrypted_sync_records
  drop constraint encrypted_sync_records_record_type_check,
  add constraint encrypted_sync_records_record_type_check
    check (record_type in ('tracker', 'entry', 'plan', 'tombstone'));
alter table public.tracker_erasure_markers
  drop constraint tracker_erasure_markers_entity_type_check,
  add constraint tracker_erasure_markers_entity_type_check
    check (entity_type in ('tracker', 'entry', 'plan'));
commit;
