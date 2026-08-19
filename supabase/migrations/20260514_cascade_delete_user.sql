-- 20260514_cascade_delete_user.sql
-- KVKK / GDPR + App Store 5.1.1(v): kullanıcı silme zincirini sağlamlaştır.
-- Her user_id FK'sini ON DELETE CASCADE'e bağlar. delete-account edge function
-- auth.admin.deleteUser() çağırınca tüm user verisi otomatik silinir.
--
-- Idempotent — birden fazla kez çalıştırılabilir.

-- ============================================================
-- 1. user_profiles → auth.users
-- ============================================================
DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'user_profiles'
  ) THEN
    ALTER TABLE public.user_profiles
      DROP CONSTRAINT IF EXISTS user_profiles_user_id_fkey;
    ALTER TABLE public.user_profiles
      ADD CONSTRAINT user_profiles_user_id_fkey
      FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
  END IF;
END $$;

-- ============================================================
-- 2. trackers → auth.users
-- ============================================================
DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'trackers'
  ) THEN
    ALTER TABLE public.trackers
      DROP CONSTRAINT IF EXISTS trackers_user_id_fkey;
    ALTER TABLE public.trackers
      ADD CONSTRAINT trackers_user_id_fkey
      FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
  END IF;
END $$;

-- ============================================================
-- 3. tracker_entries → trackers (CASCADE) + user_id güvenlik için
-- ============================================================
DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'tracker_entries'
  ) THEN
    -- tracker_id FK'sini cascade'e bağla
    ALTER TABLE public.tracker_entries
      DROP CONSTRAINT IF EXISTS tracker_entries_tracker_id_fkey;
    ALTER TABLE public.tracker_entries
      ADD CONSTRAINT tracker_entries_tracker_id_fkey
      FOREIGN KEY (tracker_id) REFERENCES public.trackers(id) ON DELETE CASCADE;
    -- user_id FK'sini cascade'e bağla
    ALTER TABLE public.tracker_entries
      DROP CONSTRAINT IF EXISTS tracker_entries_user_id_fkey;
    ALTER TABLE public.tracker_entries
      ADD CONSTRAINT tracker_entries_user_id_fkey
      FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
  END IF;
END $$;

-- ============================================================
-- 4. households → owner_id CASCADE
--
-- Found 2026-08-19 (LIFEOS-P0-02, first-ever local `supabase db reset`):
-- this block referenced a column `owner_user_id` that has never existed —
-- 20260512_households.sql's actual column (with its own inline
-- `REFERENCES auth.users(id) ON DELETE CASCADE`) is `owner_id`. Since this
-- statement would fail identically wherever it actually ran, it's very
-- unlikely to have ever successfully applied anywhere before now; fixed
-- to the real column name. The FK it re-adds is already redundant with
-- 20260512's inline REFERENCES (same ON DELETE CASCADE) — kept for
-- parity with this file's pattern for every other table, now that it
-- can actually run.
-- ============================================================
DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'households'
  ) THEN
    ALTER TABLE public.households
      DROP CONSTRAINT IF EXISTS households_owner_id_fkey;
    ALTER TABLE public.households
      ADD CONSTRAINT households_owner_id_fkey
      FOREIGN KEY (owner_id) REFERENCES auth.users(id) ON DELETE CASCADE;
  END IF;
END $$;

-- ============================================================
-- 5. household_members → household + user CASCADE
-- ============================================================
DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'household_members'
  ) THEN
    ALTER TABLE public.household_members
      DROP CONSTRAINT IF EXISTS household_members_household_id_fkey;
    ALTER TABLE public.household_members
      ADD CONSTRAINT household_members_household_id_fkey
      FOREIGN KEY (household_id) REFERENCES public.households(id) ON DELETE CASCADE;
    ALTER TABLE public.household_members
      DROP CONSTRAINT IF EXISTS household_members_user_id_fkey;
    ALTER TABLE public.household_members
      ADD CONSTRAINT household_members_user_id_fkey
      FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
  END IF;
END $$;

-- ============================================================
-- 6. household_invitations → household CASCADE
-- ============================================================
DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM information_schema.tables
    WHERE table_schema = 'public' AND table_name = 'household_invitations'
  ) THEN
    ALTER TABLE public.household_invitations
      DROP CONSTRAINT IF EXISTS household_invitations_household_id_fkey;
    ALTER TABLE public.household_invitations
      ADD CONSTRAINT household_invitations_household_id_fkey
      FOREIGN KEY (household_id) REFERENCES public.households(id) ON DELETE CASCADE;
  END IF;
END $$;

-- ============================================================
-- 7. Diğer kullanıcı tabloları (varsa)
-- ============================================================
DO $$
DECLARE
  t TEXT;
  tables_with_user_id TEXT[] := ARRAY[
    'weekly_insights',
    'ai_memory_facts',
    'subscriptions',
    'device_health_kit',
    'mood_records',
    'workout_logs'
  ];
BEGIN
  FOREACH t IN ARRAY tables_with_user_id
  LOOP
    IF EXISTS (
      SELECT 1 FROM information_schema.tables
      WHERE table_schema = 'public' AND table_name = t
    ) THEN
      EXECUTE format('
        ALTER TABLE public.%I
          DROP CONSTRAINT IF EXISTS %I_user_id_fkey;
        ALTER TABLE public.%I
          ADD CONSTRAINT %I_user_id_fkey
          FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
      ', t, t, t, t);
    END IF;
  END LOOP;
END $$;

COMMENT ON SCHEMA public IS
  'LifeOS — Cascade delete chain updated 2026-05-14 for App Store 5.1.1(v) compliance.';
