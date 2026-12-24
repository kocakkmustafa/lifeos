-- Way back of 20261224500000_ai_trial_used_keys.sql (L2-117). Runs BEFORE the way back of
-- 20261224300000. The rows of living accounts are dropped; the rows of removed accounts stay
-- with their time, as 20261224300000 keeps them.
-- Only the owner of auth.users may drop a trigger there. Where postgres is not its owner, the
-- trigger stays and its function keeps nothing any more (it only returns).
begin;
drop trigger keep_trial_on_use on ai_gateway_private.requests;
drop trigger drop_trial_on_release on ai_gateway_private.requests;
drop function ai_gateway_private.drop_trial_on_release();
create or replace function ai_gateway_private.keep_trial_on_address() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  return null;
end;
$$;
do $$
begin
  drop trigger if exists keep_trial_on_address on auth.users;
  drop function ai_gateway_private.keep_trial_on_address();
exception when insufficient_privilege then
  raise notice 'keep_trial_on_address stays on auth.users and keeps nothing (not its owner)';
end
$$;

-- The bodies of 20261224300000.
create or replace function ai_gateway_private.trial_address(p_email text) returns text
language sql immutable set search_path = '' as $$
  select case when x.domain in ('gmail.com', 'googlemail.com')
              then pg_catalog.replace(x.name, '.', '') || '@gmail.com'
              else x.name || '@' || x.domain end
    from (select pg_catalog.split_part(pg_catalog.split_part(a.address, '@', 1), '+', 1) as name,
                 pg_catalog.split_part(a.address, '@', 2) as domain
            from (select pg_catalog.lower(pg_catalog.btrim(p_email)) as address) a) x
$$;

create or replace function ai_gateway_private.trial_used_before(p_user uuid, p_at timestamptz) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from ai_gateway_private.used_trials u
                  where u.key_hash = any(ai_gateway_private.trial_keys(p_user))
                    and u.gone_at >= p_at - public.server_record_period('used_trials'))
$$;

create or replace function ai_gateway_private.remember_used_trial() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  hours integer;
begin
  if old.is_anonymous then return old; end if;
  begin
    select p.trial_hours into hours from ai_gateway_private.policy p where p.singleton;
    if exists (select 1 from ai_gateway_private.requests r
                where r.user_id = old.id and r.state <> 'released'
                  and (r.plan = 'trial'
                       -- Rows from before the plan column: inside the trial time of the account.
                       or (r.plan is null and r.created_at < old.created_at
                           + pg_catalog.make_interval(hours => coalesce(hours, 24))))) then
      if not exists (select 1 from ai_gateway_private.trial_key_secret k where k.singleton) then
        raise warning 'remember_used_trial: no key, nothing kept';
      end if;
      insert into ai_gateway_private.used_trials(key_hash, gone_at)
        select distinct k, pg_catalog.clock_timestamp()
          from pg_catalog.unnest(ai_gateway_private.trial_keys(old.id)) k
      on conflict (key_hash) do update set gone_at = excluded.gone_at;
    end if;
  exception when others then
    raise warning 'remember_used_trial: nothing kept (%)', sqlstate;
  end;
  return old;
end;
$$;

create or replace function public.server_record_periods()
returns table(kind text, keep interval, counted_from text)
language sql immutable set search_path = '' as $$
  -- The period of the store records is written once: a store event and the store state of
  -- an ended purchase without an owner are kept alike.
  with store(keep) as (values (interval '10 years'))
  select v.kind, v.keep, v.counted_from from (values
    ('ai_requests'::text, interval '12 months', 'created_at, once closed'::text),
    ('deletion_receipts', interval '3 years', 'completed_at, else requested_at'),
    ('store_events', (select st.keep from store st), 'end of the calendar year of received_at'),
    ('ownerless_purchases', (select st.keep from store st),
     'end of the calendar year in which the purchase ended (latest of expires_at, grace_period_expires_at, last_notification_at, updated_at)'),
    ('mcp_access_log', interval '90 days', 'at'),
    ('mcp_snapshots', interval '1 minute', 'end of the access'),
    ('mcp_tokens', interval '90 days', 'end of the access, and the last logged call'),
    ('cron_run_details', interval '30 days', 'end_time, else start_time; never the newest or newest successful run of a job'),
    ('used_trials', interval '12 months', 'gone_at, the removal of the account')
  ) as v(kind, keep, counted_from)
$$;

drop function ai_gateway_private.keep_trial_on_use();
drop function ai_gateway_private.keep_trial_keys(uuid, boolean, timestamptz);
drop function ai_gateway_private.trial_owner(uuid);
delete from ai_gateway_private.used_trials where owner_key is not null;
alter table ai_gateway_private.used_trials drop column owner_key;
comment on column ai_gateway_private.used_trials.gone_at is null;
commit;
