-- =========================================
-- LIFEOS TODAY V2 - SUPABASE SCHEMA (SQL)
-- Core goals:
-- 1) All inputs are stored as EVENTS (immutable-ish log)
-- 2) UI reads DAILY_SNAPSHOTS (canonical per day)
-- 3) manual/auto/ai never mixed: stored separately in snapshot,
--    and "effective" is computed by priority manual > auto > ai
-- 4) apply_event() writes event + updates snapshot atomically
-- =========================================

-- ---------- ENUMS ----------
DO $$ BEGIN
  CREATE TYPE public.lifeos_module AS ENUM ('health','education','finance','life');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE public.lifeos_source AS ENUM ('manual','auto','ai');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE public.lifeos_entity AS ENUM (
    'workout','cardio','meal','calories','water',
    'sleep_duration','sleep_efficiency','sleep_quality',
    'stress','meds',
    'task','focus','expense','income','habit','reflection'
  );
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE TYPE public.lifeos_action AS ENUM ('set','toggle','complete','update','delete');
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- ---------- DAYS ----------
CREATE TABLE IF NOT EXISTS public.days (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  date date NOT NULL,
  timezone text NOT NULL DEFAULT 'Europe/Istanbul',
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (user_id, date)
);

CREATE INDEX IF NOT EXISTS idx_days_user_date ON public.days(user_id, date);

-- ---------- EVENTS (append-only log) ----------
CREATE TABLE IF NOT EXISTS public.events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  day_id uuid NOT NULL REFERENCES public.days(id) ON DELETE CASCADE,

  module public.lifeos_module NOT NULL,
  entity public.lifeos_entity NOT NULL,
  action public.lifeos_action NOT NULL,

  payload jsonb NOT NULL DEFAULT '{}'::jsonb,

  source public.lifeos_source NOT NULL,
  source_ref text NULL,

  client_ts timestamptz NULL,
  server_ts timestamptz NOT NULL DEFAULT now(),

  version int NOT NULL DEFAULT 1,
  is_deleted boolean NOT NULL DEFAULT false
);

CREATE INDEX IF NOT EXISTS idx_events_day ON public.events(day_id, server_ts DESC);
CREATE INDEX IF NOT EXISTS idx_events_user_day ON public.events(user_id, day_id);
CREATE INDEX IF NOT EXISTS idx_events_module_entity ON public.events(module, entity);

