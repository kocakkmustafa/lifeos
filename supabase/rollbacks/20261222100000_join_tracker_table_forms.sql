-- Way back from 20261222100000_join_tracker_table_forms.sql to the older form
-- (supabase/local/older_tracker_form.sql). Not a migration: the CLI never reads
-- this folder. Run it by hand in ONE transaction, then mark the migration as
-- reverted in the history.
--
-- It refuses, before any change, when going back would lose something written
-- since: a device_id, or a number the older types cannot hold.
-- A database that was built fresh from the migrations does not need it: reset it.
DO $$
DECLARE
  problems text[] := '{}';
  n bigint;
BEGIN
  SELECT count(*) INTO n FROM public.trackers WHERE device_id IS NOT NULL;
  IF n > 0 THEN problems := problems || format('trackers with a device_id: %s', n); END IF;
  SELECT count(*) INTO n FROM public.tracker_entries WHERE device_id IS NOT NULL;
  IF n > 0 THEN problems := problems || format('tracker_entries with a device_id: %s', n); END IF;
  SELECT count(*) INTO n FROM public.trackers
   WHERE scale_min <> trunc(scale_min) OR scale_max <> trunc(scale_max)
      OR abs(scale_min) > 2147483647 OR abs(scale_max) > 2147483647;
  IF n > 0 THEN problems := problems || format('trackers with a scale that is no integer: %s', n); END IF;
  -- Range first: a value outside double precision would raise an error, not a count.
  SELECT count(*) INTO n FROM public.tracker_entries
   WHERE CASE WHEN value_num IS NULL OR value_num = 0 THEN false
              WHEN abs(value_num) > 1.7976931348623157e308 OR abs(value_num) < 5e-324 THEN true
              ELSE value_num::float8::text::numeric <> value_num END;
  IF n > 0 THEN problems := problems || format('tracker_entries with a value finer than double precision: %s', n); END IF;
  IF problems <> '{}' THEN
    RAISE EXCEPTION 'not rolled back, nothing changed: %', array_to_string(problems, '; ')
      USING ERRCODE = '23514';
  END IF;
END $$;

DROP VIEW public.v_tracker_daily_agg;
ALTER TABLE public.trackers
  ALTER COLUMN scale_min TYPE integer USING scale_min::integer,
  ALTER COLUMN scale_max TYPE integer USING scale_max::integer,
  DROP COLUMN device_id;
ALTER TABLE public.tracker_entries
  ALTER COLUMN value_num TYPE double precision USING value_num::double precision,
  DROP COLUMN device_id;
CREATE INDEX trackers_user_id_idx ON public.trackers (user_id);

CREATE VIEW public.v_tracker_daily_agg WITH (security_invoker = true) AS
  SELECT tracker_id, user_id, entry_date,
         count(*) AS entry_count,
         avg(value_num) AS avg_num,
         sum(value_num) AS sum_num,
         sum(CASE WHEN value_bool IS TRUE THEN 1 ELSE 0 END) AS true_count
    FROM public.tracker_entries
   GROUP BY tracker_id, user_id, entry_date;
REVOKE ALL ON public.v_tracker_daily_agg FROM PUBLIC, anon, authenticated, service_role;
