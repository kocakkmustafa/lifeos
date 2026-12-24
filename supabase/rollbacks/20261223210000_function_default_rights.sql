-- Way back from 20261223210000_function_default_rights.sql. Not a migration: the
-- CLI never reads this folder. Run it by hand in ONE transaction, then mark the
-- migration as reverted in the history. Functions created in between keep the
-- rights they were given. The first three statements give back the defaults of a
-- hosted project; skip them on a database that never had those defaults.
ALTER DEFAULT PRIVILEGES FOR ROLE postgres GRANT EXECUTE ON FUNCTIONS TO PUBLIC;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  GRANT EXECUTE ON FUNCTIONS TO anon, authenticated;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA storage
  GRANT EXECUTE ON FUNCTIONS TO anon, authenticated;

GRANT EXECUTE ON FUNCTION public.consume_household_invitation(text) TO authenticated;

DO $$
DECLARE
  s text;
BEGIN
  FOREACH s IN ARRAY ARRAY['graphql', 'graphql_public'] LOOP
    IF to_regnamespace(s) IS NOT NULL THEN
      EXECUTE format('GRANT USAGE ON SCHEMA %I TO anon, authenticated', s);
    END IF;
  END LOOP;
END $$;
