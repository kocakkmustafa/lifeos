-- MVP RLS + schema hardening for trackers and tracker_entries
-- Safe to run multiple times.

-- Ensure required columns/defaults
ALTER TABLE public.trackers
  ALTER COLUMN user_id SET DEFAULT auth.uid();

ALTER TABLE public.tracker_entries
  ALTER COLUMN user_id SET DEFAULT auth.uid();

-- Ensure NOT NULL constraints
ALTER TABLE public.trackers
  ALTER COLUMN user_id SET NOT NULL;

ALTER TABLE public.tracker_entries
  ALTER COLUMN user_id SET NOT NULL,
  ALTER COLUMN occurred_at SET NOT NULL;

-- Add generated entry_date if missing
--
-- Found 2026-08-19 (LIFEOS-P0-02, first-ever local `supabase db reset` for
-- this project): `occurred_at::date` is not accepted here — Postgres
-- rejects a GENERATED column expression that isn't provably IMMUTABLE, and
-- casting a timestamptz to date implicitly depends on the session TimeZone
-- GUC. `AT TIME ZONE 'UTC'` pins that away. This branch is dead on the
-- real remote project (entry_date already exists there, created before
-- migrations were adopted — see 20260101_baseline_trackers_schema.sql's
-- header for the same story) so this fix has zero remote effect; it only
-- unblocks a from-scratch local install, which had apparently never been
-- exercised before this session.
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'tracker_entries'
      AND column_name = 'entry_date'
  ) THEN
    ALTER TABLE public.tracker_entries
      ADD COLUMN entry_date date
      GENERATED ALWAYS AS ((occurred_at AT TIME ZONE 'UTC')::date) STORED;
  END IF;
END $$;

-- Enable RLS
ALTER TABLE public.trackers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.tracker_entries ENABLE ROW LEVEL SECURITY;

-- Policies for trackers
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'trackers'
      AND policyname = 'trackers_select_own'
  ) THEN
    CREATE POLICY trackers_select_own
      ON public.trackers
      FOR SELECT
      USING (auth.uid() = user_id);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'trackers'
      AND policyname = 'trackers_insert_own'
  ) THEN
    CREATE POLICY trackers_insert_own
      ON public.trackers
      FOR INSERT
      WITH CHECK (auth.uid() = user_id);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'trackers'
      AND policyname = 'trackers_update_own'
  ) THEN
    CREATE POLICY trackers_update_own
      ON public.trackers
      FOR UPDATE
      USING (auth.uid() = user_id)
      WITH CHECK (auth.uid() = user_id);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'trackers'
      AND policyname = 'trackers_delete_own'
  ) THEN
    CREATE POLICY trackers_delete_own
      ON public.trackers
      FOR DELETE
      USING (auth.uid() = user_id);
  END IF;
END $$;

-- Policies for tracker_entries
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'tracker_entries'
      AND policyname = 'tracker_entries_select_own'
  ) THEN
    CREATE POLICY tracker_entries_select_own
      ON public.tracker_entries
      FOR SELECT
      USING (auth.uid() = user_id);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'tracker_entries'
      AND policyname = 'tracker_entries_insert_own'
  ) THEN
    CREATE POLICY tracker_entries_insert_own
      ON public.tracker_entries
      FOR INSERT
      WITH CHECK (auth.uid() = user_id);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'tracker_entries'
      AND policyname = 'tracker_entries_update_own'
  ) THEN
    CREATE POLICY tracker_entries_update_own
      ON public.tracker_entries
      FOR UPDATE
      USING (auth.uid() = user_id)
      WITH CHECK (auth.uid() = user_id);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'tracker_entries'
      AND policyname = 'tracker_entries_delete_own'
  ) THEN
    CREATE POLICY tracker_entries_delete_own
      ON public.tracker_entries
      FOR DELETE
      USING (auth.uid() = user_id);
  END IF;
END $$;

-- Indexes
CREATE INDEX IF NOT EXISTS idx_trackers_user_id
  ON public.trackers (user_id);

CREATE INDEX IF NOT EXISTS idx_tracker_entries_user_id
  ON public.tracker_entries (user_id);

CREATE INDEX IF NOT EXISTS idx_tracker_entries_tracker_id_occurred_at_desc
  ON public.tracker_entries (tracker_id, occurred_at DESC);

-- why: align policy semantics + keep migration idempotent
