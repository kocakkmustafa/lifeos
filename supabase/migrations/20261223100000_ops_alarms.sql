-- L2-148: alarms for the jobs, the backup, the deletion of old rows, refused
-- access, changed rights and the budget. Additive; way back:
-- supabase/rollbacks/20261223100000_ops_alarms.sql
-- How it is run: docs/MAINTENANCE_TIMES.md
--
-- An alarm is a kind, a subject, times and one number. Kind and subject come
-- from the fixed list in ops_private.rules, never from a row that was looked
-- at, so no text, name, address or id of a person can reach a message.
--
-- check_alarms() runs every five minutes. It opens an alarm once, keeps it while
-- the fault lasts and closes it after 15 quiet minutes. Opening and closing
-- each write one notice; the function ops-alarm fetches the notices and mails
-- them. Mail is off until ops_private.alarm_mail_on() is called by hand.
--
-- Each update and delete names its rows, the single one as well: an API
-- connection may refuse a statement without a condition
-- (supabase/tests/unconditional_write_contract.sql).

create schema ops_private;
revoke all on schema ops_private from public, anon, authenticated, service_role;

create table ops_private.rules (
  kind text not null check (kind in ('job_late', 'job_stuck', 'backup_late', 'retention_overdue',
    'access_refused', 'access_rights_changed', 'budget_used', 'mail_failing', 'check_failed')),
  subject text not null check (subject ~ '^[a-z0-9_-]{1,64}$'),
  -- How long is still fine, and from which number on it is not.
  limit_time interval,
  limit_count bigint,
  active boolean not null default true,
  -- What never happened counts from here.
  watched_since timestamptz not null default now(),
  primary key (kind, subject)
);

create table ops_private.alarms (
  id bigint generated always as identity primary key,
  kind text not null,
  subject text not null,
  opened_at timestamptz not null default now(),
  clear_since timestamptz,
  closed_at timestamptz,
  amount bigint not null default 0,
  -- What the alarm is about, as a hash; it never leaves the database.
  mark text
);
create unique index alarms_one_open on ops_private.alarms (kind, subject) where closed_at is null;

create table ops_private.notices (
  id bigint generated always as identity primary key,
  alarm_id bigint not null references ops_private.alarms (id) on delete cascade,
  -- again: the alarm is still open, but what it found is not the same any more.
  phase text not null check (phase in ('start', 'again', 'end')),
  created_at timestamptz not null default now(),
  lease uuid,
  sent_at timestamptz
);
create unique index notices_one_each on ops_private.notices (alarm_id, phase) where phase <> 'again';
create index notices_waiting on ops_private.notices (created_at) where sent_at is null;

create table ops_private.watcher (
  singleton boolean primary key default true check (singleton),
  mail_on_since timestamptz,
  last_check_at timestamptz,
  last_daily_at timestamptz,
  last_sent_at timestamptz,
  failed_tries integer not null default 0,
  last_failure_code integer,
  lease uuid,
  lease_until timestamptz,
  lease_daily boolean not null default false,
  -- What the AI may cost before somebody is told; set with watch_budget().
  ai_day_nano_usd bigint check (ai_day_nano_usd > 0),
  ai_month_nano_usd bigint check (ai_month_nano_usd > 0)
);
insert into ops_private.watcher default values;

create table ops_private.backup_state (
  singleton boolean primary key default true check (singleton),
  finished_at timestamptz
);
insert into ops_private.backup_state default values;

create table ops_private.refused_calls (
  subject text not null check (subject in ('mcp', 'apple-asn-v2', 'google-rtdn')),
  slot timestamptz not null,
  calls bigint not null,
  primary key (subject, slot)
);

-- What the AI had cost in total when a day (UTC) began.
create table ops_private.budget_days (day date primary key, total_nano_usd bigint not null);

create table ops_private.accepted_rights (line text primary key);

