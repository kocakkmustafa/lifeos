-- Candidate migration BODY. Owner must create the timestamped file with the
-- existing Supabase CLI after source freeze release, then copy this body.
-- No default privileges, schema-wide grants or anonymous grants are restored.
-- Existing owner policies remain the row authorization layer.

-- Keep client grants and RLS together as an idempotent, per-table contract.
ALTER TABLE public.trackers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tracker_entries ENABLE ROW LEVEL SECURITY;

-- Plain-sync reads full DTOs, inserts/upserts, replaces and deletes own rows.
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.trackers TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.tracker_entries TO authenticated;

ALTER TABLE public.subscriptions ENABLE ROW LEVEL SECURITY;

-- PremiumService.reconcileFromServer selects/filters/orders these columns.
-- Clients cannot read raw_payload or forge an entitlement by writing.
GRANT SELECT (user_id, tier, status, expires_at, grace_period_expires_at,
  product_id, latest_transaction_id, original_transaction_id, last_notification_at)
  ON TABLE public.subscriptions TO authenticated;

-- Store webhooks UPSERT subscriptions and maintain their dedup/audit ledger.
-- BYPASSRLS does not confer table privileges.
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.subscriptions TO service_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.webhook_events TO service_role;

-- delete-account uses DELETE ... WHERE <owner-column> = userId, with minimal
-- response. PostgreSQL additionally requires SELECT on the filter column.
-- It does not need a backend SELECT * or backend mutation of profile content.
GRANT SELECT (user_id) ON TABLE public.trackers TO service_role;
GRANT DELETE ON TABLE public.trackers TO service_role;
GRANT SELECT (user_id) ON TABLE public.tracker_entries TO service_role;
GRANT DELETE ON TABLE public.tracker_entries TO service_role;
GRANT SELECT (user_id) ON TABLE public.user_profiles TO service_role;
GRANT DELETE ON TABLE public.user_profiles TO service_role;
GRANT SELECT (user_id) ON TABLE public.weekly_insights TO service_role;
GRANT DELETE ON TABLE public.weekly_insights TO service_role;
GRANT SELECT (user_id) ON TABLE public.ai_memory_facts TO service_role;
GRANT DELETE ON TABLE public.ai_memory_facts TO service_role;
GRANT SELECT (user_id) ON TABLE public.device_health_kit TO service_role;
GRANT DELETE ON TABLE public.device_health_kit TO service_role;
GRANT SELECT (owner_id) ON TABLE public.households TO service_role;
GRANT DELETE ON TABLE public.households TO service_role;
GRANT SELECT (user_id) ON TABLE public.household_members TO service_role;
GRANT DELETE ON TABLE public.household_members TO service_role;
GRANT SELECT (consumed_by, invited_by), UPDATE (consumed_by)
  ON TABLE public.household_invitations TO service_role;
GRANT DELETE ON TABLE public.household_invitations TO service_role;

-- Every above table already has ENABLE ROW LEVEL SECURITY in the replay chain.
-- Existing tracker policies bind USING and WITH CHECK to auth.uid(); the
-- subscription policy permits only owner SELECT. The ledger has no policy.
-- Household/mobile profile writers are dormant: no client grants are added.
-- UUID defaults require no sequence privilege. No view or RPC is added to
-- the Data API; existing deliberate view/RPC ACLs must remain intact.
