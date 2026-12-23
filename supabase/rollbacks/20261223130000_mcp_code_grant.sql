-- Way back of 20261223130000_mcp_code_grant.sql: run it, then put back the `mcp`
-- function that calls mcp_resolve(text). Every open access ends and the entered
-- clients are deleted. Bodies copied from 20261223030000.
update mcp_private.tokens set revoked_at = now() where revoked_at is null;
delete from mcp_private.snapshots;

drop function public.mcp_authorize(text,text,text,text[],text,text,text,text,text,text,text,text);
drop function public.mcp_redeem(text,text,text,text,text);
drop function public.mcp_resolve(text,text);
alter table mcp_private.tokens
  drop constraint tokens_open_needs_grant, drop constraint tokens_open_is_short,
  drop column client_id, drop column redirect_uri, drop column resource, drop column code_challenge,
  drop column code_sha256, drop column wrapped_key, drop column redeemed_at;
drop table mcp_private.clients;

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

revoke all on function public.mcp_register(text,text,text[],text,timestamptz,text,text)
  from public, anon, service_role;
revoke all on function public.mcp_resolve(text) from public, anon, authenticated;
grant execute on function public.mcp_register(text,text,text[],text,timestamptz,text,text) to authenticated;
grant execute on function public.mcp_resolve(text) to service_role;
