-- L2-110 (LIFE-192 slice 4): the server functions share one database role, the
-- job role (service_role). It keeps only the table rights the code of the
-- functions, the caller-rights SQL functions and the health view still use.
-- The list per function, with the reason for the wide key, is
-- supabase/functions/_shared/authority.json.
--
-- ORDER: apply this AFTER the server functions of this repository are
-- deployed. Versions from before the narrow RPCs (migrations 20261214010000,
-- 20261216100000, 20261216400000, 20261216700000 and 20261216800000) read and
-- write these tables directly and would be refused.
--
-- Rights only: no row, column or function body changes.
-- Way back: supabase/rollbacks/20261223010000_narrow_server_function_rights.sql.

-- 1. Account deletion and the store webhooks go through owner-rights RPCs
--    (delete_account_cleanup_step, store_subscription_*, webhook_event_*). A
--    REVOKE on the table also takes the column rights of the same kind.
revoke all on
  public.ai_memory_facts, public.device_health_kit, public.household_invitations,
  public.household_members, public.households, public.subscriptions,
  public.tracker_entries, public.trackers, public.user_profiles,
  public.webhook_events, public.weekly_insights
  from service_role;

-- ai_gateway_reserve runs with the caller's rights and reads the plan.
grant select (user_id, tier, product_id, status, environment, expires_at, grace_period_expires_at)
  on public.subscriptions to service_role;

-- 2. Read only by the guard on tracker writes, which the job role no longer does.
revoke all on public.tracker_erasure_markers from service_role;

-- 3. The deletion receipt: a request is written once and completed once. The
--    job role cannot move a receipt to another account, change its key or its
--    times of request.
revoke all on public.account_deletion_receipts from service_role;
grant select (idempotency_key, user_id, completed_at, tables_processed, warnings)
  on public.account_deletion_receipts to service_role;
grant insert (idempotency_key, user_id) on public.account_deletion_receipts to service_role;
grant update (completed_at, tables_processed, warnings) on public.account_deletion_receipts to service_role;

-- 4. External access: mcp_resolve and mcp_log run with the owner's rights. The
--    job role reads the log for admin_health_summary. It cannot create a token,
--    widen or revive one, or change a log line. It may still read and delete
--    tokens and snapshots, for a clean-up of ended ones.
revoke insert, update, delete on mcp_private.access_log from service_role;
revoke all on sequence mcp_private.access_log_id_seq from service_role;
revoke insert, update on mcp_private.tokens, mcp_private.snapshots from service_role;

-- 5. The gateway's policy (on or off, prices, limits, budget) is set by the
--    database owner. The gateway reads it and locks its single row, and a row
--    lock asks for UPDATE on at least one column: `singleton`, which can hold
--    nothing but true (such an update still gives the policy a new version). The
--    single row of totals is counted in its three amounts by RPCs that run with
--    the caller's rights, so the role can set those, but never make or remove it.
revoke insert, update, delete on ai_gateway_private.policy from service_role;
grant update (singleton) on ai_gateway_private.policy to service_role;
revoke insert, update, delete on ai_gateway_private.totals from service_role;
grant update (held_nano_usd, spent_nano_usd, admission_stopped)
  on ai_gateway_private.totals to service_role;
