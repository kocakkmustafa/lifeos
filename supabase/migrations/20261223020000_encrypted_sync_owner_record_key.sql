-- L2-128: the key of encrypted_sync_records is the owner plus the record id.
--
-- Two accounts can hold the same record id, for example when a backup of one
-- is opened in the other. Each account now has its own row for it.
--
-- No row changes: every (user_id, id) is already unique (UNIQUE (user_id, id))
-- and user_id is NOT NULL. That second constraint says the same as the new key
-- and goes, so a write keeps one index less.
--
-- Clients, old and new, page and update with user_id AND id and insert without
-- naming a conflict target. One read filters on the id alone: row security
-- shows each account only its own rows, so it still finds at most one.
--
-- Only this table; other tables are out of scope.
--
-- The index is built under a lock that stops reads and writes of this table.
-- One statement, so that the limit on waiting for it also holds without a
-- surrounding transaction (psql -f).
-- Way back: supabase/rollbacks/20261223020000_encrypted_sync_owner_record_key.sql.
do $$
begin
  perform set_config('lock_timeout', '10s', true);
  alter table public.encrypted_sync_records
    drop constraint if exists encrypted_sync_records_pkey,
    drop constraint if exists encrypted_sync_records_user_id_id_key,
    add constraint encrypted_sync_records_pkey primary key (user_id, id);
end $$;
