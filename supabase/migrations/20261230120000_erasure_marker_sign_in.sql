-- L2-233: an erasure marker asks for the same sign-in as the encrypted records.
--
-- A new row of public.tracker_erasure_markers, written directly or by
-- erase_tracker_records / erase_sync_records (both run with the rights of the
-- caller), needs public.sync_sign_in_ok() (20261224200000). Anything else is
-- refused with LS401, and the whole call with it: no marker, no record gone.
--
-- Only INSERT, on purpose. The erasure guard of the plain tables reads the
-- markers with the rights of the writer, and sync_sign_in_ok() raises instead
-- of hiding rows. A rule for reading would therefore ask every write to
-- trackers and tracker_entries for the sign-in too. Reading stays what those
-- tables are: open to the account's own rows (a marker holds an id, a type and
-- a time, no content), and a phone still learns what was erased. Nobody but
-- the server may change or delete a marker, so no other command needs a rule.
--
-- No row, no right and no function changes. It may run twice.
-- Way back: supabase/rollbacks/20261230120000_erasure_marker_sign_in.sql. It
-- comes before the way back of 20261224200000, which drops the function.
do $$
begin
  perform set_config('lock_timeout', '10s', true);
  drop policy if exists sync_sign_in on public.tracker_erasure_markers;
  create policy sync_sign_in on public.tracker_erasure_markers as restrictive for insert to authenticated
    with check ((select public.sync_sign_in_ok()));
end $$;