do $$
declare t text;
begin
  foreach t in array array['rules', 'alarms', 'notices', 'watcher', 'backup_state', 'refused_calls', 'budget_days',
    'accepted_rights'] loop
    execute format('alter table ops_private.%I enable row level security', t);
    execute format('revoke all on ops_private.%I from public, anon, authenticated, service_role', t);
  end loop;
end
$$;
revoke all on all sequences in schema ops_private from public, anon, authenticated, service_role;

insert into ops_private.rules (kind, subject, limit_time, limit_count, active) values
  ('job_late', 'redrive-failed-subscription-writes', '30 minutes', null, true),
  ('job_stuck', 'redrive-failed-subscription-writes', '10 minutes', null, true),
  ('job_late', 'purge-sync-pairing-sessions', '3 hours', null, true),
  ('job_stuck', 'purge-sync-pairing-sessions', '10 minutes', null, true),
  ('job_late', 'ops-alarm-check', '20 minutes', null, true),
  ('job_stuck', 'ops-alarm-check', '10 minutes', null, true),
  -- Only while mail is on: alarm_mail_on() and alarm_mail_off() switch these.
  ('job_late', 'ops-alarm-send', '20 minutes', null, false),
  ('job_stuck', 'ops-alarm-send', '10 minutes', null, false),
  ('mail_failing', 'mail', '30 minutes', null, false),
  ('backup_late', 'database', '20 hours', null, true),
  -- The time is what the hourly job may be behind, on top of the period itself.
  ('retention_overdue', 'sync-pairing-sessions', '3 hours', 1, true),
  ('access_refused', 'mcp', '1 hour', 30, true),
  ('access_refused', 'apple-asn-v2', '1 hour', 30, true),
  ('access_refused', 'google-rtdn', '1 hour', 30, true),
  ('access_rights_changed', 'database', null, 1, true),
  ('budget_used', 'day-70', null, 70, true),
  ('budget_used', 'day-90', null, 90, true),
  ('budget_used', 'day-100', null, 100, true),
  ('budget_used', 'month-70', null, 70, true),
  ('budget_used', 'month-90', null, 90, true),
  ('budget_used', 'month-100', null, 100, true),
  ('budget_used', 'stopped', null, 1, true),
  ('check_failed', 'database', null, 1, true);

