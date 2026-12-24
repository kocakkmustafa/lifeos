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
-- SCAN 1 (client-callable functions, all rules). Schemas: public and graphql_public. supabase/config.toml
-- [api] schemas serves only public; graphql_public stays in the scan because the API serves it by default
-- (extra_search_path only widens name lookup, it exposes nothing). graphql_public.graphql() is the platform's
-- placeholder once pg_graphql is dropped and is callable by anon/authenticated, so it is examined. If
-- [api] schemas grows, add the schema to _s9.schemas() below.
-- Roles: anon, authenticated, and PUBLIC. A function is client-callable if EXECUTE is held by anon or
-- authenticated per has_function_privilege (inherited grants count, so a grant to PUBLIC, or the NULL-acl
-- default which grants PUBLIC, reaches both roles; the PUBLIC canary proves it). service_role and postgres are not clients.
-- Violation rules (case-insensitive, scanning prosrc plus pg_get_functiondef so BEGIN ATOMIC bodies are covered):
--   set_config           - any mention of set_config, qualified or quoted
--   set request.*        - SET [LOCAL|SESSION] request.<x>, whitespace and double quotes tolerated
--   reset                - the word RESET (RESET request.jwt.claims / RESET ALL clear the claims, which makes the
--                          guard skip its anonymous refusal)
--   dynamic execute      - the word EXECUTE anywhere in the definition
--   alter role/db/system - ALTER ROLE|USER|DATABASE|SYSTEM (can persist a request.* default)
--   proconfig request.*  - a function-level SET of a request.* setting
--   language             - any language other than sql / plpgsql
-- SECURITY DEFINER and INVOKER get the same check. Canaries exist for: set_config (plpgsql, sql, BEGIN ATOMIC,
-- quoted), set request.*, reset, dynamic execute, alter role, and the authenticated, anon and PUBLIC grant
-- paths. NO canary for: the proconfig rule (the migration role cannot create a function with
-- SET request.jwt.claims, "permission denied to set parameter"; the rule stays in the scan) and the language
-- rule (no other language is installable here).
-- Aggregates (prokind 'a') are not scanned (no body); instead the test FAILS if any client-callable aggregate
-- exists in the covered schemas.
--
-- SCAN 2 (every function and procedure of the repo's own schemas, regardless of grants; claims writes only:
-- set_config, SET request.*, RESET, plus the dynamic EXECUTE rule of scan 1). A client reaches non-granted functions through DML (trigger functions, see
-- pg_trigger.tgfoid) or as helpers inside an RPC. Schemas: public, ai_gateway_private, mcp_private, i.e. the
-- schemas the migrations create (grep "create schema" supabase/migrations: ai_gateway_private, mcp_private;
-- everything else is public). Canaries: a trigger function, a non-granted helper and a non-granted dynamic-EXECUTE helper.
--
-- There is deliberately NO allowlist: on main nothing matches (checked against the migrated local database). If a legitimate function ever must match, add an
-- exact-signature allowlist with a one-line reason and make the test fail when an entry no longer exists or no
-- longer matches. Do not exclude by pattern. Regex false positives (a word in a comment) fail closed.
-- The count of examined functions fails only on zero; a canary self-test proves the detectors work.
--
-- What this does NOT prove: it is a static text check, not a proof. It does not follow indirection (a callable
-- function calling a helper that is not in a scanned schema), does not read extension code (e.g. behind
-- graphql.resolve, or functions pg_graphql may reach through `extensions` on the search path) or schemas that
-- are not exposed/not the repo's, does not catch a GUC written through UPDATE pg_settings ... WHERE name = 'request.jwt.claims' (matches no rule
-- in either scan), does not catch quoted or commented forms such as SET "request"."jwt"... split
-- across comments, unicode-escaped names (U&"..."), or query_to_xml-style indirection, and C/internal functions
-- are only rejected by language. It reads the freshly migrated local database, not the live one.
\set ON_ERROR_STOP on
BEGIN;

CREATE SCHEMA _s9;

CREATE FUNCTION _s9.schemas() RETURNS text[] LANGUAGE sql IMMUTABLE AS $f$
  SELECT ARRAY['public', 'graphql_public']
$f$;

CREATE FUNCTION _s9.repo_schemas() RETURNS text[] LANGUAGE sql IMMUTABLE AS $f$
  SELECT ARRAY['public', 'ai_gateway_private', 'mcp_private']
$f$;

