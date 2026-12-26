-- L2-131: a record of a newer format is never replaced by one of an older format.
--
-- schema_version is the format a record was written in. An app that knows only
-- an earlier format cannot read what the later one added, so its version would
-- drop it. The app already refuses to send such a write; this is the same rule
-- on the server, for every app that lacks the check.
--
-- An update that lowers schema_version is answered like any other lost
-- comparison (HTTP 409, SQLSTATE PT409, 20261223160000): the app reads the
-- record again and finds the newer format. The same or a higher format goes
-- through. A tombstone is a record like the others: an app that writes a kind in
-- a later format writes its tombstones in a format at least as high.
--
-- The trigger runs before the numbering (triggers of one kind run by name), so
-- a refused write takes no number. No record changes. The function is closed to
-- every role by name.
-- Way back: supabase/rollbacks/20261224820000_encrypted_sync_keep_format.sql.
create or replace function public.encrypted_sync_records_keep_format()
returns trigger language plpgsql security invoker set search_path = '' as $$
begin
  raise exception 'encrypted sync format conflict' using errcode = 'PT409';
end;
$$;

comment on function public.encrypted_sync_records_keep_format() is
  'L2-131: refuses an update that lowers schema_version (PT409).';

revoke all on function public.encrypted_sync_records_keep_format()
  from public, anon, authenticated, service_role;

do $$
begin
  perform set_config('lock_timeout', '10s', true);
  drop trigger if exists trg_encrypted_sync_records_keep_format on public.encrypted_sync_records;
  create trigger trg_encrypted_sync_records_keep_format
    before update on public.encrypted_sync_records
    for each row when (new.schema_version < old.schema_version)
    execute function public.encrypted_sync_records_keep_format();
end $$;
