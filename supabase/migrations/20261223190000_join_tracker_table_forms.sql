-- L2-006: one form for trackers, tracker_entries, user_categories, user_entries
-- and v_tracker_daily_agg, whatever form a database started from.
--
-- 20260101 and 20260102 create these objects only where they are missing. A
-- database that already had them kept its own form, so two databases with the
-- same migration history could differ in columns, constraints and indexes. This
-- migration ends that. It is written for both starting points:
--   * the older form (supabase/local/older_tracker_form.sql);
--   * the form a fresh replay of 20260101/20260102 gives.
--
-- Rules: no column and no row is dropped. A column only one form has is added
-- to the other. Where types differ the wider one wins (integer and double
-- precision become numeric; double precision goes through its text form, which
-- reads back as exactly the same double). Where one form is stricter the
-- stricter rule wins; rows that would break it stop the migration BEFORE any
-- change, with the counts, and nothing is repaired by guessing. One exception:
-- titles need not be unique per account (step 5).
--
-- Changing a type rewrites the table under an exclusive lock (older form only):
-- trackers for scale_min and scale_max, tracker_entries for value_num.
-- Way back: supabase/rollbacks/20261223190000_join_tracker_table_forms.sql.

-- Waiting for the lock ends after 10 seconds instead of holding up every
-- reader behind it; then run the file again.
SELECT pg_catalog.set_config('lock_timeout', '10s', true);
-- A double read as text keeps every digit only with this setting.
SELECT pg_catalog.set_config('extra_float_digits', '3', true);

-- ── 1. Refuse first ────────────────────────────────────────────────────────
DO $$
DECLARE
  problems text[] := '{}';
  t text;
  n bigint;
BEGIN
  SELECT count(*) INTO n FROM public.trackers WHERE title IS NULL;
  IF n > 0 THEN problems := problems || format('trackers without title: %s', n); END IF;
  SELECT count(*) INTO n FROM public.trackers
   WHERE value_type IS NULL OR value_type NOT IN ('number', 'boolean', 'text', 'scale');
  IF n > 0 THEN problems := problems || format('trackers with an unknown value_type: %s', n); END IF;
  SELECT count(*) INTO n FROM public.trackers WHERE created_at IS NULL OR updated_at IS NULL;
  IF n > 0 THEN problems := problems || format('trackers without a time: %s', n); END IF;
  SELECT count(*) INTO n FROM public.tracker_entries WHERE created_at IS NULL OR updated_at IS NULL;
  IF n > 0 THEN problems := problems || format('tracker_entries without a time: %s', n); END IF;
  SELECT count(*) INTO n FROM public.tracker_entries WHERE tracker_id IS NULL;
  IF n > 0 THEN problems := problems || format('tracker_entries without tracker_id: %s', n); END IF;
  FOREACH t IN ARRAY ARRAY['user_categories', 'user_entries'] LOOP
    -- Without device_id the table is the bare form (id, user_id, times): a row
    -- there has no name or value that could be filled in.
    IF NOT EXISTS (SELECT 1 FROM pg_attribute
                    WHERE attrelid = format('public.%I', t)::regclass
                      AND attname = 'device_id' AND NOT attisdropped) THEN
      EXECUTE format('SELECT count(*) FROM public.%I', t) INTO n;
      IF n > 0 THEN problems := problems || format('%s rows without content: %s', t, n); END IF;
    END IF;
  END LOOP;
  IF problems <> '{}' THEN
    RAISE EXCEPTION 'table forms not joined, nothing changed: %', array_to_string(problems, '; ')
      USING ERRCODE = '23514';
  END IF;
END $$;

-- ── 2. Columns only one form has ───────────────────────────────────────────
ALTER TABLE public.trackers ADD COLUMN IF NOT EXISTS device_id text;
ALTER TABLE public.tracker_entries ADD COLUMN IF NOT EXISTS device_id text;

