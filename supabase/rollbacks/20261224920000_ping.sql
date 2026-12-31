-- Way back of 20261224920000_ping.sql: the function goes, its right with it. Nothing else
-- depends on it. A caller outside gets no answer afterwards, so stop that caller first.
drop function if exists public.ping();
