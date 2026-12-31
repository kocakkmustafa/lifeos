-- Way back of 20261230120000_erasure_marker_sign_in.sql: an erasure marker asks
-- only for the own account and the stop switch again. No row, right or function
-- changes. It may run twice.
begin;
set local lock_timeout = '10s';
drop policy if exists sync_sign_in on public.tracker_erasure_markers;
commit;