-- Who may do what in our schemas, one line per right: roles, memberships,
-- schemas, tables, columns, functions with their text, row rules, triggers, file
-- buckets, jobs. Compared with the lines that were accepted last.
create function ops_private.rights_now()
returns setof text language plpgsql stable security definer set search_path = '' as $$
begin
  return query
  with ours as (
    select n.oid, n.nspname, n.nspacl, n.nspowner from pg_catalog.pg_namespace n
     where n.nspname in ('public', 'mcp_private', 'ai_gateway_private', 'ops_private')
  ), rel as (
    select c.oid, o.nspname || '.' || c.relname as name, c.relkind, c.relacl, c.relowner, c.relrowsecurity,
           c.relforcerowsecurity, c.reloptions
      from pg_catalog.pg_class c join ours o on o.oid = c.relnamespace
     where c.relkind in ('r', 'p', 'v', 'm', 'f', 'S')
       and not exists (select 1 from pg_catalog.pg_depend d
                        where d.classid = 'pg_catalog.pg_class'::regclass and d.objid = c.oid and d.deptype = 'e')
  ), fun as (
    select p.oid, p.oid::regprocedure::text as name, p.proacl, p.proowner, p.prosecdef, p.proconfig,
           pg_catalog.md5(concat(p.prosrc, pg_catalog.pg_get_function_sqlbody(p.oid))) as body
      from pg_catalog.pg_proc p join ours o on o.oid = p.pronamespace
     where not exists (select 1 from pg_catalog.pg_depend d
                        where d.classid = 'pg_catalog.pg_proc'::regclass and d.objid = p.oid and d.deptype = 'e')
  ), role as (
    -- The command line tool of the platform makes a role of this name at each
    -- sign-in, valid for minutes. One that lasts, or can do more, counts.
    select r.*, r.rolname like 'cli\_login\_%' and not (r.rolsuper or r.rolbypassrls or r.rolcreaterole or r.rolreplication)
             and coalesce(r.rolvaliduntil < now() + interval '1 day', false) as passing
      from pg_catalog.pg_roles r
  )
  select concat_ws(' ', 'role', r.rolname, r.rolsuper, r.rolcanlogin, r.rolcreaterole, r.rolcreatedb,
                   r.rolbypassrls, r.rolreplication)
    from role r where not r.passing
  union
  select concat_ws(' ', 'member', m.member::regrole, m.roleid::regrole, m.admin_option)
    from pg_catalog.pg_auth_members m join role r on r.oid = m.member where not r.passing
  union
  select concat_ws(' ', 'schema', o.nspname, o.nspowner::regrole, a.grantee::regrole, a.privilege_type, a.is_grantable)
    from ours o left join lateral pg_catalog.aclexplode(o.nspacl) a on true
  union
  select concat_ws(' ', 'table', t.name, t.relkind, t.relowner::regrole, t.relrowsecurity, t.relforcerowsecurity, t.reloptions,
                   case when t.relkind in ('v', 'm') then pg_catalog.md5(pg_catalog.pg_get_viewdef(t.oid)) end,
                   a.grantee::regrole, a.privilege_type, a.is_grantable)
    from rel t left join lateral pg_catalog.aclexplode(t.relacl) a on true
  union
  select concat_ws(' ', 'column', t.name, c.attname, a.grantee::regrole, a.privilege_type, a.is_grantable)
    from rel t join pg_catalog.pg_attribute c on c.attrelid = t.oid and c.attnum > 0 and not c.attisdropped
   cross join lateral pg_catalog.aclexplode(c.attacl) a
  union
  select concat_ws(' ', 'function', f.name, f.proowner::regrole, f.prosecdef, f.body, f.proconfig,
                   a.grantee::regrole, a.privilege_type, a.is_grantable)
    from fun f
    left join lateral pg_catalog.aclexplode(coalesce(f.proacl, pg_catalog.acldefault('f', f.proowner))) a on true
  union
  select concat_ws(' ', 'policy', p.schemaname, p.tablename, p.policyname, p.permissive, p.roles, p.cmd,
                   pg_catalog.md5(concat_ws('|', coalesce(p.qual, '-'), coalesce(p.with_check, '-'))))
    from pg_catalog.pg_policies p
   where p.schemaname in (select o.nspname from ours o) or p.schemaname = 'storage'
  union
  select concat_ws(' ', 'trigger', g.tgenabled, pg_catalog.pg_get_triggerdef(g.oid))
    from pg_catalog.pg_trigger g
   where not g.tgisinternal
     and (g.tgrelid in (select t.oid from rel t) or g.tgfoid in (select f.oid from fun f)
          or g.tgrelid = pg_catalog.to_regclass('auth.users'));
  if pg_catalog.to_regclass('storage.buckets') is not null then
    return query select concat_ws(' ', 'bucket', b.id, b.public) from storage.buckets b;
  end if;
  if pg_catalog.to_regclass('cron.job') is not null then
    return query select concat_ws(' ', 'job', j.jobname, j.username, j.active, j.schedule, pg_catalog.md5(j.command))
                   from cron.job j;
  end if;
end
$$;

-- Called by hand after a change that was made on purpose (a migration), once
-- the differences were looked at with rights_changed().
create function ops_private.rights_changed()
returns table (line text, change text) language sql stable security definer set search_path = '' as $$
  select coalesce(n.line, a.line), case when a.line is null then 'new' else 'gone' end
    from (select distinct r as line from ops_private.rights_now() r) n
    full join ops_private.accepted_rights a on a.line = n.line
   where n.line is null or a.line is null
   order by 1;
$$;

create function ops_private.accept_rights()
returns bigint language plpgsql security definer set search_path = '' as $$
declare changed bigint;
begin
  select count(*) into changed from ops_private.rights_changed();
  delete from ops_private.accepted_rights where line is not null;
  insert into ops_private.accepted_rights select distinct r from ops_private.rights_now() r;
  return changed;
