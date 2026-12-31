-- L2-230: encrypted_sync_records accepts one more record type, `record`, and a
-- function erases such records for good.
--
-- `record` stands for every record of the single store. What kind of record a
-- row holds is said only inside the encrypted content, so the server learns one
-- name and nothing about the kind. A deletion of a `record` is stored as type
-- `tombstone`, like every other deletion; that it was a `record` also stands
-- only inside. An erasure marker may name the new type too.
--
-- Everything else stays as it is: the rules for version, order, format, sign-in,
-- root key, count and erased ids look at ids and numbers, not at the type. No
-- row changes and no table right gets wider.
--
-- An app that does not know a marker of type `record` stops its sync when it
-- reads one. So first this file, then apps that read it, and only then the
-- first app that writes or erases a `record`.
--
-- Way back: supabase/rollbacks/20261230110000_encrypted_sync_record_type.sql.
-- It refuses while a row or a marker of type `record` exists.
do $$
begin
  perform set_config('lock_timeout', '10s', true);
  alter table public.encrypted_sync_records
    drop constraint encrypted_sync_records_record_type_check,
    add constraint encrypted_sync_records_record_type_check
      check (record_type in ('tracker', 'entry', 'plan', 'tombstone', 'record'));
  alter table public.tracker_erasure_markers
    drop constraint tracker_erasure_markers_entity_type_check,
    add constraint tracker_erasure_markers_entity_type_check
      check (entity_type in ('tracker', 'entry', 'plan', 'record'));
end $$;

-- Like erase_tracker_records (20260913113043), for records of the single store.
-- It runs with the rights of the caller: the row rules of the account hold, and
-- nobody can name another account.
create or replace function public.erase_sync_records(ids uuid[])
returns boolean language plpgsql security invoker set search_path = '' as $$
declare
  owner_id uuid := auth.uid();
  others uuid[];
begin
  if current_setting('transaction_isolation') not in ('read committed', 'read uncommitted') then
    raise exception 'Erasure requires READ COMMITTED' using errcode = '40001';
  end if;
  if owner_id is null then
    raise exception 'Authentication required' using errcode = '42501';
  end if;
  if ids is null or cardinality(ids) > 5000 or array_position(ids, null) is not null then
    raise exception 'Invalid erasure batch' using errcode = '22023';
  end if;
  -- The lock every write of the account waits for; what follows reads after it.
  perform pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(owner_id::text, 72623));

  -- Ids that belong to something else: a marker would keep it from ever being
  -- written again.
  others := array(
    select e.id from public.encrypted_sync_records e
     where e.user_id = owner_id and e.id = any (ids) and e.record_type not in ('record', 'tombstone')
    union
    select t.id from public.trackers t where t.user_id = owner_id and t.id = any (ids)
    union
    select n.id from public.tracker_entries n where n.user_id = owner_id and n.id = any (ids));

  insert into public.tracker_erasure_markers (user_id, id, entity_type)
    select owner_id, w.id, 'record'
      from (select unnest(ids) as id except select unnest(others)) w
    on conflict (user_id, id) do nothing;
  delete from public.encrypted_sync_records e
   where e.user_id = owner_id and e.id = any (ids) and e.id <> all (others);
  return cardinality(others) = 0;
end;
$$;

comment on function public.erase_sync_records(uuid[]) is
  'Erases records of type record for good: a marker for each id, then the row, also when it is already a deletion '
  '(type tombstone). An id without a row gets its marker too. An id that is a tracker, an entry or a plan is left '
  'out, with its row and without a marker, and the answer is then false; true means every id is erased. For a '
  'tombstone the server cannot see what it was: the caller sends only ids it knows as record.';

revoke all on function public.erase_sync_records(uuid[]) from public, anon, authenticated, service_role;
grant execute on function public.erase_sync_records(uuid[]) to authenticated;
