-- Way back of 20261223100000_ops_alarms.sql. From here on nobody is told about a
-- late job, backup or deletion. The function ops-alarm answers 502 afterwards and
-- the three functions that count refused calls log that the count was not taken;
-- both can stay deployed. The two entries in the store for secrets stay: delete
-- them by hand if the alarms do not come back. A backup job that reports with
-- ops_private.backup_done() must stop doing so first: the call fails afterwards.
-- The rules of 20261223140000 go with it: after the migration was run again, run
-- that file again too (it can be repeated).
do $$
declare job text;
begin
  if to_regclass('cron.job') is not null then
    for job in select jobname from cron.job where jobname in ('ops-alarm-check', 'ops-alarm-send') loop
      perform cron.unschedule(job);
    end loop;
  end if;
end
$$;
drop function if exists public.ops_alarm_take();
drop function if exists public.ops_alarm_sent(uuid);
drop function if exists public.ops_alarm_failed(uuid, integer);
drop function if exists public.ops_alarm_status();
drop function if exists public.ops_call_refused(text, integer);
drop schema if exists ops_private cascade;