-- The claims-write rules shared by both scans.
CREATE FUNCTION _s9.claims_rules(txt text) RETURNS text[] LANGUAGE sql IMMUTABLE AS $f$
  SELECT array_remove(ARRAY[
    CASE WHEN txt ~ 'set_config' THEN 'set_config' END,
    CASE WHEN txt ~ '\mset\s+(local\s+|session\s+)?"?request"?\s*\.' THEN 'set request.*' END,
    CASE WHEN txt ~ '\mreset\M' THEN 'reset' END
  ], NULL)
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
       AND (has_function_privilege('anon', p.oid, 'EXECUTE')
            OR has_function_privilege('authenticated', p.oid, 'EXECUTE'))
  )
  SELECT fn.sig, fn.prosecdef,
         _s9.claims_rules(fn.txt) || array_remove(ARRAY[
           CASE WHEN fn.txt ~ '\mexecute\M' THEN 'dynamic execute' END,
           CASE WHEN fn.txt ~ '\malter\s+(role|user|database|system)\M' THEN 'alter role/db/system' END,
           CASE WHEN EXISTS (SELECT 1 FROM unnest(fn.proconfig) c WHERE lower(c) ~ '^"?request\.')
                THEN 'proconfig request.*' END,
           CASE WHEN fn.lanname NOT IN ('sql', 'plpgsql') THEN 'language ' || fn.lanname END
         ], NULL)
    FROM fn
$f$;

-- Scan 2: every function/procedure of the repo's schemas, grants ignored; one row each.
CREATE FUNCTION _s9.scan_all() RETURNS TABLE (sig text, reasons text[])
LANGUAGE sql STABLE AS $f$
  SELECT format('%I.%I(%s)', n.nspname, p.proname, pg_get_function_identity_arguments(p.oid)),
         _s9.claims_rules(lower(coalesce(p.prosrc, '') || E'\n' || pg_get_functiondef(p.oid)))
         || array_remove(ARRAY[
              CASE WHEN lower(coalesce(p.prosrc, '') || E'\n' || pg_get_functiondef(p.oid)) ~ '\mexecute\M'
                   THEN 'dynamic execute' END
            ], NULL)
    FROM pg_proc p JOIN pg_namespace n ON n.oid = p.pronamespace
   WHERE n.nspname = ANY (_s9.repo_schemas()) AND p.prokind IN ('f', 'p', 'w')
$f$;

-- ------------------------------------------------------------ REAL CATALOG
DO $real$
DECLARE n integer; n_def integer; n_all integer; bad text;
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
  SELECT count(*) INTO n_all FROM _s9.scan_all();
  IF n_all = 0 THEN RAISE EXCEPTION 'S9 vacuous: scan 2 examined nothing in %', _s9.repo_schemas(); END IF;
  SELECT string_agg(sig || ' -> ' || array_to_string(reasons, ', '), E'\n  ' ORDER BY sig) INTO bad
    FROM _s9.scan_all() WHERE cardinality(reasons) > 0;
  IF bad IS NOT NULL THEN
    RAISE EXCEPTION E'S9 violated (scan 2, any function incl. triggers/helpers):\n  %', bad;
  END IF;
  SELECT string_agg(p.oid::regprocedure::text, ', ') INTO bad
    FROM pg_proc p JOIN pg_namespace ns ON ns.oid = p.pronamespace
   WHERE p.prokind = 'a' AND ns.nspname = ANY (_s9.schemas())
     AND (has_function_privilege('anon', p.oid, 'EXECUTE') OR has_function_privilege('authenticated', p.oid, 'EXECUTE'));
  IF bad IS NOT NULL THEN RAISE EXCEPTION 'S9: client-callable aggregate(s) are not scanned: %', bad; END IF;
  RAISE NOTICE 'S9 scan 2 examined % functions in %', n_all, _s9.repo_schemas();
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
CREATE FUNCTION public._s9_c_reset() RETURNS void LANGUAGE plpgsql AS
$f$ BEGIN RESET ALL; END $f$;
CREATE FUNCTION public._s9_c_quoted() RETURNS void LANGUAGE plpgsql AS
$f$ BEGIN SET LOCAL   "request" .jwt.claims = '{}'; END $f$;
-- Scan 2 canaries: a trigger function and a helper, neither granted to any client role.
CREATE FUNCTION public._s9_c_trig() RETURNS trigger LANGUAGE plpgsql AS
$f$ BEGIN PERFORM set_config('request.jwt.claims', '{}', true); RETURN NEW; END $f$;
CREATE FUNCTION public._s9_c_helper() RETURNS void LANGUAGE sql AS $f$ RESET request.jwt.claims $f$;
CREATE FUNCTION public._s9_c_dyn() RETURNS void LANGUAGE plpgsql AS
$f$ BEGIN EXECUTE 'select set_' || 'config(''request.jwt.claims'', ''{}'', true)'; END $f$;
CREATE FUNCTION public._s9_c_clean() RETURNS integer LANGUAGE sql AS $f$ SELECT 1 $f$;