-- NOT NULL without a default: step 1 made sure a table that lacks them is empty.
ALTER TABLE public.user_categories
  ADD COLUMN IF NOT EXISTS name text NOT NULL,
  ADD COLUMN IF NOT EXISTS type text NOT NULL,
  ADD COLUMN IF NOT EXISTS unit text,
  ADD COLUMN IF NOT EXISTS order_index integer NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS device_id text NOT NULL,
  ADD COLUMN IF NOT EXISTS is_deleted boolean NOT NULL DEFAULT false;
ALTER TABLE public.user_entries
  ADD COLUMN IF NOT EXISTS category_id uuid NOT NULL,
  ADD COLUMN IF NOT EXISTS entry_date date NOT NULL,
  ADD COLUMN IF NOT EXISTS value_number double precision,
  ADD COLUMN IF NOT EXISTS value_bool boolean,
  ADD COLUMN IF NOT EXISTS device_id text NOT NULL,
  ADD COLUMN IF NOT EXISTS is_deleted boolean NOT NULL DEFAULT false;

-- ── 3. Types: the wider one ────────────────────────────────────────────────
-- The view reads value_num, so it goes first and comes back in step 6. No
-- CASCADE: an unknown dependent object stops the migration.
-- Its rights come back exactly as they were (step 6), whatever they are.
CREATE TEMP TABLE view_rights_before_join AS
  SELECT a.grantee, a.privilege_type, a.is_grantable
    FROM pg_class c, aclexplode(c.relacl) a
   WHERE c.oid = 'public.v_tracker_daily_agg'::regclass
     AND a.grantee <> c.relowner;
DROP VIEW public.v_tracker_daily_agg;

DO $$
DECLARE
  c record;
BEGIN
  FOR c IN
    SELECT attrelid::regclass AS tbl, attname FROM pg_attribute
     WHERE (attrelid, attname) IN (
             ('public.trackers'::regclass, 'scale_min'),
             ('public.trackers'::regclass, 'scale_max'),
             ('public.tracker_entries'::regclass, 'value_num'))
       AND atttypid <> 'numeric'::regtype
  LOOP
    EXECUTE format('ALTER TABLE %s ALTER COLUMN %I TYPE numeric USING %I::text::numeric',
                   c.tbl, c.attname, c.attname);
  END LOOP;
END $$;

-- ── 4. Defaults and NOT NULL ───────────────────────────────────────────────
-- Only rows without a value are touched, and only with the default the older
-- form gives the column (0, false, an empty object). A missing type or time has no
-- such default: step 1 refused it.
UPDATE public.trackers SET
  sort_order = coalesce(sort_order, 0),
  is_archived = coalesce(is_archived, false)
 WHERE sort_order IS NULL OR is_archived IS NULL;
UPDATE public.tracker_entries SET meta = '{}'::jsonb WHERE meta IS NULL;

ALTER TABLE public.trackers
  ALTER COLUMN title SET NOT NULL,
  ALTER COLUMN sort_order SET DEFAULT 0,
  ALTER COLUMN sort_order SET NOT NULL,
  ALTER COLUMN is_archived SET DEFAULT false,
  ALTER COLUMN is_archived SET NOT NULL,
  ALTER COLUMN value_type SET DEFAULT 'number',
  ALTER COLUMN value_type SET NOT NULL,
  ALTER COLUMN created_at SET NOT NULL,
  ALTER COLUMN updated_at SET NOT NULL;
ALTER TABLE public.tracker_entries
  ALTER COLUMN tracker_id SET NOT NULL,
  ALTER COLUMN occurred_at SET DEFAULT now(),
  ALTER COLUMN meta SET DEFAULT '{}'::jsonb,
  ALTER COLUMN meta SET NOT NULL,
  ALTER COLUMN created_at SET NOT NULL,
  ALTER COLUMN updated_at SET NOT NULL;

-- ── 5. Constraints and indexes ─────────────────────────────────────────────
DO $$
DECLARE
  c record;
