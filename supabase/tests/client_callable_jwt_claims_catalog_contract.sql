-- LIFE-213 D5 (design item S9): catalog contract, no client-callable function can write the JWT claims.
-- Design note §12.2 ("Assumption") and §12.7 (S9), §13 (D5).
--
-- Why: sync_recovery_wrappers_guard() (D1-D4) decides on auth.jwt() claims (amr, is_anonymous). That is only
-- sound if no function a client can call is able to rewrite the request's claims setting
-- (request.jwt.claims). auth.uid() relies on the same assumption today.
--
-- Synthetic LOCAL disposable replay only. Never production. Read-only against the catalog; the self-test part
-- creates canary functions inside one transaction that ends in ROLLBACK, so it leaves nothing behind.
--
-- Schemas covered: public and graphql_public. These are exactly the PostgREST-exposed schemas in
-- supabase/config.toml [api] schemas = ["public", "graphql_public"] (extra_search_path only widens name
-- lookup, it does not expose anything). graphql_public.graphql() is the pg_graphql entry point and is
-- callable by anon/authenticated, so it is examined. If [api] schemas changes, change _s9_schemas below.
--
-- Roles covered: anon, authenticated, and PUBLIC. A function counts as client-callable if EXECUTE is held by
-- anon or authenticated per has_function_privilege (inherited grants, including through PUBLIC, count) or
-- PUBLIC holds EXECUTE in the ACL (a NULL proacl means the default, which grants PUBLIC). service_role and
-- postgres are not clients and are not examined.
--
-- What is a violation (any one of these, case-insensitive, scanning prosrc plus pg_get_functiondef so
-- SQL-standard BEGIN ATOMIC bodies are covered):
--   set_config           - any mention of set_config, qualified or quoted (pg_catalog.set_config, perform ...)
--   dynamic execute      - the word EXECUTE anywhere in the definition
--   set request.*        - SET [LOCAL|SESSION] request.<x>
--   alter role/db/system - ALTER ROLE|USER|DATABASE|SYSTEM (can persist a request.* default)
--   proconfig request.*  - a function-level SET of a request.* setting (e.g. request.jwt.claims)
--   language             - any language other than sql / plpgsql
-- SECURITY DEFINER and SECURITY INVOKER functions get the same check; there is no exemption for either.
-- Trigger functions are examined too when a client role holds EXECUTE on them (they appear in the count);
-- trigger functions that no client role can EXECUTE are out of scope, a client cannot invoke them directly.
--
-- There is deliberately NO allowlist: on main no examined function matches. If a legitimate function ever
-- must match, add an explicit exact-signature allowlist with a one-line reason here, and make the test fail
-- when an allowlisted entry no longer exists or no longer matches. Do not exclude by pattern.
--
-- The test cannot pass vacuously: it asserts a non-zero number of functions examined, and a self-test with
-- canary functions proves that every rule and every role path fires (and that a service_role-only function
-- is not examined).
--
-- What this does NOT prove: it is a static text check, not a proof. It does not follow indirection (a
-- callable function that calls a non-callable helper which writes the setting), does not look inside
-- extension code behind graphql.resolve or other extension schemas, does not see C/internal functions'
-- behaviour (those are rejected by language instead), and reads the freshly migrated local database, not
-- the live one.
\set ON_ERROR_STOP on
BEGIN;

CREATE SCHEMA _s9;

CREATE FUNCTION _s9.schemas() RETURNS text[] LANGUAGE sql IMMUTABLE AS $f$
  SELECT ARRAY['public', 'graphql_public']
$f$;

-- One row per EXAMINED function (client-callable); reasons is empty when it is clean.
CREATE FUNCTION _s9.scan() RETURNS TABLE (sig text, secdef boolean, reasons text[])
LANGUAGE sql STABLE AS $f$
  WITH fn AS (
    SELECT p.oid,
           format('%I.%I(%s)', n.nspname, p.proname, pg_get_function_identity_arguments(p.oid)) AS sig,
           l.lanname, p.prosecdef, p.proconfig,
           lower(coalesce(p.prosrc, '') || E'\n' || pg_get_functiondef(p.oid)) AS txt
      FROM pg_proc p
      JOIN pg_namespace n ON n.oid = p.pronamespace
      JOIN pg_language l ON l.oid = p.prolang
     WHERE n.nspname = ANY (_s9.schemas())
       AND p.prokind IN ('f', 'p', 'w')
       AND (   has_function_privilege('anon', p.oid, 'EXECUTE')
            OR has_function_privilege('authenticated', p.oid, 'EXECUTE')
            OR EXISTS (SELECT 1
                         FROM aclexplode(coalesce(p.proacl, acldefault('f', p.proowner))) a
                        WHERE a.grantee = 0 AND a.privilege_type = 'EXECUTE'))
  )
  SELECT fn.sig, fn.prosecdef,
         array_remove(ARRAY[
           CASE WHEN fn.txt ~ 'set_config' THEN 'set_config' END,
           CASE WHEN fn.txt ~ '\mexecute\M' THEN 'dynamic execute' END,
           CASE WHEN fn.txt ~ '\mset\s+(local\s+|session\s+)?"?request\.' THEN 'set request.*' END,
           CASE WHEN fn.txt ~ '\malter\s+(role|user|database|system)\M' THEN 'alter role/db/system' END,
           CASE WHEN EXISTS (SELECT 1 FROM unnest(fn.proconfig) c WHERE lower(c) ~ '^"?request\.')
                THEN 'proconfig request.*' END,
           CASE WHEN fn.lanname NOT IN ('sql', 'plpgsql') THEN 'language ' || fn.lanname END
         ], NULL)
    FROM fn
$f$;

