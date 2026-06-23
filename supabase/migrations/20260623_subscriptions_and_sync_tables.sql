-- 20260623_subscriptions_and_sync_tables.sql
--
-- ADDITIVE migration. Creates the tables the IAP webhooks + cloud-sync paths
-- assume but that were never migrated (be-03 / be-09):
--
--   * subscriptions       — written by apple-asn-v2 / google-rtdn (service role,
--                           bypasses RLS), read by the client (own rows only).
--   * webhook_events      — replay-dedup ledger for RTDN/ASN (be-10).
--   * user_profiles       — per-user profile / settings sync target.
--   * weekly_insights     — weekly AI insight sync target.
--   * ai_memory_facts     — on-device-brain memory facts sync target.
--   * device_health_kit   — health permission/device linkage sync target.
--   * daily_snapshots     — per-day aggregate snapshot sync target.
--
-- `households` / `household_members` / `household_invitations` already exist
-- (20260512_households.sql) so they are intentionally NOT recreated here.
--
-- Conventions mirror 20260512_households.sql:
--   * UUID PKs, auth.users FK ON DELETE CASCADE (keeps delete-account / 5.1.1v
--     working — see 20260514_cascade_delete_user.sql).
--   * RLS ON, users can only touch their own rows (user_id = auth.uid()).
--   * Edge functions use the service role and bypass RLS to write.
--
-- Idempotent — CREATE TABLE IF NOT EXISTS + guarded policy creation, safe to
-- re-run. APPLY = USER (do not auto-deploy).

-- ============================================================
-- 1. subscriptions  (be-03)
-- ============================================================
CREATE TABLE IF NOT EXISTS public.subscriptions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  store TEXT NOT NULL CHECK (store IN ('apple', 'google')),
  product_id TEXT NOT NULL,
  tier TEXT NOT NULL CHECK (tier IN ('free', 'plus', 'pro')),
  period TEXT NOT NULL CHECK (period IN ('monthly', 'yearly', 'lifetime')),
  status TEXT NOT NULL CHECK (status IN (
    'active', 'in_grace_period', 'on_hold', 'paused',
    'cancelled', 'expired', 'refunded', 'revoked'
  )),
  original_transaction_id TEXT NOT NULL,
  latest_transaction_id TEXT,
  environment TEXT CHECK (environment IN ('Sandbox', 'Production')),
  expires_at TIMESTAMPTZ,
  grace_period_expires_at TIMESTAMPTZ,
  auto_renew BOOLEAN NOT NULL DEFAULT true,
  last_notification_type TEXT,
  last_notification_subtype TEXT,
  last_notification_at TIMESTAMPTZ,
  raw_payload JSONB,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (store, original_transaction_id)
);

CREATE INDEX IF NOT EXISTS subscriptions_user_idx
  ON public.subscriptions(user_id);

ALTER TABLE public.subscriptions ENABLE ROW LEVEL SECURITY;

-- Users can read their own subscriptions. Writes are service-role only
-- (webhooks) and bypass RLS; there is intentionally no client INSERT/UPDATE
-- policy so the client can never forge an entitlement.
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public' AND tablename = 'subscriptions'
      AND policyname = 'subscriptions_self_select'
  ) THEN
    CREATE POLICY subscriptions_self_select ON public.subscriptions
      FOR SELECT USING (user_id = auth.uid());
  END IF;
END $$;

-- ============================================================
-- 2. webhook_events  (be-10 — replay dedup ledger)
-- ============================================================
CREATE TABLE IF NOT EXISTS public.webhook_events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  store TEXT NOT NULL CHECK (store IN ('apple', 'google')),
  event_id TEXT NOT NULL,
  received_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (store, event_id)
);

-- Service-role only — no user ever reads/writes this ledger. RLS ON with no
-- policy = deny-all to anon/authenticated; the service role bypasses it.
ALTER TABLE public.webhook_events ENABLE ROW LEVEL SECURITY;

-- ============================================================
-- 3. user_profiles  (be-09)
-- ============================================================
CREATE TABLE IF NOT EXISTS public.user_profiles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL UNIQUE REFERENCES auth.users(id) ON DELETE CASCADE,
  data JSONB NOT NULL DEFAULT '{}'::jsonb,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS user_profiles_user_idx
  ON public.user_profiles(user_id);

ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;

