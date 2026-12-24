-- L2-140: what the local stack of CI ("Gate extras · sql", `supabase db start`) has before our
-- first migration, reduced to the rights the contracts meet there. Only for
-- supabase/local/ci_rights_run.py (own throwaway cluster). Runs as the superuser
-- supabase_admin; migrations, seed and contracts then run as postgres, which is NOT a
-- superuser there.
--
-- What differs from replay_stubs.sql (which runs everything as a superuser postgres):
--   * postgres has CREATEROLE, CREATEDB and BYPASSRLS, owns the database, is a member of the
--     API roles, and owns nothing of the platform schemas;
--   * auth and storage belong to the platform; postgres holds every table right there, with
--     the grant option (the migrations pass rights there on to service_role)
--     (as on the stack, where a trigger on auth.users is the usual pattern);
--   * the run log of pg_cron (cron.job_run_details) is as the extension's own scripts and the
--     stack's after-create script leave it: owned by the platform, SELECT and DELETE for
--     PUBLIC, row security on with the policy of pg_cron (a role that cannot bypass it sees
--     and deletes only the runs under its own user name; a delete of other rows takes zero
--     rows instead of failing); postgres holds every right except TRIGGER, with the grant
--     option, and bypasses row security; on the sequence of run ids only SELECT for PUBLIC.
--     cron.job is left out on purpose: the migrations schedule only where pg_cron is
--     installed, and the job list is asserted by CI itself.
CREATE ROLE postgres LOGIN CREATEROLE CREATEDB BYPASSRLS;
-- The stack lets postgres switch triggers off for a session (supautils); contracts use it.
GRANT SET ON PARAMETER session_replication_role TO postgres;
ALTER DATABASE postgres OWNER TO postgres;
ALTER SCHEMA public OWNER TO postgres;

CREATE ROLE anon NOLOGIN;
CREATE ROLE authenticated NOLOGIN;
CREATE ROLE service_role NOLOGIN BYPASSRLS;
GRANT anon, authenticated, service_role TO postgres;
GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;

CREATE SCHEMA auth;
GRANT USAGE ON SCHEMA auth TO postgres WITH GRANT OPTION;
GRANT USAGE ON SCHEMA auth TO anon, authenticated, service_role;
-- The columns of the platform's tables that our migrations and contracts touch.
CREATE TABLE auth.users (
  instance_id uuid,
  id uuid PRIMARY KEY,
  aud varchar(255),
  role varchar(255),
  email varchar(255),
  encrypted_password varchar(255),
  email_confirmed_at timestamptz,
  raw_app_meta_data jsonb,
  raw_user_meta_data jsonb,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz,
  banned_until timestamptz,
  is_sso_user boolean NOT NULL DEFAULT false,
  deleted_at timestamptz,
  is_anonymous boolean NOT NULL DEFAULT false
);
CREATE TABLE auth.sessions (
  id uuid PRIMARY KEY,
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz,
  not_after timestamptz,
  aal text
);
CREATE TABLE auth.identities (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  provider_id text NOT NULL,
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  identity_data jsonb NOT NULL,
  provider text NOT NULL,
  created_at timestamptz DEFAULT now(),
  UNIQUE (provider_id, provider)
);
GRANT ALL ON auth.users, auth.sessions, auth.identities TO postgres WITH GRANT OPTION;
CREATE FUNCTION auth.jwt() RETURNS jsonb LANGUAGE sql STABLE AS
  $$ SELECT nullif(current_setting('request.jwt.claims', true), '')::jsonb $$;