end
$$;

-- The gateway has no limit of its own on the money by default, so the amounts to
-- compare with are set here, by hand. They only warn; they stop nothing.
create function ops_private.watch_budget(p_day_usd numeric, p_month_usd numeric)
returns void language plpgsql security definer set search_path = '' as $$
begin
  if p_day_usd is null or p_month_usd is null or not (p_day_usd between 0.01 and 1000000)
     or not (p_month_usd between 0.01 and 1000000) then
    raise exception 'both amounts are needed, in US dollars' using errcode = '22023';
  end if;
  update ops_private.watcher
     set ai_day_nano_usd = p_day_usd * 1000000000, ai_month_nano_usd = p_month_usd * 1000000000
   where singleton;
end
$$;

-- Spent and reserved since the day and the month began (UTC). The gateway keeps
-- one running total; the first look of a day writes down where it stood. The
-- total falls when a reservation was too high, and the start falls with it.
create function ops_private.budget_spent(p_today date, out day_nano_usd bigint, out month_nano_usd bigint)
language plpgsql security definer set search_path = '' as $$
declare v_total bigint;
begin
  select t.held_nano_usd + t.spent_nano_usd into strict v_total from ai_gateway_private.totals t where t.singleton;
  insert into ops_private.budget_days as b (day, total_nano_usd) values (p_today, v_total)
  on conflict (day) do update set total_nano_usd = excluded.total_nano_usd where b.total_nano_usd > excluded.total_nano_usd;
  select v_total - min(b.total_nano_usd) filter (where b.day = p_today), v_total - min(b.total_nano_usd)
    into day_nano_usd, month_nano_usd
    from ops_private.budget_days b
   where b.day between pg_catalog.date_trunc('month', p_today::timestamp)::date and p_today;
end
$$;

-- One rule: is it broken now, and by how much (minutes, hours, rows, calls,
-- changes or percent, by kind).
create function ops_private.measure(r ops_private.rules, out firing boolean, out amount bigint, out mark text)
language plpgsql security definer set search_path = '' as $$
declare
  since timestamptz;
  begun timestamptz;
  known boolean;
