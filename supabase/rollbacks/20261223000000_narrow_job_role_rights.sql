-- Way back of 20261223000000_narrow_job_role_rights.sql: the rights it took, no
-- more. Rights only, no row changes. The last part gives the job role EXECUTE
-- on the four owner functions, as on a project where functions start open.
do $$
declare
  t record;
  privs text := 'truncate, references, trigger';
begin
  if current_setting('server_version_num')::int >= 170000 then
    privs := privs || ', maintain';
  end if;
  for t in
    select c.relname from pg_catalog.pg_class c
     where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'v', 'm', 'p', 'f')
       -- These four never had them.
       and c.relname not in ('admin_health_summary', 'sync_pairing_sessions', 'sync_recovery_wrappers',
                             'tracker_erasure_markers')
  loop
    execute format('grant %s on public.%I to service_role', privs, t.relname);
  end loop;
  execute format(
    'alter default privileges for role postgres in schema public grant %s on tables to service_role', privs);
end $$;

alter default privileges for role postgres in schema public
  grant update on sequences to anon, authenticated, service_role;

grant execute on function public.mcp_register(text,text,text[],text,timestamptz,text,text) to service_role;
grant execute on function public.mcp_refresh(text,text[],text,text) to service_role;
grant execute on function public.mcp_revoke(text) to service_role;
grant execute on function public.mcp_access_log(text) to service_role;
