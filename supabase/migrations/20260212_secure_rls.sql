-- Phase 4: Secure RLS policies for user_profiles table
-- Extends the existing RLS hardening from 20260131_mvp_trackers_rls.sql
-- Safe to run multiple times (idempotent).

-- ============================================================
-- 1. user_profiles: schema hardening
-- ============================================================

ALTER TABLE public.user_profiles
  ALTER COLUMN user_id SET DEFAULT auth.uid();

DO $$
BEGIN
  -- Add NOT NULL constraint if not already set
  IF EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'user_profiles'
      AND column_name = 'user_id'
      AND is_nullable = 'YES'
  ) THEN
    ALTER TABLE public.user_profiles
      ALTER COLUMN user_id SET NOT NULL;
  END IF;
END $$;

-- ============================================================
-- 2. Enable RLS
-- ============================================================

ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;

-- ============================================================
-- 3. Policies for user_profiles
-- ============================================================

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'user_profiles'
      AND policyname = 'user_profiles_select_own'
  ) THEN
    CREATE POLICY user_profiles_select_own
      ON public.user_profiles
      FOR SELECT
      USING (auth.uid() = user_id);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'user_profiles'
      AND policyname = 'user_profiles_insert_own'
  ) THEN
    CREATE POLICY user_profiles_insert_own
      ON public.user_profiles
      FOR INSERT
      WITH CHECK (auth.uid() = user_id);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'user_profiles'
      AND policyname = 'user_profiles_update_own'
  ) THEN
    CREATE POLICY user_profiles_update_own
      ON public.user_profiles
      FOR UPDATE
      USING (auth.uid() = user_id)
      WITH CHECK (auth.uid() = user_id);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'user_profiles'
      AND policyname = 'user_profiles_delete_own'
  ) THEN
    CREATE POLICY user_profiles_delete_own
      ON public.user_profiles
      FOR DELETE
      USING (auth.uid() = user_id);
  END IF;
END $$;

-- ============================================================
-- 4. Index
-- ============================================================

CREATE INDEX IF NOT EXISTS idx_user_profiles_user_id
  ON public.user_profiles (user_id);

-- ============================================================
-- 5. Verify existing policies on trackers & tracker_entries
--    (no-op if 20260131_mvp_trackers_rls.sql already ran)
-- ============================================================

ALTER TABLE public.trackers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tracker_entries ENABLE ROW LEVEL SECURITY;

-- why: complete RLS coverage for all user-facing tables