begin
  firing := false;
  amount := 0;
  if not r.active then return; end if;

  if r.kind in ('job_late', 'job_stuck') then
    known := false;
    if pg_catalog.to_regclass('cron.job') is not null then
      select true into known from cron.job j where j.jobname = r.subject and j.active;
      known := coalesce(known, false);
      select max(d.end_time) into since
        from cron.job_run_details d join cron.job j using (jobid)
       where j.jobname = r.subject and d.status = 'succeeded';
      -- The newest run only: an older one that a crash left open is over.
      select case when d.status in ('starting', 'running', 'connecting', 'sending') then d.start_time end into begun
        from cron.job_run_details d join cron.job j using (jobid)
       where j.jobname = r.subject order by d.runid desc limit 1;
    end if;
    if r.kind = 'job_stuck' then
      firing := coalesce(begun < now() - r.limit_time, false);
      amount := coalesce(extract(epoch from now() - begun) / 60, 0)::bigint;
    else
      since := greatest(since, r.watched_since);
      -- A job that is gone or switched off will not run: no need to wait.
      firing := not known or since < now() - r.limit_time;
      amount := (extract(epoch from now() - since) / 60)::bigint;
    end if;

  elsif r.kind = 'backup_late' then
    select greatest(b.finished_at, r.watched_since) into since from ops_private.backup_state b;
    since := coalesce(since, r.watched_since);
    firing := since < now() - r.limit_time;
    amount := (extract(epoch from now() - since) / 3600)::bigint;

  elsif r.kind = 'retention_overdue' and r.subject = 'sync-pairing-sessions' then
    -- The two periods of purge_sync_pairing_sessions().
    select count(*) into amount from public.sync_pairing_sessions s
     where s.expires_at < now() - interval '7 days' - r.limit_time
        or (s.expires_at < now() - r.limit_time and s.approved_at is not null and s.consumed_at is null);
    firing := amount >= r.limit_count;

  elsif r.kind = 'access_refused' then
    select coalesce(sum(c.calls), 0) into amount from ops_private.refused_calls c
     where c.subject = r.subject and c.slot > now() - r.limit_time;
    if r.subject = 'mcp' then
      -- A valid token that asked for more than it was given.
      amount := amount + (select count(*) from mcp_private.access_log l
                           where l.outcome = 'denied' and l.at > now() - r.limit_time);
    end if;
    firing := amount >= r.limit_count;

  elsif r.kind = 'access_rights_changed' then
    select count(*), pg_catalog.md5(string_agg(c.change || c.line, '|' order by c.line, c.change))
      into amount, mark from ops_private.rights_changed() c;
    firing := amount >= r.limit_count;

  elsif r.kind = 'budget_used' and r.subject = 'stopped' then
    -- The gateway itself takes nothing more: it stopped, or one more request does
    -- not fit into its total.
    select count(*) into amount from ai_gateway_private.totals t, ai_gateway_private.policy p
     where t.singleton and p.singleton
       and (t.admission_stopped or t.held_nano_usd + t.spent_nano_usd
         + ai_gateway_private.estimated_reserve(to_jsonb(p), p.max_input_estimate_tokens) > p.total_budget_nano_usd);
    -- Its budget for the day or the month comes with a later migration
    -- (20261223110000), reckoned the same way. Its noted level stays for the whole period, also when
    -- there is room again, so it is not asked.
    if amount = 0 and pg_catalog.to_regprocedure('public.ai_gateway_budget_status()') is not null then
      execute 'select count(*) from (select 1 from public.ai_gateway_budget_status() s, ai_gateway_private.policy p
        where p.singleton and s.used_nano_usd + ai_gateway_private.estimated_reserve(to_jsonb(p), p.max_input_estimate_tokens)
          > s.budget_nano_usd limit 1) x' into amount;
    end if;
    firing := amount >= r.limit_count;

  elsif r.kind = 'budget_used' then
    select floor(case when r.subject like 'day-%' then s.day_nano_usd * 100.0 / w.ai_day_nano_usd
                      else s.month_nano_usd * 100.0 / w.ai_month_nano_usd end)::bigint
      into amount from ops_private.watcher w, ops_private.budget_spent((now() at time zone 'UTC')::date) s;
    if amount is null then
      raise exception 'watch_budget() was not called: nothing to compare with' using errcode = '55000';
    end if;
    firing := amount >= r.limit_count;

  elsif r.kind = 'mail_failing' then
    -- Its own notice does not count: it can only leave once the mail works.
    select count(*), min(n.created_at) into amount, since
      from ops_private.notices n join ops_private.alarms a on a.id = n.alarm_id
     where n.sent_at is null and a.kind <> 'mail_failing';
    -- What was found before the mail was switched on waits since then.
    select greatest(since, w.mail_on_since) < now() - r.limit_time and since is not null
           or coalesce(w.last_daily_at < now() - interval '25 hours', w.mail_on_since < now() - r.limit_time)
      into firing from ops_private.watcher w;
    firing := coalesce(firing, false);

  else
    raise exception 'no measure for this rule' using errcode = '0A000';
  end if;
end
$$;

create function ops_private.set_alarm(p_kind text, p_subject text, p_firing boolean, p_amount bigint,
                                      p_mark text default null)
