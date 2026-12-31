-- Way back of 20261230130000_plain_sync_sign_in.sql: the plain sync tables ask
-- only for the own account and the stop switch again. No row, right or function
-- changes. It may run twice.
begin;
set local lock_timeout = '10s';
drop policy if exists sync_sign_in on public.trackers;
drop policy if exists sync_sign_in on public.tracker_entries;
drop policy if exists sync_sign_in on public.user_categories;
drop policy if exists sync_sign_in on public.user_entries;
commit;