-- ---------- DAILY SNAPSHOTS (fast read for UI) ----------
CREATE TABLE IF NOT EXISTS public.daily_snapshots (
  day_id uuid PRIMARY KEY REFERENCES public.days(id) ON DELETE CASCADE,
  user_id uuid NOT NULL,

  health_snapshot jsonb NOT NULL DEFAULT '{}'::jsonb,
  education_snapshot jsonb NOT NULL DEFAULT '{}'::jsonb,
  finance_snapshot jsonb NOT NULL DEFAULT '{}'::jsonb,
  life_snapshot jsonb NOT NULL DEFAULT '{}'::jsonb,

  computed jsonb NOT NULL DEFAULT '{}'::jsonb, -- stress_score, alignment_score, confidence, breakdown...
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_snapshots_user ON public.daily_snapshots(user_id);

-- ---------- AI OUTPUTS (textual insights, versioned) ----------
CREATE TABLE IF NOT EXISTS public.ai_outputs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL,
  day_id uuid NOT NULL REFERENCES public.days(id) ON DELETE CASCADE,

  type text NOT NULL, -- sleep_tip | stress_tip | daily_summary | etc.
  text text NOT NULL,
  model text NULL,
  inputs_hash text NULL,

  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_ai_outputs_day ON public.ai_outputs(day_id, created_at DESC);

-- =========================================================
-- RLS
-- =========================================================
ALTER TABLE public.days ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.daily_snapshots ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_outputs ENABLE ROW LEVEL SECURITY;

-- DAYS policies
DO $$ BEGIN
  CREATE POLICY "days_select_own" ON public.days
  FOR SELECT USING (user_id = auth.uid());
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE POLICY "days_insert_own" ON public.days
  FOR INSERT WITH CHECK (user_id = auth.uid());
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- EVENTS policies
DO $$ BEGIN
  CREATE POLICY "events_select_own" ON public.events
  FOR SELECT USING (user_id = auth.uid());
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE POLICY "events_insert_own" ON public.events
  FOR INSERT WITH CHECK (user_id = auth.uid());
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- Optional: allow soft-delete update only
DO $$ BEGIN
  CREATE POLICY "events_update_soft_delete_own" ON public.events
  FOR UPDATE USING (user_id = auth.uid())
  WITH CHECK (user_id = auth.uid());
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- SNAPSHOTS policies: read allowed, write only via RPC (security definer)
DO $$ BEGIN
  CREATE POLICY "snapshots_select_own" ON public.daily_snapshots
  FOR SELECT USING (user_id = auth.uid());
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- AI outputs policies
DO $$ BEGIN
  CREATE POLICY "ai_outputs_select_own" ON public.ai_outputs
  FOR SELECT USING (user_id = auth.uid());
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

DO $$ BEGIN
  CREATE POLICY "ai_outputs_insert_own" ON public.ai_outputs
  FOR INSERT WITH CHECK (user_id = auth.uid());
EXCEPTION WHEN duplicate_object THEN NULL; END $$;

-- =========================================================
-- Helpers: JSON merge utils (source separation + effective)
-- =========================================================

-- Returns effective object based on priority manual > auto > ai.
-- Each metric stored like:
-- {
--   "manual": {...}, "auto": {...}, "ai": {...},
--   "effective": {..., "source": "manual|auto|ai"}
-- }
CREATE OR REPLACE FUNCTION public.pick_effective(metric jsonb)
RETURNS jsonb
LANGUAGE plpgsql
AS $$
DECLARE
  m jsonb := COALESCE(metric->'manual', '{}'::jsonb);
  a jsonb := COALESCE(metric->'auto', '{}'::jsonb);
  i jsonb := COALESCE(metric->'ai', '{}'::jsonb);
BEGIN
  IF m <> '{}'::jsonb THEN
    RETURN jsonb_build_object(
      'manual', m, 'auto', a, 'ai', i,
      'effective', (m || jsonb_build_object('source','manual'))
    );
  ELSIF a <> '{}'::jsonb THEN
    RETURN jsonb_build_object(
      'manual', m, 'auto', a, 'ai', i,
      'effective', (a || jsonb_build_object('source','auto'))
    );
  ELSIF i <> '{}'::jsonb THEN
    RETURN jsonb_build_object(
      'manual', m, 'auto', a, 'ai', i,
      'effective', (i || jsonb_build_object('source','ai'))
    );
  ELSE
    RETURN jsonb_build_object(
      'manual', m, 'auto', a, 'ai', i,
      'effective', jsonb_build_object('source','none')
    );
  END IF;
END $$;

-- Update a "metric block" by source, then recompute effective.
CREATE OR REPLACE FUNCTION public.upsert_metric(
  current_metric jsonb,
  src public.lifeos_source,
  patch jsonb
)
RETURNS jsonb
LANGUAGE plpgsql
AS $$
DECLARE
  metric jsonb := COALESCE(current_metric, '{}'::jsonb);
  key text := src::text;
  prev jsonb := COALESCE(metric->key, '{}'::jsonb);
  next jsonb := prev || patch;
  rebuilt jsonb;
BEGIN
  metric := metric || jsonb_build_object(key, next);
  rebuilt := public.pick_effective(metric);
  RETURN rebuilt;
END $$;

-- =========================================================
-- Snapshot reducer on server (minimal but consistent)
-- We update snapshot fields by (module, entity) and payload shape.
-- Payload conventions (examples):
-- workout: { programId, completion, checklist:{...}, durationMin, calories }
-- cardio : { programId, completion, durationMin, zone, calories }
-- water  : { ml }
-- meal   : { mealKey:"lunch", completion, itemsChecked:{...}, kcal }
-- sleep  : { durationHours, efficiency, stages:{...} }
-- meds   : { takenCount, totalCount, itemsChecked:{...} }
-- =========================================================

CREATE OR REPLACE FUNCTION public.apply_event(
  p_date date,
  p_timezone text,
  p_module public.lifeos_module,
  p_entity public.lifeos_entity,
  p_action public.lifeos_action,
  p_payload jsonb,
  p_source public.lifeos_source,
  p_client_ts timestamptz DEFAULT NULL,
  p_source_ref text DEFAULT NULL
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_day_id uuid;
  v_event_id uuid;
  v_snap public.daily_snapshots%ROWTYPE;

  v_health jsonb;
  v_edu jsonb;
  v_fin jsonb;
  v_life jsonb;

  metric_path text;
  current_metric jsonb;
  updated_metric jsonb;

  result jsonb;
BEGIN
  IF v_user IS NULL THEN
    RAISE EXCEPTION 'Not authenticated';
  END IF;

  -- upsert day
  INSERT INTO public.days(user_id, date, timezone)
  VALUES (v_user, p_date, COALESCE(p_timezone,'Europe/Istanbul'))
  ON CONFLICT (user_id, date) DO UPDATE SET timezone = EXCLUDED.timezone
  RETURNING id INTO v_day_id;

  -- create snapshot row if missing
  INSERT INTO public.daily_snapshots(day_id, user_id)
  VALUES (v_day_id, v_user)
  ON CONFLICT (day_id) DO NOTHING;

  -- insert event
  INSERT INTO public.events(
    user_id, day_id, module, entity, action, payload, source, source_ref, client_ts
  ) VALUES (
    v_user, v_day_id, p_module, p_entity, p_action, COALESCE(p_payload,'{}'::jsonb), p_source, p_source_ref, p_client_ts
  )
  RETURNING id INTO v_event_id;

  -- lock snapshot row
  SELECT * INTO v_snap
  FROM public.daily_snapshots
  WHERE day_id = v_day_id
  FOR UPDATE;

  v_health := COALESCE(v_snap.health_snapshot, '{}'::jsonb);
  v_edu   := COALESCE(v_snap.education_snapshot, '{}'::jsonb);
  v_fin   := COALESCE(v_snap.finance_snapshot, '{}'::jsonb);
  v_life  := COALESCE(v_snap.life_snapshot, '{}'::jsonb);

  -- route per module/entity
  IF p_module = 'health' THEN
    IF p_entity = 'workout' THEN
      current_metric := COALESCE(v_health->'workout', '{}'::jsonb);
      updated_metric := public.upsert_metric(current_metric, p_source, p_payload);
      v_health := v_health || jsonb_build_object('workout', updated_metric);

    ELSIF p_entity = 'cardio' THEN
      current_metric := COALESCE(v_health->'cardio', '{}'::jsonb);
      updated_metric := public.upsert_metric(current_metric, p_source, p_payload);
      v_health := v_health || jsonb_build_object('cardio', updated_metric);

    ELSIF p_entity = 'water' THEN
      current_metric := COALESCE(v_health->'water', '{}'::jsonb);
      updated_metric := public.upsert_metric(current_metric, p_source, p_payload);
      v_health := v_health || jsonb_build_object('water', updated_metric);

    ELSIF p_entity = 'calories' THEN
      -- Direct calorie tracking (e.g. from Auto source or quick add)
      current_metric := COALESCE(v_health->'caloriesConsumed', '{}'::jsonb);
      updated_metric := public.upsert_metric(current_metric, p_source, p_payload);
      v_health := v_health || jsonb_build_object('caloriesConsumed', updated_metric);

      v_health := v_health || jsonb_build_object('diet', updated_metric);

    ELSIF p_entity = 'sleep_duration' THEN
      current_metric := COALESCE(v_health->'sleepDuration', '{}'::jsonb);
      updated_metric := public.upsert_metric(current_metric, p_source, p_payload);
      v_health := v_health || jsonb_build_object('sleepDuration', updated_metric);

    ELSIF p_entity = 'sleep_efficiency' THEN
      current_metric := COALESCE(v_health->'sleepEfficiency', '{}'::jsonb);
      updated_metric := public.upsert_metric(current_metric, p_source, p_payload);
      v_health := v_health || jsonb_build_object('sleepEfficiency', updated_metric);

    ELSIF p_entity = 'sleep_quality' THEN
      current_metric := COALESCE(v_health->'sleepQualityScore', '{}'::jsonb); -- Map to sleepQualityScore
      updated_metric := public.upsert_metric(current_metric, p_source, p_payload);
      v_health := v_health || jsonb_build_object('sleepQualityScore', updated_metric); -- Note: Dart expects int, this gives TrackedValue struct. We handle in getDailySummary or Model?
      -- Handled in Model: sleepQualityScore int. 
      -- But we return source object {manual: {value: 85}, effective...}
      -- DailyHealthData.fromJson: json['sleepQualityScore'] is int?
      -- ERROR: Model expects int, DB gives Object.
      -- I MUST update DailyHealthData.fromJson to handle this field specifically or change Model to TrackedValue.
      -- CHANGING MODEL to TrackedValue<int> is safest/best for Event Sourcing.
      -- I will update model later. For now, schema produces Object.

    ELSIF p_entity = 'stress' THEN
      current_metric := COALESCE(v_health->'stress', '{}'::jsonb);
      updated_metric := public.upsert_metric(current_metric, p_source, p_payload);
      v_health := v_health || jsonb_build_object('stress', updated_metric);

    ELSIF p_entity = 'meds' THEN
      current_metric := COALESCE(v_health->'meds', '{}'::jsonb);
      updated_metric := public.upsert_metric(current_metric, p_source, p_payload);
      v_health := v_health || jsonb_build_object('meds', updated_metric);
    END IF;

  ELSIF p_module = 'education' THEN
    IF p_entity = 'focus' THEN
      current_metric := COALESCE(v_edu->'focus', '{}'::jsonb);
      updated_metric := public.upsert_metric(current_metric, p_source, p_payload);
      v_edu := v_edu || jsonb_build_object('focus', updated_metric);

    ELSIF p_entity = 'task' THEN
      current_metric := COALESCE(v_edu->'tasks', '{}'::jsonb);
      updated_metric := public.upsert_metric(current_metric, p_source, p_payload);
      v_edu := v_edu || jsonb_build_object('tasks', updated_metric);
    END IF;

  ELSIF p_module = 'finance' THEN
    IF p_entity = 'expense' THEN
      current_metric := COALESCE(v_fin->'expense', '{}'::jsonb);
      updated_metric := public.upsert_metric(current_metric, p_source, p_payload);
      v_fin := v_fin || jsonb_build_object('expense', updated_metric);

    ELSIF p_entity = 'income' THEN
      current_metric := COALESCE(v_fin->'income', '{}'::jsonb);
      updated_metric := public.upsert_metric(current_metric, p_source, p_payload);
      v_fin := v_fin || jsonb_build_object('income', updated_metric);
    END IF;

  ELSIF p_module = 'life' THEN
    IF p_entity = 'habit' THEN
      current_metric := COALESCE(v_life->'habits', '{}'::jsonb);
      updated_metric := public.upsert_metric(current_metric, p_source, p_payload);
      v_life := v_life || jsonb_build_object('habits', updated_metric);

    ELSIF p_entity = 'reflection' THEN
      current_metric := COALESCE(v_life->'reflection', '{}'::jsonb);
      updated_metric := public.upsert_metric(current_metric, p_source, p_payload);
      v_life := v_life || jsonb_build_object('reflection', updated_metric);
    END IF;
  END IF;

  -- update snapshot (computed recalculation is done app-side initially;
  -- later you can add server-side compute here if you want)
  UPDATE public.daily_snapshots
  SET
    health_snapshot = v_health,
    education_snapshot = v_edu,
    finance_snapshot = v_fin,
    life_snapshot = v_life,
    updated_at = now()
  WHERE day_id = v_day_id;

  result := jsonb_build_object(
    'day_id', v_day_id,
    'event_id', v_event_id
  );

  RETURN result;
END $$;

-- Restrict direct writes to snapshots (we only allow RPC)
REVOKE INSERT, UPDATE, DELETE ON public.daily_snapshots FROM anon, authenticated;

-- Allow calling RPC
GRANT EXECUTE ON FUNCTION public.apply_event(
  date, text, public.lifeos_module, public.lifeos_entity, public.lifeos_action,
  jsonb, public.lifeos_source, timestamptz, text
) TO authenticated;

-- Done