returns void language plpgsql security definer set search_path = '' as $$
declare a ops_private.alarms%rowtype;
begin
  select * into a from ops_private.alarms where kind = p_kind and subject = p_subject and closed_at is null;
  if p_firing then
    if a.id is null then
      insert into ops_private.alarms (kind, subject, amount, mark) values (p_kind, p_subject, p_amount, p_mark)
      returning * into a;
      insert into ops_private.notices (alarm_id, phase) values (a.id, 'start');
    else
      update ops_private.alarms set amount = p_amount, mark = p_mark, clear_since = null where id = a.id;
      -- A second change must not hide behind the first one.
      if a.mark is distinct from p_mark then
        insert into ops_private.notices (alarm_id, phase) values (a.id, 'again');
      end if;
    end if;
  elsif a.id is not null then
    if a.clear_since is null then
      update ops_private.alarms set clear_since = now() where id = a.id;
    elsif a.clear_since <= now() - interval '15 minutes' then
      -- Over since it was clear, not since we were sure.
      update ops_private.alarms set closed_at = a.clear_since where id = a.id;
      insert into ops_private.notices (alarm_id, phase) values (a.id, 'end');
    end if;
  end if;
end
$$;

create function ops_private.check_alarms()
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

-- The backup itself runs outside this database and says here that it is done and
-- was read back. The role it uses gets EXECUTE on this one function.
create function ops_private.backup_done(p_finished_at timestamptz default now())
returns void language plpgsql security definer set search_path = '' as $$
begin
  if p_finished_at is null or p_finished_at > now() + interval '5 minutes' then
    raise exception 'the backup time is missing or in the future' using errcode = '22023';
  end if;
  update ops_private.backup_state set finished_at = greatest(finished_at, p_finished_at) where singleton;
end
$$;

-- Once a day from 06:00 UTC, also when all is well: only so is the silence noticed.
create function ops_private.daily_due(p_last timestamptz, p_now timestamptz)
returns boolean language sql immutable set search_path = '' as $$
  -- The last 06:00 that has passed; a mail that was missed is due at any hour.
  select p_last is null
      or p_last < pg_catalog.date_trunc('day', p_now - interval '6 hours', 'UTC') + interval '6 hours';
$$;

-- What the function ops-alarm calls. Checks first, then hands out what waits for
-- three minutes; a second caller in that time gets nothing.
create function public.ops_alarm_take()
returns jsonb language plpgsql security definer set search_path = '' set timezone = 'UTC' set lock_timeout = '5s' as $$
declare
  w ops_private.watcher%rowtype;
  v_lease uuid;
  v_daily boolean;
  v_notices jsonb;
  v_open jsonb;
  v_waiting bigint;
begin
  perform ops_private.check_alarms();
  select * into w from ops_private.watcher for update;
  -- The check stepped back because another one holds its place. When that one
  -- hangs, nothing was looked at: say so instead of "all is well".
  if w.last_check_at is null or w.last_check_at < now() - interval '15 minutes' then
    perform ops_private.set_alarm('job_late', 'ops-alarm-check', true, (extract(epoch from now()
      - coalesce(w.last_check_at, (select min(r.watched_since) from ops_private.rules r))) / 60)::bigint);
  end if;
  if w.lease_until > now() then return jsonb_build_object('lease', null, 'busy', true); end if;
  select count(*) into v_waiting from ops_private.notices where sent_at is null;
  v_daily := ops_private.daily_due(w.last_daily_at, now());
  if v_waiting = 0 and not v_daily then return jsonb_build_object('lease', null, 'busy', false); end if;

  v_lease := pg_catalog.gen_random_uuid();
  update ops_private.watcher set lease = v_lease, lease_until = now() + interval '3 minutes', lease_daily = v_daily
   where singleton;
  update ops_private.notices set lease = null where lease is not null and sent_at is null;
  update ops_private.notices set lease = v_lease
   where id in (select n.id from ops_private.notices n where n.sent_at is null order by n.id limit 50);
  select coalesce(jsonb_agg(jsonb_build_object('kind', a.kind, 'subject', a.subject, 'phase', n.phase,
           'openedAt', a.opened_at, 'closedAt', case when n.phase = 'end' then a.closed_at end, 'count', a.amount) order by n.id), '[]')
    into v_notices from ops_private.notices n join ops_private.alarms a on a.id = n.alarm_id where n.lease = v_lease;
  select coalesce(jsonb_agg(jsonb_build_object('kind', a.kind, 'subject', a.subject, 'openedAt', a.opened_at,
           'count', a.amount) order by a.id), '[]')
    into v_open from ops_private.alarms a where a.closed_at is null;
  return jsonb_build_object('lease', v_lease, 'busy', false, 'daily', v_daily, 'notices', v_notices, 'open', v_open,
    'more', v_waiting - jsonb_array_length(v_notices));
