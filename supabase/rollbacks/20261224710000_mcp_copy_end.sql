-- Way back of 20261224710000_mcp_copy_end.sql. Nothing it removed comes back;
-- without it an ended copy goes with the hourly purge again (one minute after
-- the end, at its next run), and the key of an unredeemed code with the next
-- approval of its account or the 90-day purge.
do $$
begin
  -- Nested: the inner statement names cron.job, planned only where it exists.
  if pg_catalog.to_regclass('cron.job') is not null then
    if exists (select 1 from cron.job where jobname = 'mcp-end-ended-copies') then
      perform cron.unschedule('mcp-end-ended-copies');
    end if;
  end if;
end
$$;
-- Switched off, not deleted: an alarm that is open then ends by itself.
update ops_private.rules set active = false where subject = 'mcp-end-ended-copies';
drop function if exists mcp_private.end_ended_copies();
