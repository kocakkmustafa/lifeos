-- L2-130: how much an account really stores in encrypted_sync_records, counted
-- by the server, and a limit on it that starts switched off.
--
-- ops_private.encrypted_sync_usage has one row per account:
--   live_records     records that are not deleted
--   deleted_records  deletions that other devices still have to read
--   stored_bytes     bytes of every text column of all of them
-- It changes in the transaction of the write itself: a write that fails leaves
-- no trace, two devices at once are counted one after the other. It counts
-- whether the limit is on or not. Rows a device refused count too: they are here.
--
-- ops_private.encrypted_sync_quota is the one setting. `enforce` is false: only
-- counting. Turned on or changed by the owner of the database, for the next
-- write, without a new app:
--   update ops_private.encrypted_sync_quota set enforce = true where singleton;
--
-- With the limit on, a write is refused (HTTP 413, SQLSTATE PT413,
-- sync_quota_exceeded) only when it makes the account larger and the account is
-- then above a limit, or when one record grows above the limit of a record.
-- What is smaller or as large as before goes through, also far above a limit
-- that was lowered. So does every deletion: one that replaces a record always,
-- one of a record the server never had until deletions alone fill twice the
-- limit (a deletion is small; a large row marked as deleted counts as a record).
-- A deletion that is written again larger is held to the same two limits, and a
-- new record is refused when records and deletions together fill three times the
-- number of records: deleting and adding in turn is no way around the limit.
-- Not 503 (SQLSTATE class 53) on purpose: that says "try again".
--
-- No client and no job role reads or writes any of it. Without its one row the
-- setting counts as switched off: a fault here must not stop the sync.
-- Way back: supabase/rollbacks/20261224840000_encrypted_sync_usage_quota.sql.
create table ops_private.encrypted_sync_quota (
  singleton boolean primary key default true check (singleton),
  enforce boolean not null default false,
  max_records bigint not null default 200000 check (max_records >= 0),
  max_bytes bigint not null default 268435456 check (max_bytes >= 0),
  max_record_bytes bigint not null default 262144 check (max_record_bytes >= 0)
);
alter table ops_private.encrypted_sync_quota enable row level security;
insert into ops_private.encrypted_sync_quota default values;

create table ops_private.encrypted_sync_usage (
  user_id uuid primary key,
  live_records bigint not null default 0,
  deleted_records bigint not null default 0,
  stored_bytes bigint not null default 0,
  updated_at timestamptz not null default now()
);
alter table ops_private.encrypted_sync_usage enable row level security;

-- What one statement changed for one account: added to its row, then compared
-- with the limits. p_growth: bytes added by rows that are no small deletion;
-- p_grown_record: the largest of them; p_new_deletions: deletions of records
-- the server never had, and deletions that were there and grew.
create function ops_private.encrypted_sync_usage_add(
  p_user uuid, p_live bigint, p_deleted bigint, p_bytes bigint,
  p_growth bigint, p_grown_record bigint, p_new_deletions bigint
) returns void language plpgsql security invoker set search_path = '' as $$
declare
  q ops_private.encrypted_sync_quota;
  u ops_private.encrypted_sync_usage;
begin
  insert into ops_private.encrypted_sync_usage as t (user_id, live_records, deleted_records, stored_bytes)
    values (p_user, p_live, p_deleted, p_bytes)
    on conflict (user_id) do update
      set live_records = t.live_records + p_live, deleted_records = t.deleted_records + p_deleted,
          stored_bytes = t.stored_bytes + p_bytes, updated_at = now()
    returning * into u;
  select * into q from ops_private.encrypted_sync_quota;
  if q.enforce is not true then
    return;
  end if;
  if p_grown_record > q.max_record_bytes then
    raise exception 'sync_quota_exceeded' using errcode = 'PT413',
      detail = format('record_bytes=%s limit=%s', p_grown_record, q.max_record_bytes);
  end if;
  if (p_live > 0 and u.live_records > q.max_records)
     or (p_live > 0 and u.live_records + u.deleted_records > 3 * q.max_records)
     or (p_growth > 0 and u.stored_bytes > q.max_bytes)
     or (p_new_deletions > 0
         and (u.deleted_records > 2 * q.max_records or u.stored_bytes > 2 * q.max_bytes)) then
    raise exception 'sync_quota_exceeded' using errcode = 'PT413',
      detail = format('records=%s/%s deletions=%s bytes=%s/%s',
                      u.live_records, q.max_records, u.deleted_records, u.stored_bytes, q.max_bytes);
  end if;
end;
$$;