REVOKE ALL ON FUNCTION public._s9_c_setcfg(), public._s9_c_exec(), public._s9_c_sqlcfg(),
  public._s9_c_setlocal(), public._s9_c_atomic(), public._s9_c_alter(),
  public._s9_c_public(), public._s9_c_service(), public._s9_c_clean(), public._s9_c_reset(),
  public._s9_c_quoted(), public._s9_c_trig(), public._s9_c_helper(), public._s9_c_dyn()
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public._s9_c_setcfg(), public._s9_c_exec(),
  public._s9_c_atomic(), public._s9_c_clean(), public._s9_c_reset() TO authenticated;
GRANT EXECUTE ON FUNCTION public._s9_c_sqlcfg(), public._s9_c_setlocal(), public._s9_c_alter(), public._s9_c_quoted() TO anon;
GRANT EXECUTE ON FUNCTION public._s9_c_public() TO PUBLIC;
GRANT EXECUTE ON FUNCTION public._s9_c_service() TO service_role;

DO $self$
DECLARE
  r record; got text[]; n_flagged integer;
  want text[][] := ARRAY[
    ['_s9_c_setcfg', 'set_config'], ['_s9_c_exec', 'dynamic execute'], ['_s9_c_sqlcfg', 'set_config'],
    ['_s9_c_setlocal', 'set request.*'],
    ['_s9_c_atomic', 'set_config'], ['_s9_c_alter', 'alter role/db/system'], ['_s9_c_public', 'set_config'], ['_s9_c_reset', 'reset'], ['_s9_c_quoted', 'set request.*']];
  i integer;
BEGIN
  FOR i IN 1 .. array_length(want, 1) LOOP
    SELECT reasons INTO got FROM _s9.scan() WHERE sig = format('public.%I()', want[i][1]);
    IF got IS NULL THEN RAISE EXCEPTION 'S9 self-test: % was not examined', want[i][1]; END IF;
    IF NOT (want[i][2] = ANY (got)) THEN
      RAISE EXCEPTION 'S9 self-test: % was not flagged as % (got %)', want[i][1], want[i][2], got;
    END IF;
  END LOOP;
  IF EXISTS (SELECT 1 FROM _s9.scan() WHERE sig IN ('public._s9_c_trig()', 'public._s9_c_helper()', 'public._s9_c_dyn()')) THEN
    RAISE EXCEPTION 'S9 self-test: non-granted canaries must not be in scan 1';
  END IF;
  -- 13 = the 11 literal-text canaries + _s9_c_exec (granted, but scan 2 ignores grants) + _s9_c_dyn.
  IF (SELECT count(*) FROM _s9.scan_all() WHERE cardinality(reasons) > 0 AND sig ~ '_s9_c_') <> 13 THEN
    RAISE EXCEPTION 'S9 self-test: scan 2 did not flag the trigger and helper canaries';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM _s9.scan_all() WHERE sig = 'public._s9_c_trig()' AND cardinality(reasons) > 0)
     OR NOT EXISTS (SELECT 1 FROM _s9.scan_all() WHERE sig = 'public._s9_c_helper()' AND 'reset' = ANY (reasons))
     OR NOT EXISTS (SELECT 1 FROM _s9.scan_all() WHERE sig = 'public._s9_c_dyn()' AND 'dynamic execute' = ANY (reasons)) THEN
    RAISE EXCEPTION 'S9 self-test: scan 2 missed the trigger or helper canary';
  END IF;
  IF EXISTS (SELECT 1 FROM _s9.scan() WHERE sig = 'public._s9_c_service()') THEN
    RAISE EXCEPTION 'S9 self-test: a service_role-only function was examined';
  END IF;
  SELECT reasons INTO got FROM _s9.scan() WHERE sig = 'public._s9_c_clean()';
  IF got IS NULL OR cardinality(got) <> 0 THEN
    RAISE EXCEPTION 'S9 self-test: clean canary missing or flagged (%)', got;
  END IF;
  SELECT count(*) INTO n_flagged FROM _s9.scan() WHERE cardinality(reasons) > 0;
  IF n_flagged <> 9 THEN RAISE EXCEPTION 'S9 self-test: expected 9 flagged canaries, got %', n_flagged; END IF;
END
$self$;
\echo 'PASS S9 SELF-TEST: canaries fire in scan 1 and scan 2; service_role-only is not examined by scan 1'
ROLLBACK;
