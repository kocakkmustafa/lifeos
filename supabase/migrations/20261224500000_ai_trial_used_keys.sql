-- L2-117: the keys of a used trial are kept from its first use on, while the account lives.
-- So a second living account of the same person (the same mailbox written with a "+" part, or
-- with dots at gmail.com) gets no free trial either, and an address change carries the keys
-- along. Additive; way back: supabase/rollbacks/20261224500000_ai_trial_used_keys.sql
--
-- A kept row is still one keyed SHA-256 of a sign-in (20261224300000) and a time. New is
--   owner_key  while the account lives: SHA-256 of the same secret key and its id, so that the
--              account itself keeps its own trial. Set to null at the removal of the account.
--              No account id is stored; without the key a row cannot be matched to one.
--   gone_at    the time the 12 months count from: the last admitted trial request while the
--              account lives, the removal afterwards.
-- When it is written:
--   * an AI request of an account is admitted under the trial: every key of the account;
--   * a living account whose trial is kept changes its address: the keys of the new address
--     are added, the old ones stay;
--   * every trial request of an account is put back: its own rows go, nothing was used;
--   * the account is removed: when it used its trial (a request that was not put back), its
--     rows lose the owner and get the time of the removal, and its keys of that moment are
--     added; when it did not, its rows are removed.
-- A row of another living account, or a row without an owner, is never taken by a living
-- account while its 12 months run. An account that holds a row of its own inside its period
-- keeps its trial, whatever its keys meet (an honest address change, a newly linked sign-in):
-- only a new trial is refused. The admission of a request, putting it back, an address change
-- and the removal of an account never fail because of this step: an error here is logged as
-- a warning and nothing is kept.

-- 1. The owner of a row.
alter table ai_gateway_private.used_trials
  add column owner_key bytea check (owner_key is null or octet_length(owner_key) = 32);
create index used_trials_owner_key on ai_gateway_private.used_trials(owner_key) where owner_key is not null;
comment on column ai_gateway_private.used_trials.gone_at is
  'start of the 12 months: the last admitted trial request while the account lives, then its removal';
comment on column ai_gateway_private.used_trials.owner_key is
  'keyed SHA-256 of the id of the living account the row belongs to; null after its removal';

create function ai_gateway_private.trial_owner(p_user uuid) returns bytea
language sql stable security definer set search_path = '' as $$
  select pg_catalog.sha256(k.secret || pg_catalog.convert_to('owner:' || p_user::text, 'UTF8'))
    from ai_gateway_private.trial_key_secret k
   where k.singleton
$$;
revoke all on function ai_gateway_private.trial_owner(uuid) from public, anon, authenticated, service_role;

-- 2. Keep the keys of one account, with it as owner or without an owner. A row of another
--    owner stays as it is while its period runs.
create function ai_gateway_private.keep_trial_keys(p_user uuid, p_owned boolean, p_at timestamptz)
returns void language sql security definer set search_path = '' as $$
  insert into ai_gateway_private.used_trials(key_hash, gone_at, owner_key)
    select distinct k.key_hash, p_at, case when p_owned then ai_gateway_private.trial_owner(p_user) end
      from pg_catalog.unnest(ai_gateway_private.trial_keys(p_user)) as k(key_hash)
  on conflict (key_hash) do update
    set gone_at = greatest(ai_gateway_private.used_trials.gone_at, excluded.gone_at),
        owner_key = excluded.owner_key
    -- A row without an owner gets a newer time only from a removal; a living account does not
    -- take it, so putting its requests back can never drop the keys of a removed account.
    where (ai_gateway_private.used_trials.owner_key is null and excluded.owner_key is null)
       or ai_gateway_private.used_trials.owner_key = excluded.owner_key
       -- Past its period a row blocks nobody, so it may go to the account that uses it now.
       or ai_gateway_private.used_trials.gone_at < excluded.gone_at - public.server_record_period('used_trials')
$$;
revoke all on function ai_gateway_private.keep_trial_keys(uuid, boolean, timestamptz)
  from public, anon, authenticated, service_role;

-- 3. The check of the gateway: a row of the last 12 months that is not the account's own, and
--    no row of its own inside its period (then its trial runs, or ran, here already).
create or replace function ai_gateway_private.trial_used_before(p_user uuid, p_at timestamptz) returns boolean
language sql stable security definer set search_path = '' as $$
  select not exists (select 1 from ai_gateway_private.used_trials u
                      where u.owner_key = ai_gateway_private.trial_owner(p_user)
                        and u.gone_at >= p_at - public.server_record_period('used_trials'))
     and exists (select 1 from ai_gateway_private.used_trials u
                  where u.key_hash = any(ai_gateway_private.trial_keys(p_user))
                    and u.owner_key is distinct from ai_gateway_private.trial_owner(p_user)
                    and u.gone_at >= p_at - public.server_record_period('used_trials'))
$$;

-- 4. At the admission of a trial request (ai_gateway_reserve, rights of service_role).
create function ai_gateway_private.keep_trial_on_use() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if exists (select 1 from auth.users u where u.id = new.user_id and not u.is_anonymous) then
    begin
      perform ai_gateway_private.keep_trial_keys(new.user_id, true, new.created_at);
    exception when others then
      raise warning 'keep_trial_on_use: nothing kept (%)', sqlstate;
    end;
  end if;
  return null;
end;
$$;
revoke all on function ai_gateway_private.keep_trial_on_use() from public, anon, authenticated, service_role;
create trigger keep_trial_on_use after insert on ai_gateway_private.requests
  for each row when (new.plan = 'trial') execute function ai_gateway_private.keep_trial_on_use();

