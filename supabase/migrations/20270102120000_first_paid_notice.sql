-- L2-231: one line in the alarm mail when the first paid subscription is there.
-- Additive; way back: supabase/rollbacks/20270102120000_first_paid_notice.sql
--
-- News and no fault: it is mailed once, never stands among the open alarms and
-- has no end. Paid is a subscription of the real store environment
-- ('Production') that was neither refunded nor revoked; purchases of testers
-- ('Sandbox') do not count. A free first period given by the store cannot be told
-- apart here and counts; the mail says so. The mail gets the kind, the time and
-- a count, never a person, a product or a transaction.
--
-- check_alarms() looks every five minutes. The purchase itself is not touched:
-- no trigger and no new step stands in its way. When this look breaks it counts
-- as a rule that broke, like any other.

-- One row once it was said; what it was about is not kept.
create table ops_private.first_paid (
  singleton boolean primary key default true check (singleton),
  noticed_at timestamptz not null default now()
);
alter table ops_private.first_paid enable row level security;
revoke all on ops_private.first_paid from public, anon, authenticated, service_role;

create function ops_private.first_paid_notice()
returns void language plpgsql security definer set search_path = '' as $$
declare
  v_amount bigint;
  v_alarm bigint;
begin
  if exists (select 1 from ops_private.first_paid) then return; end if;
  select count(*) into v_amount from public.subscriptions s
   where s.environment = 'Production' and s.tier <> 'free' and s.status not in ('refunded', 'revoked');
  if v_amount = 0 then return; end if;
  insert into ops_private.first_paid default values on conflict do nothing;
  if not found then return; end if;
  -- Closed from the beginning: the daily mail lists only what is open.
  insert into ops_private.alarms (kind, subject, closed_at, amount)
  values ('first_paid', 'subscription', now(), v_amount) returning id into v_alarm;
  insert into ops_private.notices (alarm_id, phase) values (v_alarm, 'start');
end
$$;
revoke execute on function ops_private.first_paid_notice() from public, anon, authenticated, service_role;

-- As in 20261223100000, with the look at the first paid subscription.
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
  begin
    perform ops_private.first_paid_notice();
  exception when others then
    failed := failed + 1;
    broken := broken || 'first_paid/subscription ';
    raise warning 'alarm rule first_paid/subscription failed: %', sqlstate;
  end;
  perform ops_private.set_alarm('check_failed', 'database', failed > 0, failed, pg_catalog.md5(broken));
  delete from ops_private.refused_calls where slot < now() - interval '2 days';
  delete from ops_private.budget_days where day < current_date - 62;
  delete from ops_private.alarms a where a.closed_at < now() - interval '90 days'
     and not exists (select 1 from ops_private.notices n where n.alarm_id = a.id and n.sent_at is null);
  update ops_private.watcher set last_check_at = now() where singleton;
end
$$;
