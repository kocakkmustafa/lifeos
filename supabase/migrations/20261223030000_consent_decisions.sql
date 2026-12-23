-- L2-112: consent on the server, for every purpose, and checked where a row is
-- written. Additive; way back: supabase/rollbacks/20261223030000_consent_decisions.sql
--
-- 1. consent_decisions: each decision of an account (purpose, version of the
--    text, time). Content-free. Written by the account itself through
--    consent_record(); a decision is never changed. It goes with the account.
--    Deciding without an account stays on the device and is never sent.
-- 2. ai_gateway_reserve_consented: the reservation is written only while the
--    account's consent record covers it, in one transaction. A withdrawal that
--    lands between the gateway's own check and the reservation still counts.
-- 3. mcp_register / mcp_refresh / mcp_resolve: no snapshot is stored or handed
--    out without a current consent for external access.

create table ai_gateway_private.consent_decisions (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  purpose text not null
    check (purpose in ('ai_transfer', 'health', 'crash_report', 'external_access')),
  granted boolean not null,
  text_version text not null check (length(text_version) between 1 and 64),
  scope_version integer not null,
  scope text[] not null default '{}'
    check (scope <@ array['finance', 'relationships']::text[]
           and cardinality(scope) <= 2),
  -- The device's clock; recorded_at is ours.
  decided_at timestamptz not null,
  recorded_at timestamptz not null default now(),
  -- The same decision sent again changes nothing.
  unique (user_id, purpose, granted, decided_at)
);
alter table ai_gateway_private.consent_decisions enable row level security;
revoke all on ai_gateway_private.consent_decisions
  from public, anon, authenticated, service_role;
revoke all on sequence ai_gateway_private.consent_decisions_id_seq
  from public, anon, authenticated, service_role;

-- The text and scope version a consent must carry today. Must equal
-- ConsentPurpose in lib/domain/consent/consent.dart
-- (test/core/privacy/consent_server_record_test.dart).
create function ai_gateway_private.consent_is_current(p_purpose text, p_text text, p_scope integer)
returns boolean language sql immutable set search_path = '' as $$
  select (p_purpose, p_text, p_scope) in (
    ('ai_transfer', 'ai-text-v2', 1),
    ('health', 'health-v1', 1),
    ('crash_report', 'crash-v1', 1),
    ('external_access', 'external-v1', 1)
  );
$$;

-- Is this purpose open for the account now: a grant for today's text that no
-- withdrawal came after, by arrival or by the time of the decision. So a grant
-- that an old device sends late does not undo a newer withdrawal. A device clock
-- ahead of ours counts as the time of arrival.
create function ai_gateway_private.consent_active(p_user uuid, p_purpose text)
returns boolean language sql stable set search_path = '' as $$
  select exists (
    select 1 from ai_gateway_private.consent_decisions g
     where g.user_id = p_user and g.purpose = p_purpose and g.granted
       and ai_gateway_private.consent_is_current(g.purpose, g.text_version, g.scope_version)
       and not exists (
         select 1 from ai_gateway_private.consent_decisions w
          where w.user_id = p_user and w.purpose = p_purpose and not w.granted
            and (w.id > g.id
              or least(w.decided_at, w.recorded_at) > least(g.decided_at, g.recorded_at))));
$$;
-- One account's withdrawal and its new external access take turns: whichever is
-- second sees the other one finished. Held until the transaction ends.
create function ai_gateway_private.consent_lock(p_user uuid)
returns void language sql volatile set search_path = '' as $$
  select pg_advisory_xact_lock(hashtextextended('consent:' || p_user::text, 0));
$$;
revoke all on function ai_gateway_private.consent_lock(uuid)
  from public, anon, authenticated, service_role;
revoke all on function ai_gateway_private.consent_is_current(text, text, integer)
  from public, anon, authenticated, service_role;
revoke all on function ai_gateway_private.consent_active(uuid, text)
  from public, anon, authenticated, service_role;

-- The account's own decisions, oldest first:
-- [{"purpose","granted","textVersion","scopeVersion","scope":[],"decidedAt"}]
create function public.consent_record(p_account uuid, p_decisions jsonb)
returns void language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := auth.uid();
begin
  if uid is null or not exists (
    select 1 from auth.users u where u.id = uid and u.is_anonymous = false
  ) then
    raise exception 'not_authenticated' using errcode = '28000';
  end if;
  -- The session changed to another account while the call was on its way.
  if p_account is distinct from uid then
    raise exception 'wrong_account' using errcode = '42501';
  end if;
  if p_decisions is null or jsonb_typeof(p_decisions) <> 'array'
     or jsonb_array_length(p_decisions) > 200 then
    raise exception 'invalid_consent' using errcode = '22023';
  end if;
  perform ai_gateway_private.consent_lock(uid);
  insert into ai_gateway_private.consent_decisions
    (user_id, purpose, granted, text_version, scope_version, scope, decided_at)
  select uid, d.v ->> 'purpose', (d.v ->> 'granted')::boolean, d.v ->> 'textVersion',
         (d.v ->> 'scopeVersion')::integer,
         array(select jsonb_array_elements_text(coalesce(d.v -> 'scope', '[]'::jsonb))),
         (d.v ->> 'decidedAt')::timestamptz
    from jsonb_array_elements(p_decisions) with ordinality as d(v, n)
   order by d.n
  on conflict (user_id, purpose, granted, decided_at) do nothing;
  -- One account cannot fill the table: the newest thousand stay.
  delete from ai_gateway_private.consent_decisions
   where user_id = uid and id <= (
     select o.id from ai_gateway_private.consent_decisions o
      where o.user_id = uid order by o.id desc offset 1000 limit 1);
  -- Taking external access back closes it here too, whatever the app reached.
  if not ai_gateway_private.consent_active(uid, 'external_access') then
    -- Tokens first, like mcp_revoke, so that the two never wait for each other.
    update mcp_private.tokens set revoked_at = now()
     where user_id = uid and revoked_at is null;
    delete from mcp_private.snapshots s using mcp_private.tokens t
     where s.token_id = t.token_id and t.user_id = uid;
  end if;