-- 4b. When a trial request is put back and the account has no other trial request left that
--     was not put back, nothing was used: its own rows go. While its keys meet a row of
--     another account inside its period they stay, so that its trial is not refused later.
create function ai_gateway_private.drop_trial_on_release() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  begin
    if not exists (select 1 from ai_gateway_private.requests r
                    where r.user_id = new.user_id and r.plan = 'trial' and r.state <> 'released')
       and not exists (select 1 from ai_gateway_private.used_trials u
                        where u.key_hash = any(ai_gateway_private.trial_keys(new.user_id))
                          and u.owner_key is distinct from ai_gateway_private.trial_owner(new.user_id)
                          and u.gone_at >= pg_catalog.clock_timestamp() - public.server_record_period('used_trials')) then
      delete from ai_gateway_private.used_trials u
       where u.owner_key = ai_gateway_private.trial_owner(new.user_id);
    end if;
  exception when others then
    raise warning 'drop_trial_on_release: nothing dropped (%)', sqlstate;
  end;
  return null;
end;
$$;
revoke all on function ai_gateway_private.drop_trial_on_release() from public, anon, authenticated, service_role;
create trigger drop_trial_on_release after update of state on ai_gateway_private.requests
  for each row when (new.plan = 'trial' and new.state = 'released' and old.state is distinct from 'released')
  execute function ai_gateway_private.drop_trial_on_release();

-- 5. At an address change of a living account whose trial is kept.
create or replace function ai_gateway_private.keep_trial_on_address() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  last_use timestamptz;
begin
  -- The type of the column differs between the platform and the stand-ins, so the trigger has no WHEN.
  if old.email is not distinct from new.email then return null; end if;
  begin
    -- The new keys get the time of its last trial request, so the change does not lengthen
    -- the period.
    select max(u.gone_at) into last_use from ai_gateway_private.used_trials u
     where u.owner_key = ai_gateway_private.trial_owner(new.id);
    if last_use is not null then
      perform ai_gateway_private.keep_trial_keys(new.id, true, last_use);
    end if;
  exception when others then
    raise warning 'keep_trial_on_address: nothing kept (%)', sqlstate;
  end;
  return null;
end;
$$;
revoke all on function ai_gateway_private.keep_trial_on_address() from public, anon, authenticated, service_role;

-- 6. At the removal of an account (the trigger of 20261224300000 stays, its function is new).
create or replace function ai_gateway_private.remember_used_trial() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  hours integer;
  owner bytea;
  at_time timestamptz := pg_catalog.clock_timestamp();
begin
  if old.is_anonymous then return old; end if;
  begin
    owner := ai_gateway_private.trial_owner(old.id);
    select p.trial_hours into hours from ai_gateway_private.policy p where p.singleton;
    if exists (select 1 from ai_gateway_private.requests r
                where r.user_id = old.id and r.state <> 'released'
                  and (r.plan = 'trial'
                       -- Rows from before the plan column: inside the trial time of the account.
                       or (r.plan is null and r.created_at < old.created_at
                           + pg_catalog.make_interval(hours => coalesce(hours, 24))))) then
      if owner is null then
        raise warning 'remember_used_trial: no key, nothing kept';
      end if;
      update ai_gateway_private.used_trials u
         set owner_key = null, gone_at = greatest(u.gone_at, at_time)
       where u.owner_key = owner;
      perform ai_gateway_private.keep_trial_keys(old.id, false, at_time);
    else
      delete from ai_gateway_private.used_trials u where u.owner_key = owner;
    end if;
  exception when others then
    raise warning 'remember_used_trial: nothing kept (%)', sqlstate;
  end;
  return old;
end;
$$;

-- The trigger is made where the role may add one to auth.users.
do $$
begin
  if not exists (select 1 from pg_catalog.pg_trigger g
                  where g.tgrelid = 'auth.users'::regclass and g.tgname = 'keep_trial_on_address') then
    create trigger keep_trial_on_address after update of email on auth.users
      for each row execute function ai_gateway_private.keep_trial_on_address();
  end if;
exception when insufficient_privilege then
  raise warning 'keep_trial_on_address: no trigger made';
end
$$;

-- 7a. A name that begins with "+" has no part before it: the whole name is the mailbox, so
--     such addresses at one domain do not all meet in one key (body of 20261224300000).
create or replace function ai_gateway_private.trial_address(p_email text) returns text
language sql immutable set search_path = '' as $$
  select case when x.domain in ('gmail.com', 'googlemail.com')
              then pg_catalog.replace(x.name, '.', '') || '@gmail.com'
              else x.name || '@' || x.domain end
    from (select case when pg_catalog.split_part(y.local, '+', 1) = '' then y.local
                      else pg_catalog.split_part(y.local, '+', 1) end as name,
                 y.domain
            from (select pg_catalog.split_part(a.address, '@', 1) as local,
                         pg_catalog.split_part(a.address, '@', 2) as domain
                    from (select pg_catalog.lower(pg_catalog.btrim(p_email)) as address) a) y) x
$$;

-- 7. The living accounts that have used their trial already.
do $$
declare
  hours integer;
begin
  select p.trial_hours into hours from ai_gateway_private.policy p where p.singleton;
  perform ai_gateway_private.keep_trial_keys(x.user_id, true, x.last_use)
    from (select r.user_id, max(r.created_at) as last_use
            from ai_gateway_private.requests r join auth.users u on u.id = r.user_id
           where not u.is_anonymous and r.state <> 'released'
             and (r.plan = 'trial'
                  or (r.plan is null and r.created_at < u.created_at + pg_catalog.make_interval(hours => coalesce(hours, 24))))
           group by r.user_id) x;
end
$$;

-- 8. The retention table says from when the 12 months count (body of 20261224300000).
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
    ('used_trials', interval '12 months', 'gone_at: the last trial request while the account lives, then its removal')
  ) as v(kind, keep, counted_from)
$$;
