-- Way back of 20261223010000_narrow_server_function_rights.sql: the rights it
-- took, no more. Rights only, no row changes. Needed before an older version of
-- a server function, one that writes these tables directly, is deployed again.
grant select, insert, update, delete on public.subscriptions, public.webhook_events to service_role;

grant delete on
  public.ai_memory_facts, public.device_health_kit, public.household_invitations,
  public.household_members, public.households, public.tracker_entries, public.trackers,
  public.user_profiles, public.weekly_insights
  to service_role;
grant select (user_id) on
  public.ai_memory_facts, public.device_health_kit, public.household_members,
  public.tracker_entries, public.trackers, public.user_profiles, public.weekly_insights
  to service_role;
grant select (owner_id) on public.households to service_role;
grant select (consumed_by, invited_by), update (consumed_by) on public.household_invitations to service_role;

grant select on public.tracker_erasure_markers to service_role;

revoke all on public.account_deletion_receipts from service_role;
grant select, insert, update on public.account_deletion_receipts to service_role;

grant insert, update, delete on mcp_private.access_log to service_role;
grant usage on sequence mcp_private.access_log_id_seq to service_role;
grant insert, update on mcp_private.tokens, mcp_private.snapshots to service_role;

revoke update (singleton) on ai_gateway_private.policy from service_role;
grant insert, update, delete on ai_gateway_private.policy to service_role;
revoke update on ai_gateway_private.totals from service_role;
grant insert, update, delete on ai_gateway_private.totals to service_role;
