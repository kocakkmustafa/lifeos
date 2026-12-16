-- LIFE-213 D4 (option 3, "proof of the previous generation"): step-up rule and
-- the anonymous refusal.
-- Design: scratch note tasarim-life-213-secenek3-protokol.md §12.2, §12.3,
-- §13 (D4), §13.1 (founder decision b, 2026-12-16).
-- Requires 20261216500000 (D1), 20261216600000 (D2), 20261216900000 (D3).
--
-- Function only: the guard trigger function is replaced with the same
-- signature, still SECURITY INVOKER with an empty search_path, and its EXECUTE
-- stays closed to every API role. No table, column, policy, trigger definition
-- or grant changes; no existing row is changed or deleted. The step-up rule is
-- written inline (no new function, no new EXECUTE, no /rpc surface). The delete
-- policy does not change.
--
-- Fixed order (each step decides before the next one runs):
--  1.  UPDATE                    -> 55000
--  2.  per-account advisory lock
--  3.  K0 take and clear the proof (never stored, on every branch)
--  4.  K1 verifier required      -> 22023
--  4b. anonymous session (NEW)   -> LS401. The JWT claim is_anonymous is JSON
--      true: every insert is refused, first generation and rotation, with or
--      without a proof, right proof included. The recovery kit is not offered
--      to an anonymous account; the account is linked first. A claim that is
--      missing or not a boolean decides nothing here (step 6 still applies).
--  5.  strictly next generation  -> 55000
--  6.  identity, n = the newest stored generation = new.generation - 1:
--        | state                  | no proof          | right proof | wrong or malformed proof |
--        | K2 no row yet (gen 1)  | step-up or LS401  | 22023       | 22023                    |
--        | K3 row n, no verifier  | step-up or LS401  | 22023       | 22023                    |
--        | K4 row n, verifier     | step-up or LS401  | accepted    | 28000                    |
--      A proof is never "rescued" by step-up: if one is sent it must be right.
--      The right proof needs no step-up.
--  7.  8-row cap                 -> 54000, LAST: a caller that did not pass
--      step 6 sees LS401 / 28000 / 22023, never "the table is full".
--
-- Step-up (one definition, §12.2). True only if ALL of:
--   a. the JWT claim amr is a JSON array;
--   b. only entries count that are JSON objects with a JSON-number timestamp
--      and a method from the allowed sign-in methods below;
--   c. floor(now) minus the largest counted timestamp is at most 600 seconds,
--      the same ten minutes as account deletion (LIFE-181). The comparison is on
--      whole seconds: a DELIBERATE deviation from the unrounded
--      extract(epoch from now()) of design 12.2 item 3 (the window can reach
--      600.999 s, negligible), decided 2026-12-16;
--   d. a timestamp up to 300 seconds ahead of floor(now) counts as fresh (clock
--      difference); one MORE than 300 seconds ahead is not counted as a
--      sign-in at all (fail closed, so a future Auth version or hook that wrote
--      milliseconds could not make every stale token fresh for ever).
-- Anything unreadable counts as "no step-up" (LS401), never as an error: the
-- number cast runs only after the type checks.
--
-- Allowed methods, as named by Supabase Auth's AuthenticationMethod:
--   password, otp, magiclink, oauth, email/signup, recovery, sso/saml, web3.
-- Never counted: token_refresh (a refreshed token must not look like a fresh
-- sign-in) and anonymous. totp is NOT counted (decided 2026-12-16): it is a
-- second factor, and a stolen session could enrol its own TOTP factor and so
-- mint a fresh amr entry; the real user's primary method is in amr anyway.
-- Not counted until the H1 check settles them: email_change, invite. The
-- design list also names "phone"; it stays OUT (decided 2026-12-16): Supabase
-- Auth has no sign-in method of that name (a phone one-time code signs in as
-- "otp"; the MFA phone factor is "mfa/phone"). Also not in the list:
-- mfa/phone, mfa/webauthn, mfa/recovery_code, passkey,
-- oauth_provider/authorization_code.
--
-- With no claims at all (service role, direct SQL, no request.jwt.claims) a row
-- without a proof gets LS401: no sign-in can be shown. No other writer exists
-- today.
--
-- The claims come from auth.jwt(): PostgREST sets request.jwt.claims from the
-- verified JWT, the same source auth.uid() and the RLS policies already trust.
--
-- H1 VERIFICATION PENDING (design §12.5b): that a refreshed token keeps the amr
-- timestamp of the real sign-in, what updateUser / MFA / e-mail change add to
-- amr, the live secure_password_change / double_confirm_changes / anonymous
-- settings, and that is_anonymous arrives as a JSON boolean were NOT checked
-- against the live project. Not live before that check. The check must also
-- cover: a phone change followed by an OTP sign-in with the attacker's own code,
-- and an e-mail change followed by an OTP / magic-link sign-in; and the live
-- project must require double confirmation of changes and secure password
-- change before this goes live.
--
-- D5 (design S9) is a second condition for going live: the catalog test that no
-- exposed function can write request.jwt.claims. Until it exists, "the claims
-- are the verified JWT" is an assumption, not a tested fact.
--
-- Test note: the contract's "claims are not JSON" probe expects 22P02 from
-- auth.jwt(). That code is outside the acceptance list, cannot be reached
-- through PostgREST (it only sets verified JSON) and depends on the local
-- Supabase version.
--
-- Local stack only until the owner applies it to live (APPLY = USER).

