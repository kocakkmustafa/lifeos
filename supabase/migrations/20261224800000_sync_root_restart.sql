-- L2-124: a way out for an account whose newest root no device holds and
-- whose person has no recovery code (the only phone was lost).
--
-- A next root (20261224400000) needs the proof of the root before it. Without
-- any device holding that root and without the code that opens it, the account
-- could never sync again. This lets the person start over: the claim of the
-- next version with origin 'restart'.
--
--  * It proves nothing and carries no root before it (22023 when it does):
--    nobody can open the records of the older roots with it, and its device
--    never reads them. They stay on the server, as they are, for a device or a
--    code that still holds an older root (that device keeps its keys; the code
--    opens the root it closes).
--  * Only a person signed in within the last ten minutes may do it, through
--    the app (42501 for any other role), and it ends every other sign-in of
--    the account for the encrypted sync in the same step
--    (public.sync_end_other_sign_ins(), which also obeys the stop switch). A
--    stolen sign-in older than that is refused (LS401).
--  * It carries a verifier, so that a next root with proof can follow it.
--  * It is the next version like any other: the primary key lets one claim of
--    a version in, a next root and a start over at the same moment have one
--    winner, and the claim lock orders it with every write of a record or a
--    wrapper (LR004 for the old root afterwards).
--  * A recovery wrapper of a root below a start over is never removed by a
--    client (restrictive delete policy): no chain leads past a start over, so
--    the code of such a wrapper is the only way left to the records under it.
--  * The app asks it only after the person said in plain words that the data
--    under the older roots stays closed to this device (never by itself), and
--    marks a new recovery code as owed for it.
--
-- Way back: supabase/rollbacks/20261224800000_sync_root_restart.sql.

alter table public.sync_root_claims
  drop constraint sync_root_claims_origin_check,
  add constraint sync_root_claims_origin_check
    check (origin in ('new', 'kept', 'next', 'restart'));

comment on column public.sync_root_claims.origin is
  'new: a first root made on an empty account; kept: a first root a device held '
  'before claims existed; next: a root proven by the one before it; restart: a '
  'start over by a fresh sign-in, with no root before it. L2-124.';

create or replace function public.sync_root_claims_guard()
returns trigger language plpgsql security invoker set search_path = '' as $$
declare
  v_proof text;
  v_current integer;
  v_verifier text;
begin
  if tg_op <> 'INSERT' then
    raise exception 'sync_root_claims rows are immutable' using errcode = '55000';
  end if;
  -- One decision per account at a time: a claim waits for another one, and for
  -- every write of a record or wrapper of the account that already started.
  perform pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended('sync_root_claims:' || new.user_id::text, 0));
  v_proof := new.prev_proof_b64;
  new.prev_proof_b64 := null;
  new.created_at := pg_catalog.now();
  if (new.origin in ('next', 'restart')) is distinct from (new.key_version > 1) then
    raise exception 'only a root after the first one is a next root' using errcode = '22023';
  end if;
  if new.key_version = 1 then
    if v_proof is not null or new.prev_root_sealed_b64 is not null then
      raise exception 'the first root has no root before it' using errcode = '22023';
    end if;
    if new.origin = 'new' and (
         exists (select 1 from public.encrypted_sync_records r where r.user_id = new.user_id)
         or exists (select 1 from public.sync_recovery_wrappers w where w.user_id = new.user_id)) then
      raise exception 'this account already has encrypted data; pair this device instead'
        using errcode = 'LR001';
    end if;
    return new;
  end if;
  -- Read after the lock wait: every statement here sees what committed before.
  select max(c.key_version) into v_current
    from public.sync_root_claims c where c.user_id = new.user_id;
  if new.key_version <= coalesce(v_current, 0) then
    -- This version is taken: the primary key refuses it (23505).
    return new;
  end if;
  if new.key_version <> coalesce(v_current, 0) + 1 then
    raise exception 'a new root must be exactly the next version' using errcode = '55000';
  end if;
  -- L2-124 (20261224800000): a start over, for an account none of whose
  -- devices holds the newest root and whose person has no recovery code. It
  -- proves nothing and carries nothing: a fresh sign-in is its only right, and
  -- it ends every other sign-in like a next root. A next root can follow it.
  if new.origin = 'restart' then
    if v_proof is not null or new.prev_root_sealed_b64 is not null then
      raise exception 'a start over has no root before it' using errcode = '22023';
    end if;
    if new.next_verifier_b64 is null then
      raise exception 'a start over must let a next root follow it' using errcode = '22023';
    end if;
    if current_user <> 'authenticated' then
      raise exception 'only the person may start over' using errcode = '42501';
    end if;
    perform public.sync_end_other_sign_ins();
    return new;
  end if;
  -- L2-124 (20261224410000): the root before travels with the new one, closed
  -- under it, so that a device holding only the newest root reads older records.
  if new.prev_root_sealed_b64 is null then
    raise exception 'a new root carries the root before it' using errcode = '22023';
  end if;
  select c.next_verifier_b64 into v_verifier
    from public.sync_root_claims c
   where c.user_id = new.user_id and c.key_version = v_current;
  if v_verifier is null then
    raise exception 'the root before this one cannot be proven' using errcode = '22023';
  end if;
  if v_proof is null or v_proof !~ '^[A-Za-z0-9_-]{43}$'
     or pg_catalog.rtrim(pg_catalog.translate(pg_catalog.encode(pg_catalog.sha256(
          pg_catalog.convert_to('lifeos.sync-root.next-verifier.v1', 'UTF8')
          || pg_catalog.decode('00', 'hex')
          || pg_catalog.decode(
               pg_catalog.rpad(pg_catalog.translate(v_proof, '-_', '+/'), 44, '='), 'base64')),
          'base64'), '+/', '-_'), '=') is distinct from v_verifier then
    raise exception 'this device does not hold the root before this one' using errcode = '28000';
  end if;
  if current_user = 'authenticated' then
    perform public.sync_end_other_sign_ins();
  end if;
  return new;
end;
$$;


revoke all on function public.sync_root_claims_guard()
  from public, anon, authenticated, service_role;

create policy sync_recovery_wrappers_keep_before_restart on public.sync_recovery_wrappers
  as restrictive for delete to authenticated
  using (not exists (
    select 1 from public.sync_root_claims c
     where c.user_id = sync_recovery_wrappers.user_id
       and c.origin = 'restart'
       and c.key_version > sync_recovery_wrappers.key_version));
