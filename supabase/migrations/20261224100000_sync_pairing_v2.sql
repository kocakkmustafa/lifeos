-- L2-124 part 1: pairing version 2, the new phone commits to its key first.
--
-- In version 1 (20261203100000) the new phone wrote its public key at once and
-- both phones showed eight digits of a hash over that key. Someone who can
-- change the answers of the server could swap the key for one of its own and
-- try keys until the eight digits fit (docs/crypto/pairing-v1.md, limits).
-- Version 2 takes that search away (docs/crypto/pairing-v2.md):
--
--   1. the new phone writes only a commitment, the hash of its public key;
--   2. the old phone answers with its own public key;
--   3. only then the new phone opens its key, which must fit the commitment;
--   4. both phones show eight digits of a hash over BOTH keys; the old phone
--      seals the root key after the person said the codes are equal;
--   5. the new phone uses the request once, as before.
--
-- Whoever answers in step 2 does not know the new phone's key yet, and the key
-- opened in step 3 was fixed before the answer: one try, not a search.
--
-- The phones check every step themselves; the rules below only keep an honest
-- server in that order. Version 1 is refused: no new request of that form, and
-- no step on a row of that form. Old rows stay until the purge removes them.
-- No SECURITY DEFINER, no new function: the guard is replaced with the same
-- signature and stays closed to every role.

alter table public.sync_pairing_sessions
  add column pairing_version smallint not null default 1,
  add column requester_commitment_b64 text
    constraint sync_pairing_sessions_commitment_format
    check (requester_commitment_b64 ~ '^[A-Za-z0-9_-]{43}$'),
  add column answered_at timestamptz;

-- Rows written before stay version 1; every new row is version 2.
alter table public.sync_pairing_sessions
  alter column pairing_version set default 2,
  add constraint sync_pairing_sessions_version check (pairing_version in (1, 2)),
  alter column requester_public_key_b64 drop not null,
  alter column requester_key_digest_b64 drop not null;

alter table public.sync_pairing_sessions
  drop constraint sync_pairing_sessions_approval_complete;

alter table public.sync_pairing_sessions
  add constraint sync_pairing_sessions_steps check (
    case when pairing_version = 1 then
      requester_public_key_b64 is not null
      and requester_key_digest_b64 is not null
      and requester_commitment_b64 is null
      and answered_at is null
      and (approved_at is null) = (approver_device_id is null)
      and (approved_at is null) = (approver_public_key_b64 is null)
      and (approved_wrapper_b64 is null or approved_at is not null)
    else
      requester_commitment_b64 is not null
      and (answered_at is null) = (approver_device_id is null)
      and (answered_at is null) = (approver_public_key_b64 is null)
      and (requester_public_key_b64 is null) = (requester_key_digest_b64 is null)
      and (requester_public_key_b64 is null or answered_at is not null)
      and (approved_at is null or requester_public_key_b64 is not null)
      and (approved_wrapper_b64 is null or approved_at is not null)
    end
  );

comment on column public.sync_pairing_sessions.requester_commitment_b64 is
  'L2-124: base64url SHA-256 of "lifeos.pairing.commit.v2" 0x00 account 0x00 '
  'public key text, written before the key itself.';
comment on column public.sync_pairing_sessions.answered_at is
  'L2-124: when the old phone wrote its public key (server time).';

-- State machine of version 2, in the database so that an honest server keeps
-- the order even for a changed client.
--   INSERT : version 2, the commitment and the requester's name only.
--   UPDATE : (a) answer  - once: approver name and public key, answered_at;
--            (b) reveal  - once, after the answer: the requester's public key
--                          and its digest, both fitting the commitment;
--            (c) approve - once, after the reveal: the sealed payload,
--                          approved_at;
--            (d) consume - once, after approval: consumed_at, payload erased.
--            Nothing else changes; every step only while the row is live.
create or replace function public.sync_pairing_sessions_guard()
returns trigger language plpgsql security invoker set search_path = '' as $$
declare
  v_key bytea;
