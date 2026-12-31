-- public.ping(): a guest gets the constant and nothing more; its way back.
-- Reads the catalog; runs on a local database only, everything is rolled back.
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE
  f pg_catalog.pg_proc%ROWTYPE;
  r text;
  open_to_guest text;
BEGIN
  SELECT * INTO STRICT f FROM pg_catalog.pg_proc WHERE oid = 'public.ping()'::regprocedure;
  IF f.prosecdef OR f.provolatile <> 's' OR f.pronargs <> 0 OR f.prorettype <> 'integer'::regtype
     OR f.proconfig IS DISTINCT FROM ARRAY['search_path=""'] OR btrim(f.prosrc, E' \n') <> 'select 1;' THEN
    RAISE EXCEPTION 'ping() is not the constant with caller rights and an empty search path';
  END IF;
  -- Exactly the owner and the guest role hold EXECUTE; no PUBLIC, no grant option.
  SELECT string_agg(a.grantee::regrole::text || CASE WHEN a.is_grantable THEN '*' ELSE '' END, ',' ORDER BY 1) INTO r
    FROM aclexplode(f.proacl) a WHERE a.grantee <> f.proowner;
  IF r IS DISTINCT FROM 'anon' THEN RAISE EXCEPTION 'ping() is open to %', r; END IF;

  SELECT string_agg(c.oid::regclass::text, ', ') INTO open_to_guest
    FROM pg_catalog.pg_class c JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
   WHERE (n.nspname = 'public' OR n.nspname LIKE '%\_private') AND c.relkind IN ('r', 'p', 'v', 'm', 'f')
     AND (has_any_column_privilege('anon', c.oid, 'SELECT, INSERT, UPDATE') OR has_table_privilege('anon', c.oid, 'DELETE'));
  IF open_to_guest IS NOT NULL THEN RAISE EXCEPTION 'a guest may use: %', open_to_guest; END IF;
END $$;

SET LOCAL ROLE anon;
DO $$
BEGIN
  IF public.ping() IS DISTINCT FROM 1 THEN RAISE EXCEPTION 'a guest gets no 1'; END IF;
  BEGIN
    PERFORM 1 FROM public.user_profiles;
    RAISE EXCEPTION USING ERRCODE = 'P0002', MESSAGE = 'a guest read a table';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
END $$;
RESET ROLE;

DO $$
DECLARE r text;
BEGIN
  FOREACH r IN ARRAY ARRAY['authenticated', 'service_role'] LOOP
    EXECUTE format('SET LOCAL ROLE %I', r);
    BEGIN
      PERFORM public.ping();
      RAISE EXCEPTION USING ERRCODE = 'P0002', MESSAGE = r || ' may call ping()';
    EXCEPTION WHEN insufficient_privilege THEN NULL;
    END;
    RESET ROLE;
  END LOOP;
END $$;
\echo 'PASS ping: a guest gets 1, no other role may ask, a guest still reads nothing'

-- The way back removes it (also twice), and the migration can be applied again.
\ir ../rollbacks/20261224920000_ping.sql
\ir ../rollbacks/20261224920000_ping.sql
DO $$ BEGIN
  IF to_regprocedure('public.ping()') IS NOT NULL THEN RAISE EXCEPTION 'the way back leaves ping()'; END IF;
END $$;
\ir ../migrations/20261224920000_ping.sql
DO $$ BEGIN
  IF NOT has_function_privilege('anon', 'public.ping()', 'EXECUTE')
     OR has_function_privilege('authenticated', 'public.ping()', 'EXECUTE') THEN
    RAISE EXCEPTION 'applied again, ping() has other rights';
  END IF;
END $$;
\echo 'PASS ping: way back and applied again'
ROLLBACK;