end
$$;

-- True when the mail of this lease is now marked as sent.
create function public.ops_alarm_sent(p_lease uuid)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  update ops_private.watcher
     set last_daily_at = case when lease_daily then now() else last_daily_at end,
         last_sent_at = now(), failed_tries = 0, last_failure_code = null,
         lease = null, lease_until = null, lease_daily = false
   where lease = p_lease;
  if not found then return false; end if;
  update ops_private.notices set sent_at = now() where lease = p_lease and sent_at is null;
  return true;
end
$$;

-- The mail was not taken. The next call tries again; the code is a number of the
-- mail protocol, or 0 when there was no answer.
create function public.ops_alarm_failed(p_lease uuid, p_code integer)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  update ops_private.watcher
     set failed_tries = failed_tries + 1,
         last_failure_code = case when p_code between 0 and 599 then p_code else 0 end,
         lease = null, lease_until = null, lease_daily = false
   where lease = p_lease;
  return found;
end
$$;

-- For a look from outside: does the watcher itself work.
create function public.ops_alarm_status()
returns jsonb language sql stable security definer set search_path = '' set timezone = 'UTC' as $$
  select jsonb_build_object(
    'watching', w.mail_on_since is not null
      and coalesce(w.last_check_at > now() - interval '15 minutes', false)
      and coalesce(w.last_daily_at > now() - interval '25 hours', false)
      and not exists (select 1 from ops_private.notices n
                       where n.sent_at is null and n.created_at < now() - interval '30 minutes'),
    'mailOn', w.mail_on_since is not null,
    'lastCheckAt', w.last_check_at, 'lastSentAt', w.last_sent_at, 'lastDailyAt', w.last_daily_at,
    'failedTries', w.failed_tries, 'lastFailureCode', w.last_failure_code,
    'open', (select count(*) from ops_private.alarms a where a.closed_at is null),
    'waiting', (select count(*) from ops_private.notices n where n.sent_at is null))
  from ops_private.watcher w;
$$;

-- A door that turned callers away says how many. Never who.
create function public.ops_call_refused(p_source text, p_count integer)
returns boolean language plpgsql security definer set search_path = '' set lock_timeout = '2s' as $$
begin
  if p_source is null or p_source not in ('mcp', 'apple-asn-v2', 'google-rtdn') or p_count is null or p_count < 1 then
    raise exception 'unknown source or count' using errcode = '22023';
  end if;
  insert into ops_private.refused_calls as c (subject, slot, calls)
  values (p_source, pg_catalog.date_bin('10 minutes', now(), '2000-01-01 00:00:00+00'), least(p_count, 10000))
  on conflict (subject, slot) do update set calls = c.calls + excluded.calls;
  return true;
end
$$;

-- Asks the function ops-alarm to fetch and mail. Address and key come from the
-- store for secrets; without them the job fails, which is an alarm of its own.
create function ops_private.call_sender()
returns void language plpgsql security definer set search_path = '' as $$
declare
  v_url text;
  v_key text;
begin
  select max(s.decrypted_secret) filter (where s.name = 'ops_alarm_url'),
         max(s.decrypted_secret) filter (where s.name = 'ops_alarm_call_key')
    into v_url, v_key from vault.decrypted_secrets s where s.name in ('ops_alarm_url', 'ops_alarm_call_key');
  if v_url is null or v_url !~ '^https://[^\s]+$' then
    raise exception 'ops_alarm_url is not set to an https address' using errcode = '55000';
  end if;
  if v_key is null or length(v_key) < 32 then
    raise exception 'ops_alarm_call_key is not set or shorter than 32' using errcode = '55000';
  end if;
  perform net.http_post(url := v_url, body := '{}'::jsonb,
    headers := jsonb_build_object('Content-Type', 'application/json', 'x-ops-call-key', v_key),
    timeout_milliseconds := 30000);
