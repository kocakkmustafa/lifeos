-- Stand-in of pg_graphql for supabase/local/ci_rights_run.py: the objects a client reaches
-- through it, with the owner they have on the stack. The resolver answers a fixed text; what
-- the contracts read is who may run it, not what it does.
CREATE SCHEMA graphql;
CREATE FUNCTION graphql.resolve(query text DEFAULT NULL, variables jsonb DEFAULT '{}',
                                "operationName" text DEFAULT NULL, extensions jsonb DEFAULT NULL)
  RETURNS jsonb LANGUAGE sql AS $$ SELECT '{"data": null}'::jsonb $$;
-- The entry point the API serves; on the stack the platform's event trigger creates it and adds
-- it to the extension.
CREATE FUNCTION graphql_public.graphql("operationName" text DEFAULT NULL, query text DEFAULT NULL,
                                       variables jsonb DEFAULT NULL, extensions jsonb DEFAULT NULL)
  RETURNS jsonb LANGUAGE sql AS $$ SELECT graphql.resolve(query, coalesce(variables, '{}'), "operationName", extensions) $$;