-- Once per statement, after its rows: the row of the account is the last thing
-- a request locks, so a deletion of many records and a write of one of them
-- wait for each other instead of ending in a deadlock.
create function ops_private.encrypted_sync_count_usage()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if tg_op = 'INSERT' then
    perform ops_private.encrypted_sync_usage_add(
        n.user_id, count(*) filter (where not n.gone), count(*) filter (where n.gone), sum(n.bytes),
        coalesce(sum(n.bytes) filter (where not n.small), 0),
        coalesce(max(n.bytes) filter (where not n.small), 0),
        count(*) filter (where n.small))
      from (select r.user_id, r.bytes, r.gone, r.gone and r.bytes <= 2048 as small
              from (select user_id, deleted_at is not null as gone,
                           octet_length(ciphertext_b64) + octet_length(nonce_b64) + octet_length(content_hash) + octet_length(device_id) + octet_length(record_type) as bytes
                      from new_rows) r) n
     group by n.user_id order by n.user_id;
  elsif tg_op = 'UPDATE' then
    perform ops_private.encrypted_sync_usage_add(
        c.user_id, sum(c.live), sum(c.gone), sum(c.added),
        coalesce(sum(c.added) filter (where not c.small), 0),
        coalesce(max(c.bytes) filter (where not c.small and c.added > 0), 0),
        count(*) filter (where c.small and c.was_gone and c.added > 0))
      from (select user_id,
                   (n.id is not null and n.deleted_at is null)::int - (o.id is not null and o.deleted_at is null)::int as live,
                   (n.deleted_at is not null)::int - (o.deleted_at is not null)::int as gone,
                   coalesce(n.bytes, 0) as bytes,
                   coalesce(n.bytes, 0) - coalesce(o.bytes, 0) as added,
                   n.deleted_at is not null and n.bytes <= 2048 as small,
                   o.deleted_at is not null as was_gone
              from (select user_id, id, deleted_at,
                           octet_length(ciphertext_b64) + octet_length(nonce_b64) + octet_length(content_hash) + octet_length(device_id) + octet_length(record_type) as bytes
                      from new_rows) n
              full join (select user_id, id, deleted_at,
                           octet_length(ciphertext_b64) + octet_length(nonce_b64) + octet_length(content_hash) + octet_length(device_id) + octet_length(record_type) as bytes
                      from old_rows) o using (user_id, id)) c
     group by c.user_id order by c.user_id;
  else
    -- Only an update: the account itself may be going.
    update ops_private.encrypted_sync_usage u
       set live_records = u.live_records - o.live, deleted_records = u.deleted_records - o.gone,
           stored_bytes = u.stored_bytes - o.bytes, updated_at = now()
      from (select user_id, count(*) filter (where deleted_at is null) as live, count(deleted_at) as gone,
                   sum(octet_length(ciphertext_b64) + octet_length(nonce_b64) + octet_length(content_hash) + octet_length(device_id) + octet_length(record_type)) as bytes
              from old_rows group by user_id) o
     where u.user_id = o.user_id;
  end if;
  return null;
end;
$$;

-- Counts every account again and answers how many were wrong. Used once below;
-- by hand after a restore or a job that ran without triggers. No write to the
-- records goes on meanwhile.
create function ops_private.encrypted_sync_recount()
returns bigint language plpgsql security invoker set search_path = '' as $$
declare
  wrong bigint;
begin
  lock table public.encrypted_sync_records in share row exclusive mode;
  with counted as (
    select a.user_id, count(r.id) filter (where r.deleted_at is null) as live, count(r.deleted_at) as gone,
           coalesce(sum(octet_length(r.ciphertext_b64) + octet_length(r.nonce_b64) + octet_length(r.content_hash) + octet_length(r.device_id) + octet_length(r.record_type)), 0) as bytes
      from (select user_id from ops_private.encrypted_sync_usage
            union select user_id from public.encrypted_sync_records) a
      left join public.encrypted_sync_records r on r.user_id = a.user_id
     group by a.user_id
  ), stored as (
    insert into ops_private.encrypted_sync_usage as u (user_id, live_records, deleted_records, stored_bytes)
      select user_id, live, gone, bytes from counted
      on conflict (user_id) do update
        set live_records = excluded.live_records, deleted_records = excluded.deleted_records,
            stored_bytes = excluded.stored_bytes, updated_at = now()
        where (u.live_records, u.deleted_records, u.stored_bytes)
              is distinct from (excluded.live_records, excluded.deleted_records, excluded.stored_bytes)
      returning 1
  )
  select count(*) into wrong from stored;
  return wrong;
end;
$$;

revoke all on table ops_private.encrypted_sync_quota, ops_private.encrypted_sync_usage
  from public, anon, authenticated, service_role;
revoke all on function ops_private.encrypted_sync_usage_add(uuid, bigint, bigint, bigint, bigint, bigint, bigint)
  from public, anon, authenticated, service_role;
revoke all on function ops_private.encrypted_sync_count_usage() from public, anon, authenticated, service_role;
revoke all on function ops_private.encrypted_sync_recount() from public, anon, authenticated, service_role;

do $$
begin
  perform set_config('lock_timeout', '10s', true);
  -- First the lock, then the count, then the triggers: no write is missed.
  perform ops_private.encrypted_sync_recount();
  create trigger trg_encrypted_sync_records_usage_insert
    after insert on public.encrypted_sync_records referencing new table as new_rows
    for each statement execute function ops_private.encrypted_sync_count_usage();
  create trigger trg_encrypted_sync_records_usage_update
    after update on public.encrypted_sync_records referencing old table as old_rows new table as new_rows
    for each statement execute function ops_private.encrypted_sync_count_usage();
  create trigger trg_encrypted_sync_records_usage_delete
    after delete on public.encrypted_sync_records referencing old table as old_rows
    for each statement execute function ops_private.encrypted_sync_count_usage();
  -- Last: it holds up writes to auth.users (every sign-in is one), so the count
  -- must not run meanwhile. The table it looks through has one row per account.
  alter table ops_private.encrypted_sync_usage
    add constraint encrypted_sync_usage_user_id_fkey
    foreign key (user_id) references auth.users (id) on delete cascade;
end $$;
