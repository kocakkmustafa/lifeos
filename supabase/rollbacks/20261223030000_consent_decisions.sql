-- Way back of 20261223030000_consent_decisions.sql. First put the gateway
-- version back that calls ai_gateway_reserve; the new one answers 503 without
-- ai_gateway_reserve_consented. Deletes the recorded decisions: the devices
-- keep theirs and send them again after a new migration.
create or replace function public.mcp_register(
  p_token_id text, p_key_sha256 text, p_categories text[], p_label text,
  p_expires_at timestamptz, p_nonce text, p_ciphertext text
) returns void language plpgsql security definer set search_path = '' as $$
declare uid uuid := auth.uid();
begin
  if uid is null then raise exception 'not_authenticated' using errcode = '28000'; end if;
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
  where t.token_id = p_token_id and t.revoked_at is null and t.expires_at > now();
$$;

drop function public.ai_gateway_reserve_consented(uuid,uuid,uuid,text,uuid,text,text,text[]);
drop function public.consent_record(uuid, jsonb);
drop function ai_gateway_private.consent_lock(uuid);
drop function ai_gateway_private.consent_active(uuid, text);
drop function ai_gateway_private.consent_is_current(text, text, integer);
drop table ai_gateway_private.consent_decisions;
