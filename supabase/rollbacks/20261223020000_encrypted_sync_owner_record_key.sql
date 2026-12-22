-- Way back of 20261223020000_encrypted_sync_owner_record_key.sql: the id alone
-- is the key again. It deletes nothing. Once two accounts hold the same id the
-- old key cannot exist: then this stops before any change and names the number,
-- and the way on is a new migration. Meant for use before clients write again.
begin;
set local lock_timeout = '10s';
lock table public.encrypted_sync_records in access exclusive mode;

do $$
declare
  shared bigint;
begin
  select count(*) into shared
    from (select 1 from public.encrypted_sync_records group by id having count(*) > 1) d;
  if shared > 0 then
    raise exception 'nothing changed: % record ids belong to more than one account', shared
      using errcode = '23505';
  end if;
end $$;

alter table public.encrypted_sync_records
  drop constraint if exists encrypted_sync_records_pkey,
  drop constraint if exists encrypted_sync_records_user_id_id_key,
  add constraint encrypted_sync_records_pkey primary key (id),
  add constraint encrypted_sync_records_user_id_id_key unique (user_id, id);
commit;
