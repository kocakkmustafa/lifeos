-- L2-124: a new root key of an account replaces the one before it in one step
-- that only one device can win.
--
-- 20261223234500_sync_root_claim.sql lets one claim of version 1 in. A new
-- root (after a code was seen, or a device was removed) is the claim of the
-- next version:
--
--  * Versions are strictly sequential: the claim of version n + 1 needs the
--    claim of version n (else 55000). The primary key lets exactly one claim of
--    a version in; of two devices at the same moment the second gets 23505 and
--    reads the winner's claim.
--  * A device proves that it holds the root key before: every claim may carry
--    next_verifier_b64, the SHA-256 of a secret only the holder of its key can
--    make (HMAC under the key, lib/core/sync/sync_root_gate.dart). The claim of
--    version n + 1 carries that secret as prev_proof_b64; the server compares
--    its SHA-256 with the verifier of version n (else 28000) and never stores
--    it. A claim without a verifier cannot be followed by a proof (22023). A
--    stolen sign-in without the key can therefore not replace the root.
--  * A new root ends every other sign-in of the account for the encrypted sync
--    in the same transaction (public.sync_end_other_sign_ins(), which needs a
--    sign-in of the last ten minutes and obeys the stop switch): a removed or
--    lost device cannot go on with the old key.
--  * It takes the claim lock exclusively. A write of a record or of a recovery
--    wrapper holds it shared and must carry the current version (LR004), so a
--    write of the old root and a new root never pass each other, and no wrapper
--    of an old root is written after the new one.
--  * Records and wrappers of earlier versions stay; their owner reads them with
--    the old keys his device keeps.
--
-- Way back: supabase/rollbacks/20261224400000_sync_root_next.sql.

alter table public.sync_root_claims
  drop constraint sync_root_claims_key_version_check,
  add constraint sync_root_claims_key_version_check check (key_version >= 1),
  drop constraint sync_root_claims_origin_check,
  add constraint sync_root_claims_origin_check check (origin in ('new', 'kept', 'next')),
  add column next_verifier_b64 text
    constraint sync_root_claims_next_verifier_format
    check (next_verifier_b64 ~ '^[A-Za-z0-9_-]{43}$'),
  add column prev_proof_b64 text
    constraint sync_root_claims_prev_proof_never_stored
    check (prev_proof_b64 is null);

comment on column public.sync_root_claims.next_verifier_b64 is
  'SHA-256 of the secret that proves the key of this version when the next '
  'root is claimed. NULL: no next root can follow this claim. L2-124.';
comment on column public.sync_root_claims.prev_proof_b64 is
  'Write path only: the guard checks and clears it. Always NULL in storage.';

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
  if (new.origin = 'next') is distinct from (new.key_version > 1) then
    raise exception 'only a root after the first one is a next root' using errcode = '22023';
  end if;
  if new.key_version = 1 then
    if v_proof is not null then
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

grant insert (next_verifier_b64, prev_proof_b64) on public.sync_root_claims to authenticated;

-- A recovery wrapper written by a phone closes the current root, never an
-- earlier one (the rule of the records, 20261224200000).
create function public.sync_recovery_wrappers_current_root()
returns trigger language plpgsql security invoker set search_path = '' as $$
declare
  v_current integer;
begin
  if current_user <> 'authenticated' then
    return new;
  end if;
  -- The claim is read after the lock wait; only read committed sees a claim
  -- written meanwhile.
  if pg_catalog.current_setting('transaction_isolation') <> 'read committed' then
    raise exception 'write a recovery wrapper in read committed' using errcode = '40001';
  end if;
  perform pg_catalog.pg_advisory_xact_lock_shared(
    pg_catalog.hashtextextended('sync_root_claims:' || new.user_id::text, 0));
  select max(c.key_version) into v_current
    from public.sync_root_claims c where c.user_id = new.user_id;
  if v_current is not null and new.key_version is distinct from v_current then
    raise exception 'close the current root key of the account' using errcode = 'LR004';
  end if;
  return new;
end
$$;

revoke all on function public.sync_recovery_wrappers_current_root()
  from public, anon, authenticated, service_role;

create trigger trg_sync_recovery_wrappers_current_root
  before insert on public.sync_recovery_wrappers
  for each row execute function public.sync_recovery_wrappers_current_root();
