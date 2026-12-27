-- L2-175: the approval screen says who receives the data, not only a name.
-- Way back: supabase/rollbacks/20261224910000_mcp_client_facts.sql
--
-- A client now carries the country it is in, the address of its own terms and
-- what those terms say about training on what it reads. mcp_client_facts takes
-- the place of mcp_client_lookup and answers with all of it: under the same
-- conditions as before (signed-in account, current consent for external access,
-- client entered and not switched off, return address compared as a whole), and
-- only when every part is filled in; otherwise the same null for every reason.
-- A client that is switched on must have all three, so an approval, an exchange
-- and a read (all of them ask for a client that is not switched off) hold it
-- too, not only the screen. One entered before without them is switched off
-- here; it is switched on again together with its facts.

alter table mcp_private.clients
  add column country text check (country ~ '^[A-Z]{2}$'),
  add column terms_url text check (
    char_length(terms_url) <= 500 and terms_url ~ '^https://[A-Za-z0-9.-]+(/[!-~]*)?$'),
  add column training text check (training in ('no', 'yes', 'choice'));

update mcp_private.clients set disabled_at = now() where disabled_at is null;

alter table mcp_private.clients add constraint clients_open_with_facts check (
  disabled_at is not null
  or (country is not null and terms_url is not null and training is not null));

comment on column mcp_private.clients.country is 'ISO 3166 alpha-2 code of the country the recipient is in';
comment on column mcp_private.clients.terms_url is 'the recipient''s own terms, read by a person when the client is entered';
comment on column mcp_private.clients.training is 'by those terms: trains on what it reads (yes), does not (no), or the person chooses there (choice)';

drop function public.mcp_client_lookup(text, text);

create function public.mcp_client_facts(p_client_id text, p_redirect_uri text)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  uid uuid := auth.uid();
  facts jsonb;
begin
  if uid is null then raise exception 'not_authenticated' using errcode = '28000'; end if;
  if not ai_gateway_private.consent_active(uid, 'external_access') then
    raise exception 'consent_required' using errcode = 'P0001';
  end if;
  if coalesce(p_client_id, '') !~ '^[A-Za-z0-9._-]{3,64}$'
     or char_length(coalesce(p_redirect_uri, '')) not between 1 and 500 then
    return null;
  end if;
  select jsonb_build_object('name', c.name, 'country', c.country,
                            'termsUrl', c.terms_url, 'training', c.training)
    into facts from mcp_private.clients c
   where c.client_id = p_client_id and c.disabled_at is null
     and p_redirect_uri = any (c.redirect_uris)
     and c.country is not null and c.terms_url is not null and c.training is not null;
  return facts;
end $$;

revoke all on function public.mcp_client_facts(text, text) from public, anon, authenticated, service_role;
grant execute on function public.mcp_client_facts(text, text) to authenticated;
