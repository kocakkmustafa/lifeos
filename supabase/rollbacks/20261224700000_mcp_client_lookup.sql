-- Way back of 20261224700000_mcp_client_lookup.sql. Nothing was stored by it;
-- without it the approval screen of the app refuses every request.
drop function if exists public.mcp_client_lookup(text, text);
