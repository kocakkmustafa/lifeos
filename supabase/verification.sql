-- Verification for MVP RLS/schema/indexes on trackers and tracker_entries

-- 1) RLS status
SELECT schemaname, tablename, rowsecurity, forcerowsecurity
FROM pg_tables
WHERE schemaname = 'public'
  AND tablename IN ('trackers', 'tracker_entries');

-- 2) Policies list
SELECT schemaname, tablename, policyname, permissive, roles, cmd, qual, with_check
FROM pg_policies
WHERE schemaname = 'public'
  AND tablename IN ('trackers', 'tracker_entries')
ORDER BY tablename, policyname;

-- 3) Column checks
SELECT table_name, column_name, is_nullable, column_default, data_type
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name IN ('trackers', 'tracker_entries')
  AND column_name IN ('user_id', 'occurred_at', 'entry_date')
ORDER BY table_name, column_name;

-- 4) Index checks
SELECT schemaname, tablename, indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'public'
  AND tablename IN ('trackers', 'tracker_entries')
  AND (
    indexname = 'idx_trackers_user_id' OR
    indexname = 'idx_tracker_entries_user_id' OR
    indexname = 'idx_tracker_entries_tracker_id_occurred_at_desc'
  )
ORDER BY tablename, indexname;

-- 4b) Quick checks: entry_date generated + key indexes
SELECT
  table_name,
  column_name,
  is_generated,
  generation_expression
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name = 'tracker_entries'
  AND column_name = 'entry_date';

SELECT indexname
FROM pg_indexes
WHERE schemaname = 'public'
  AND tablename IN ('trackers', 'tracker_entries')
  AND indexname IN (
    'idx_trackers_user_id',
    'idx_tracker_entries_user_id',
    'idx_tracker_entries_tracker_id_occurred_at_desc'
  )
ORDER BY indexname;

-- 5) Permission smoke tests (run as authenticated user)
-- NOTE: These are example queries. Execute after setting auth.uid() by logging in via Supabase.
-- Example insert (should succeed when user_id = auth.uid()):
-- INSERT INTO public.trackers (id, user_id, title, value_type, created_at, updated_at)
-- VALUES (gen_random_uuid(), auth.uid(), 'Test Tracker', 'number', now(), now());
--
-- Example select (should return only own rows):
-- SELECT id, user_id, title FROM public.trackers LIMIT 10;
--
-- Example forbidden insert (should fail):
-- INSERT INTO public.trackers (id, user_id, title, value_type, created_at, updated_at)
-- VALUES (gen_random_uuid(), '00000000-0000-0000-0000-000000000000', 'Bad', 'number', now(), now());

-- why: add quick generated/index verification