-- ============================================================
-- 4. weekly_insights  (be-09)
-- ============================================================
CREATE TABLE IF NOT EXISTS public.weekly_insights (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  week_start DATE,
  data JSONB NOT NULL DEFAULT '{}'::jsonb,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS weekly_insights_user_idx
  ON public.weekly_insights(user_id);

ALTER TABLE public.weekly_insights ENABLE ROW LEVEL SECURITY;

-- ============================================================
-- 5. ai_memory_facts  (be-09)
-- ============================================================
CREATE TABLE IF NOT EXISTS public.ai_memory_facts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  data JSONB NOT NULL DEFAULT '{}'::jsonb,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS ai_memory_facts_user_idx
  ON public.ai_memory_facts(user_id);

ALTER TABLE public.ai_memory_facts ENABLE ROW LEVEL SECURITY;

-- ============================================================
-- 6. device_health_kit  (be-09)
-- ============================================================
CREATE TABLE IF NOT EXISTS public.device_health_kit (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  data JSONB NOT NULL DEFAULT '{}'::jsonb,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS device_health_kit_user_idx
  ON public.device_health_kit(user_id);

ALTER TABLE public.device_health_kit ENABLE ROW LEVEL SECURITY;

-- ============================================================
-- 7. daily_snapshots  (be-09)
-- ============================================================
CREATE TABLE IF NOT EXISTS public.daily_snapshots (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  snapshot_date DATE,
  data JSONB NOT NULL DEFAULT '{}'::jsonb,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS daily_snapshots_user_idx
  ON public.daily_snapshots(user_id);

ALTER TABLE public.daily_snapshots ENABLE ROW LEVEL SECURITY;

-- ============================================================
-- 8. Self-only RLS policies for the sync tables.
--    Each user can fully manage ONLY their own rows. Generated via a loop so
--    the four CRUD policies stay consistent across tables. Guarded so re-runs
--    don't error on existing policies.
-- ============================================================
DO $$
DECLARE
  t TEXT;
  sync_tables TEXT[] := ARRAY[
    'user_profiles',
    'weekly_insights',
    'ai_memory_facts',
    'device_health_kit',
    'daily_snapshots'
  ];
BEGIN
  FOREACH t IN ARRAY sync_tables
  LOOP
    -- SELECT
    IF NOT EXISTS (
      SELECT 1 FROM pg_policies
      WHERE schemaname = 'public' AND tablename = t
        AND policyname = t || '_self_select'
    ) THEN
      EXECUTE format(
        'CREATE POLICY %I ON public.%I FOR SELECT USING (user_id = auth.uid());',
        t || '_self_select', t);
    END IF;

    -- INSERT
    IF NOT EXISTS (
      SELECT 1 FROM pg_policies
      WHERE schemaname = 'public' AND tablename = t
        AND policyname = t || '_self_insert'
    ) THEN
      EXECUTE format(
        'CREATE POLICY %I ON public.%I FOR INSERT WITH CHECK (user_id = auth.uid());',
        t || '_self_insert', t);
    END IF;

    -- UPDATE
    IF NOT EXISTS (
      SELECT 1 FROM pg_policies
      WHERE schemaname = 'public' AND tablename = t
        AND policyname = t || '_self_update'
    ) THEN
      EXECUTE format(
        'CREATE POLICY %I ON public.%I FOR UPDATE USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());',
        t || '_self_update', t);
    END IF;

    -- DELETE
    IF NOT EXISTS (
      SELECT 1 FROM pg_policies
      WHERE schemaname = 'public' AND tablename = t
        AND policyname = t || '_self_delete'
    ) THEN
      EXECUTE format(
        'CREATE POLICY %I ON public.%I FOR DELETE USING (user_id = auth.uid());',
        t || '_self_delete', t);
    END IF;
  END LOOP;
END $$;

COMMENT ON TABLE public.subscriptions IS
  'IAP entitlements — written by apple-asn-v2 / google-rtdn (service role). Added 2026-06-23 (be-03).';
COMMENT ON TABLE public.webhook_events IS
  'Replay-dedup ledger for store webhooks. Added 2026-06-23 (be-10).';
