-- Way back of 20261224705000_mcp_client_lookup.sql. Nothing was stored by it;
-- without it the approval screen of the app refuses every request.
drop function if exists public.mcp_client_lookup(text, text);
