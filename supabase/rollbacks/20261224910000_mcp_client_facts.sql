-- Way back of 20261224910000_mcp_client_facts.sql: the lookup by name comes
-- back as 20261224705000_mcp_client_lookup.sql made it. An app that asks for
-- the facts then refuses every request. The country, terms and training of the
-- entered clients are dropped with their columns; a client the migration
-- switched off stays off until somebody switches it on.
drop function if exists public.mcp_client_facts(text, text);

alter table mcp_private.clients
  drop constraint if exists clients_open_with_facts,
  drop column if exists country,
  drop column if exists terms_url,
  drop column if exists training;

create function public.mcp_client_lookup(p_client_id text, p_redirect_uri text)
returns text language plpgsql stable security definer set search_path = '' as $$
declare
  uid uuid := auth.uid();
  client_name text;
begin
  if uid is null then raise exception 'not_authenticated' using errcode = '28000'; end if;
  if not ai_gateway_private.consent_active(uid, 'external_access') then
    raise exception 'consent_required' using errcode = 'P0001';
  end if;
  if coalesce(p_client_id, '') !~ '^[A-Za-z0-9._-]{3,64}$'
     or char_length(coalesce(p_redirect_uri, '')) not between 1 and 500 then
    return null;
  end if;
  select c.name into client_name from mcp_private.clients c
   where c.client_id = p_client_id and c.disabled_at is null
     and p_redirect_uri = any (c.redirect_uris);
  return client_name;
end $$;

revoke all on function public.mcp_client_lookup(text, text) from public, anon, authenticated, service_role;
grant execute on function public.mcp_client_lookup(text, text) to authenticated;
