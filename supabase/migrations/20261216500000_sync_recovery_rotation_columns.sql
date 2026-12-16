-- LIFE-213 D1 (option 3, "proof of the previous generation"): schema only.
-- Design: scratch note tasarim-life-213-secenek3-protokol.md §2-§4, §12, §13.
--
-- Additive only: two NEW nullable columns with no default and no backfill, a
-- CHECK on each, and a column INSERT grant on both. No existing row, policy,
-- trigger, function or existing grant is changed; nothing is deleted. Existing
-- rows keep NULL in both columns (adding a nullable column without a default
-- rewrites nothing; each CHECK passes on NULL).
--
--  * rotation_verifier_b64 - V_n = base64url(SHA-256("lifeos.option-c.rotation-
--    verifier.v1\0" || ps_n)), 43 chars. The server keeps only this digest; the
--    proof secret ps_n is derived on the client from the recovery kit.
--  * rotation_proof_b64    - WRITE PATH ONLY. A rotation insert will carry
--    base64url(ps_n) of the previous generation; the guard trigger (D2/D3) reads
--    it, checks it against the previous row's verifier and clears it before the
--    row is stored. The CHECK makes "never stored" a schema rule: with the trigger
--    missing or disabled a proof-bearing insert fails (23514) instead of keeping
--    the secret. Until D2 lands every proof-bearing insert is refused this way.
--
-- Not in this slice (later slices of the same plan): verifier required, proof
-- check, step-up (JWT amr) rule, anonymous refusal (founder decision b,
-- 2026-12-16), catalog test. The delete policy does not change in any slice.
--
-- Local stack only until the owner applies it to live (APPLY = USER). Not live
-- before the H1 checks of the design note (§12.5b, JWT amr behaviour).

alter table public.sync_recovery_wrappers
  add column rotation_verifier_b64 text
    constraint sync_recovery_wrappers_rotation_verifier_format
    check (rotation_verifier_b64 ~ '^[A-Za-z0-9_-]{43}$'),
  add column rotation_proof_b64 text
    constraint sync_recovery_wrappers_rotation_proof_never_stored
    check (rotation_proof_b64 is null);

comment on column public.sync_recovery_wrappers.rotation_verifier_b64 is
  'LIFE-213: base64url SHA-256 verifier of this generation''s rotation proof '
  'secret (the secret itself never reaches storage). NULL on rows written before '
  'LIFE-213.';
comment on column public.sync_recovery_wrappers.rotation_proof_b64 is
  'LIFE-213: write path only; the guard trigger checks and clears it. Always NULL '
  'in storage (CHECK).';

-- Owner inserts both columns; still no UPDATE grant (rows are immutable).
grant insert (rotation_verifier_b64, rotation_proof_b64)
  on public.sync_recovery_wrappers to authenticated;