end
$$;

-- The accepted line of the sending job follows the switch; nothing else does.
create function ops_private.accept_send_job()
returns void language sql security definer set search_path = '' as $$
  delete from ops_private.accepted_rights where line like 'job ops-alarm-send %';
  insert into ops_private.accepted_rights
  select distinct r from ops_private.rights_now() r where r like 'job ops-alarm-send %';
$$;

create function ops_private.alarm_mail_on()
returns void language plpgsql security definer set search_path = '' as $$
begin
  if pg_catalog.to_regclass('cron.job') is null then
    raise exception 'pg_cron is not there: nothing would run' using errcode = '55000';
  end if;
  if pg_catalog.to_regclass('vault.decrypted_secrets') is null then
    raise exception 'the store for secrets is not there' using errcode = '55000';
  end if;
  if not exists (select 1 from pg_catalog.pg_proc p join pg_catalog.pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'net' and p.proname = 'http_post') then
    raise exception 'pg_net is not there: no call could leave' using errcode = '55000';
  end if;
  if exists (select 1 from ops_private.watcher where ai_day_nano_usd is null or ai_month_nano_usd is null) then
    raise exception 'watch_budget() was not called: no amount to compare the AI cost with' using errcode = '55000';
  end if;
  -- Raises when a value is missing. The first mail comes from this call.
  update ops_private.watcher set mail_on_since = now(), last_daily_at = null where singleton;
  perform ops_private.call_sender();
  if exists (select 1 from cron.job where jobname = 'ops-alarm-send') then
    perform cron.unschedule('ops-alarm-send');
  end if;
  perform cron.schedule('ops-alarm-send', '2-57/5 * * * *', 'select ops_private.call_sender();');
  update ops_private.rules set active = true, watched_since = now()
   where subject = 'ops-alarm-send' or kind = 'mail_failing';
  perform ops_private.accept_send_job();
end
$$;

create function ops_private.alarm_mail_off()
returns void language plpgsql security definer set search_path = '' as $$
begin
  if pg_catalog.to_regclass('cron.job') is not null
     and exists (select 1 from cron.job where jobname = 'ops-alarm-send') then
    perform cron.unschedule('ops-alarm-send');
  end if;
  update ops_private.watcher set mail_on_since = null where singleton;
  update ops_private.rules set active = false where subject = 'ops-alarm-send' or kind = 'mail_failing';
  perform ops_private.accept_send_job();
end
$$;

revoke all on all functions in schema ops_private from public, anon, authenticated, service_role;
revoke all on function public.ops_alarm_take() from public, anon, authenticated;
revoke all on function public.ops_alarm_sent(uuid) from public, anon, authenticated;
revoke all on function public.ops_alarm_failed(uuid, integer) from public, anon, authenticated;
revoke all on function public.ops_alarm_status() from public, anon, authenticated;
revoke all on function public.ops_call_refused(text, integer) from public, anon, authenticated;
grant execute on function public.ops_alarm_take() to service_role;
grant execute on function public.ops_alarm_sent(uuid) to service_role;
grant execute on function public.ops_alarm_failed(uuid, integer) to service_role;
grant execute on function public.ops_alarm_status() to service_role;
grant execute on function public.ops_call_refused(text, integer) to service_role;

do $$
begin
  if not exists (select 1 from pg_available_extensions where name = 'pg_cron') then
    raise notice 'pg_cron unavailable; ops-alarm-check NOT scheduled. Schedule it wherever this database actually runs.';
    return;
  end if;

  create extension if not exists pg_cron;

  if exists (select 1 from cron.job where jobname = 'ops-alarm-check') then
    perform cron.unschedule('ops-alarm-check');
  end if;

  perform cron.schedule(
    'ops-alarm-check',
    '*/5 * * * *',
    $job$select ops_private.check_alarms();$job$
  );
end
$$;

-- Last: what stands now is what was meant.
select ops_private.accept_rights();
