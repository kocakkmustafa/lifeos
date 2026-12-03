-- LIFE-186 PR-B (SEC-02, shared decision A): server registry for the sync
-- recovery path. Zero-knowledge: the server stores only OPAQUE, client-side
-- sealed material and can never unwrap it.
--
--  * sync_recovery_wrappers  - the sync root key wrapped under the recovery kit
--    (HKDF/AES-GCM, see lib/core/crypto/sync_recovery_protocol.dart). The kit is
--    32 random bytes shown to the user once and never uploaded, so a stolen
--    session token alone cannot recover the key (no offline guessing either:
--    the wrapping key has 256 bits of entropy). `locator_b64` is derived from the
--    kit on the client so a new device can find its row without the server
--    learning the kit. The wrapper body is one opaque blob (`wrapper_b64`): the
--    wire format can evolve through `wrapper_version` without a schema change.
--  * sync_pairing_sessions   - short-lived rendezvous between a NEW device and an
--    already-paired device of the SAME account. The new device publishes only its
--    X25519 PUBLIC key (and a digest the user compares on screen); the approving
--    device answers with its public key and the root key sealed under the
--    shared secret. Single use: consuming a session erases the sealed payload.
--
-- Trust limits the SERVER cannot close (client protocol, PR-C/PR-D): device ids
-- are client-chosen labels, not a security boundary; any session of the account
-- may answer a live pairing session first. The new device must therefore verify
-- the approver itself (show/compare the approver's key digest, check the received
-- root key against an existing wrapper) before trusting the payload. The 24 h
-- session cap is a deliberate trade-off: it bounds table growth, and a stolen
-- token can use it to block pairing for a day (recovery by kit is unaffected).
-- Availability limits a stolen token can also cause (never destruction of the
-- real wrapper): it can fill the 8-wrapper cap with sequential generations, so
-- the user cannot rotate the recovery kit until the aged-out rule frees slots
-- (7 days), and it can consume an approved session before the new device reads
-- it (consume is not bound to the requester). The client must show "recovery kit
-- changed" / "pairing consumed" to the user (PR-C/PR-D).
--
-- Both tables are in the client Data API, owner-only. There is deliberately NO
-- SECURITY DEFINER function here (rls_contract.sql keeps public free of them):
-- every rule is a column grant, an RLS policy or an invoker trigger.
-- Account deletion needs no extra step: both rows cascade from auth.users.
--
-- Local stack only until the owner applies it to live (APPLY = USER).

-- ============================================================
-- 1. sync_recovery_wrappers
-- ============================================================

create table public.sync_recovery_wrappers (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  generation integer not null check (generation >= 1),
  key_version integer not null check (key_version >= 1),
  wrapper_version integer not null check (wrapper_version >= 1),
  locator_b64 text not null check (
    length(locator_b64) between 22 and 128 and locator_b64 ~ '^[A-Za-z0-9_-]+$'
  ),
  wrapper_b64 text not null check (
    length(wrapper_b64) between 1 and 8192 and wrapper_b64 ~ '^[A-Za-z0-9+/_=-]+$'
  ),
  created_at timestamptz not null default now(),
  -- One active wrapper per generation; rotation inserts the next generation.
  unique (user_id, generation),
  unique (user_id, locator_b64)
);

comment on table public.sync_recovery_wrappers is
  'Sync root key wrapped under the user''s recovery kit (opaque client-side '
  'ciphertext; the server cannot unwrap it). LIFE-186 PR-B, 2026-12-03.';

alter table public.sync_recovery_wrappers enable row level security;

create policy sync_recovery_wrappers_select_own on public.sync_recovery_wrappers
  for select using (auth.uid() = user_id);
create policy sync_recovery_wrappers_insert_own on public.sync_recovery_wrappers
  for insert with check (auth.uid() = user_id);
