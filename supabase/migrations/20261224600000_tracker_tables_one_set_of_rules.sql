-- L2-006: the four tracker tables end with the same triggers and policies, whatever form a
-- database started from (the columns were joined by 20261223190000). A database that began
-- from an older form (supabase/local/older_tracker_form.sql) can carry, beside the rules of the
-- migrations:
--   * the policies entries_{select,insert,update,delete}_own on tracker_entries and
--     user_entries, and categories_{...}_own on user_categories, each beside the *_own policy
--     of the table that the migrations make;
--   * the triggers trg_trackers_updated, trg_entries_updated, trg_entries_updated_at and
--     trg_categories_updated_at, which set updated_at to the server time on every change.
-- Both go. Taking away a permissive policy never widens what anybody may do; the *_own
-- policies stay. updated_at is the author's time of a row, which the sync compares, so the
-- server does not rewrite it; a database built from the migrations has no such trigger.
-- A trigger function that no trigger uses after this and that no migration makes goes too
-- (public.set_updated_at, made by 20260102, stays). No row is changed.
-- Way back: supabase/rollbacks/20261224600000_tracker_tables_one_set_of_rules.sql

-- Waiting for the lock ends after 10 seconds instead of holding up every reader behind it;
-- then run the file again.
SELECT pg_catalog.set_config('lock_timeout', '10s', true);

DO $$
DECLARE
  r record;
  fns oid[] := '{}';
  f oid;
BEGIN
  FOR r IN SELECT g.oid, g.tgname, g.tgfoid, g.tgrelid::regclass AS rel
             FROM pg_catalog.pg_trigger g
             JOIN (VALUES ('public.trackers'::regclass, 'trg_trackers_updated'::name),
                          ('public.tracker_entries'::regclass, 'trg_entries_updated'::name),
                          ('public.user_entries'::regclass, 'trg_entries_updated_at'::name),
                          ('public.user_categories'::regclass, 'trg_categories_updated_at'::name)) v(rel, name)
               ON g.tgrelid = v.rel AND g.tgname = v.name
            WHERE NOT g.tgisinternal LOOP
    fns := fns || r.tgfoid;
    EXECUTE format('DROP TRIGGER %I ON %s', r.tgname, r.rel);
  END LOOP;

  FOREACH f IN ARRAY fns LOOP
    IF NOT EXISTS (SELECT 1 FROM pg_catalog.pg_trigger g WHERE g.tgfoid = f)
       AND EXISTS (SELECT 1 FROM pg_catalog.pg_proc p
                    WHERE p.oid = f AND p.pronamespace = 'public'::regnamespace
                      AND p.proname <> 'set_updated_at') THEN
      EXECUTE format('DROP FUNCTION %s', f::regprocedure);
    END IF;
  END LOOP;

  FOR r IN SELECT p.polname, p.polrelid::regclass AS rel
             FROM pg_catalog.pg_policy p
             JOIN (VALUES ('public.tracker_entries'::regclass, 'entries'),
                          ('public.user_entries'::regclass, 'entries'),
                          ('public.user_categories'::regclass, 'categories')) v(rel, prefix)
               ON p.polrelid = v.rel
            WHERE p.polname IN (v.prefix || '_select_own', v.prefix || '_insert_own',
                                v.prefix || '_update_own', v.prefix || '_delete_own') LOOP
    EXECUTE format('DROP POLICY %I ON %s', r.polname, r.rel);
  END LOOP;
END
$$;
