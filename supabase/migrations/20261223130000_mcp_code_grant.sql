-- L2-166: external access only through an OAuth 2.1 code grant (public client,
-- PKCE). Way back: supabase/rollbacks/20261223130000_mcp_code_grant.sql
--
-- 1. mcp_private.clients: who may ask at all, with the exact return addresses.
--    Empty until a client is entered, so nobody can connect. No client secret.
-- 2. mcp_authorize replaces mcp_register: the owner's approval names client,
--    return address, target and the S256 challenge and is good for one code.
--    The app makes the code and the key of the snapshot; only the digest of
--    the code comes here, and the key only sealed with the code.
-- 3. mcp_redeem: the code gives the token once, and the 15 minutes begin. A
--    second try with the code ends the access it gave.
-- 4. mcp_resolve asks for the target too, and answers only for a redeemed code
--    of a client that is still allowed.
-- A token written before this has no grant. It is closed, and no open row can
-- exist without a grant any more.

create table mcp_private.clients (
  client_id text primary key check (client_id ~ '^[A-Za-z0-9._-]{3,64}$'),
  name text not null check (char_length(name) between 1 and 60),
  -- Compared as a whole. https, or http to the caller's own machine.
  redirect_uris text[] not null check (
    array_to_string(redirect_uris, ' ') ~ '^[ -~]+$' and
    cardinality(redirect_uris) between 1 and 10
    and array_position(redirect_uris, null) is null
    and array_to_string(redirect_uris, ' ') ~
      '^(https://[A-Za-z0-9.-]+(:[0-9]+)?|http://127\.0\.0\.1:[0-9]+)/[^ #*\\]*( (https://[A-Za-z0-9.-]+(:[0-9]+)?|http://127\.0\.0\.1:[0-9]+)/[^ #*\\]*)*$'),
  disabled_at timestamptz,
  created_at timestamptz not null default now()
);
alter table mcp_private.clients enable row level security;
revoke all on mcp_private.clients from public, anon, authenticated, service_role;

-- First, because it locks the table until the end: nobody writes in between.
alter table mcp_private.tokens
  add column client_id text references mcp_private.clients(client_id),
  add column redirect_uri text check (char_length(redirect_uri) <= 500),
  add column resource text check (resource ~ '^https://[^ #]+$' and char_length(resource) <= 300),
  add column code_challenge text check (code_challenge ~ '^[A-Za-z0-9_-]{43}$'),
  add column code_sha256 text unique check (code_sha256 ~ '^[0-9a-f]{64}$'),
  -- base64 of 12 bytes nonce, 32 bytes key and 16 bytes tag; gone once redeemed.
  add column wrapped_key text check (wrapped_key ~ '^[A-Za-z0-9+/]{80}$'),
  add column redeemed_at timestamptz;

update mcp_private.tokens set revoked_at = now() where revoked_at is null;
delete from mcp_private.snapshots;

alter table mcp_private.tokens
  add constraint tokens_open_needs_grant check (
    revoked_at is not null
    or (client_id is not null and redirect_uri is not null and resource is not null
        and code_challenge is not null and code_sha256 is not null
        and (wrapped_key is null) = (redeemed_at is not null))),
  -- Five minutes for the code and fifteen for the token.
  add constraint tokens_open_is_short check (
    revoked_at is not null or expires_at <= created_at + interval '20 minutes');

-- What an account may store. Asked before the write: a broken CHECK would put the
-- whole row into the database's log.
create function mcp_private.copy_is_valid(p_categories text[], p_nonce text, p_ciphertext text)
returns boolean language sql immutable set search_path = '' as $$
  select coalesce(cardinality(p_categories) between 1 and 5
    and p_categories <@ array['health','finance','relationships','education','life']
    and char_length(p_nonce) between 16 and 32
    and octet_length(p_ciphertext) between 1 and 2000000, false);
$$;
revoke all on function mcp_private.copy_is_valid(text[], text, text)
  from public, anon, authenticated, service_role;

drop function public.mcp_register(text,text,text[],text,timestamptz,text,text);
drop function public.mcp_resolve(text);

-- Called by the owner's app after the approval. Every wrong part of the request
-- gets the same answer.
create function public.mcp_authorize(
  p_client_id text, p_redirect_uri text, p_resource text, p_categories text[],
  p_code_challenge text, p_challenge_method text, p_code_sha256 text,
  p_token_id text, p_key_sha256 text, p_wrapped_key text, p_nonce text, p_ciphertext text
) returns void language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := auth.uid();
  client_name text;
