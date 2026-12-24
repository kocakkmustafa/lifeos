-- Way back of 20261224000000_service_stop_switch.sql. Run by hand (the CLI does
-- not read this folder). Afterwards nothing can stop AI, sync and external
-- access from one place any more; a function that still asks service_open
-- gets an error and answers "stopped" (503) for every request, so take the
-- functions back to the version before first, then run this.
-- The log of who turned the switch goes with it: copy it first if it is needed.
do $$
declare
  t text;
begin
  foreach t in array array[
    'ai_memory_facts', 'daily_snapshots', 'device_health_kit', 'encrypted_sync_records',
    'sync_pairing_sessions', 'sync_recovery_wrappers', 'tracker_entries', 'tracker_erasure_markers',
    'trackers', 'user_categories', 'user_entries', 'user_profiles', 'weekly_insights'
  ] loop
    execute format('drop policy if exists sync_stop on public.%I', t);
  end loop;
end
$$;

drop function if exists public.sync_open();
drop function if exists public.service_open(text);
drop function if exists ops_private.service_resume(text[], text);
drop function if exists ops_private.service_stop(text[], text);
drop table if exists ops_private.service_stop_log;
drop table if exists ops_private.service_stops;
