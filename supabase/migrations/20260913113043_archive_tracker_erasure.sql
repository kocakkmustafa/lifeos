-- Deploy and verify this migration before releasing the erasure-aware client.
-- Permanent erasure IDs are immutable, content-free and account-scoped.
CREATE TABLE IF NOT EXISTS public.tracker_erasure_markers (
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  id uuid NOT NULL,
  entity_type text NOT NULL CHECK (entity_type IN ('tracker', 'entry', 'plan')),
  deleted_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, id)
);
ALTER TABLE public.tracker_erasure_markers ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON public.tracker_erasure_markers FROM PUBLIC, anon, authenticated, service_role;
GRANT SELECT, INSERT ON public.tracker_erasure_markers TO authenticated;
GRANT SELECT ON public.tracker_erasure_markers TO service_role;

DROP POLICY IF EXISTS tracker_erasure_markers_select_own ON public.tracker_erasure_markers;
CREATE POLICY tracker_erasure_markers_select_own ON public.tracker_erasure_markers
  FOR SELECT TO authenticated USING ((SELECT auth.uid()) = user_id);
DROP POLICY IF EXISTS tracker_erasure_markers_insert_own ON public.tracker_erasure_markers;
CREATE POLICY tracker_erasure_markers_insert_own ON public.tracker_erasure_markers
  FOR INSERT TO authenticated WITH CHECK ((SELECT auth.uid()) = user_id);

-- All source writes and erasures for one account serialize at the same lock.
-- This covers writes from older clients, including an INSERT waiting while
-- the erasure transaction commits. No network work holds the database lock.
CREATE OR REPLACE FUNCTION public.lifeos_guard_erased_tracker_record()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
BEGIN
  -- A REPEATABLE READ snapshot can predate the erasure despite waiting for
  -- its lock. PostgREST's normal READ COMMITTED writes use a fresh lookup;
  -- stale-snapshot writers must retry instead of resurrecting private data.
  IF current_setting('transaction_isolation') NOT IN ('read committed', 'read uncommitted') THEN
    RAISE EXCEPTION 'Erasure-protected writes require READ COMMITTED' USING ERRCODE = '40001';
  END IF;
  IF current_user IN ('authenticated', 'anon') AND
     auth.uid() IS DISTINCT FROM NEW.user_id THEN
    RAISE EXCEPTION 'Tracker write owner mismatch' USING ERRCODE = '42501';
  END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(NEW.user_id::text, 72623));
  IF TG_TABLE_NAME = 'tracker_erasure_markers' THEN
    RETURN NEW;
  END IF;
  IF EXISTS (SELECT 1 FROM public.tracker_erasure_markers m
             WHERE m.user_id = NEW.user_id AND m.id = NEW.id) THEN
    RAISE EXCEPTION 'Record was permanently erased' USING ERRCODE = '23514';
  END IF;
  IF TG_TABLE_NAME = 'tracker_entries' THEN
    IF EXISTS (SELECT 1 FROM public.tracker_erasure_markers m
               WHERE m.user_id = NEW.user_id AND m.id = NEW.tracker_id
                 AND m.entity_type = 'tracker') THEN
      RAISE EXCEPTION 'Tracker was permanently erased' USING ERRCODE = '23514';
    END IF;
  END IF;
  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION public.lifeos_guard_erased_tracker_record() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.lifeos_guard_erased_tracker_record() TO authenticated, service_role;

DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['trackers', 'tracker_entries',
    'encrypted_sync_records', 'tracker_erasure_markers'] LOOP
    EXECUTE format('DROP TRIGGER IF EXISTS lifeos_erasure_guard ON public.%I', t);
    EXECUTE format('CREATE TRIGGER lifeos_erasure_guard BEFORE INSERT OR UPDATE ON public.%I '
      'FOR EACH ROW EXECUTE FUNCTION public.lifeos_guard_erased_tracker_record()', t);
  END LOOP;
END;
$$;

-- SECURITY INVOKER: ordinary owner RLS remains in force. The caller cannot
-- supply an owner or gain service-role access. Multiple calls are idempotent.
-- Encrypted descendants are identified by the client after authenticated
-- decryption; unreadable/unknown descendants must remain pending in the UI.
CREATE OR REPLACE FUNCTION public.erase_tracker_records(
  tracker_ids uuid[], entry_ids uuid[] DEFAULT '{}', plan_ids uuid[] DEFAULT '{}'
) RETURNS boolean LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
DECLARE owner_id uuid := auth.uid();
BEGIN
  IF current_setting('transaction_isolation') NOT IN ('read committed', 'read uncommitted') THEN
    RAISE EXCEPTION 'Erasure requires READ COMMITTED' USING ERRCODE = '40001';
  END IF;
  IF owner_id IS NULL THEN
    RAISE EXCEPTION 'Authentication required' USING ERRCODE = '42501';
  END IF;
  IF tracker_ids IS NULL OR entry_ids IS NULL OR plan_ids IS NULL OR
     cardinality(tracker_ids) + cardinality(entry_ids) + cardinality(plan_ids) > 5000 OR
     array_position(tracker_ids, NULL) IS NOT NULL OR
     array_position(entry_ids, NULL) IS NOT NULL OR array_position(plan_ids, NULL) IS NOT NULL THEN
    RAISE EXCEPTION 'Invalid erasure batch' USING ERRCODE = '22023';
  END IF;
  PERFORM pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(owner_id::text, 72623));

  INSERT INTO public.tracker_erasure_markers (user_id, id, entity_type)
    SELECT owner_id, id, 'tracker' FROM unnest(tracker_ids) AS id
    ON CONFLICT (user_id, id) DO NOTHING;
  INSERT INTO public.tracker_erasure_markers (user_id, id, entity_type)
    SELECT owner_id, e.id, 'entry' FROM public.tracker_entries e
      WHERE e.user_id = owner_id AND e.tracker_id = ANY(tracker_ids)
    ON CONFLICT (user_id, id) DO NOTHING;
  INSERT INTO public.tracker_erasure_markers (user_id, id, entity_type)
    SELECT owner_id, id, 'entry' FROM unnest(entry_ids) AS id
    ON CONFLICT (user_id, id) DO NOTHING;
  INSERT INTO public.tracker_erasure_markers (user_id, id, entity_type)
    SELECT owner_id, id, 'plan' FROM unnest(plan_ids) AS id
    ON CONFLICT (user_id, id) DO NOTHING;

  DELETE FROM public.tracker_entries e WHERE e.user_id = owner_id AND
    (e.tracker_id = ANY(tracker_ids) OR e.id = ANY(entry_ids));
  DELETE FROM public.trackers t WHERE t.user_id = owner_id AND t.id = ANY(tracker_ids);
  DELETE FROM public.encrypted_sync_records e WHERE e.user_id = owner_id AND
    EXISTS (SELECT 1 FROM public.tracker_erasure_markers m
            WHERE m.user_id = owner_id AND m.id = e.id);
  RETURN true;
END;
$$;
REVOKE ALL ON FUNCTION public.erase_tracker_records(uuid[], uuid[], uuid[]) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.erase_tracker_records(uuid[], uuid[], uuid[]) TO authenticated;