-- A client may retire only an AGED-OUT, SUPERSEDED generation: the row must have
-- a newer sibling that is itself at least 7 days old. The newest wrapper can
-- never be deleted with a (stolen) session token, not even by one blind
-- `DELETE FROM ...`, and a sibling an attacker inserts NOW does not make the
-- real wrapper deletable for a week (generations are also strictly sequential,
-- see the guard, so there is no "huge generation" shortcut). The week is also the
-- grace period in which the previous recovery kit still works after a rotation.
-- Snapshot-safe: no row counting. Account deletion still cascades (RI actions
-- bypass RLS). Residual risk, by design: a session token stolen AND kept for
-- more than 7 days can still retire old generations; the client must surface
-- "recovery kit changed" to the user.
create policy sync_recovery_wrappers_delete_superseded on public.sync_recovery_wrappers
  for delete using (
    auth.uid() = user_id
    and exists (
      select 1 from public.sync_recovery_wrappers n
       where n.user_id = sync_recovery_wrappers.user_id
         and n.generation > sync_recovery_wrappers.generation
         and n.created_at < now() - interval '7 days'
    )
  );
-- No UPDATE policy and no UPDATE grant: a wrapper is immutable.

-- Immutable rows + a small per-user cap. Invoker + empty search_path (project
-- convention, 20260520_advisor_fixes.sql); every name is schema-qualified.
create function public.sync_recovery_wrappers_guard()
returns trigger language plpgsql security invoker set search_path = '' as $$
begin
  if tg_op = 'UPDATE' then
    raise exception 'sync_recovery_wrappers rows are immutable; insert a new generation'
      using errcode = '55000';
  end if;
  -- Serialise concurrent inserts of one account so the cap cannot be raced.
  perform pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended('sync_recovery_wrappers:' || new.user_id::text, 0));
  if (select count(*) from public.sync_recovery_wrappers w
       where w.user_id = new.user_id) >= 8 then
    raise exception 'sync_recovery_wrappers limit reached for this account'
      using errcode = '54000';
  end if;
  -- Generations are strictly sequential (1, 2, 3, ...): no gap to jump into, no
  -- huge number that would freeze rotation, no retired number coming back.
  if new.generation is distinct from (select coalesce(max(w.generation), 0) + 1
                                        from public.sync_recovery_wrappers w
                                       where w.user_id = new.user_id) then
    raise exception 'sync_recovery_wrappers generation must be exactly the next one'
      using errcode = '55000';
  end if;
  return new;
end;
$$;

-- Trigger functions are never called by clients (project convention,
-- 20261027004714_converge_legacy_api_grants.sql).
revoke all on function public.sync_recovery_wrappers_guard()
  from public, anon, authenticated, service_role;

create trigger trg_sync_recovery_wrappers_guard
  before insert or update on public.sync_recovery_wrappers
  for each row execute function public.sync_recovery_wrappers_guard();

-- Owner reads and inserts its own rows and deletes superseded ones. created_at/id
-- are server defaults, so INSERT is granted per column.
revoke all on public.sync_recovery_wrappers from public, anon, authenticated;
grant select, delete on public.sync_recovery_wrappers to authenticated;
grant insert (user_id, generation, key_version, wrapper_version, locator_b64, wrapper_b64)
  on public.sync_recovery_wrappers to authenticated;

-- ============================================================
-- 2. sync_pairing_sessions
-- ============================================================