-- ------------------------------------------------------------ REAL CATALOG
DO $real$
DECLARE n integer; n_def integer; bad text;
BEGIN
  SELECT count(*), count(*) FILTER (WHERE secdef) INTO n, n_def FROM _s9.scan();
  IF n = 0 THEN
    RAISE EXCEPTION 'S9 vacuous: no client-callable function was examined in %', _s9.schemas();
  END IF;
  SELECT string_agg(sig || ' -> ' || array_to_string(reasons, ', '), E'\n  ' ORDER BY sig) INTO bad
    FROM _s9.scan() WHERE cardinality(reasons) > 0;
  IF bad IS NOT NULL THEN
    RAISE EXCEPTION E'S9 violated: client-callable function(s) could write request.jwt.claims:\n  %', bad;
  END IF;
  RAISE NOTICE 'S9 examined % client-callable functions (% security definer) in %: none writes the claims',
    n, n_def, _s9.schemas();
END
$real$;
\echo 'PASS S9 REAL CATALOG: no client-callable function in public/graphql_public carries a claims-writing construct'

-- ------------------------------------------------------------ SELF-TEST (canaries)
-- The detector must fire for every rule and every role path, and ignore service_role-only functions.
-- (No canary for the proconfig rule: the migration role is not allowed to create a function with
-- SET request.jwt.claims, 'permission denied to set parameter', which is itself a guard; the rule stays.)
CREATE FUNCTION public._s9_c_setcfg() RETURNS void LANGUAGE plpgsql AS
$f$ BEGIN PERFORM pg_catalog.set_config('request.jwt.claims', '{}', true); END $f$;
CREATE FUNCTION public._s9_c_exec() RETURNS void LANGUAGE plpgsql AS
$f$ BEGIN EXECUTE 'select 1'; END $f$;
CREATE FUNCTION public._s9_c_sqlcfg() RETURNS text LANGUAGE sql AS
$f$ SELECT "pg_catalog"."set_config"('request.jwt.claims', '{}', true) $f$;
CREATE FUNCTION public._s9_c_setlocal() RETURNS void LANGUAGE plpgsql AS
$f$ BEGIN SET LOCAL request.jwt.claims = '{}'; END $f$;
CREATE FUNCTION public._s9_c_atomic() RETURNS text LANGUAGE sql
  BEGIN ATOMIC SELECT set_config('request.jwt.claims', '{}', true); END;
CREATE FUNCTION public._s9_c_alter() RETURNS void LANGUAGE plpgsql AS
$f$ BEGIN ALTER ROLE authenticator SET request.jwt.claims = '{}'; END $f$;
CREATE FUNCTION public._s9_c_public() RETURNS text LANGUAGE sql AS
$f$ SELECT set_config('request.jwt.claims', '{}', true) $f$;
CREATE FUNCTION public._s9_c_service() RETURNS text LANGUAGE sql AS
$f$ SELECT set_config('request.jwt.claims', '{}', true) $f$;
CREATE FUNCTION public._s9_c_clean() RETURNS integer LANGUAGE sql AS $f$ SELECT 1 $f$;

REVOKE ALL ON FUNCTION public._s9_c_setcfg(), public._s9_c_exec(), public._s9_c_sqlcfg(),
  public._s9_c_setlocal(), public._s9_c_atomic(), public._s9_c_alter(),
  public._s9_c_public(), public._s9_c_service(), public._s9_c_clean()
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public._s9_c_setcfg(), public._s9_c_exec(),
  public._s9_c_atomic(), public._s9_c_clean() TO authenticated;
GRANT EXECUTE ON FUNCTION public._s9_c_sqlcfg(), public._s9_c_setlocal(), public._s9_c_alter() TO anon;
GRANT EXECUTE ON FUNCTION public._s9_c_public() TO PUBLIC;
GRANT EXECUTE ON FUNCTION public._s9_c_service() TO service_role;

DO $self$
DECLARE
  r record; got text[]; n_flagged integer;
  want text[][] := ARRAY[
    ['_s9_c_setcfg', 'set_config'], ['_s9_c_exec', 'dynamic execute'], ['_s9_c_sqlcfg', 'set_config'],
    ['_s9_c_setlocal', 'set request.*'],
    ['_s9_c_atomic', 'set_config'], ['_s9_c_alter', 'alter role/db/system'], ['_s9_c_public', 'set_config']];
  i integer;
BEGIN
  FOR i IN 1 .. array_length(want, 1) LOOP
    SELECT reasons INTO got FROM _s9.scan() WHERE sig = format('public.%I()', want[i][1]);
    IF got IS NULL THEN RAISE EXCEPTION 'S9 self-test: % was not examined', want[i][1]; END IF;
    IF NOT (want[i][2] = ANY (got)) THEN
      RAISE EXCEPTION 'S9 self-test: % was not flagged as % (got %)', want[i][1], want[i][2], got;
    END IF;
  END LOOP;
  IF EXISTS (SELECT 1 FROM _s9.scan() WHERE sig = 'public._s9_c_service()') THEN
    RAISE EXCEPTION 'S9 self-test: a service_role-only function was examined';
  END IF;
  SELECT reasons INTO got FROM _s9.scan() WHERE sig = 'public._s9_c_clean()';
  IF got IS NULL OR cardinality(got) <> 0 THEN
    RAISE EXCEPTION 'S9 self-test: clean canary missing or flagged (%)', got;
  END IF;
  SELECT count(*) INTO n_flagged FROM _s9.scan() WHERE cardinality(reasons) > 0;
  IF n_flagged <> 7 THEN RAISE EXCEPTION 'S9 self-test: expected 7 flagged canaries, got %', n_flagged; END IF;
END
$self$;
\echo 'PASS S9 SELF-TEST: every rule and role path fires on canaries; service_role-only is not examined'
ROLLBACK;
