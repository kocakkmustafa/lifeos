-- Way back of 20261223000000_narrow_job_role_rights.sql. Rights only, no row
-- changes. It restores the state of a project whose tables, sequences and
-- functions start open (the hosted default until 2026). On one that starts
-- closed it gives the job role and the defaults more than they had before:
-- there, compare with a dump of the rights taken before the migration.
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
       -- The tables and views that had them; a later one never did.
       and c.relname in (
         'account_deletion_receipts', 'ai_memory_facts', 'daily_snapshots', 'device_health_kit',
         'encrypted_sync_records', 'household_invitations', 'household_members', 'households',
         'subscriptions', 'tracker_entries', 'trackers', 'user_categories', 'user_entries',
         'user_profiles', 'v_subscribers_by_environment', 'v_tracker_daily_agg',
         'v_unattributed_purchases', 'v_webhook_dead_letters', 'webhook_events', 'weekly_insights')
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