BEGIN
  FOR c IN SELECT * FROM (VALUES
    ('trackers', 'trackers_value_type_check',
     $c$CHECK (value_type IN ('number', 'boolean', 'text', 'scale'))$c$),
    ('user_categories', 'user_categories_type_check', $c$CHECK (type IN ('number', 'boolean'))$c$),
    ('user_entries', 'user_entries_category_id_fkey',
     'FOREIGN KEY (category_id) REFERENCES public.user_categories(id) ON DELETE CASCADE'),
    ('user_entries', 'user_entries_value_check',
     'CHECK (is_deleted = true OR value_number IS NOT NULL OR value_bool IS NOT NULL)')
  ) AS v(tbl, name, def)
  LOOP
    IF NOT EXISTS (SELECT 1 FROM pg_constraint
                    WHERE conrelid = format('public.%I', c.tbl)::regclass AND conname = c.name) THEN
      EXECUTE format('ALTER TABLE public.%I ADD CONSTRAINT %I %s', c.tbl, c.name, c.def);
    END IF;
  END LOOP;
END $$;

-- A tracker is known by its id. The app lets one account name two trackers
-- alike, and a rule against it would refuse the second at sync: it goes where a
-- form had it.
ALTER TABLE public.trackers DROP CONSTRAINT IF EXISTS trackers_user_title_unique;

CREATE INDEX IF NOT EXISTS tracker_entries_tracker_date_idx
  ON public.tracker_entries (tracker_id, entry_date DESC);
CREATE INDEX IF NOT EXISTS tracker_entries_user_tracker_time_idx
  ON public.tracker_entries (user_id, tracker_id, occurred_at DESC);
CREATE INDEX IF NOT EXISTS idx_categories_user_deleted ON public.user_categories (user_id, is_deleted);
CREATE INDEX IF NOT EXISTS idx_categories_user_updated ON public.user_categories (user_id, updated_at);
CREATE INDEX IF NOT EXISTS idx_entries_user_category_date
  ON public.user_entries (user_id, category_id, entry_date);
CREATE INDEX IF NOT EXISTS idx_entries_user_date ON public.user_entries (user_id, entry_date);
CREATE INDEX IF NOT EXISTS idx_entries_user_deleted ON public.user_entries (user_id, is_deleted);
CREATE INDEX IF NOT EXISTS idx_entries_user_updated ON public.user_entries (user_id, updated_at);
-- The same index twice: 20260131 always creates idx_trackers_user_id.
DROP INDEX IF EXISTS public.trackers_user_id_idx;

-- ── 6. The view, with the columns of both forms ────────────────────────────
CREATE VIEW public.v_tracker_daily_agg WITH (security_invoker = true) AS
  SELECT tracker_id, user_id, entry_date,
         count(*) AS entry_count,
         avg(value_num) AS avg_num,
         sum(value_num) AS sum_num,
         sum(CASE WHEN value_bool IS TRUE THEN 1 ELSE 0 END) AS true_count,
         sum(value_num) AS value_sum,
         avg(value_num) AS value_avg
    FROM public.tracker_entries
   GROUP BY tracker_id, user_id, entry_date;
-- A new view starts with the default rights of its project. No client or
-- function reads it.
-- The rights the view had before: nothing more, nothing less.
REVOKE ALL ON public.v_tracker_daily_agg FROM PUBLIC, anon, authenticated, service_role;
DO $$
DECLARE
  r record;
BEGIN
  FOR r IN SELECT * FROM view_rights_before_join LOOP
    EXECUTE format('GRANT %s ON public.v_tracker_daily_agg TO %s%s', r.privilege_type,
                   CASE WHEN r.grantee = 0 THEN 'PUBLIC' ELSE r.grantee::regrole::text END,
                   CASE WHEN r.is_grantable THEN ' WITH GRANT OPTION' ELSE '' END);
  END LOOP;
END $$;
DROP TABLE view_rights_before_join;