-- plpgsql and VOLATILE on purpose (the platform's is SQL and STABLE): the planner
-- can then neither inline it nor ask it once before the scan. Which of two
-- policies answers first is the planner's choice and differs between server
-- versions; a contract that leans on that choice fails here and not only in CI.
CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE plpgsql VOLATILE AS
  $$ BEGIN
       RETURN (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'sub')::uuid;
     END $$;
GRANT EXECUTE ON FUNCTION auth.jwt(), auth.uid() TO postgres, anon, authenticated, service_role;

ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  GRANT ALL ON TABLES TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  GRANT ALL ON SEQUENCES TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA public
  GRANT EXECUTE ON FUNCTIONS TO anon, authenticated, service_role;

CREATE SCHEMA storage;
GRANT USAGE ON SCHEMA storage TO postgres, anon, authenticated, service_role;
-- The platform opens new functions of postgres in storage as well, not only in public.
ALTER DEFAULT PRIVILEGES FOR ROLE postgres IN SCHEMA storage
  GRANT EXECUTE ON FUNCTIONS TO anon, authenticated, service_role;
CREATE TABLE storage.buckets (id text PRIMARY KEY, name text NOT NULL UNIQUE, public boolean DEFAULT false);
CREATE TABLE storage.objects (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  bucket_id text REFERENCES storage.buckets(id),
  name text,
  owner_id text
);
ALTER TABLE storage.buckets ENABLE ROW LEVEL SECURITY;
ALTER TABLE storage.objects ENABLE ROW LEVEL SECURITY;
GRANT ALL ON storage.buckets, storage.objects TO postgres WITH GRANT OPTION;
GRANT ALL ON storage.buckets, storage.objects TO anon, authenticated, service_role;

CREATE SCHEMA cron;
CREATE SEQUENCE cron.runid_seq;
CREATE TABLE cron.job_run_details (
  jobid bigint, runid bigint PRIMARY KEY DEFAULT pg_catalog.nextval('cron.runid_seq'), job_pid integer,
  database text, username text, command text, status text, return_message text,
  start_time timestamptz, end_time timestamptz);
-- pg_cron--1.2--1.3.sql and pg_cron--1.4--1.4-1.sql:
GRANT SELECT ON cron.job_run_details TO public;
GRANT DELETE ON cron.job_run_details TO public;
ALTER TABLE cron.job_run_details ENABLE ROW LEVEL SECURITY;
CREATE POLICY cron_job_run_details_policy ON cron.job_run_details
  USING (username OPERATOR(pg_catalog.=) current_user);
GRANT SELECT ON SEQUENCE cron.runid_seq TO public;
-- On the stack table and sequence are members of the extension pg_cron (contracts that list
-- rights tell the extension's own grants to PUBLIC apart by that). This cluster has no pg_cron,
-- so they join the one extension every cluster has; only the membership is read.
ALTER EXTENSION plpgsql ADD SEQUENCE cron.runid_seq;
ALTER EXTENSION plpgsql ADD TABLE cron.job_run_details;
-- the stack's after-create script of pg_cron:
GRANT USAGE ON SCHEMA cron TO postgres WITH GRANT OPTION;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA cron TO postgres WITH GRANT OPTION;
REVOKE TRIGGER ON cron.job_run_details FROM postgres CASCADE;

-- GraphQL as the stack has it (image migrations 20220317095840_pg_graphql and
-- 20260421000001_rescope_pg_graphql_access_trigger, run by the platform role): graphql_public
-- belongs to the platform, which gives the API roles USAGE; the extension's objects belong to the
-- platform too, and its event trigger gives the API roles USAGE on graphql and EXECUTE on the
-- resolver. postgres holds none of these grants, so a REVOKE by postgres takes nothing away.
-- postgres may drop the extension (the stack lets it manage it); then the platform's placeholder
-- takes the place of the entry point. The extension itself is a stand-in
-- (supabase/local/platform_extensions/extension), found through extension_control_path (PostgreSQL 18 on);
-- an older server has no stand-in, and the run prints that.
CREATE SCHEMA graphql_public;
GRANT USAGE ON SCHEMA graphql_public TO postgres, anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA graphql_public GRANT ALL ON FUNCTIONS TO postgres, anon, authenticated, service_role;
CREATE SCHEMA extensions;
-- Owner's rights here stand for the stack, where the platform's extension manager runs the drop
-- with its own role; postgres itself may not create in graphql_public.
CREATE FUNCTION extensions.set_graphql_placeholder() RETURNS event_trigger
  LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp AS $f$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_event_trigger_dropped_objects() WHERE schema_name = 'graphql_public') THEN
    CREATE OR REPLACE FUNCTION graphql_public.graphql("operationName" text DEFAULT NULL, query text DEFAULT NULL,
                                                      variables jsonb DEFAULT NULL, extensions jsonb DEFAULT NULL)
      RETURNS jsonb LANGUAGE plpgsql AS
      $p$ BEGIN RETURN jsonb_build_object('errors', jsonb_build_array(jsonb_build_object('message', 'pg_graphql extension is not enabled.'))); END $p$;
  END IF;
END $f$;
CREATE EVENT TRIGGER issue_graphql_placeholder ON sql_drop WHEN TAG IN ('DROP EXTENSION')
  EXECUTE FUNCTION extensions.set_graphql_placeholder();
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_available_extensions WHERE name = 'pg_graphql') THEN
    SET LOCAL ROLE postgres;
    CREATE EXTENSION pg_graphql;
    RESET ROLE;
    GRANT USAGE ON SCHEMA graphql TO postgres, anon, authenticated, service_role;
    GRANT EXECUTE ON FUNCTION graphql.resolve(text, jsonb, text, jsonb) TO postgres, anon, authenticated, service_role;
    GRANT USAGE ON SCHEMA graphql, graphql_public TO postgres WITH GRANT OPTION;
  ELSE
    RAISE WARNING 'no GraphQL stand-in on this server (needs extension_control_path, PostgreSQL 18): the GraphQL rights are asserted only in CI';
  END IF;
END $$;