create table public.sync_pairing_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  -- Published by the NEW device (public values only).
  requester_device_id text not null check (
    length(requester_device_id) between 1 and 128 and requester_device_id ~ '^[A-Za-z0-9._:-]+$'
  ),
  requester_public_key_b64 text not null check (
    length(requester_public_key_b64) between 43 and 64
    and requester_public_key_b64 ~ '^[A-Za-z0-9+/_=-]+$'
  ),
  requester_key_digest_b64 text not null check (
    length(requester_key_digest_b64) between 22 and 64
    and requester_key_digest_b64 ~ '^[A-Za-z0-9+/_=-]+$'
  ),
  created_at timestamptz not null default now(),
  -- Server-decided lifetime: a client cannot extend it (no INSERT/UPDATE grant).
  expires_at timestamptz not null default (now() + interval '10 minutes'),
  -- Answered by the APPROVING device.
  approver_device_id text check (
    length(approver_device_id) between 1 and 128 and approver_device_id ~ '^[A-Za-z0-9._:-]+$'
  ),
  approver_public_key_b64 text check (
    length(approver_public_key_b64) between 43 and 64
    and approver_public_key_b64 ~ '^[A-Za-z0-9+/_=-]+$'
  ),
  approved_wrapper_b64 text check (
    length(approved_wrapper_b64) between 1 and 8192
    and approved_wrapper_b64 ~ '^[A-Za-z0-9+/_=-]+$'
  ),
  approved_at timestamptz,
  consumed_at timestamptz,
  constraint sync_pairing_sessions_ttl check (
    expires_at > created_at and expires_at <= created_at + interval '15 minutes'
  ),
  constraint sync_pairing_sessions_approval_complete check (
    (approved_at is null) = (approver_device_id is null)
    and (approved_at is null) = (approver_public_key_b64 is null)
    and (approved_wrapper_b64 is null or approved_at is not null)
  ),
  -- Approved and not yet consumed => the sealed payload is present; once
  -- consumed it is erased (single use).
  constraint sync_pairing_sessions_payload_lifecycle check (
    approved_at is null or ((consumed_at is null) = (approved_wrapper_b64 is not null))
  ),
  constraint sync_pairing_sessions_consumed_after_approval check (
    consumed_at is null or approved_at is not null
  ),
  constraint sync_pairing_sessions_distinct_devices check (
    approver_device_id is null or approver_device_id <> requester_device_id
  )
);

-- Guard counts, RLS filter, purge and the account-deletion cascade all filter by
-- user and by time.
create index sync_pairing_sessions_user_created_idx
  on public.sync_pairing_sessions (user_id, created_at);
create index sync_pairing_sessions_expires_idx
  on public.sync_pairing_sessions (expires_at);

comment on table public.sync_pairing_sessions is
  'Short-lived, single-use device pairing rendezvous (public keys + a sealed '
  'payload only the new device can open). LIFE-186 PR-B, 2026-12-03.';

alter table public.sync_pairing_sessions enable row level security;

create policy sync_pairing_sessions_select_own on public.sync_pairing_sessions
  for select using (auth.uid() = user_id);
create policy sync_pairing_sessions_insert_own on public.sync_pairing_sessions
  for insert with check (auth.uid() = user_id);
create policy sync_pairing_sessions_update_own on public.sync_pairing_sessions
  for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
-- No DELETE policy for clients: a consumed row stays as the replay record until
-- purge_sync_pairing_sessions() (service role) removes it.

-- State machine, enforced in the database so a modified client cannot skip it.
--   INSERT : only the requester columns; approval/consumption fields stay empty;
--            at most 5 live (unexpired, unconsumed) sessions and 50 created in the
--            last 24 hours per account (older rows never count, so an unpurged
--            backlog cannot lock pairing for good).
--   UPDATE : (a) approve - once, while live: approver_* + sealed payload set,
--            approved_at stamped by the server;
--            (b) consume - once, after approval, while live: consumed_at stamped
--            by the server and the sealed payload erased.
--            Nothing else may change.
create function public.sync_pairing_sessions_guard()
returns trigger language plpgsql security invoker set search_path = '' as $$
begin
  if tg_op = 'INSERT' then
    if new.approver_device_id is not null or new.approver_public_key_b64 is not null
       or new.approved_wrapper_b64 is not null or new.approved_at is not null
       or new.consumed_at is not null then
      raise exception 'a pairing session starts without approval or consumption data'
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
  if new.id is distinct from old.id
     or new.user_id is distinct from old.user_id
     or new.requester_device_id is distinct from old.requester_device_id
     or new.requester_public_key_b64 is distinct from old.requester_public_key_b64
     or new.requester_key_digest_b64 is distinct from old.requester_key_digest_b64
     or new.created_at is distinct from old.created_at
     or new.expires_at is distinct from old.expires_at
     or new.approved_at is distinct from old.approved_at then
    raise exception 'pairing session identity, lifetime and approval stamp are immutable'
      using errcode = '55000';
  end if;
  if old.consumed_at is not null then
    raise exception 'pairing session already consumed' using errcode = '55000';
  end if;
  if old.expires_at <= pg_catalog.now() then
    raise exception 'pairing session expired' using errcode = '55000';
  end if;

  if old.approved_at is null then
    -- approve
    if new.approver_device_id is null or new.approver_public_key_b64 is null
       or new.approved_wrapper_b64 is null or new.consumed_at is not null then
      raise exception 'approval needs approver device, public key and sealed payload'
        using errcode = '55000';
    end if;
    new.approved_at := pg_catalog.now();
  else
    -- consume
    if new.consumed_at is null
       or new.approver_device_id is distinct from old.approver_device_id
       or new.approver_public_key_b64 is distinct from old.approver_public_key_b64
       or new.approved_wrapper_b64 is distinct from old.approved_wrapper_b64 then
      raise exception 'an approved session can only be consumed' using errcode = '55000';
    end if;
    new.consumed_at := pg_catalog.now();
    new.approved_wrapper_b64 := null;
  end if;
  return new;
