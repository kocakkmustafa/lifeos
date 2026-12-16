-- LIFE-213 D3 (option 3, "proof of the previous generation"): the proof branch.
-- Design: scratch note tasarim-life-213-secenek3-protokol.md §4, §12.3, §13.
-- Requires 20261216500000 (D1, columns) and 20261216600000 (D2, guard order).
--
-- Function only: the guard trigger function is replaced with the same
-- signature, still SECURITY INVOKER with an empty search_path, and its EXECUTE
-- stays closed to every API role. No table, column, policy, trigger definition
-- or grant changes; no existing row is changed or deleted.
--
-- Fixed order (each step decides before the next one runs):
--  1. UPDATE                    -> 55000 (rows are immutable; unchanged)
--  2. per-account advisory lock (unchanged)
--  3. K0 take and clear the proof: rotation_proof_b64 is copied into a local
--     variable and set to NULL first, on every branch, so it never reaches a
--     constraint, a stored row or a "Failing row contains" error detail.
--  4. K1 verifier required      -> 22023 (unchanged)
--  5. strictly next generation  -> 55000 (unchanged; before the proof check,
--     because "which row is the predecessor" depends on it)
--  6. proof (NEW), n = the newest stored generation = new.generation - 1:
--       K2 no row yet (generation 1)        + a proof -> 22023
--       K3 row n has no verifier (pre-213)  + a proof -> 22023
--       K4 row n has a verifier             + a proof -> accepted only if
--          base64url(SHA-256("lifeos.option-c.rotation-verifier.v1" || 0x00 ||
--          proof bytes)) equals row n's verifier; anything else, including a
--          proof that is not 43 base64url characters -> 28000
--     A row without a proof passes this step in D3 on every branch.
--  7. 8-row cap                 -> 54000, LAST
--
-- The server sees the proof (the previous generation's rotation proof value,
-- derived on the client from the recovery kit) once, in this trigger, and keeps
-- only the SHA-256 verifier of each generation. Nothing in an error message
-- repeats the proof. Comparing digests needs no constant-time comparison (the
-- compared value is the stored public digest, not a secret).
--
-- NOT SAFE ON ITS OWN: in this slice a row WITHOUT a proof is still accepted, so
-- a stolen session token could plant generation n+1 with a verifier of its own,
-- and this proof check would then refuse the real user's proof. D4 (step-up on
-- the JWT amr claim + the anonymous refusal) closes that and turns the
-- proofless cells into "step-up or LS401". D3 must not go live without D4.
--
-- Residual, by design (note §10 P2-3/P2-4): the proof travels in the request
-- body and is not bound to the new row; statement or parameter logging on the
-- database could record it. A refused or rolled-back insert does not spend it.
--
-- Local stack only until the owner applies it to live (APPLY = USER).

create or replace function public.sync_recovery_wrappers_guard()
returns trigger language plpgsql security invoker set search_path = '' as $$
declare
  v_proof text;
  v_prev_verifier text;
  v_digest bytea;
begin
  if tg_op = 'UPDATE' then
    raise exception 'sync_recovery_wrappers rows are immutable; insert a new generation'
      using errcode = '55000';
  end if;
  -- Serialise concurrent inserts of one account so the sequence, the proof
  -- check and the cap cannot be raced.
  perform pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended('sync_recovery_wrappers:' || new.user_id::text, 0));
  -- K0: the proof is a write path only; never stored (D1 CHECK), taken out of
  -- the row before any rule below can fail.
  v_proof := new.rotation_proof_b64;
  new.rotation_proof_b64 := null;
  -- K1: every new generation carries its rotation verifier.
  if new.rotation_verifier_b64 is null then
    raise exception 'sync_recovery_wrappers rotation verifier is required'
      using errcode = '22023';
  end if;
  -- Generations are strictly sequential (1, 2, 3, ...): no gap to jump into, no
  -- huge number that would freeze rotation, no retired number coming back.
  if new.generation is distinct from (select coalesce(max(w.generation), 0) + 1
                                        from public.sync_recovery_wrappers w
                                       where w.user_id = new.user_id) then
    raise exception 'sync_recovery_wrappers generation must be exactly the next one'
      using errcode = '55000';
  end if;
  -- Proof of the previous generation. After the sequence rule the predecessor
  -- is the row of generation - 1 (the newest one; no client can delete it).
  if v_proof is not null then
    if new.generation > 1 then
      select w.rotation_verifier_b64 into v_prev_verifier
        from public.sync_recovery_wrappers w
       where w.user_id = new.user_id and w.generation = new.generation - 1;
    end if;
    if v_prev_verifier is null then
      -- K2 (first generation) and K3 (predecessor written before LIFE-213):
      -- there is nothing a proof could be checked against.
      raise exception 'sync_recovery_wrappers rotation proof is not accepted for this generation'
        using errcode = '22023';
    end if;
    -- K4. The shape is checked before decoding, so a malformed value can never
    -- reach decode() (which would answer with its own SQLSTATE). decode()
    -- ignores the two unused bits of the last character, so one 32-byte value
    -- has four spellings; each of them still needs the value itself. The
    -- length is looked at first, so an oversized value is not scanned.
    if pg_catalog.length(v_proof) <> 43 or v_proof !~ '^[A-Za-z0-9_-]{43}$' then
      raise exception 'sync_recovery_wrappers rotation proof does not match'
        using errcode = '28000';
    end if;
    v_digest := pg_catalog.sha256(
      pg_catalog.convert_to('lifeos.option-c.rotation-verifier.v1', 'UTF8')
      || pg_catalog.decode('00', 'hex')
      || pg_catalog.decode(
           pg_catalog.rpad(pg_catalog.translate(v_proof, '-_', '+/'), 44, '='),
           'base64'));
    if pg_catalog.rtrim(
         pg_catalog.translate(pg_catalog.encode(v_digest, 'base64'), '+/', '-_'),
         '=') is distinct from v_prev_verifier then
      raise exception 'sync_recovery_wrappers rotation proof does not match'
        using errcode = '28000';
    end if;
  end if;
  -- Cap last.
  if (select count(*) from public.sync_recovery_wrappers w
       where w.user_id = new.user_id) >= 8 then
    raise exception 'sync_recovery_wrappers limit reached for this account'
      using errcode = '54000';
  end if;
  return new;
end;
$$;

comment on function public.sync_recovery_wrappers_guard() is
  'LIFE-186 PR-B guard + LIFE-213 D2 order + D3 proof: immutable, lock, take and '
  'clear proof, verifier required (22023), next generation (55000), proof '
  'against the previous verifier (28000; 22023 where no verifier exists), cap of '
  '8 last (54000).';

-- Trigger functions are never called by clients (unchanged boundary; repeated so
-- the replaced function cannot carry a wider EXECUTE).
revoke all on function public.sync_recovery_wrappers_guard()
  from public, anon, authenticated, service_role;
