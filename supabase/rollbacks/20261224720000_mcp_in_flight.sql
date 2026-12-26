-- Way back of 20261224720000_mcp_in_flight.sql. Deploy the mcp function of the
-- commit before first: the newer one asks mcp_recheck and, without it, refuses
-- every tool call (it fails closed).
drop function if exists public.mcp_recheck(text,text);
