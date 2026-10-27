-- Projects created before Supabase's 2026-05-30 default still carry the legacy
-- table-wide Data API grants on every replayed public object. 20261020124346
-- only adds least-privilege grants, so on such a project the broad table-level
-- grants keep winning (authenticated can read subscriptions.raw_payload; RLS is
-- then the only layer). The 2026-10-30 cutover changes defaults for FUTURE
-- objects only and never removes them. Converge to the fresh-replay ACL that
-- fresh_schema_grant_contract.sql and rls_contract.sql prove.
-- On a fresh replay (automatic grants disabled) every REVOKE is a no-op.
-- Residual TRUNCATE/REFERENCES/TRIGGER are out of scope here, as in the
-- contract; they are identical on both replays.

-- Opt in now (the cutover's own statements), so later migrations behave the
-- same whether they land before or after 2026-10-30.
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  REVOKE SELECT, INSERT, UPDATE, DELETE ON TABLES FROM anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  REVOKE USAGE, SELECT ON SEQUENCES FROM anon, authenticated, service_role;

-- Dormant household/profile writers and server-only tables: no client grant.
REVOKE SELECT, INSERT, UPDATE, DELETE ON TABLE
  public.subscriptions, public.user_profiles, public.weekly_insights,
  public.ai_memory_facts, public.device_health_kit, public.daily_snapshots,
  public.households, public.household_members, public.household_invitations,
  public.v_tracker_daily_agg
  FROM authenticated;

-- Backend reaches these only through the delete-account steps (DELETE by owner
-- column), the store webhooks (subscriptions, webhook_events) and RPCs.
REVOKE SELECT, INSERT, UPDATE ON TABLE
  public.trackers, public.tracker_entries, public.user_profiles,
  public.weekly_insights, public.ai_memory_facts, public.device_health_kit,
  public.households, public.household_members, public.household_invitations
  FROM service_role;
REVOKE SELECT, INSERT, UPDATE, DELETE ON TABLE
  public.encrypted_sync_records, public.user_categories, public.user_entries,
  public.daily_snapshots, public.v_tracker_daily_agg,
  public.v_unattributed_purchases, public.v_webhook_dead_letters
  FROM service_role;
REVOKE DELETE ON TABLE public.account_deletion_receipts FROM service_role;

-- Trigger functions need no caller EXECUTE; the RPCs keep their declared roles
-- (erasure: authenticated; redrive: pg_cron as postgres).
REVOKE EXECUTE ON FUNCTION public.set_updated_at(),
  public.encrypted_sync_records_forbid_user_id_change(),
  public.subscriptions_reject_stale_notification()
  FROM anon, authenticated, service_role;
REVOKE EXECUTE ON FUNCTION public.lifeos_guard_erased_tracker_record() FROM anon;
REVOKE EXECUTE ON FUNCTION public.erase_tracker_records(uuid[], uuid[], uuid[]) FROM service_role;
REVOKE EXECUTE ON FUNCTION public.redrive_failed_subscription_writes(int, int) FROM service_role;

-- A table-level REVOKE also drops that privilege's column grants, so restate
-- the column grants of 20261020124346 (idempotent on a fresh replay).
GRANT SELECT (user_id, tier, status, expires_at, grace_period_expires_at,
  product_id, latest_transaction_id, original_transaction_id, last_notification_at)
  ON TABLE public.subscriptions TO authenticated;
GRANT SELECT (user_id) ON TABLE public.trackers TO service_role;
GRANT SELECT (user_id) ON TABLE public.tracker_entries TO service_role;
GRANT SELECT (user_id) ON TABLE public.user_profiles TO service_role;
GRANT SELECT (user_id) ON TABLE public.weekly_insights TO service_role;
GRANT SELECT (user_id) ON TABLE public.ai_memory_facts TO service_role;
GRANT SELECT (user_id) ON TABLE public.device_health_kit TO service_role;
GRANT SELECT (owner_id) ON TABLE public.households TO service_role;
GRANT SELECT (user_id) ON TABLE public.household_members TO service_role;
GRANT SELECT (consumed_by, invited_by), UPDATE (consumed_by)
  ON TABLE public.household_invitations TO service_role;
