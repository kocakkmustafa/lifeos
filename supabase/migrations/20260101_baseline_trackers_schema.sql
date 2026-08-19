-- 20260101_baseline_trackers_schema.sql
--
-- RECONSTRUCTED BASELINE — not a literal historical record.
--
-- Found while testing LIFEOS-P0-02's new migration via `supabase db reset`:
-- the earliest existing migration, 20260131_mvp_trackers_rls.sql, ALTERs
-- `public.trackers` / `public.tracker_entries` as if they already exist,
-- but no migration file anywhere creates them. On the REAL remote project
-- they exist and work (the app is live against them) — they were almost
-- certainly created by hand via the Studio UI before this repo adopted
-- migrations as the source of truth, and that step was never captured.
--
-- Net effect: `supabase db reset` — the exact command the roadmap
-- prescribes for testing RLS (§9, every P0-02/P0-04 acceptance step) — has
-- apparently never successfully completed for this project locally.
-- Confirmed: no supabase-prefixed Docker containers existed on this
-- machine before this session's first `supabase start` attempt, which
-- failed at this exact point (`relation "public.trackers" does not
-- exist`, SQLSTATE 42P01).
--
-- Attempted to pull the authoritative remote schema first (`supabase db
-- pull` / `db dump`, both CLI 2.90.0 and upgraded 2.114.0) — both fail
-- identically: `permission denied to alter role` on the CLI's temporary
-- login-role provisioning step. This is a remote-project permission
-- constraint, not a local/CLI-version bug; not pursued further to avoid
-- handling raw DB credentials outside this flow.
--
-- Columns below are reconstructed from what's independently, and
-- convergently, known to be true from CODE that already runs against the
-- real table (not guessed): lib/core/services/supabase_dtos.dart's
-- TrackerDto/TrackerEntryDto (exact column names + nullability, both
-- fromRow and toRow — so both directions of real traffic agree), plus
-- every constraint later migrations ALTER onto these tables
-- (20260131_mvp_trackers_rls.sql, 20260514_cascade_delete_user.sql,
-- 20260520_advisor_fixes.sql) — this file intentionally does NOT
-- duplicate any of those (no entry_date, no FKs, no RLS/policies): it
-- creates only the minimal column shell those later, already-idempotent
-- migrations need in order to find something to ALTER.
--
-- Purely additive/defensive: CREATE TABLE IF NOT EXISTS only. Against the
-- REAL remote project (where these tables already exist) this is a
-- guaranteed no-op. Local-only impact: unblocks `supabase db reset` for
-- every migration after it, including LIFEOS-P0-02's own.

CREATE TABLE IF NOT EXISTS public.trackers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID,
  title TEXT,
  icon TEXT,
  color TEXT,
  sort_order INTEGER,
  is_archived BOOLEAN DEFAULT false,
  value_type TEXT,
  unit TEXT,
  scale_min NUMERIC,
  scale_max NUMERIC,
  device_id TEXT,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.tracker_entries (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID,
  tracker_id UUID,
  occurred_at TIMESTAMPTZ,
  value_num NUMERIC,
  value_bool BOOLEAN,
  value_text TEXT,
  note TEXT,
  meta JSONB,
  device_id TEXT,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- why: local-only baseline so `supabase db reset` can replay the full
-- migration chain from scratch; see header for the deviation record.
