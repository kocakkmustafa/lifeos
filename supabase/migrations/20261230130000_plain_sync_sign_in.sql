-- L2-234: the plain sync tables ask for the same sign-in as the encrypted records.
--
-- Every command of a signed-in account on public.trackers, tracker_entries,
-- user_categories and user_entries needs public.sync_sign_in_ok()
-- (20261224200000). Anything else is refused with LS401 as soon as a row would
-- be read or written. It raises instead of hiding rows, so that an app never
-- takes a refused read for deleted data.
--
-- erase_tracker_records and erase_sync_records run with the rights of the
-- caller and are asked too; a valid sign-in erases as before. The erasure guard
-- answers before the rule: an id that was erased is refused with 23514.
-- Server paths (the owner of the database, the service role, functions with the
-- owner's rights) are not asked.
--
-- Every sign-in of the app carries what the rule reads: the apps sign in with
-- mail and password and have no anonymous account.
--
-- No row, no right and no function changes. It may run twice.
-- Way back: supabase/rollbacks/20261230130000_plain_sync_sign_in.sql. It comes
-- before the way back of 20261224200000, which drops the function.
do $$
begin
  perform set_config('lock_timeout', '10s', true);
  drop policy if exists sync_sign_in on public.trackers;
  create policy sync_sign_in on public.trackers as restrictive for all to authenticated
    using ((select public.sync_sign_in_ok())) with check ((select public.sync_sign_in_ok()));
  drop policy if exists sync_sign_in on public.tracker_entries;
  create policy sync_sign_in on public.tracker_entries as restrictive for all to authenticated
    using ((select public.sync_sign_in_ok())) with check ((select public.sync_sign_in_ok()));
  drop policy if exists sync_sign_in on public.user_categories;
  create policy sync_sign_in on public.user_categories as restrictive for all to authenticated
    using ((select public.sync_sign_in_ok())) with check ((select public.sync_sign_in_ok()));
  drop policy if exists sync_sign_in on public.user_entries;
  create policy sync_sign_in on public.user_entries as restrictive for all to authenticated
    using ((select public.sync_sign_in_ok())) with check ((select public.sync_sign_in_ok()));
end $$;