begin
  if uid is null then raise exception 'not_authenticated' using errcode = '28000'; end if;
  perform ai_gateway_private.consent_lock(uid);
  if not ai_gateway_private.consent_active(uid, 'external_access') then
    raise exception 'consent_required' using errcode = 'P0001';
  end if;
  select c.name into client_name from mcp_private.clients c
   where c.client_id = p_client_id and c.disabled_at is null
     and p_redirect_uri = any (c.redirect_uris);
  if not found
     or p_challenge_method is distinct from 'S256'
     or coalesce(p_code_challenge, '') !~ '^[A-Za-z0-9_-]{43}$'
     or coalesce(p_resource, '') !~ '^https://[^ #]+$' or char_length(p_resource) > 300
     or char_length(p_redirect_uri) > 500
     or coalesce(p_code_sha256, '') !~ '^[0-9a-f]{64}$'
     or coalesce(p_token_id, '') !~ '^[0-9a-f]{32}$'
     or coalesce(p_key_sha256, '') !~ '^[0-9a-f]{64}$'
     or coalesce(p_wrapped_key, '') !~ '^[A-Za-z0-9+/]{80}$'
     or not mcp_private.copy_is_valid(p_categories, p_nonce, p_ciphertext) then
    raise exception 'invalid_request' using errcode = 'P0001';
  end if;
  if (select count(*) from mcp_private.tokens
      where user_id = uid and revoked_at is null and expires_at > now()) >= 5 then
    raise exception 'too_many_tokens' using errcode = 'P0001';
  end if;
  insert into mcp_private.tokens(token_id, user_id, key_sha256, categories, label, expires_at,
    client_id, redirect_uri, resource, code_challenge, code_sha256, wrapped_key)
  values (p_token_id, uid, p_key_sha256, p_categories, client_name, now() + interval '5 minutes',
    p_client_id, p_redirect_uri, p_resource, p_code_challenge, p_code_sha256, p_wrapped_key);
  insert into mcp_private.snapshots(token_id, nonce, ciphertext, byte_size)
  values (p_token_id, p_nonce, p_ciphertext, octet_length(p_ciphertext));
  -- What ran out is of no more use to anybody: the copy goes, and a key never fetched.
  -- Last: the insert holds the account's row, so a deletion of the account cannot cross.
  update mcp_private.tokens set revoked_at = coalesce(revoked_at, now()), wrapped_key = null
   where user_id = uid and wrapped_key is not null and (revoked_at is not null or expires_at <= now());
  delete from mcp_private.snapshots s using mcp_private.tokens t
   where s.token_id = t.token_id and t.user_id = uid and t.expires_at <= now();
end $$;

-- As before, and what cannot be stored is refused before the write.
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
  if not mcp_private.copy_is_valid(p_categories, p_nonce, p_ciphertext) then
    raise exception 'invalid_request' using errcode = 'P0001';
  end if;
  update mcp_private.tokens set categories = p_categories where token_id = p_token_id;
  insert into mcp_private.snapshots(token_id, nonce, ciphertext, byte_size, updated_at)
  values (p_token_id, p_nonce, p_ciphertext, octet_length(p_ciphertext), now())
  on conflict (token_id) do update set nonce = excluded.nonce,
    ciphertext = excluded.ciphertext, byte_size = excluded.byte_size, updated_at = now();
end $$;

-- Null for every refusal: the caller learns nothing about the reason.
create function public.mcp_redeem(
  p_code_sha256 text, p_client_id text, p_redirect_uri text, p_resource text, p_code_challenge text
) returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  owner uuid;
  t mcp_private.tokens%rowtype;
begin
  select user_id into owner from mcp_private.tokens where code_sha256 = p_code_sha256;
  if not found then return null; end if;
  -- Before the row lock, in the same order as consent_record.
  perform ai_gateway_private.consent_lock(owner);
  select * into t from mcp_private.tokens where code_sha256 = p_code_sha256 for update;
  if not found then return null; end if;
  if t.redeemed_at is not null then
    -- Two parties hold the code: neither keeps the access.
    update mcp_private.tokens set revoked_at = coalesce(revoked_at, now()) where token_id = t.token_id;
    delete from mcp_private.snapshots where token_id = t.token_id;
    return null;
  end if;
  if t.revoked_at is not null or t.expires_at <= now()
     or t.client_id is distinct from p_client_id
     or t.redirect_uri is distinct from p_redirect_uri
     or t.resource is distinct from p_resource
     or t.code_challenge is distinct from p_code_challenge
     or not ai_gateway_private.consent_active(owner, 'external_access')
     or not exists (select 1 from mcp_private.clients c
                     where c.client_id = t.client_id and c.disabled_at is null) then
    return null;
  end if;
  update mcp_private.tokens
     set redeemed_at = now(), expires_at = now() + interval '15 minutes', wrapped_key = null
   where token_id = t.token_id;
  return jsonb_build_object('tokenId', t.token_id, 'wrappedKey', t.wrapped_key,
    'categories', to_jsonb(t.categories), 'expiresIn', 900);
end $$;

create function public.mcp_resolve(p_token_id text, p_resource text)
returns jsonb language sql security definer set search_path = '' as $$
  select jsonb_build_object(
    'keySha256', t.key_sha256,
    'categories', to_jsonb(t.categories),
    'nonce', s.nonce,
    'ciphertext', s.ciphertext,
    'recentCalls', (select count(*) from mcp_private.access_log l
                     where l.token_id = t.token_id and l.at > now() - interval '1 minute'))
  from mcp_private.tokens t
  join mcp_private.snapshots s using (token_id)
  join mcp_private.clients c on c.client_id = t.client_id and c.disabled_at is null
  where t.token_id = p_token_id and t.resource = p_resource
    and t.revoked_at is null and t.redeemed_at <= now() and t.expires_at > now()
    and ai_gateway_private.consent_active(t.user_id, 'external_access');
$$;

revoke all on function public.mcp_authorize(text,text,text,text[],text,text,text,text,text,text,text,text)
  from public, anon, service_role;
revoke all on function public.mcp_redeem(text,text,text,text,text) from public, anon, authenticated;
revoke all on function public.mcp_resolve(text,text) from public, anon, authenticated;
grant execute on function public.mcp_authorize(text,text,text,text[],text,text,text,text,text,text,text,text)
  to authenticated;
grant execute on function public.mcp_redeem(text,text,text,text,text) to service_role;
grant execute on function public.mcp_resolve(text,text) to service_role;
