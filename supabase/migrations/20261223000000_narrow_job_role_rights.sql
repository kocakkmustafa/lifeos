-- L2-107: rights nobody uses go, found by supabase/tests/final_rights_contract.sql.
--
-- 1. The job role (service_role) kept TRUNCATE, REFERENCES, TRIGGER and
--    MAINTAIN on every public table and view from the old GRANT ALL default.
--    20261027151040 took them from the client roles only. No server function,
--    job or test uses them, and TRUNCATE empties a table for all accounts at
--    once without asking a row rule. New tables no longer start with them.
-- 2. New sequences still started with UPDATE for the client roles and the job
--    role (20261027004714 took USAGE and SELECT). They start closed now.
-- 3. The four owner functions of external access answer only to a signed-in
--    account (auth.uid()). The job role has no account and does not call them;
--    where functions start open it could still execute them.
--
-- Rights only: no row, column or function body changes. Nothing that server
-- functions, old or new, read or write goes through these rights.
-- Way back: supabase/rollbacks/20261223000000_narrow_job_role_rights.sql.
do $$
declare
  t record;
  privs text := 'truncate, references, trigger';
begin
  -- MAINTAIN exists from Postgres 17.
  if current_setting('server_version_num')::int >= 170000 then
    privs := privs || ', maintain';
  end if;
  for t in
    select c.relname from pg_catalog.pg_class c
     where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'v', 'm', 'p', 'f')
  loop
    execute format('revoke %s on public.%I from service_role', privs, t.relname);
  end loop;
  execute format(
    'alter default privileges for role postgres in schema public revoke %s on tables from service_role', privs);
end $$;

alter default privileges for role postgres in schema public
  revoke all on sequences from anon, authenticated, service_role;

revoke execute on function public.mcp_register(text,text,text[],text,timestamptz,text,text) from service_role;
revoke execute on function public.mcp_refresh(text,text[],text,text) from service_role;
revoke execute on function public.mcp_revoke(text) from service_role;
revoke execute on function public.mcp_access_log(text) from service_role;
