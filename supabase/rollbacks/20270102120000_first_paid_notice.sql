-- Way back of 20270102120000_first_paid_notice.sql. check_alarms() is again the one
-- of 20261223100000. A notice that still waits is mailed; that it was said is
-- forgotten, so the migration run again says it again.
create or replace function ops_private.check_alarms()
returns void language plpgsql security definer set search_path = '' set lock_timeout = '5s' as $$
declare
  r ops_private.rules%rowtype;
  m record;
  failed bigint := 0;
  broken text := '';
begin
  -- Two that meet: the second leaves the work to the first.
  if not pg_catalog.pg_try_advisory_xact_lock(1480, 1) then return; end if;
  for r in select * from ops_private.rules where kind <> 'check_failed' order by kind, subject loop
    begin
      select * into m from ops_private.measure(r);
      perform ops_private.set_alarm(r.kind, r.subject, m.firing, m.amount, m.mark);
    exception when others then
      -- One rule that breaks must not blind the others. Its alarm stays as it is.
      failed := failed + 1;
      broken := broken || r.kind || '/' || r.subject || ' ';
      raise warning 'alarm rule % % failed: %', r.kind, r.subject, sqlstate;
    end;
  end loop;
  perform ops_private.set_alarm('check_failed', 'database', failed > 0, failed, pg_catalog.md5(broken));
  delete from ops_private.refused_calls where slot < now() - interval '2 days';
  delete from ops_private.budget_days where day < current_date - 62;
  delete from ops_private.alarms a where a.closed_at < now() - interval '90 days'
     and not exists (select 1 from ops_private.notices n where n.alarm_id = a.id and n.sent_at is null);
  update ops_private.watcher set last_check_at = now() where singleton;
end
$$;
drop function ops_private.first_paid_notice();
drop table ops_private.first_paid;
