-- L2-006: a new function is closed to clients until a migration opens it.
--
-- A hosted project lets anon and authenticated run every function postgres
-- creates in public, and PostgreSQL lets PUBLIC run every new function, so far
-- each migration had to close its functions by name. From here on nobody but
-- the owner may run a new function of postgres until a migration grants it by
-- name; a client right needs a reason in supabase/tests/function_execute_contract.sql.
-- service_role keeps the project default in public (server code), as for tables
-- in 20261223000000 it is narrowed by name where needed.
--
-- Also, nothing of the app needs them:
--   * GraphQL is switched off (the app reads through the REST API);
--   * public.consume_household_invitation is no longer callable by a signed-in
--     user; no screen calls it, household sharing is not part of the app. The
--     server role keeps it.
-- Functions that exist are not touched otherwise.
-- Way back: supabase/rollbacks/20261223210000_function_default_rights.sql.

-- Only without IN SCHEMA can a right of PUBLIC that PostgreSQL gives by itself
-- be taken away; it holds for new functions of postgres in every schema.
ALTER DEFAULT PRIVILEGES FOR ROLE postgres REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;
-- A project has such defaults in public and, set by the platform, in other
-- schemas (storage). Every one of postgres is closed, whatever its schema.
DO $$
DECLARE
  s name;
BEGIN
  FOR s IN
    SELECT DISTINCT n.nspname
      FROM pg_default_acl d
      JOIN pg_namespace n ON n.oid = d.defaclnamespace,
           aclexplode(d.defaclacl) a
     WHERE d.defaclrole = 'postgres'::regrole AND d.defaclobjtype = 'f'
       AND a.grantee IN (0, 'anon'::regrole, 'authenticated'::regrole)
  LOOP
    EXECUTE format('ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA %I '
                   'REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC, anon, authenticated', s);
  END LOOP;
END $$;

REVOKE EXECUTE ON FUNCTION public.consume_household_invitation(text) FROM PUBLIC, anon, authenticated;

-- GraphQL: its schemas and their rights belong to the platform, whose way to
-- switch it off is to drop the extension; its entry point in graphql_public is
-- then replaced by the platform's placeholder, which only answers that GraphQL
-- is off.
DROP EXTENSION IF EXISTS pg_graphql;
