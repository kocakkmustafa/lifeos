-- L2-006: a function that postgres creates is closed to every client role until
-- a migration opens it by name (20261223210000_function_default_rights.sql).
-- Runs on the local stack and on the replay with the default rights of a hosted
-- project (supabase/local/replay.py). Everything is rolled back.
\set ON_ERROR_STOP on

BEGIN;

DO $$
BEGIN
  IF current_user <> 'postgres' THEN
    RAISE EXCEPTION 'run as postgres: the defaults under test are those of postgres, not of %', current_user;
  END IF;
END $$;

CREATE FUNCTION public.default_rights_probe() RETURNS int LANGUAGE sql AS $$ SELECT 1 $$;
CREATE SCHEMA default_rights_probe_private;
CREATE FUNCTION default_rights_probe_private.probe() RETURNS int LANGUAGE sql AS $$ SELECT 1 $$;

DO $$
DECLARE
  fn text;
  r text;
BEGIN
  FOREACH fn IN ARRAY ARRAY['public.default_rights_probe()', 'default_rights_probe_private.probe()'] LOOP
    FOREACH r IN ARRAY ARRAY['anon', 'authenticated'] LOOP
      IF has_function_privilege(r, fn, 'EXECUTE') THEN
        RAISE EXCEPTION '% may run the new function % without a grant', r, fn;
      END IF;
    END LOOP;
    IF EXISTS (SELECT 1 FROM pg_proc p, aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                WHERE p.oid = fn::regprocedure AND a.grantee = 0) THEN
      RAISE EXCEPTION 'PUBLIC may run the new function %', fn;
    END IF;
  END LOOP;
  -- The server role keeps the project default in public, whatever it is.
  IF has_function_privilege('service_role', 'public.default_rights_probe()', 'EXECUTE') IS DISTINCT FROM
     EXISTS (SELECT 1 FROM pg_default_acl d, aclexplode(d.defaclacl) a
              WHERE d.defaclrole = 'postgres'::regrole AND d.defaclnamespace = 'public'::regnamespace
                AND d.defaclobjtype = 'f' AND a.grantee = 'service_role'::regrole) THEN
    RAISE EXCEPTION 'service_role right on a new function differs from the project default';
  END IF;

  -- No default of postgres, in any schema, opens new functions to a client.
  IF EXISTS (SELECT 1 FROM pg_default_acl d, aclexplode(d.defaclacl) a
              WHERE d.defaclrole = 'postgres'::regrole AND d.defaclobjtype = 'f'
                AND a.grantee IN (0, 'anon'::regrole, 'authenticated'::regrole)) THEN
    RAISE EXCEPTION 'a default of postgres still opens new functions to PUBLIC, anon or authenticated';
  END IF;

  IF has_function_privilege('authenticated', 'public.consume_household_invitation(text)', 'EXECUTE') THEN
    RAISE EXCEPTION 'a signed-in user may still accept a household invitation';
  END IF;

  -- GraphQL is off: the extension is not installed, and nothing a client may run
  -- in its schemas reaches a resolver. Its schemas and their rights belong to the
  -- platform, so these two facts are what is asserted.
  IF EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'pg_graphql') THEN
    RAISE EXCEPTION 'the GraphQL extension is still installed';
  END IF;
  FOR fn, r IN
    SELECT p.oid::regprocedure::text, c.r
      FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
     CROSS JOIN unnest(ARRAY['anon', 'authenticated']) AS c(r)
     WHERE n.nspname IN ('graphql', 'graphql_public')
       AND has_schema_privilege(c.r, n.oid, 'USAGE') AND has_function_privilege(c.r, p.oid, 'EXECUTE')
       AND (n.nspname = 'graphql'
            OR CASE WHEN p.prokind IN ('f', 'p') THEN pg_get_functiondef(p.oid) ELSE p.prosrc END ~* '\mgraphql"?\s*\.'
            OR p.prolang NOT IN (SELECT oid FROM pg_language WHERE lanname IN ('sql', 'plpgsql')))
  LOOP
    RAISE EXCEPTION '% may still reach GraphQL through %', r, fn;
  END LOOP;
END $$;

SELECT 'function_default_rights_contract PASS' AS result;
ROLLBACK;