begin
  if tg_op = 'INSERT' then
    if new.pairing_version is distinct from 2
       or new.requester_commitment_b64 is null
       or new.requester_public_key_b64 is not null
       or new.requester_key_digest_b64 is not null then
      raise exception 'pairing version 1 is no longer accepted'
        using errcode = 'LR002';
    end if;
    if new.approver_device_id is not null or new.approver_public_key_b64 is not null
       or new.approved_wrapper_b64 is not null or new.approved_at is not null
       or new.answered_at is not null or new.consumed_at is not null then
      raise exception 'a pairing session starts without answer, approval or use'
        using errcode = '55000';
    end if;
    perform pg_catalog.pg_advisory_xact_lock(
      pg_catalog.hashtextextended('sync_pairing_sessions:' || new.user_id::text, 0));
    if (select count(*) from public.sync_pairing_sessions s
         where s.user_id = new.user_id
           and s.consumed_at is null and s.expires_at > pg_catalog.now()) >= 5
       or (select count(*) from public.sync_pairing_sessions s
            where s.user_id = new.user_id
              and s.created_at > pg_catalog.now() - interval '24 hours') >= 50 then
      raise exception 'sync_pairing_sessions limit reached for this account'
        using errcode = '54000';
    end if;
    return new;
  end if;

  -- UPDATE
  if old.pairing_version is distinct from 2 then
    raise exception 'pairing version 1 is no longer accepted' using errcode = 'LR002';
  end if;
  if new.id is distinct from old.id
     or new.user_id is distinct from old.user_id
     or new.pairing_version is distinct from old.pairing_version
     or new.requester_device_id is distinct from old.requester_device_id
     or new.requester_commitment_b64 is distinct from old.requester_commitment_b64
     or new.created_at is distinct from old.created_at
     or new.expires_at is distinct from old.expires_at
     or new.answered_at is distinct from old.answered_at
     or new.approved_at is distinct from old.approved_at then
    raise exception 'pairing session identity, lifetime and stamps are immutable'
      using errcode = '55000';
  end if;
  if old.consumed_at is not null then
    raise exception 'pairing session already consumed' using errcode = '55000';
  end if;
  if old.expires_at <= pg_catalog.now() then
    raise exception 'pairing session expired' using errcode = '55000';
  end if;

  if old.answered_at is null then
    -- (a) answer
    if new.approver_device_id is null or new.approver_public_key_b64 is null
       or new.requester_public_key_b64 is not null
       or new.requester_key_digest_b64 is not null
       or new.approved_wrapper_b64 is not null or new.consumed_at is not null then
      raise exception 'an answer carries the approver name and public key only'
        using errcode = '55000';
    end if;
    new.answered_at := pg_catalog.now();
    return new;
  end if;

  if new.approver_device_id is distinct from old.approver_device_id
     or new.approver_public_key_b64 is distinct from old.approver_public_key_b64 then
    raise exception 'the answer of a pairing session is immutable' using errcode = '55000';
  end if;

  if old.requester_public_key_b64 is null then
    -- (b) reveal
    if new.requester_public_key_b64 is null or new.requester_key_digest_b64 is null
       or new.approved_wrapper_b64 is not null or new.consumed_at is not null then
      raise exception 'a reveal carries the requester public key and digest only'
        using errcode = '55000';
    end if;
    -- An X25519 key is 32 bytes: 43 characters of base64url. The form is
    -- looked at before decode() can answer with its own SQLSTATE.
    if pg_catalog.length(new.requester_public_key_b64) <> 43
       or new.requester_public_key_b64 !~ '^[A-Za-z0-9_-]{43}$' then
      raise exception 'the revealed key does not fit the commitment' using errcode = 'LR003';
    end if;
    if pg_catalog.rtrim(pg_catalog.translate(pg_catalog.encode(pg_catalog.sha256(
         pg_catalog.convert_to('lifeos.pairing.commit.v2', 'UTF8')
         || pg_catalog.decode('00', 'hex')
         || pg_catalog.convert_to(new.user_id::text, 'UTF8')
         || pg_catalog.decode('00', 'hex')
         || pg_catalog.convert_to(new.requester_public_key_b64, 'UTF8')),
         'base64'), '+/', '-_'), '=') is distinct from old.requester_commitment_b64 then
      raise exception 'the revealed key does not fit the commitment' using errcode = 'LR003';
    end if;
    v_key := pg_catalog.decode(
      pg_catalog.rpad(pg_catalog.translate(new.requester_public_key_b64, '-_', '+/'), 44, '='),
      'base64');
    if pg_catalog.rtrim(pg_catalog.translate(pg_catalog.encode(pg_catalog.sha256(v_key),
         'base64'), '+/', '-_'), '=') is distinct from new.requester_key_digest_b64 then
      raise exception 'the revealed key does not fit the commitment' using errcode = 'LR003';
    end if;
    return new;
  end if;

  if new.requester_public_key_b64 is distinct from old.requester_public_key_b64
     or new.requester_key_digest_b64 is distinct from old.requester_key_digest_b64 then
    raise exception 'the revealed key of a pairing session is immutable' using errcode = '55000';
  end if;

  if old.approved_at is null then
    -- (c) approve
    if new.approved_wrapper_b64 is null or new.consumed_at is not null then
      raise exception 'approval needs the sealed payload' using errcode = '55000';
    end if;
    new.approved_at := pg_catalog.now();
    return new;
  end if;

  -- (d) consume
  if new.consumed_at is null
     or new.approved_wrapper_b64 is distinct from old.approved_wrapper_b64 then
    raise exception 'an approved session can only be consumed' using errcode = '55000';
  end if;
  new.consumed_at := pg_catalog.now();
  new.approved_wrapper_b64 := null;
  return new;
end;
$$;

comment on function public.sync_pairing_sessions_guard() is
  'LIFE-186 PR-B guard, L2-124 version 2: commitment, answer, reveal (LR003 when '
  'the key does not fit), approve, consume; version 1 refused (LR002).';

revoke all on function public.sync_pairing_sessions_guard()
  from public, anon, authenticated, service_role;

-- Column rights by name: the key leaves the insert and becomes the reveal step.
revoke insert (requester_public_key_b64, requester_key_digest_b64)
  on public.sync_pairing_sessions from authenticated;
grant insert (requester_commitment_b64) on public.sync_pairing_sessions to authenticated;
grant update (requester_public_key_b64, requester_key_digest_b64)
  on public.sync_pairing_sessions to authenticated;

-- The stop switch of 20261224000000 on the root claims of 20261223234500 (an account reads and
-- writes its claim there). No policy of that table reads the table itself, so the sub-select
-- form: the database asks once per statement.
create policy sync_stop on public.sync_root_claims as restrictive for all to authenticated
  using ((select public.sync_open())) with check ((select public.sync_open()));