end;
$$;
revoke all on function public.consent_record(uuid, jsonb) from public, anon, service_role;
grant execute on function public.consent_record(uuid, jsonb) to authenticated;

create function public.ai_gateway_reserve_consented(
  p_user uuid, p_session uuid, p_request uuid, p_digest text, p_version uuid, p_task text,
  p_consent_version text, p_classes text[]
) returns jsonb language plpgsql security invoker set search_path = '' as $$
begin
  -- The lock makes a withdrawal wait for this transaction, or this one see it.
  -- An unknown or null class is in no record; no class at all is no question.
  perform 1 from ai_gateway_private.consents c
    where c.user_id = p_user and c.withdrawn_at is null
      and c.consent_version = p_consent_version
      and cardinality(p_classes) > 0 and p_classes <@ c.scope
    for share;
  if not found then return jsonb_build_object('outcome', 'consent_required'); end if;
  return public.ai_gateway_reserve(p_user, p_session, p_request, p_digest, p_version, p_task);
end;
$$;
revoke all on function public.ai_gateway_reserve_consented(uuid,uuid,uuid,text,uuid,text,text,text[])
  from public, anon, authenticated;
grant execute on function public.ai_gateway_reserve_consented(uuid,uuid,uuid,text,uuid,text,text,text[])
  to service_role;

-- Bodies copied from 20261102000000; only the consent checks are new.
create or replace function public.mcp_register(
  p_token_id text, p_key_sha256 text, p_categories text[], p_label text,
  p_expires_at timestamptz, p_nonce text, p_ciphertext text
) returns void language plpgsql security definer set search_path = '' as $$
declare uid uuid := auth.uid();
begin
  if uid is null then raise exception 'not_authenticated' using errcode = '28000'; end if;
  perform ai_gateway_private.consent_lock(uid);
  if not ai_gateway_private.consent_active(uid, 'external_access') then
    raise exception 'consent_required' using errcode = 'P0001';
  end if;
  if (select count(*) from mcp_private.tokens
      where user_id = uid and revoked_at is null and expires_at > now()) >= 5 then
    raise exception 'too_many_tokens' using errcode = 'P0001';
  end if;
  insert into mcp_private.tokens(token_id, user_id, key_sha256, categories, label, expires_at)
  values (p_token_id, uid, p_key_sha256, p_categories, p_label, p_expires_at);
  insert into mcp_private.snapshots(token_id, nonce, ciphertext, byte_size)
  values (p_token_id, p_nonce, p_ciphertext, octet_length(p_ciphertext));
end $$;

create or replace function public.mcp_refresh(
  p_token_id text, p_categories text[], p_nonce text, p_ciphertext text
) returns void language plpgsql security definer set search_path = '' as $$
declare t mcp_private.tokens%rowtype;
begin
  -- Before the row lock, in the same order as consent_record.
  perform ai_gateway_private.consent_lock(auth.uid());
  select * into t from mcp_private.tokens
    where token_id = p_token_id and user_id = auth.uid() for update;
  if not found or t.revoked_at is not null or t.expires_at <= now() then
    raise exception 'token_inactive' using errcode = 'P0001';
  end if;
  if not (p_categories <@ t.categories) then
    raise exception 'scope_can_only_shrink' using errcode = 'P0001';
  end if;
  if cardinality(p_categories) = 0 then
    update mcp_private.tokens set revoked_at = now() where token_id = p_token_id;
    delete from mcp_private.snapshots where token_id = p_token_id;
    return;
  end if;
  if not ai_gateway_private.consent_active(t.user_id, 'external_access') then
    raise exception 'consent_required' using errcode = 'P0001';
  end if;
  update mcp_private.tokens set categories = p_categories where token_id = p_token_id;
  insert into mcp_private.snapshots(token_id, nonce, ciphertext, byte_size, updated_at)
  values (p_token_id, p_nonce, p_ciphertext, octet_length(p_ciphertext), now())
  on conflict (token_id) do update set nonce = excluded.nonce,
    ciphertext = excluded.ciphertext, byte_size = excluded.byte_size, updated_at = now();
end $$;

create or replace function public.mcp_resolve(p_token_id text)
returns jsonb language sql security definer set search_path = '' as $$
  select jsonb_build_object(
    'keySha256', t.key_sha256,
    'categories', to_jsonb(t.categories),
    'nonce', s.nonce,
    'ciphertext', s.ciphertext,
    'recentCalls', (select count(*) from mcp_private.access_log l
                     where l.token_id = t.token_id and l.at > now() - interval '1 minute'))
  from mcp_private.tokens t join mcp_private.snapshots s using (token_id)
  where t.token_id = p_token_id and t.revoked_at is null and t.expires_at > now()
    and ai_gateway_private.consent_active(t.user_id, 'external_access');
$$;
