-- L2-124: each new root carries the root before it, closed under the new one.
--
-- 20261224400000_sync_root_next.sql lets a next root replace the one before
-- it. A device that joins later (paired after the new root, or opened by the
-- recovery code) receives only the newest root key; records written under an
-- older one would be lost for it once the last device holding that key is
-- gone. So the claim of version n + 1 carries prev_root_sealed_b64: the root of
-- version n closed with AES-256-GCM under a key derived from the root of
-- n + 1, bound to account and version (syncRootSealPrevious,
-- lib/core/sync/sync_root_gate.dart). Whoever holds the newest root opens the
-- older ones step by step; the server cannot. The app keeps an opened key only
-- when its check value is the claim of its version, so a changed value is
-- never used.
--
--  * A claim of a version above 1 without it is refused (22023), in the same
--    guard and under the same claim lock as its proof; a first root has none.
--  * Rows stay immutable, as before.
--  * A claim of a version above 1 made under 20261224400000 alone carries no
--    such value: the keys below it cannot come back from the chain. That state
--    exists only where 20261224400000 ran without this one (the two go out
--    together); the app then stops the walk there and goes on with the newest
--    root.
--
-- Way back: supabase/rollbacks/20261224410000_sync_root_chain.sql.

alter table public.sync_root_claims
  add column prev_root_sealed_b64 text
    constraint sync_root_claims_prev_root_sealed_format
    check (prev_root_sealed_b64 ~ '^[A-Za-z0-9_-]{80}$');

comment on column public.sync_root_claims.prev_root_sealed_b64 is
  'The root of key_version - 1 closed under the root of this version '
  '(nonce, ciphertext, tag; base64url). NULL for the first root. L2-124.';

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

grant insert (prev_root_sealed_b64) on public.sync_root_claims to authenticated;
