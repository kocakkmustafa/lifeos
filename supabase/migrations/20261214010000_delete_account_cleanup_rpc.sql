-- LIFE-192: delete-account user-data cleanup behind one narrow SECURITY DEFINER
-- RPC instead of table DML held by the service_role key.
--
-- Why definer: until now the delete-account Edge Function reached the eleven
-- user-data tables through service_role table grants (DELETE on each, UPDATE of
-- household_invitations.consumed_by). With this function the key only needs
-- EXECUTE on ONE entry point whose body is a fixed list of eleven statements;
-- the per-table DML grants for the function are no longer its authority (the
-- grants themselves are removed in a later, separately verified slice).
--
-- Security shape:
--   * Owner is the migration role (postgres); the body runs as the owner and
--     bypasses RLS. That is why the body is a closed `case` over literal step
--     labels: no dynamic SQL, every name schema-qualified, search_path pinned
--     to the empty string.
--   * Only service_role may call it. Supabase's default ACL grants EXECUTE on
--     new public functions to anon/authenticated, so it is revoked explicitly
--     (same pattern as mcp_resolve / mcp_log).
--   * Unknown step or null user is an error (22023), never a silent no-op.
--   * The step list mirrors cleanupSteps in
--     supabase/functions/delete-account/deletion_contract.ts one to one
--     (labels, tables, columns, operations); deletion_cleanup_rpc_test.ts in
--     that directory is the guard that fails when the two drift.
--   * A per-function database role is NOT part of this slice (YENI-50).

create function public.delete_account_cleanup_step(p_user uuid, p_step text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if p_user is null then
    raise exception 'delete_account_cleanup_step: user is required'
      using errcode = '22023';
  end if;

  case p_step
    -- consumed_by has an auth.users FK without ON DELETE CASCADE: keep the
    -- other household's consumed invitation, only sever this user's link.
    when 'invitation-consumer' then
      update public.household_invitations set consumed_by = null
       where consumed_by = p_user;
    when 'invitation-inviter' then
      delete from public.household_invitations where invited_by = p_user;
    when 'household-membership' then
      delete from public.household_members where user_id = p_user;
    when 'owned-household' then
      delete from public.households where owner_id = p_user;
    when 'tracker-entries' then
      delete from public.tracker_entries where user_id = p_user;
    when 'trackers' then
      delete from public.trackers where user_id = p_user;
    when 'profile' then
      delete from public.user_profiles where user_id = p_user;
    when 'weekly-insights' then
      delete from public.weekly_insights where user_id = p_user;
    when 'ai-memory' then
      delete from public.ai_memory_facts where user_id = p_user;
    when 'subscriptions' then
      delete from public.subscriptions where user_id = p_user;
    when 'device-health-kit' then
      delete from public.device_health_kit where user_id = p_user;
    else
      raise exception 'delete_account_cleanup_step: unknown step'
        using errcode = '22023';
  end case;
end;
$$;

revoke all on function public.delete_account_cleanup_step(uuid, text) from public, anon, authenticated;
grant execute on function public.delete_account_cleanup_step(uuid, text) to service_role;
