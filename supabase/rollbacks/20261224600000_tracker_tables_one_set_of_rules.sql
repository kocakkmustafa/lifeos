-- Way back from 20261224600000_tracker_tables_one_set_of_rules.sql to the older form
-- (supabase/local/older_tracker_form.sql). Not a migration: the CLI never reads this folder.
-- Run it by hand (the file is one transaction), then mark the migration as reverted.
-- It is written for a database that started from that older form: it makes the extra
-- policies and the change-time triggers again, the triggers on public.set_updated_at. A
-- database built fresh from the migrations never had them and does not need it. The
-- policies are made for the role authenticated with the own-row condition; a database whose
-- extra rules had other roles or another function gets these instead.
BEGIN;
SELECT pg_catalog.set_config('lock_timeout', '10s', true);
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
COMMIT;