end;
$$;

revoke all on function public.sync_pairing_sessions_guard()
  from public, anon, authenticated, service_role;

create trigger trg_sync_pairing_sessions_guard
  before insert or update on public.sync_pairing_sessions
  for each row execute function public.sync_pairing_sessions_guard();

-- Column grants: the client can neither pick the lifetime nor stamp approval.
revoke all on public.sync_pairing_sessions from public, anon, authenticated;
grant select on public.sync_pairing_sessions to authenticated;
grant insert (user_id, requester_device_id, requester_public_key_b64, requester_key_digest_b64)
  on public.sync_pairing_sessions to authenticated;
grant update (approver_device_id, approver_public_key_b64, approved_wrapper_b64, consumed_at)
  on public.sync_pairing_sessions to authenticated;

-- ============================================================
-- 3. Housekeeping (backend only)
-- ============================================================

-- Removes (a) sessions that expired more than p_keep ago (default 7 days) and
-- (b) approved-but-never-consumed sessions once they have expired, so the sealed
-- payload is gone at the next hourly run (at most about 70 minutes after expiry;
-- the payload is sealed to the new device's key, and an expired session can no
-- longer be consumed, so no replay record is lost). Called by the service role / the
-- scheduled job below; clients cannot execute it. The service role gets only what
-- the DELETE needs: the filter columns (never the sealed payload) and DELETE
-- itself (BYPASSRLS does not confer table privileges).
revoke all on public.sync_recovery_wrappers from service_role;
revoke all on public.sync_pairing_sessions from service_role;
grant select (id, expires_at, approved_at, consumed_at), delete
  on public.sync_pairing_sessions to service_role;

create function public.purge_sync_pairing_sessions(p_keep interval default interval '7 days')
returns bigint language plpgsql security invoker set search_path = '' as $$
declare
  v_deleted bigint;
begin
  if p_keep is null or p_keep < interval '1 hour' then
    raise exception 'p_keep must be at least one hour' using errcode = '22023';
  end if;
  delete from public.sync_pairing_sessions s
   where s.expires_at < pg_catalog.now() - p_keep
      or (s.expires_at < pg_catalog.now()
          and s.approved_at is not null and s.consumed_at is null);
  get diagnostics v_deleted = row_count;
  return v_deleted;
end;
$$;

revoke all on function public.purge_sync_pairing_sessions(interval)
  from public, anon, authenticated;
grant execute on function public.purge_sync_pairing_sessions(interval) to service_role;

-- Run it: a purge nobody calls leaves the housekeeping promise empty (same
-- reasoning and pattern as 20260820140000_schedule_webhook_redrive.sql). Hourly;
-- degrades to a notice where pg_cron is missing, the function stays callable.
do $$
begin
  if not exists (select 1 from pg_available_extensions where name = 'pg_cron') then
    raise notice 'pg_cron unavailable; purge_sync_pairing_sessions NOT scheduled. Schedule it wherever this database actually runs.';
    return;
  end if;

  create extension if not exists pg_cron;

  if exists (select 1 from cron.job where jobname = 'purge-sync-pairing-sessions') then
    perform cron.unschedule('purge-sync-pairing-sessions');
  end if;

  perform cron.schedule(
    'purge-sync-pairing-sessions',
    '17 * * * *',
    $job$select public.purge_sync_pairing_sessions();$job$
  );
end
$$;
