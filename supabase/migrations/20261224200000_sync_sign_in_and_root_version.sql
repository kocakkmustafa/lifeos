-- L2-124: rules of sign-in and root version for the tables of the encrypted
-- sync, kept by the server for every request of a phone:
--
--  * public.sync_sign_in_ok(): true only for a sign-in the auth service still
--    has (its session row exists, belongs to this account, is not past its
--    end), of an account that is neither anonymous, banned nor deleted, and
--    that was not ended by sync_end_other_sign_ins(). Anything else raises
--    LS401 (the app keeps it as its code 'auth'). It raises instead of hiding
--    rows, so that an app never takes a refused read for deleted data. Every
--    table of the encrypted sync carries it as a restrictive policy for every
--    command. It refuses as soon as a row would be read or written: a read
--    that meets no row of the account answers nothing.
--  * public.sync_end_other_sign_ins(): the account ends every sign-in older
--    than now for the encrypted sync, except the one that asks. Only a sign-in
--    made in the last ten minutes may do it (the same ten minutes as the step-up
--    of the recovery wrappers). A sign-in made afterwards is let in. It obeys
--    the stop switch like every other request of a phone.
--  * public.sync_access: the one row per account that this writes (the time
--    and the kept sign-in). Clients read their own row and never write it.
--  * Once the account has a root claim, a record written by a client must carry
--    the current root version (the highest key_version of its claims); any
--    other version is refused with LR004 (the app's code 'root_outdated').
--    Older records stay readable and can be written again under the current
--    version. An account without a claim is not asked: its records come from a
--    phone that held its key before claims existed, and the first claim of such
--    a key is checked by the claim itself (20261223234500). The check holds the
--    claim lock shared, so a new root and a write of the old one cannot pass
--    each other.
--
-- Server paths (the service role and functions running with the owner's rights)
-- are not asked: the rules are about what a phone may do. A function that runs
-- with the phone's own rights (the erasure of a tracker) is asked like the
-- phone. The end time is the database's clock; a sign-in the auth service dates
-- a moment before it counts as older and signs in again. A device is removed on the server by
-- ending its sign-in (by the auth service, or with sync_end_other_sign_ins).
-- Way back: supabase/rollbacks/20261224200000_sync_sign_in_and_root_version.sql.

create table public.sync_access (
  user_id uuid primary key references auth.users(id) on delete cascade,
  sessions_from timestamptz not null,
  kept_session_id uuid not null,
  changed_at timestamptz not null default now()
);

comment on table public.sync_access is
  'Sign-ins older than sessions_from, except kept_session_id, are refused by '
  'the encrypted sync. Written only by sync_end_other_sign_ins(). L2-124.';

alter table public.sync_access enable row level security;

create policy sync_access_select_own on public.sync_access
  for select to authenticated using (auth.uid() = user_id);

revoke all on public.sync_access from public, anon, authenticated, service_role;
grant select on public.sync_access to authenticated;

create function public.sync_sign_in_ok()
returns boolean language plpgsql stable security definer set search_path = '' as $$
declare
  v_claims jsonb := auth.jwt();
  v_user uuid := auth.uid();
  v_session text := auth.jwt() ->> 'session_id';
  v_created timestamptz;
  v_from timestamptz;
  v_kept uuid;
begin
  if v_user is null
     or (pg_catalog.jsonb_typeof(v_claims -> 'is_anonymous') = 'boolean'
         and (v_claims ->> 'is_anonymous')::boolean)
     or v_session is null
     or v_session !~ '^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$' then
    raise exception 'sign in again' using errcode = 'LS401';
  end if;
  select coalesce(s.created_at, '-infinity'::timestamptz) into v_created
    from auth.sessions s
    join auth.users u on u.id = s.user_id
   where s.id = v_session::uuid
     and s.user_id = v_user
     and (s.not_after is null or s.not_after > pg_catalog.now())
     and u.is_anonymous = false
     and u.deleted_at is null
     and (u.banned_until is null or u.banned_until <= pg_catalog.now());
  if not found then
    raise exception 'sign in again' using errcode = 'LS401';
  end if;
  select a.sessions_from, a.kept_session_id into v_from, v_kept
    from public.sync_access a where a.user_id = v_user;
  if found and v_created < v_from and v_session::uuid is distinct from v_kept then
    raise exception 'sign in again' using errcode = 'LS401';
  end if;
  return true;
end
$$;

create function public.sync_end_other_sign_ins()
returns timestamptz language plpgsql security definer set search_path = '' as $$
declare
  v_user uuid := auth.uid();
  v_session uuid;
  v_from timestamptz;
begin
  perform public.sync_open();
  perform public.sync_sign_in_ok();
  v_session := (auth.jwt() ->> 'session_id')::uuid;
  if not exists (select 1 from auth.sessions s
                  where s.id = v_session and s.user_id = v_user
                    and s.created_at >= pg_catalog.now() - interval '10 minutes') then
    raise exception 'a fresh sign-in is needed' using errcode = 'LS401';
  end if;
  perform pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended('sync_access:' || v_user::text, 0));
  insert into public.sync_access as a (user_id, sessions_from, kept_session_id, changed_at)
  values (v_user, pg_catalog.now(), v_session, pg_catalog.now())
  on conflict (user_id) do update
    set sessions_from = greatest(a.sessions_from, pg_catalog.now()),
        kept_session_id = excluded.kept_session_id,
        changed_at = pg_catalog.now()
  returning a.sessions_from into v_from;
  return v_from;
end
$$;

revoke all on function public.sync_sign_in_ok() from public, anon, authenticated, service_role;
revoke all on function public.sync_end_other_sign_ins() from public, anon, authenticated, service_role;
-- A policy calls its function with the rights of the account that asks.
grant execute on function public.sync_sign_in_ok() to authenticated;
grant execute on function public.sync_end_other_sign_ins() to authenticated;

-- Every table of the encrypted sync. sync_recovery_wrappers calls the function
-- directly: its delete policy reads the table itself, and a sub-select there is
-- refused as infinite recursion (the same reason as its stop policy).
create policy sync_sign_in on public.encrypted_sync_records as restrictive for all to authenticated
  using ((select public.sync_sign_in_ok())) with check ((select public.sync_sign_in_ok()));
create policy sync_sign_in on public.sync_pairing_sessions as restrictive for all to authenticated
  using ((select public.sync_sign_in_ok())) with check ((select public.sync_sign_in_ok()));
create policy sync_sign_in on public.sync_root_claims as restrictive for all to authenticated
  using ((select public.sync_sign_in_ok())) with check ((select public.sync_sign_in_ok()));
create policy sync_sign_in on public.sync_access as restrictive for all to authenticated
  using ((select public.sync_sign_in_ok())) with check ((select public.sync_sign_in_ok()));
-- CASE fixes the order: first whose row it is, then the sign-in. Without it the
-- planner chooses which policy answers first, and the guard's own read of the
-- table (sequence rule) would get another answer on another server version.
create policy sync_sign_in on public.sync_recovery_wrappers as restrictive for all to authenticated
  using (case when auth.uid() = user_id then public.sync_sign_in_ok() else false end)
  with check (case when auth.uid() = user_id then public.sync_sign_in_ok() else false end);
create policy sync_stop on public.sync_access as restrictive for all to authenticated
  using ((select public.sync_open())) with check ((select public.sync_open()));

create function public.encrypted_sync_records_current_root()
returns trigger language plpgsql security invoker set search_path = '' as $$
declare
  v_current integer;
begin
  if current_user <> 'authenticated' then
    return new;
  end if;
  -- The claim is read after the lock wait, so it must be read committed to see
  -- a claim written while this write waited; the erasure guard of this table
  -- already refuses every other isolation level (40001).
  -- Shared with every write of the account, exclusive with a root claim.
  perform pg_catalog.pg_advisory_xact_lock_shared(
    pg_catalog.hashtextextended('sync_root_claims:' || new.user_id::text, 0));
  select max(c.key_version) into v_current
    from public.sync_root_claims c where c.user_id = new.user_id;
  if v_current is not null and new.key_version is distinct from v_current then
    raise exception 'write this record under the current root key of the account'
      using errcode = 'LR004';
  end if;
  return new;
end
$$;

revoke all on function public.encrypted_sync_records_current_root()
  from public, anon, authenticated, service_role;

create trigger trg_encrypted_sync_records_current_root
  before insert or update on public.encrypted_sync_records
  for each row execute function public.encrypted_sync_records_current_root();
