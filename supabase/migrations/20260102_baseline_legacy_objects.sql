-- 20260102_baseline_legacy_objects.sql
--
-- RECONSTRUCTED BASELINE, part 2 — see 20260101_baseline_trackers_schema.sql
-- for the full story (this project's migration history is missing every
-- object created before migrations were adopted).
--
-- Continuing to trace `supabase db reset` failures past trackers/
-- tracker_entries surfaced FOUR more objects referenced by later
-- migrations (20260212, 20260514, 20260520) that no migration creates:
--   * user_profiles      — 20260212/20260514 ALTER/reference it years
--                          before 20260623_subscriptions_and_sync_tables.sql
--                          creates it. Confidence: HIGH — 20260623's own
--                          `CREATE TABLE IF NOT EXISTS public.user_profiles`
--                          is the real, current schema; copied verbatim
--                          below so this is a genuine no-op once 20260623
--                          runs, not a second, drifting definition.
--   * set_updated_at()   — 20260520 does `ALTER FUNCTION ... SET
--                          search_path = ''`, meaning it must already
--                          exist. Confidence: MEDIUM — not found defined
--                          anywhere in this repo; reconstructed as the
--                          standard `NEW.updated_at = now()` trigger
--                          pattern (near-universal for this exact
--                          function name/purpose), not verified against
--                          production.
--   * user_categories,
--     user_entries        — 20260520 enables RLS + adds owner-only
--                          policies on both. Confidence: LOW — no current
--                          app code references either name (current code
--                          only uses trackers/tracker_entries); these
--                          read as an EARLIER naming scheme for the same
--                          concept, possibly retired since. Minimal
--                          columns only (id, user_id) — just enough for
--                          20260520's ALTER/GRANT/POLICY statements to
--                          have something to attach to locally. NOT a
--                          claim about their real production shape.
--   * v_tracker_daily_agg — 20260520 does `ALTER VIEW ... SET
--                          (security_invoker = true)`, meaning it must
--                          already exist. Confidence: LOW — reconstructed
--                          as a plausible daily-aggregate view over
--                          tracker_entries (matching its name) so the
--                          ALTER has a target; the real aggregation logic
--                          in production is unverified and may differ.
--
-- All four are LOCAL-ONLY scaffolding to unblock `supabase db reset`.
-- Every remote table this touches already exists in production, so
-- `IF NOT EXISTS` / `CREATE OR REPLACE` throughout make this a no-op
-- there — but if the LOW-confidence items ever need to be relied on for
-- something beyond "let the migration chain replay," pull the real
-- definitions from remote first (see 20260101's note on why `supabase db
-- pull`/`db dump` didn't work this session — a CREATEROLE permission
-- gap on the linked project, worth revisiting).

-- ============================================================
-- user_profiles (HIGH confidence — verbatim from 20260623's own
-- CREATE TABLE IF NOT EXISTS, just moved earlier so 20260212/20260514
-- have something to ALTER)
-- ============================================================
CREATE TABLE IF NOT EXISTS public.user_profiles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL UNIQUE REFERENCES auth.users(id) ON DELETE CASCADE,
  data JSONB NOT NULL DEFAULT '{}'::jsonb,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ============================================================
-- set_updated_at() (MEDIUM confidence — standard pattern)
-- ============================================================
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ============================================================
-- user_categories, user_entries (LOW confidence — minimal stub shape)
-- ============================================================
CREATE TABLE IF NOT EXISTS public.user_categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.user_entries (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ============================================================
-- v_tracker_daily_agg (LOW confidence — plausible shape from its name;
-- 20260520 only needs a view to exist to ALTER its security mode)
-- ============================================================
-- Note: computes the day inline rather than referencing tracker_entries'
-- entry_date column — this baseline runs BEFORE
-- 20260131_mvp_trackers_rls.sql adds that generated column.
--
-- Guarded rather than CREATE OR REPLACE, and that difference is the whole
-- point of this file. Every table above uses CREATE TABLE IF NOT EXISTS so it
-- is a genuine no-op where the object already exists. CREATE OR REPLACE VIEW
-- is the OPPOSITE of a no-op: against a database that already has this view
-- with a different column list — which the real project does, since this
-- shape is reconstructed from the view's NAME and is marked LOW confidence
-- above — Postgres refuses outright (SQLSTATE 42P16, "cannot drop columns
-- from view" / "cannot change name of view column"). It cannot be softened
-- with IF NOT EXISTS because Postgres has no CREATE VIEW IF NOT EXISTS.
--
-- Measured 2026-08-19: this is why the `Supabase Preview` check had been red
-- on EVERY commit since these baseline files were added — a failure that
-- predates and is unrelated to the P0-03 work it was sitting behind
-- (DEFTER L-159). 20260520 only needs SOME view here to ALTER, so where a
-- real one already exists, leaving it untouched is both sufficient and the
-- only safe option: replacing the live definition with a guess would be
-- strictly worse than not running at all.
DO $baseline$
BEGIN
  IF to_regclass('public.v_tracker_daily_agg') IS NULL THEN
    EXECUTE $view$
      CREATE VIEW public.v_tracker_daily_agg AS
      SELECT
        te.user_id,
        te.tracker_id,
        (te.occurred_at AT TIME ZONE 'UTC')::date AS entry_date,
        count(*) AS entry_count,
        sum(te.value_num) AS value_sum,
        avg(te.value_num) AS value_avg
      FROM public.tracker_entries te
      GROUP BY te.user_id, te.tracker_id,
               (te.occurred_at AT TIME ZONE 'UTC')::date;
    $view$;
  END IF;
END
$baseline$;

-- why: local-only baseline so `supabase db reset` can replay the full
-- migration chain from scratch; see header for per-object confidence.
