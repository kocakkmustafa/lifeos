-- L2-106: every function that PUBLIC, anon or authenticated may call, by name.
--
-- rls_contract.sql lists SECURITY DEFINER functions only. This file covers all
-- functions of the application schemas, in both directions: a function a client
-- role may call and that is not listed fails, and a listed right that is gone
-- fails too, so the list stays exact. Read only, no fixture.
--
-- It runs twice. On the local stack (`tool/ci_local_extra.sh sql`), and on a
-- replay in which functions made by postgres are executable by anon and
-- authenticated from birth, the default of a hosted Supabase project
-- (supabase/local/replay.py). In the replay "REVOKE ... FROM PUBLIC" alone does
-- not close a function: the migration has to name anon and authenticated.
\set ON_ERROR_STOP on

BEGIN READ ONLY;

DO $$
DECLARE
  unexpected text;
  gone text;
BEGIN
  WITH allowed(role, fn) AS (VALUES
    -- Client RPCs. Each body binds the caller through auth.uid().
    ('authenticated', 'public.erase_sync_records(uuid[])'),
    ('authenticated', 'public.erase_tracker_records(uuid[],uuid[],uuid[])'),
    ('authenticated', 'public.consent_record(uuid,jsonb)'),
    -- L2-220a: one mark of the first month for the caller's own account, only
    -- while its consent to counting is on; no content.
    ('authenticated', 'public.usage_mark(uuid,text,date)'),
    ('authenticated', 'public.mcp_authorize(text,text,text,text[],text,text,text,text,text,text,text,text)'),
    ('authenticated', 'public.mcp_refresh(text,text[],text,text)'),
    ('authenticated', 'public.mcp_revoke(text)'),
    ('authenticated', 'public.mcp_access_log(text)'),
    -- L2-167: who the client is, for the approval screen; null for every refusal.
    ('authenticated', 'public.mcp_client_facts(text,text)'),
    -- L2-223: the policy sync_stop calls it with the rights of the account. It
    -- reads one switch and answers true or raises; it takes no argument.
    ('authenticated', 'public.sync_open()'),
    -- L2-124: the policy sync_sign_in calls it with the rights of the account.
    -- It reads the asking sign-in, its account and the account's row of
    -- sync_access, and answers true or raises; no argument.
    ('authenticated', 'public.sync_sign_in_ok()'),
    -- L2-124: ends the account's other sign-ins for the encrypted sync; only
    -- for the caller's own account (auth.uid()) and a sign-in of the last ten
    -- minutes; no argument.
    ('authenticated', 'public.sync_end_other_sign_ins()'),
    -- The only function a guest may call: the constant 1, no table, no argument
    -- (ping_contract.sql).
    ('anon', 'public.ping()'),
    -- Trigger functions, SECURITY INVOKER: a direct call is refused by
    -- PostgreSQL itself ("can only be called as triggers"). PUBLIC keeps the
    -- built-in EXECUTE, so every role holds it.
    ('public', 'public.set_updated_at()'),
    ('anon', 'public.set_updated_at()'),
    ('authenticated', 'public.set_updated_at()'),
    ('public', 'public.encrypted_sync_records_forbid_user_id_change()'),
    ('anon', 'public.encrypted_sync_records_forbid_user_id_change()'),
    ('authenticated', 'public.encrypted_sync_records_forbid_user_id_change()'),
    ('public', 'public.subscriptions_reject_stale_notification()'),
    ('anon', 'public.subscriptions_reject_stale_notification()'),
    ('authenticated', 'public.subscriptions_reject_stale_notification()'),
    ('authenticated', 'public.lifeos_guard_erased_tracker_record()')
  ), actual AS (
    SELECT r.role, format('%I.%I(%s)', n.nspname, p.proname,
             (SELECT coalesce(string_agg(format_type(t, NULL), ',' ORDER BY o), '')
                FROM unnest(p.proargtypes::oid[]) WITH ORDINALITY AS a(t, o))) AS fn
      FROM pg_proc p
      JOIN pg_namespace n ON n.oid = p.pronamespace
     CROSS JOIN (VALUES ('public'), ('anon'), ('authenticated')) AS r(role)
     WHERE (n.nspname = 'public' OR n.nspname LIKE '%\_private')
       AND has_function_privilege(r.role, p.oid, 'EXECUTE')
       AND NOT EXISTS (SELECT 1 FROM pg_depend d
                        WHERE d.classid = 'pg_proc'::regclass AND d.objid = p.oid AND d.deptype = 'e')
  )
  SELECT (SELECT string_agg(role || ' -> ' || fn, '; ' ORDER BY fn, role)
            FROM (SELECT * FROM actual EXCEPT SELECT * FROM allowed) x),
         (SELECT string_agg(role || ' -> ' || fn, '; ' ORDER BY fn, role)
            FROM (SELECT * FROM allowed EXCEPT SELECT * FROM actual) x)
    INTO unexpected, gone;

  IF unexpected IS NOT NULL THEN
    RAISE EXCEPTION 'client-callable function(s) not listed: %. Revoke EXECUTE from PUBLIC, anon and authenticated by name, or list it here with a reason.', unexpected;
  END IF;
  IF gone IS NOT NULL THEN
    RAISE EXCEPTION 'listed function right(s) missing: %. A client would be refused; restore the grant or update this list.', gone;
  END IF;
END $$;

-- Functions only the server key calls are not in the list above, so the sweep
-- refuses any client right on them. Named here so that a renamed or dropped
-- one cannot make that refusal vacuous.
DO $$
BEGIN
  -- L2-169: asked by the mcp function right before an answer leaves.
  IF to_regprocedure('public.mcp_recheck(text,text)') IS NULL THEN
    RAISE EXCEPTION 'public.mcp_recheck(text,text) is missing';
  END IF;
END $$;

ROLLBACK;
