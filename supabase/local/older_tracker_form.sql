-- L2-006: an older form of four tables and one view, with synthetic rows and extra rules.
--
-- 20260101 and 20260102 create these objects only where they do not exist yet,
-- so a database that already had them keeps its own columns, constraints and
-- indexes through the whole chain. This fixture is such a starting point: load
-- it BEFORE the first migration (tool/tests/test_tracker_forms.py).
-- Local test data only; no statement about any real database.
CREATE TABLE public.trackers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  title text NOT NULL,
  icon text,
  color text,
  sort_order integer NOT NULL DEFAULT 0,
  is_archived boolean NOT NULL DEFAULT false,
  value_type text NOT NULL DEFAULT 'number'
    CHECK (value_type IN ('number', 'boolean', 'text', 'scale')),
  unit text,
  scale_min integer,
  scale_max integer,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT trackers_user_title_unique UNIQUE (user_id, title)
);
CREATE INDEX trackers_user_id_idx ON public.trackers (user_id);

CREATE TABLE public.tracker_entries (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  tracker_id uuid NOT NULL REFERENCES public.trackers(id) ON DELETE CASCADE,
  occurred_at timestamptz NOT NULL DEFAULT now(),
  entry_date date GENERATED ALWAYS AS ((occurred_at AT TIME ZONE 'UTC')::date) STORED,
  value_num double precision,
  value_bool boolean,
  value_text text,
  note text,
  meta jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX tracker_entries_tracker_date_idx ON public.tracker_entries (tracker_id, entry_date DESC);
CREATE INDEX tracker_entries_user_tracker_time_idx
  ON public.tracker_entries (user_id, tracker_id, occurred_at DESC);

CREATE TABLE public.user_categories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  name text NOT NULL,
  type text NOT NULL CHECK (type IN ('number', 'boolean')),
  unit text,
  order_index integer NOT NULL DEFAULT 0,
  device_id text NOT NULL,
  is_deleted boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_categories_user_deleted ON public.user_categories (user_id, is_deleted);
CREATE INDEX idx_categories_user_updated ON public.user_categories (user_id, updated_at);

CREATE TABLE public.user_entries (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  category_id uuid NOT NULL REFERENCES public.user_categories(id) ON DELETE CASCADE,
  entry_date date NOT NULL,
  value_number double precision,
  value_bool boolean,
  device_id text NOT NULL,
  is_deleted boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT user_entries_value_check
    CHECK (is_deleted = true OR value_number IS NOT NULL OR value_bool IS NOT NULL)
);
CREATE INDEX idx_entries_user_category_date ON public.user_entries (user_id, category_id, entry_date);
CREATE INDEX idx_entries_user_date ON public.user_entries (user_id, entry_date);
CREATE INDEX idx_entries_user_deleted ON public.user_entries (user_id, is_deleted);
CREATE INDEX idx_entries_user_updated ON public.user_entries (user_id, updated_at);

CREATE VIEW public.v_tracker_daily_agg AS
  SELECT tracker_id, user_id, entry_date,
         count(*) AS entry_count,
         avg(value_num) AS avg_num,
         sum(value_num) AS sum_num,
         sum(CASE WHEN value_bool IS TRUE THEN 1 ELSE 0 END) AS true_count
    FROM public.tracker_entries
   GROUP BY tracker_id, user_id, entry_date;

-- Rules beside the ones of the migrations: four policies per table with the same condition as
-- their *_own policies, and triggers that set updated_at on every change.
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;
CREATE TRIGGER trg_trackers_updated BEFORE UPDATE ON public.trackers
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER trg_entries_updated BEFORE UPDATE ON public.tracker_entries
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER trg_entries_updated_at BEFORE UPDATE ON public.user_entries
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
CREATE TRIGGER trg_categories_updated_at BEFORE UPDATE ON public.user_categories
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
DO $$
DECLARE
  t record;
BEGIN
  FOR t IN SELECT * FROM (VALUES ('tracker_entries', 'entries'), ('user_entries', 'entries'),
                                 ('user_categories', 'categories')) v(tab, prefix) LOOP
    EXECUTE format('CREATE POLICY %I ON public.%I FOR SELECT TO authenticated USING (auth.uid() = user_id)',
                   t.prefix || '_select_own', t.tab);
    EXECUTE format('CREATE POLICY %I ON public.%I FOR INSERT TO authenticated WITH CHECK (auth.uid() = user_id)',
                   t.prefix || '_insert_own', t.tab);
    EXECUTE format('CREATE POLICY %I ON public.%I FOR UPDATE TO authenticated USING (auth.uid() = user_id)'
                   ' WITH CHECK (auth.uid() = user_id)', t.prefix || '_update_own', t.tab);
    EXECUTE format('CREATE POLICY %I ON public.%I FOR DELETE TO authenticated USING (auth.uid() = user_id)',
                   t.prefix || '_delete_own', t.tab);
  END LOOP;
END
$$;

INSERT INTO auth.users (id, email) VALUES
  ('a0000000-0000-4000-8000-000000000001', 'older-a@example.test'),
  ('a0000000-0000-4000-8000-000000000002', 'older-b@example.test');
INSERT INTO public.trackers (id, user_id, title, value_type, unit, scale_min, scale_max, created_at, updated_at) VALUES
  ('b0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000001', 'Water', 'number', 'l', NULL, NULL, '2026-02-01 08:00+00', '2026-02-02 08:00+00'),
  ('b0000000-0000-4000-8000-000000000002', 'a0000000-0000-4000-8000-000000000001', 'Mood', 'scale', NULL, 1, 10, '2026-02-01 08:00+00', '2026-02-01 08:00+00'),
  ('b0000000-0000-4000-8000-000000000003', 'a0000000-0000-4000-8000-000000000002', 'Water', 'boolean', NULL, NULL, NULL, '2026-02-01 08:00+00', '2026-02-01 08:00+00');
-- Values that a careless change from double precision to numeric would alter.
INSERT INTO public.tracker_entries (id, user_id, tracker_id, occurred_at, value_num, value_bool, note, meta) VALUES
  ('c0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000001', 'b0000000-0000-4000-8000-000000000001', '2026-02-03 23:30+00', 0.1::float8 + 0.2::float8, NULL, 'n', '{"k": [1, null]}'),
  ('c0000000-0000-4000-8000-000000000002', 'a0000000-0000-4000-8000-000000000001', 'b0000000-0000-4000-8000-000000000001', '2026-02-03 01:00+00', 1.7976931348623157e308, NULL, NULL, '{}'),
  ('c0000000-0000-4000-8000-000000000003', 'a0000000-0000-4000-8000-000000000001', 'b0000000-0000-4000-8000-000000000001', '2026-02-04 01:00+00', 5e-324, NULL, NULL, '{}'),
  ('c0000000-0000-4000-8000-000000000004', 'a0000000-0000-4000-8000-000000000002', 'b0000000-0000-4000-8000-000000000003', '2026-02-04 01:00+00', NULL, true, NULL, '{}');
INSERT INTO public.user_categories (id, user_id, name, type, device_id) VALUES
  ('d0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000001', 'Steps', 'number', 'old-device');
INSERT INTO public.user_entries (id, user_id, category_id, entry_date, value_number, device_id) VALUES
  ('e0000000-0000-4000-8000-000000000001', 'a0000000-0000-4000-8000-000000000001', 'd0000000-0000-4000-8000-000000000001', '2026-02-03', 1234.5, 'old-device');
