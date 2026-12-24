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
  identity_data jsonb NOT NULL DEFAULT '{}'::jsonb,
  provider text NOT NULL,
  created_at timestamptz DEFAULT now(),
  UNIQUE (provider_id, provider)
);
GRANT ALL ON auth.users, auth.sessions, auth.identities TO postgres WITH GRANT OPTION;
CREATE FUNCTION auth.jwt() RETURNS jsonb LANGUAGE sql STABLE AS
  $$ SELECT nullif(current_setting('request.jwt.claims', true), '')::jsonb $$;
CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS
  $$ SELECT (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'sub')::uuid $$;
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
