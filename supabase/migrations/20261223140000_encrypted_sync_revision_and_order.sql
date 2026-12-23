-- L2-129: the server numbers the versions and the changes of encrypted_sync_records.
--
-- revision    which version of a record this is. A write names the one that
--             follows the version it has read. Of two writes from the same
--             version one is stored, the other is refused (HTTP 409, SQLSTATE
--             PT409). A write that names no version is refused as well.
-- change_seq  the place of the last change in the account, larger with every
--             insert and update. It is the time of the server in microseconds,
--             or one more than the last number when that time is not later.
--             Readers page by it: a row that changes while they read moves
--             behind them to the end and is read again. No two rows of an
--             account share a number, so the order needs no second key.
--
-- Neither comes from a client: a value sent for change_seq is replaced, and an
-- insert always starts at revision 1. updated_at stays the time of the author.
--
-- The numbers follow the order of the commits: every write of an account waits
-- for the same lock as an erasure (20260913113043) and keeps it to its commit.
-- The trigger of the erasure runs first (triggers run by name) and refuses a
-- write for another account, so nobody waits here for the lock of someone else.
--
-- Two limits. A record that is deleted and inserted again starts at revision 1
-- again: a client also compares the content it has read. And if the record with
-- the highest number is deleted while the clock of the server steps back, a new
-- number can be one that was used before: a kept place is good for one pull,
-- and the next pull starts at the front.
--
-- Rows already there keep everything and get their numbers in the order of
-- updated_at. The table is locked while this runs. One statement for the table,
-- so that the limit on waiting for it also holds with psql -f.
-- Way back: supabase/rollbacks/20261223140000_encrypted_sync_revision_and_order.sql.

create or replace function public.encrypted_sync_records_number_change()
returns trigger language plpgsql security invoker set search_path = '' as $$
begin
  if tg_op = 'INSERT' then
    new.revision := 1;
  elsif new.revision is distinct from old.revision + 1 then
    raise exception 'encrypted sync version conflict' using errcode = 'PT409';
  end if;
  perform pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(new.user_id::text, 72623));
  -- Read after the lock: a new statement sees what the last holder committed.
  select greatest(coalesce(max(r.change_seq), 0) + 1,
                  (extract(epoch from clock_timestamp()) * 1000000)::bigint)
    into new.change_seq
    from public.encrypted_sync_records r
   where r.user_id = new.user_id;
  return new;
end;
$$;
revoke all on function public.encrypted_sync_records_number_change()
  from public, anon, authenticated, service_role;

do $$
begin
  perform set_config('lock_timeout', '10s', true);
  alter table public.encrypted_sync_records
    add column if not exists revision bigint not null default 1,
    add column if not exists change_seq bigint;

  -- Numbering is no write of a client: the row rules of the triggers and their
  -- lock for each account stay out of it.
  alter table public.encrypted_sync_records disable trigger user;
  update public.encrypted_sync_records r
     set change_seq = n.change_seq
    from (select user_id, id,
                 (extract(epoch from now()) * 1000000)::bigint
                   + row_number() over (partition by user_id order by updated_at, id) as change_seq
            from public.encrypted_sync_records) n
   where r.user_id = n.user_id and r.id = n.id and r.change_seq is null;
  alter table public.encrypted_sync_records enable trigger user;

  alter table public.encrypted_sync_records alter column change_seq set not null;
  create unique index if not exists encrypted_sync_records_user_change
    on public.encrypted_sync_records (user_id, change_seq);

  drop trigger if exists trg_encrypted_sync_records_number_change on public.encrypted_sync_records;
  create trigger trg_encrypted_sync_records_number_change
    before insert or update on public.encrypted_sync_records
    for each row execute function public.encrypted_sync_records_number_change();
end $$;
