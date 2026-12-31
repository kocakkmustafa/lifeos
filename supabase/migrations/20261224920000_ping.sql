-- A constant answer for a guest: a caller can tell that the database runs statements.
-- Additive; way back: supabase/rollbacks/20261224920000_ping.sql
--
-- It takes nothing, reads no table and says nothing about accounts, versions or load.
-- STABLE, because the API runs a function on a GET only when it cannot write. The caller's
-- own rights are enough. Closed to every role by name, then open to the guest role alone.
create function public.ping()
returns integer language sql stable security invoker set search_path = '' as $$
  select 1;
$$;
comment on function public.ping() is 'Answers 1.';
revoke all on function public.ping() from public, anon, authenticated, service_role;
grant execute on function public.ping() to anon;
