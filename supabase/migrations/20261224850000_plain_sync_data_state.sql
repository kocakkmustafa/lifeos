-- L2-133: how much of the plain sync data is stored encrypted as well, and a
-- removal of exactly that part which only the owner of the database can call.
-- This migration removes nothing and starts no job.
--
-- The app converts by itself: a run reads public.trackers and
-- public.tracker_entries and stores what the encrypted table lacks. The server
-- cannot open an encrypted record, so it compares account, id, kind and time.
--
-- ops_private.plain_sync_rows names a state for every plain row:
--   converted        the encrypted table has this record of the same account, at
--                    least as late, or its deletion. Milliseconds are compared:
--                    the plain time may be finer than the time of a phone.
--   encrypted_older  it is there, but the plain row is later (an older app
--                    wrote it since); the next run of a newer app takes it over
--   not_converted    it is not there
--   never_read       public.user_categories and public.user_entries: no app
--                    reads them, so nothing converts them
--
-- Counting:   select * from ops_private.plain_sync_state();
-- Rehearsal:  select * from ops_private.plain_sync_remove();
-- Removal:    select * from ops_private.plain_sync_remove(<sum of the rehearsal>);
--
-- Way back: supabase/rollbacks/20261224850000_plain_sync_data_state.sql. It takes
-- the functions away; rows that were removed come back only from a backup.
create view ops_private.plain_sync_rows with (security_invoker = true) as
select p.source, p.id, p.user_id, p.tracker_id, p.updated_at,
       case
         when e.id is null then 'not_converted'
         when date_trunc('milliseconds', e.updated_at) >= date_trunc('milliseconds', p.updated_at) then 'converted'
         else 'encrypted_older'
       end as state
  from (select 'trackers' as source, 'tracker' as kind, id, user_id, null::uuid as tracker_id, updated_at
          from public.trackers
        union all
        select 'tracker_entries', 'entry', id, user_id, tracker_id, updated_at
          from public.tracker_entries) p
  left join public.encrypted_sync_records e
    on e.id = p.id and e.user_id = p.user_id and e.record_type in (p.kind, 'tombstone');

create function ops_private.plain_sync_state()
returns table (source text, state text, accounts bigint, records bigint)
language sql stable security invoker set search_path = '' as $$
  select r.source, r.state, count(distinct r.user_id), count(*)
    from ops_private.plain_sync_rows r group by 1, 2
  union all
  select 'user_categories', 'never_read', count(distinct user_id), count(*) from public.user_categories
  union all
  select 'user_entries', 'never_read', count(distinct user_id), count(*) from public.user_entries
  order by 1, 2;
$$;

-- Without p_expected it only says what it would remove. With it, it removes when
-- the number of rows is exactly that one, and stops otherwise.
--
-- Only rows that are 'converted' go. A tracker stays while one of its entries
-- stays: the entries hang on it and would go with it. An account with a plain
-- change in the last p_quiet is left out: an older app is still at work there and
-- sees only the plain tables. p_account limits it to one account.
create function ops_private.plain_sync_remove(
  p_expected bigint default null, p_account uuid default null, p_quiet interval default interval '30 days'
) returns table (source text, records bigint)
language plpgsql security invoker set search_path = '' as $$
declare
  v_entries uuid[];
  v_trackers uuid[];
  v_found bigint;
begin
  if p_quiet is null or p_quiet < interval '0' then
    raise exception 'plain_sync_remove: p_quiet is not a waiting time' using errcode = '22023';
  end if;
  if p_expected is not null then
    set local lock_timeout = '10s';
    -- Nothing may change between the count and the removal.
    lock table public.trackers, public.tracker_entries in share row exclusive mode;
    lock table public.encrypted_sync_records in share mode;
  end if;

  with busy as materialized (
    select distinct r.user_id from ops_private.plain_sync_rows r
     where r.updated_at > now() - p_quiet
  ), going as materialized (
    select r.source, r.id, r.tracker_id from ops_private.plain_sync_rows r
     where r.state = 'converted'
       and (p_account is null or r.user_id = p_account)
       and not exists (select 1 from busy b where b.user_id = r.user_id)
  ), entries as materialized (
    select g.id from going g where g.source = 'tracker_entries'
  )
  select coalesce((select array_agg(e.id) from entries e), '{}'),
         coalesce(array_agg(g.id), '{}')
    into v_entries, v_trackers
    from going g
   where g.source = 'trackers'
     and not exists (select 1 from public.tracker_entries t
                      where t.tracker_id = g.id and not exists (select 1 from entries e where e.id = t.id));

  v_found := cardinality(v_entries) + cardinality(v_trackers);
  if p_expected is not null then
    if p_expected <> v_found then
      raise exception 'plain_sync_remove: % rows expected, % found; nothing removed', p_expected, v_found
        using errcode = 'P0001';
    end if;
    delete from public.tracker_entries t where t.id = any (v_entries);
    delete from public.trackers t where t.id = any (v_trackers);
  end if;
  return query values ('tracker_entries', cardinality(v_entries)::bigint), ('trackers', cardinality(v_trackers)::bigint);
end;
$$;

revoke all on ops_private.plain_sync_rows from public, anon, authenticated, service_role;
revoke all on function ops_private.plain_sync_state() from public, anon, authenticated, service_role;
revoke all on function ops_private.plain_sync_remove(bigint, uuid, interval) from public, anon, authenticated, service_role;