create or replace function public.sync_recovery_wrappers_guard()
returns trigger language plpgsql security invoker set search_path = '' as $$
declare
  v_proof text;
  v_prev_verifier text;
  v_digest bytea;
  v_claims jsonb;
  v_latest numeric;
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
  -- 4b: nothing is written from an anonymous session, whatever else it sends.
  v_claims := auth.jwt();
  if (v_claims -> 'is_anonymous') = 'true'::jsonb then
    raise exception 'sync_recovery_wrappers is not available to an anonymous account'
      using errcode = 'LS401';
  end if;
  -- Generations are strictly sequential (1, 2, 3, ...): no gap to jump into, no
  -- huge number that would freeze rotation, no retired number coming back.
  if new.generation is distinct from (select coalesce(max(w.generation), 0) + 1
                                        from public.sync_recovery_wrappers w
                                       where w.user_id = new.user_id) then
    raise exception 'sync_recovery_wrappers generation must be exactly the next one'
      using errcode = '55000';
  end if;
  -- Identity. After the sequence rule the predecessor is the row of
  -- generation - 1 (the newest one; no client can delete it).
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
  else
    -- No proof (K2, K3 and the proofless cell of K4): a recent real sign-in.
    -- CASE guarantees that the cast runs only on a JSON number.
    if pg_catalog.jsonb_typeof(v_claims -> 'amr') = 'array' then
      select max(case
                   when pg_catalog.jsonb_typeof(e.entry) = 'object'
                    and pg_catalog.jsonb_typeof(e.entry -> 'timestamp') = 'number'
                    and pg_catalog.jsonb_typeof(e.entry -> 'method') = 'string'
                    and (e.entry ->> 'method') in (
                          'password', 'otp', 'magiclink', 'oauth', 'email/signup',
                          'recovery', 'sso/saml', 'web3')
                   then case
                          when (e.entry -> 'timestamp')::numeric
                               <= pg_catalog.floor(extract(epoch from pg_catalog.now()))::numeric + 300
                          then (e.entry -> 'timestamp')::numeric
                        end
                 end)
        into v_latest
        from pg_catalog.jsonb_array_elements(v_claims -> 'amr') as e(entry);
    end if;
    -- (greatest is SQL syntax, not a function: it has no schema to qualify.)
    if v_latest is null
       or greatest(
            pg_catalog.floor(extract(epoch from pg_catalog.now()))::numeric - v_latest,
            0) > 600 then
      raise exception 'sync_recovery_wrappers needs a recent sign-in'
        using errcode = 'LS401';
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
  'LIFE-186 PR-B guard + LIFE-213 D2 order + D3 proof + D4 step-up: immutable, '
  'lock, take and clear proof, verifier required (22023), anonymous refused '
  '(LS401), next generation (55000), right proof (else 28000; 22023 where no '
  'verifier exists) or a sign-in within 600 s (else LS401; not counted: totp, a timestamp over 300 s ahead), cap of 8 last (54000).';

-- Trigger functions are never called by clients (unchanged boundary; repeated so
-- the replaced function cannot carry a wider EXECUTE).
revoke all on function public.sync_recovery_wrappers_guard()
  from public, anon, authenticated, service_role;
