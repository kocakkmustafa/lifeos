-- LIFE-213 D2 (option 3, "proof of the previous generation"): guard order.
-- Design: scratch note tasarim-life-213-secenek3-protokol.md §12.3, §13.
-- Requires 20261216500000_sync_recovery_rotation_columns.sql (D1).
--
-- Function only: the guard trigger function is replaced with the same
-- signature, still SECURITY INVOKER with an empty search_path, and its EXECUTE
-- stays closed to every API role. No table, column, policy, trigger definition
-- or grant changes; no existing row is changed or deleted.
--
-- Fixed order (each step decides before the next one runs):
--  1. UPDATE                    -> 55000 (rows are immutable; unchanged)
--  2. per-account advisory lock (unchanged)
--  3. K0 clear the proof        -> rotation_proof_b64 is read (D3 checks it) and
--     set to NULL first, on every branch, so the secret never reaches a
--     constraint, a stored row or a "Failing row contains" error detail.
--  4. K1 verifier required      -> 22023 (each new generation starts or
--     continues the verifier chain; rows written before LIFE-213 keep NULL)
--  5. strictly next generation  -> 55000 (unchanged rule)
--  6. 8-row cap                 -> 54000, LAST (before D2 it ran first): only a
--     caller that passed every other rule learns that the table is full.
--
-- Not in this slice: the proof check against the previous verifier (D3), the
-- step-up rule on the JWT amr claim (D4; waits for the H1 check of live token
-- behaviour, note §12.5b), the anonymous refusal (founder decision b,
-- 2026-12-16; with D4). The delete policy does not change in any slice.
-- main's client never writes this table, so "verifier required" changes nothing
-- for users until the client slice ships.
--
-- Local stack only until the owner applies it to live (APPLY = USER).

create or replace function public.sync_recovery_wrappers_guard()
returns trigger language plpgsql security invoker set search_path = '' as $$
begin
  if tg_op = 'UPDATE' then
    raise exception 'sync_recovery_wrappers rows are immutable; insert a new generation'
      using errcode = '55000';
  end if;
  -- Serialise concurrent inserts of one account so the sequence and the cap
  -- cannot be raced.
  perform pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended('sync_recovery_wrappers:' || new.user_id::text, 0));
  -- K0: the proof is a write path only; never stored (D1 CHECK), cleared before
  -- any rule below can fail. D3 reads it here before clearing.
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
  'LIFE-186 PR-B guard + LIFE-213 D2 order: immutable, lock, clear proof, '
  'verifier required (22023), next generation (55000), cap of 8 last (54000).';

-- Trigger functions are never called by clients (unchanged boundary; repeated so
-- the replaced function cannot carry a wider EXECUTE).
revoke all on function public.sync_recovery_wrappers_guard()
  from public, anon, authenticated, service_role;
