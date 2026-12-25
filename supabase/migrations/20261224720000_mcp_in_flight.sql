-- L2-169: a call answered after its access was taken back is refused.
-- Way back: supabase/rollbacks/20261224720000_mcp_in_flight.sql
--
-- The mcp function asks mcp_resolve once, at the start of a request, and then
-- opens the copy and builds the answer. A revocation, a withdrawn consent, a
-- narrowed scope or a disabled client that lands in between did not stop that
-- answer. mcp_recheck is asked again right before the answer leaves, under the
-- same conditions as mcp_resolve, and gives the areas the access has at that
-- moment: null when the access is closed. The answer is then built only from
-- those areas, or refused.
--
-- What was answered before the revocation was written stays answered: the
-- order is the moment of the last check.
--
-- Called only by the mcp function with its key (service_role); no client role.

create function public.mcp_recheck(p_token_id text, p_resource text)
returns jsonb language sql security definer set search_path = '' as $$
  select to_jsonb(t.categories)
  from mcp_private.tokens t
  join mcp_private.snapshots s using (token_id)
  join mcp_private.clients c on c.client_id = t.client_id and c.disabled_at is null
  where t.token_id = p_token_id and t.resource = p_resource
    and t.revoked_at is null and t.redeemed_at <= now() and t.expires_at > now()
    and ai_gateway_private.consent_active(t.user_id, 'external_access');
$$;

revoke all on function public.mcp_recheck(text,text) from public, anon, authenticated;
grant execute on function public.mcp_recheck(text,text) to service_role;
