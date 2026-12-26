-- LIFEOS-P0-04 — TRANSACTION-ONLY AUTHORIZATION POLICY/TRIGGER PROBE.
-- LOCAL, synthetic, disposable target only. Never an existing user database.
--
-- Product ACL/Data API reachability is a DIFFERENT contract:
-- supabase/tests/fresh_schema_grant_contract.sql checks the explicit migration
-- with automatic public DML grants disabled and the ACL-neutral seed. Run that
-- contract first; this probe cannot substitute for it or for HTTP/JWT tests.
--
-- The six named probe GRANTs below exist only inside BEGIN/ROLLBACK. They let
-- dormant row policies and the SELECT-only subscription policy be exercised
-- without adding client privileges to a product migration or the reset seed.
-- Existing explicit grants on trackers, tracker_entries, encrypted_sync_records,
-- user_categories and user_entries remain load-bearing; this file adds none
-- for those tables. No anon, service_role, schema, view or default grants.
--
-- A forged tracker write may be rejected by the existing invoker trigger
-- before RLS; this is a combined authorization barrier probe, not isolated
-- attribution to the policy. SET ROLE + synthetic claims do not validate JWTs.
--
-- LIFEOS-P0-04 — RLS contract test (roadmap §9 LIFEOS-P0-04, item 2).
--
-- Future execution: standalone psql -X against an explicitly approved,
-- existing disposable local target only. No target startup or discovery here.
--
-- WHAT THIS ASSERTS, and why each half is necessary:
--
--   NEGATIVE — a second, fully valid authenticated user cannot SELECT, UPDATE
--   or DELETE another user's rows, and an unauthenticated caller sees nothing.
--
--   POSITIVE — the owner CAN read under the declared probe ACLs. Every DML
--   grant needed by a policy assertion is verified before switching roles.
--   Missing grants must fail as a fixture prerequisite, never be swallowed as
--   successful RLS denial. Historical seed parity masked the distinction
--   (DEFTER L-147, L-158); real product ACLs now have their separate contract.
--
--   COVERAGE — every RLS-enabled public table with a user_id column must
--   appear in the spec below or in the documented exclusion list. A table
--   added later fails this file instead of quietly going untested. That is
--   the same drift that let clearAllUserData() cover 5 of 30 boxes for months.
--
-- NOT COVERED HERE, and covered by tool/api_contract_check.sh instead: expired
-- tokens, forged signatures and the anon-key boundary. Those live at the
-- gateway, not in Postgres — auth.uid() merely reads request.jwt.claims, which
-- PostgREST sets only after validating the token, so asserting them here would
-- prove the database trusts a claim it is handed. Which it must.
--
-- Roles are switched with SET LOCAL inside an explicit transaction. Outside
-- one, SET LOCAL silently does nothing and every query keeps running as the
-- superuser — which bypasses RLS and makes the whole file vacuous. Measured
-- 2026-08-19: that mistake showed anon reading a victim's profile row, a
-- "finding" that was purely an artefact of the missing transaction.

\set ON_ERROR_STOP on

BEGIN;

-- PROBE ACL SCOPE: transaction-local DDL, rolled back with synthetic rows.
-- These are not shipped API grants. Never move them to seed/migrations, use
-- GRANT ALL/ALL TABLES, or treat this file as a Data API surface acceptance.
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.ai_memory_facts TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.daily_snapshots TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.device_health_kit TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.weekly_insights TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.user_profiles TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.subscriptions TO authenticated;

CREATE TEMP TABLE _spec (
  tbl          text PRIMARY KEY,
  extra_cols   text NOT NULL DEFAULT '',
  extra_vals   text NOT NULL DEFAULT ''
) ON COMMIT DROP;

INSERT INTO _spec (tbl, extra_cols, extra_vals) VALUES
  ('trackers',                 ', id, title', $$, 'c0de0000-0000-4000-8000-0000000000a1', 'Victim'$$),
  ('ai_memory_facts',          '', ''),
  ('daily_snapshots',          '', ''),
  ('device_health_kit',        '', ''),
  ('user_categories',          ', id, name, type, device_id',
     $$, 'c0de0000-0000-4000-8000-0000000000b1', 'Victim', 'number', 'dev-victim'$$),
  ('user_entries',             ', category_id, entry_date, value_number, device_id',
     $$, 'c0de0000-0000-4000-8000-0000000000b1', current_date, 1, 'dev-victim'$$),
  ('weekly_insights',          '', ''),
  ('user_profiles',            '', ''),
  ('tracker_entries',          ', occurred_at, tracker_id', $$, now(), 'c0de0000-0000-4000-8000-0000000000a1'$$),
  ('subscriptions',
     ', store, product_id, tier, period, status, original_transaction_id',
     $$, 'apple', 'p1', 'plus', 'monthly', 'active', 'tx-victim'$$),
  ('encrypted_sync_records',
     ', id, record_type, schema_version, key_version, nonce_b64, ciphertext_b64, content_hash, device_id, updated_at',
     $$, gen_random_uuid(), 'tracker', 1, 1, 'bm9uY2U=', 'Y2lwaGVy', 'hash', 'dev-victim', now()$$),
  ('user_profiles_placeholder_removed', '', '');
DELETE FROM _spec WHERE tbl = 'user_profiles_placeholder_removed';

-- Tables deliberately NOT covered here, each with a reason. Anything absent
-- from BOTH lists fails the coverage guard below.
CREATE TEMP TABLE _excluded (tbl text PRIMARY KEY, reason text NOT NULL)
  ON COMMIT DROP;
INSERT INTO _excluded VALUES
  ('tracker_erasure_markers',
   'Immutable owner SELECT/INSERT only, unlike mutable CRUD fixtures. tool/rls_contract_check.sh runs tracker_erasure_contract.sql in its full SQL suite: positive/negative owner, anonymous, RPC and old-writer controls.'),
  ('households',
   'MEASURED BROKEN, not merely dormant: reading it as the legitimate owner raises 42P17 "infinite recursion detected in policy for relation households". households_member_select does EXISTS(SELECT FROM household_members) and household_members_self_select does OR EXISTS(SELECT FROM households) — a mutual cycle. Fail-closed, so nothing leaks, but the whole sharing surface is dead at the database. Asserted inert below rather than silently skipped. Fixing the cycle belongs with the R2 privacy/authorization review that gates household sharing (roadmap §5), not here.'),
  ('household_invitations',
   'same dormant, cycle-affected surface; it has no ownership column at all, so an owner-based fixture is not even expressible until that design review lands.'),
  ('account_deletion_receipts',
   'server-side only: zero RLS policies, and 20260819100000 explicitly REVOKEs authenticated. Written solely by the delete-account Edge Function through a service-role client, which bypasses RLS. There is no owner to read it, so the owner-can-read control below would be wrong here rather than useful.'),
  ('household_members',
   'household sharing is not activated (roadmap §5: pending R2 privacy/authorization review). Its policies are membership-derived rather than user_id-owned, so they need their own fixture and belong with that work, not here.'),
  ('sync_recovery_wrappers',
   'Column-grant-only table (INSERT per column, no UPDATE grant or policy; DELETE only for superseded generations): this file''s generic probe needs table-level UPDATE for every _spec table, so it cannot express it. Covered by sync_recovery_contract.sql (same tool/rls_contract_check.sh run): exact table/column privileges, owner/cross-user/anon/forged-owner, immutability, cap, cascade.'),
  ('sync_pairing_sessions',
   'Column-grant-only state machine (approve once, consume once, server-decided lifetime, no client DELETE). Covered by sync_recovery_contract.sql (same tool/rls_contract_check.sh run), including blind (column-free WHERE) cross-user UPDATEs.'),
  ('sync_root_claims',
   'Insert-once table (SELECT and per-column INSERT, no UPDATE or DELETE for clients): the generic probe needs table-level UPDATE. Covered by tool/tests/test_sync_root_and_pairing.py with parallel sessions: cross-user read and insert, immutability, one claim per account, cascade.'),
  ('sync_access',
   'Read-only for clients (SELECT own; no INSERT, UPDATE or DELETE right; written only by sync_end_other_sign_ins()): the generic probe needs table-level UPDATE. Covered by tool/tests/test_sync_sign_in.py with parallel sessions: cross-user read, no client write, the fresh-sign-in rule, cascade.');

DO $contract$
DECLARE
  victim   uuid := '11111111-1111-1111-1111-111111111111';
  attacker uuid := '22222222-2222-2222-2222-222222222222';
  r         record;
  missing   text;
  n         bigint;
  i         int;
  -- The spec is copied into arrays up front. A session that has SET LOCAL ROLE
  -- to `authenticated` or `anon` cannot read these temp tables, and the
  -- resulting "permission denied for table _spec" would abort the run before a
  -- single policy was exercised.
  tbls      text[];
  cols      text[];
  vals      text[];
BEGIN
  -- 0) COVERAGE GUARD ------------------------------------------------------
  -- Keyed on HAVING POLICIES, not on owning a column literally named user_id.
  -- The narrower predicate missed two tables that already exist: households
  -- (ownership column is owner_id) and household_invitations (no ownership
  -- column at all). A fully permissive new table using any other name would
  -- have sailed past a guard whose stated purpose is that a table added later
  -- fails this file rather than going quietly untested.
  SELECT string_agg(c.relname, ', ' ORDER BY c.relname) INTO missing
  FROM pg_class c
  JOIN pg_namespace ns ON ns.oid = c.relnamespace
  WHERE ns.nspname = 'public'
    AND c.relkind = 'r'
    AND c.relrowsecurity
    AND EXISTS (SELECT 1 FROM pg_policies p
                WHERE p.schemaname = 'public' AND p.tablename = c.relname)
    AND c.relname NOT IN (SELECT tbl FROM _spec)
    AND c.relname NOT IN (SELECT tbl FROM _excluded);
  IF missing IS NOT NULL THEN
    RAISE EXCEPTION
      'RLS contract coverage gap: % has RLS and policies but is neither tested nor excluded. Add it to _spec, or to _excluded with a reason.',
      missing;
  END IF;

  -- 0b) ANON HOLDS NOTHING -------------------------------------------------
  -- RLS does not restrain TRUNCATE: it is a table-level privilege, so no
  -- policy is consulted and a role that cannot read one row can still destroy
  -- every user's rows. Measured 2026-08-19: anon held REFERENCES/TRIGGER/
  -- TRUNCATE on ten tables — the residue of the platform's GRANT ALL default —
  -- and `TRUNCATE public.user_profiles` as anon SUCCEEDED. Checking only
  -- SELECT, as this file first did, reports PASS while that is true.
  SELECT string_agg(DISTINCT g.table_name || ':' || g.privilege_type, ', ')
    INTO missing
  FROM information_schema.role_table_grants g
  WHERE g.table_schema = 'public' AND g.grantee = 'anon';
  IF missing IS NOT NULL THEN
    RAISE EXCEPTION
      'anon holds table privileges it must not have: %. RLS cannot restrain TRUNCATE/REFERENCES/TRIGGER — they are table-level.',
      missing;
  END IF;

  -- Sequences are a separate privilege kind and information_schema's table
  -- grants do not list them. The revoke migration cleans them; without this the
  -- GATE did not guard them, so a sequence added by a future migration would
  -- carry the platform default and nothing would notice — the same drift, one
  -- object kind over.
  SELECT string_agg(c.relname, ', ' ORDER BY c.relname) INTO missing
  FROM pg_class c
  JOIN pg_namespace ns ON ns.oid = c.relnamespace
  WHERE ns.nspname = 'public' AND c.relkind = 'S'
    AND (has_sequence_privilege('anon', c.oid, 'USAGE')
      OR has_sequence_privilege('anon', c.oid, 'SELECT')
      OR has_sequence_privilege('anon', c.oid, 'UPDATE'));
  IF missing IS NOT NULL THEN
    RAISE EXCEPTION 'anon holds privileges on sequence(s): %', missing;
  END IF;

  -- 0c) VIEWS RUN WITH THE CALLER'S RIGHTS ---------------------------------
  -- A view runs with its DEFINER's rights unless security_invoker is set,
  -- which bypasses RLS entirely for anyone allowed to select from it. That is
  -- what 20260520_advisor_fixes.sql exists to fix, and it is the one object in
  -- this schema that can leak while every table stays correct. Regressing it
  -- was measured to serve a victim's row to both an attacker and to anon while
  -- this file still reported PASS, because the coverage guard only looks at
  -- relkind='r'.
  SELECT string_agg(c.relname, ', ' ORDER BY c.relname) INTO missing
  FROM pg_class c
  JOIN pg_namespace ns ON ns.oid = c.relnamespace
  WHERE ns.nspname = 'public'
    AND c.relkind IN ('v', 'm')
    AND NOT COALESCE(
      (SELECT option_value = 'true'
         FROM pg_options_to_table(c.reloptions)
        WHERE option_name = 'security_invoker'), false);
  IF missing IS NOT NULL THEN
    RAISE EXCEPTION
      'view(s) % run with definer rights (security_invoker is not true), which bypasses RLS for every caller allowed to select from them',
      missing;
  END IF;

  -- Any public table with RLS switched OFF is a finding on its own.
  SELECT string_agg(c.relname, ', ' ORDER BY c.relname) INTO missing
  FROM pg_class c
  JOIN pg_namespace ns ON ns.oid = c.relnamespace
  WHERE ns.nspname = 'public' AND c.relkind = 'r' AND NOT c.relrowsecurity;
  IF missing IS NOT NULL THEN
    RAISE EXCEPTION 'RLS is DISABLED on public table(s): %', missing;
  END IF;

  -- 0d) NO SECURITY DEFINER FUNCTIONS IN public ---------------------------
  -- security_invoker=true governs how a VIEW resolves permissions. It says
  -- nothing about a FUNCTION the view calls, which still runs as its owner and
  -- bypasses RLS for every caller. Measured: a view with security_invoker=true
  -- over a SECURITY DEFINER function served one user's row to another and to
  -- anon, while every table stayed correct and this file reported PASS.
  -- Nothing in public is SECURITY DEFINER today; this keeps it that way, since
  -- adding one is how the view assertion above would stop being enough.
  -- Allowlisted, each with a reason:
  --   consume_household_invitation — must write a household_members row for
  --   the INVITEE while reading an invitation the invitee cannot see, so it
  --   genuinely needs to cross the RLS boundary. Dormant (the household
  --   surface is 42P17-broken, see _excluded); only the server role may run
  --   it (L2-006), and it is held to the search_path rule below.
  --   redrive_failed_subscription_writes — replays store notifications whose
  --   write failed. Its caller is pg_cron, which has no session user and
  --   therefore no RLS identity to act under; the rows it repairs belong to
  --   whichever subscriber the notification was about, so acting as any single
  --   user would be wrong rather than merely inconvenient. Unlike the
  --   invitation function it is NOT reachable by anyone: EXECUTE is revoked
  --   from public/anon/authenticated, asserted below.
  --   mcp_authorize / mcp_refresh / mcp_revoke / mcp_access_log (K6-A,
  --   20261102000000_mcp_readonly.sql) — the token table lives in the
  --   mcp_private schema, which authenticated cannot touch (USAGE revoked);
  --   these four are the ONLY door, each bound to auth.uid() inside the body.
  --   EXECUTE: authenticated yes, anon/public no (asserted below).
  --   mcp_resolve / mcp_redeem / mcp_log / mcp_recheck — called only by the `mcp` edge function with the
  --   service role; EXECUTE is revoked from public/anon/authenticated
  --   (asserted below). Behaviour is covered by mcp_readonly_contract.sql.
  SELECT string_agg(p.proname, ', ' ORDER BY p.proname) INTO missing
  FROM pg_proc p
  JOIN pg_namespace ns ON ns.oid = p.pronamespace
  WHERE ns.nspname = 'public' AND p.prosecdef
    AND p.proname NOT IN ('consume_household_invitation',
                          -- L2-112: the account's own consent decisions, bound to
                          -- auth.uid() in the body (consent_decisions_contract.sql).
                          'consent_record',
                          -- L2-220a: one mark of the account's own first month, bound
                          -- to auth.uid() in the body (usage_counts_contract.sql).
                          'usage_mark',
                          -- L2-148: alarms and their counters; called only by edge
                          -- functions with the job role. Checked right below.
                          'ops_alarm_take', 'ops_alarm_sent', 'ops_alarm_failed',
                          'ops_alarm_status', 'ops_call_refused',
                          'redrive_failed_subscription_writes',
                          'mcp_authorize', 'mcp_refresh', 'mcp_revoke',
                          'mcp_access_log', 'mcp_resolve', 'mcp_redeem', 'mcp_log',
                          -- L2-169: asked again right before an answer leaves.
                          'mcp_recheck',
                          -- L2-167: the name of a known outside client for the
                          -- approval screen; reads mcp_private.clients only,
                          -- bound to auth.uid() and the account's consent, writes
                          -- nothing (mcp_client_lookup_contract.sql). EXECUTE:
                          -- authenticated yes, anon/public no (asserted below).
                          'mcp_client_lookup',
                          -- called only by the delete-account edge function with
                          -- the service role; closed-case body, EXECUTE revoked
                          -- from clients (delete_account_cleanup_rpc_contract.sql).
                          'delete_account_cleanup_step',
                          -- LIFE-192: the store webhook ledger; called only by
                          -- apple-asn-v2 / google-rtdn with the service role;
                          -- fixed single statements, EXECUTE revoked from
                          -- clients (store_webhook_ledger_rpc_contract.sql and
                          -- measured just below).
                          'webhook_event_insert', 'webhook_event_outcome',
                          'webhook_event_release', 'webhook_event_settle',
                          -- LIFE-192 slice 2: read-only lookup of one store row;
                          -- called only by apple-asn-v2 / google-rtdn with the
                          -- service role; fixed single SELECT, EXECUTE revoked
                          -- from clients (store_subscription_lookup_contract.sql
                          -- and measured just below).
                          'store_subscription_lookup',
                          -- L2-181: says whether an account is gone; one
                          -- boolean, called only by apple-asn-v2 and
                          -- google-rtdn with the service role, EXECUTE revoked
                          -- from clients (store_account_gone_contract.sql).
                          'store_account_gone',
                          -- LIFE-192 slice 3a: binds the owner of an unowned
                          -- store row (first owner stays); called only by
                          -- apple-asn-v2 /verify with the service role; fixed
                          -- single UPDATE, EXECUTE revoked from clients
                          -- (store_subscription_bind_owner_contract.sql and
                          -- measured just below).
                          'store_subscription_bind_owner',
                          -- LIFE-192 slice 3b: writes a store row (insert if
                          -- absent, else the given keys; first owner stays);
                          -- called only by apple-asn-v2 and google-rtdn with
                          -- the service role; fixed INSERT + UPDATE, EXECUTE
                          -- revoked from clients
                          -- (store_subscription_write_contract.sql and
                          -- measured just below).
                          'store_subscription_write',
                          -- L2-223: the stop switch. Both read one row of
                          -- ops_private.service_stops, which no client role can
                          -- touch; service_open answers true or false, sync_open
                          -- true or refuses; no argument reaches a row
                          -- of an account. service_open: service role only (it
                          -- counts a refused call); sync_open: authenticated only,
                          -- for the restrictive sync_stop policy, which calls it
                          -- with the rights of the account. EXECUTE and the policy
                          -- are asserted in service_stop_contract.sql.
                          'service_open', 'sync_open',
                          -- L2-124: sync_sign_in_ok reads only the asking sign-in
                          -- (auth.sessions, auth.users, its own sync_access row) and
                          -- answers true or refuses, for the restrictive policy
                          -- sync_sign_in; sync_end_other_sign_ins writes only the
                          -- caller's own sync_access row (auth.uid()), after a
                          -- sign-in of the last ten minutes. No argument. Both are
                          -- proven in tool/tests/test_sync_sign_in.py.
                          'sync_sign_in_ok', 'sync_end_other_sign_ins',
                          -- L2-113: both AI budgets, what they have used and the
                          -- level noted; amounts only, no account, no argument, one
                          -- fixed SELECT. The two tables it reads are closed to
                          -- every role, the service role too
                          -- (ai_gateway_budget_contract.sql), so with the caller's
                          -- rights it would need a grant on both; measured just below.
                          'ai_gateway_budget_status',
                          -- L2-140: the hourly removal of expired server records and
                          -- its count of overdue rows; run by the job as postgres,
                          -- otherwise service role only; no argument names a person,
                          -- only a batch size or a grace time. They reach tables the
                          -- service role cannot delete from or read; rights measured
                          -- in server_record_retention_contract.sql (a).
                          'purge_expired_server_records', 'server_records_overdue');

  -- The ai_gateway_budget_status claim is measured: exactly one, and nobody but
  -- its owner and the service role may execute it.
  IF (SELECT count(*) FROM pg_proc p JOIN pg_namespace ns ON ns.oid = p.pronamespace
       WHERE ns.nspname = 'public' AND p.proname = 'ai_gateway_budget_status') <> 1 THEN
    RAISE EXCEPTION 'expected exactly 1 ai_gateway_budget_status function in public; update this allowlist with the migration';
  END IF;
  IF EXISTS (
    SELECT 1
      FROM pg_proc p
      JOIN pg_namespace ns ON ns.oid = p.pronamespace
     WHERE ns.nspname = 'public'
       AND p.proname = 'ai_gateway_budget_status'
       AND (has_function_privilege('anon', p.oid, 'EXECUTE')
            OR has_function_privilege('authenticated', p.oid, 'EXECUTE')
            OR NOT has_function_privilege('service_role', p.oid, 'EXECUTE')
            OR EXISTS (SELECT 1
                         FROM aclexplode(COALESCE(p.proacl, acldefault('f', p.proowner))) a
                        WHERE a.grantee NOT IN (p.proowner, 'service_role'::regrole)))
  ) THEN
    RAISE EXCEPTION 'ai_gateway_budget_status (SECURITY DEFINER, service-role only) is EXECUTE-able by another role, or not by the service role';
  END IF;

  -- The store_subscription_write claim is measured, like the bind below.
  IF (SELECT count(*) FROM pg_proc p JOIN pg_namespace ns ON ns.oid = p.pronamespace
       WHERE ns.nspname = 'public' AND p.proname = 'store_subscription_write') <> 1 THEN
    RAISE EXCEPTION 'expected exactly 1 store_subscription_write function in public; update this allowlist with the migration';
  END IF;
  IF EXISTS (
    SELECT 1
      FROM pg_proc p
      JOIN pg_namespace ns ON ns.oid = p.pronamespace
     WHERE ns.nspname = 'public'
       AND p.proname = 'store_subscription_write'
       AND (has_function_privilege('anon', p.oid, 'EXECUTE')
            OR has_function_privilege('authenticated', p.oid, 'EXECUTE'))
  ) THEN
    RAISE EXCEPTION 'store_subscription_write (SECURITY DEFINER, service-role only) is EXECUTE-able by anon/authenticated';
  END IF;

  -- The store_subscription_bind_owner claim is measured, like the lookup below.
  IF (SELECT count(*) FROM pg_proc p JOIN pg_namespace ns ON ns.oid = p.pronamespace
       WHERE ns.nspname = 'public' AND p.proname = 'store_subscription_bind_owner') <> 1 THEN
    RAISE EXCEPTION 'expected exactly 1 store_subscription_bind_owner function in public; update this allowlist with the migration';
  END IF;
  IF EXISTS (
    SELECT 1
      FROM pg_proc p
      JOIN pg_namespace ns ON ns.oid = p.pronamespace
     WHERE ns.nspname = 'public'
       AND p.proname = 'store_subscription_bind_owner'
       AND (has_function_privilege('anon', p.oid, 'EXECUTE')
            OR has_function_privilege('authenticated', p.oid, 'EXECUTE'))
  ) THEN
    RAISE EXCEPTION 'store_subscription_bind_owner (SECURITY DEFINER, service-role only) is EXECUTE-able by anon/authenticated';
  END IF;

  -- The store_subscription_lookup claim is measured, like the ledger below.
  IF (SELECT count(*) FROM pg_proc p JOIN pg_namespace ns ON ns.oid = p.pronamespace
       WHERE ns.nspname = 'public' AND p.proname = 'store_subscription_lookup') <> 1 THEN
    RAISE EXCEPTION 'expected exactly 1 store_subscription_lookup function in public; update this allowlist with the migration';
  END IF;
  IF EXISTS (
    SELECT 1
      FROM pg_proc p
      JOIN pg_namespace ns ON ns.oid = p.pronamespace
     WHERE ns.nspname = 'public'
       AND p.proname = 'store_subscription_lookup'
       AND (has_function_privilege('anon', p.oid, 'EXECUTE')
            OR has_function_privilege('authenticated', p.oid, 'EXECUTE'))
  ) THEN
    RAISE EXCEPTION 'store_subscription_lookup (SECURITY DEFINER, service-role only) is EXECUTE-able by anon/authenticated';
  END IF;

  -- The webhook_event_* claim is measured, like the re-drive below.
  IF (SELECT count(*) FROM pg_proc p JOIN pg_namespace ns ON ns.oid = p.pronamespace
       WHERE ns.nspname = 'public'
         AND p.proname IN ('webhook_event_insert', 'webhook_event_outcome',
                           'webhook_event_release', 'webhook_event_settle')) <> 4 THEN
    RAISE EXCEPTION 'expected exactly 4 webhook_event_* functions in public; update this allowlist with the migration';
  END IF;
  IF EXISTS (
    SELECT 1
      FROM pg_proc p
      JOIN pg_namespace ns ON ns.oid = p.pronamespace
     WHERE ns.nspname = 'public'
       AND p.proname IN ('webhook_event_insert', 'webhook_event_outcome',
                         'webhook_event_release', 'webhook_event_settle')
       AND (has_function_privilege('anon', p.oid, 'EXECUTE')
            OR has_function_privilege('authenticated', p.oid, 'EXECUTE'))
  ) THEN
    RAISE EXCEPTION 'a webhook_event_* SECURITY DEFINER function (service-role only) is EXECUTE-able by anon/authenticated';
  END IF;

  -- L2-148: the alarm functions, the same two measurements.
  IF (SELECT count(*) FROM pg_proc p JOIN pg_namespace ns ON ns.oid = p.pronamespace
       WHERE ns.nspname = 'public' AND p.proname LIKE 'ops\_%') <> 5 THEN
    RAISE EXCEPTION 'expected exactly 5 ops_* functions in public; update this allowlist with the migration';
  END IF;
  IF EXISTS (
    SELECT 1 FROM pg_proc p JOIN pg_namespace ns ON ns.oid = p.pronamespace
     WHERE ns.nspname = 'public' AND p.proname LIKE 'ops\_%'
       AND (has_function_privilege('anon', p.oid, 'EXECUTE')
            OR has_function_privilege('authenticated', p.oid, 'EXECUTE'))
  ) THEN
    RAISE EXCEPTION 'an ops_* SECURITY DEFINER function (service-role only) is EXECUTE-able by anon/authenticated';
  END IF;

  -- The mcp_* claims are measured too, for the same reason as the re-drive:
  -- a DROP + CREATE would silently restore EXECUTE to public.
  -- Existence first: a renamed function must not make the checks below vacuous.
  IF (SELECT count(*) FROM pg_proc p JOIN pg_namespace ns ON ns.oid = p.pronamespace
       WHERE ns.nspname = 'public'
         AND p.proname IN ('mcp_authorize', 'mcp_refresh', 'mcp_revoke', 'mcp_access_log',
                           'mcp_resolve', 'mcp_redeem', 'mcp_log', 'mcp_client_lookup',
                           'mcp_recheck')) <> 9 THEN
    RAISE EXCEPTION 'expected exactly 9 mcp_* functions in public; update this allowlist with the migration';
  END IF;
  IF EXISTS (
    SELECT 1
      FROM pg_proc p
      JOIN pg_namespace ns ON ns.oid = p.pronamespace
     WHERE ns.nspname = 'public'
       AND p.proname IN ('mcp_authorize', 'mcp_refresh', 'mcp_revoke', 'mcp_access_log',
                         'mcp_resolve', 'mcp_redeem', 'mcp_log', 'mcp_client_lookup',
                         'mcp_recheck')
       AND has_function_privilege('anon', p.oid, 'EXECUTE')
  ) THEN
    RAISE EXCEPTION 'an mcp_* SECURITY DEFINER function is EXECUTE-able by anon';
  END IF;
  IF EXISTS (
    SELECT 1
      FROM pg_proc p
      JOIN pg_namespace ns ON ns.oid = p.pronamespace
     WHERE ns.nspname = 'public'
       AND p.proname IN ('mcp_resolve', 'mcp_redeem', 'mcp_log', 'mcp_recheck')
       AND has_function_privilege('authenticated', p.oid, 'EXECUTE')
  ) THEN
    RAISE EXCEPTION 'mcp_resolve/mcp_redeem/mcp_log/mcp_recheck (service-role only) are EXECUTE-able by authenticated';
  END IF;

  -- The allowlist entry above claims the re-drive is unreachable. Claims about
  -- privileges rot the moment someone re-creates the function without the
  -- revoke, so it is measured rather than trusted: CREATE OR REPLACE keeps the
  -- existing grants, but a DROP + CREATE silently restores the default EXECUTE
  -- to public, which would hand every authenticated user a SECURITY DEFINER
  -- function that writes subscriptions.
  IF EXISTS (
    SELECT 1
      FROM pg_proc p
      JOIN pg_namespace ns ON ns.oid = p.pronamespace
     WHERE ns.nspname = 'public'
       AND p.proname = 'redrive_failed_subscription_writes'
       AND (has_function_privilege('anon', p.oid, 'EXECUTE')
            OR has_function_privilege('authenticated', p.oid, 'EXECUTE'))
  ) THEN
    RAISE EXCEPTION
      'redrive_failed_subscription_writes is EXECUTE-able by anon/authenticated — a SECURITY DEFINER function that writes subscriptions is reachable by every signed-in user';
  END IF;
  IF missing IS NOT NULL THEN
    RAISE EXCEPTION
      'SECURITY DEFINER function(s) % in public run as their owner and bypass RLS for every caller. If one is genuinely needed, allowlist it above with a reason.',
      missing;
  END IF;

  -- A SECURITY DEFINER function without a pinned search_path resolves
  -- unqualified names using the CALLER's path, which is the classic way to
  -- hijack one. 20260520_advisor_fixes.sql set this convention for
  -- set_updated_at; the only function that actually runs as its owner was the
  -- one that missed it, until 20260819210000. Asserted for every SECDEF
  -- function including the allowlisted one — being allowed to cross the RLS
  -- boundary is exactly why it must not be hijackable.
  SELECT string_agg(p.proname, ', ' ORDER BY p.proname) INTO missing
  FROM pg_proc p
  JOIN pg_namespace ns ON ns.oid = p.pronamespace
  WHERE ns.nspname = 'public' AND p.prosecdef
    AND NOT EXISTS (
      SELECT 1 FROM unnest(COALESCE(p.proconfig, ARRAY[]::text[])) cfg
      WHERE cfg LIKE 'search\_path=%' ESCAPE '\');
  IF missing IS NOT NULL THEN
    RAISE EXCEPTION
      'SECURITY DEFINER function(s) % have no pinned search_path and resolve unqualified names using the caller''s path',
      missing;
  END IF;

  -- PROBE POSITIVE PREREQUISITE: a 42501 below must not merely mean a
  -- missing table grant. This checks all _spec tables, including the five
  -- existing explicit-grant tables deliberately not granted by this probe.
  SELECT string_agg(s.tbl, ', ' ORDER BY s.tbl) INTO missing
  FROM _spec s
  WHERE NOT (has_table_privilege('authenticated', 'public.' || s.tbl, 'SELECT')
    AND has_table_privilege('authenticated', 'public.' || s.tbl, 'INSERT')
    AND has_table_privilege('authenticated', 'public.' || s.tbl, 'UPDATE')
    AND has_table_privilege('authenticated', 'public.' || s.tbl, 'DELETE'));
  IF missing IS NOT NULL THEN
    RAISE EXCEPTION 'authorization probe missing required table DML grants: %; do not widen product grants to fix this fixture', missing;
  END IF;

  -- 1) FIXTURES ------------------------------------------------------------
  -- Cleared by EMAIL first, not just ON CONFLICT (id). auth.users has a unique
  -- partial index on email, so a leftover account with one of these addresses
  -- and a DIFFERENT id makes the insert below fail on that constraint — and
  -- the run then dies with "duplicate key value violates users_email_partial_key",
  -- which looks like a defect and is not one. Measured 2026-08-19 after an
  -- ad-hoc probe left such a user behind. A security gate that goes red for
  -- environmental reasons teaches people to ignore it, so this file makes
  -- itself hermetic instead of assuming a clean database. Safe: the whole
  -- transaction ends in ROLLBACK.
  DELETE FROM auth.users WHERE email IN ('victim@rls.test', 'attacker@rls.test');

  INSERT INTO auth.users (id, instance_id, aud, role, email,
                          encrypted_password, created_at, updated_at)
  VALUES
    (victim,   '00000000-0000-0000-0000-000000000000', 'authenticated',
     'authenticated', 'victim@rls.test',   'x', now(), now()),
    (attacker, '00000000-0000-0000-0000-000000000000', 'authenticated',
     'authenticated', 'attacker@rls.test', 'x', now(), now())
  ON CONFLICT (id) DO NOTHING;
  INSERT INTO auth.sessions (id, user_id) SELECT u.id, u.id FROM auth.users u ON CONFLICT (id) DO NOTHING;

  -- Parents before children: an entry names its tracker or category.
  SELECT array_agg(tbl ORDER BY tbl = 'tracker_entries', tbl),
         array_agg(extra_cols ORDER BY tbl = 'tracker_entries', tbl),
         array_agg(extra_vals ORDER BY tbl = 'tracker_entries', tbl)
    INTO tbls, cols, vals
  FROM _spec;

  FOR i IN 1 .. array_length(tbls, 1) LOOP
    EXECUTE format('INSERT INTO public.%I (user_id%s) VALUES (%L%s) ON CONFLICT DO NOTHING',
                   tbls[i], cols[i], victim, vals[i]);
  END LOOP;

  -- 2) POSITIVE CONTROL ----------------------------------------------------
  -- Proves the named synthetic rows are readable under this transaction's
  -- probe ACLs; it says nothing about shipped product table/column grants.
  SET LOCAL ROLE authenticated;
  PERFORM set_config('request.jwt.claims',
    json_build_object('sub', victim, 'role', 'authenticated', 'session_id', victim)::text, true);

  FOR i IN 1 .. array_length(tbls, 1) LOOP
    EXECUTE format('SELECT count(*) FROM public.%I WHERE user_id = %L', tbls[i], victim)
      INTO n;
    IF n < 1 THEN
      RAISE EXCEPTION
        'AUTHORIZATION PROBE POSITIVE FAILED on %: owner row is not readable under verified probe grants; inspect fixture/policy/trigger prerequisites, not product ACL expansion.',
        tbls[i];
    END IF;
  END LOOP;
  RESET ROLE;

  -- 3) CROSS-USER READ -----------------------------------------------------
  SET LOCAL ROLE authenticated;
  PERFORM set_config('request.jwt.claims',
    json_build_object('sub', attacker, 'role', 'authenticated', 'session_id', attacker)::text, true);

  FOR i IN 1 .. array_length(tbls, 1) LOOP
    EXECUTE format('SELECT count(*) FROM public.%I', tbls[i]) INTO n;
    IF n <> 0 THEN
      RAISE EXCEPTION 'CROSS-USER READ on %: attacker sees % row(s)', tbls[i], n;
    END IF;
  END LOOP;

  -- 4) CROSS-USER WRITE / DELETE -------------------------------------------
  FOR i IN 1 .. array_length(tbls, 1) LOOP
    -- ROW_COUNT, not RETURNING. `RETURNING 1` happens to work because 1 is a
    -- CONSTANT: the moment someone tidies it to `RETURNING id` or `RETURNING *`
    -- the statement references a column, the SELECT policy applies again, and
    -- the assertion silently goes back to re-testing SELECT. Measured: with a
    -- permissive DELETE policy, `RETURNING 1` reports the row and `RETURNING id`
    -- reports zero while the row is in fact deleted. ROW_COUNT has no such edge.
    EXECUTE format('UPDATE public.%I SET user_id = user_id WHERE user_id = %L',
                   tbls[i], victim);
    GET DIAGNOSTICS n = ROW_COUNT;
    IF n <> 0 THEN
      RAISE EXCEPTION 'CROSS-USER UPDATE on %: attacker changed % row(s)', tbls[i], n;
    END IF;

    EXECUTE format('DELETE FROM public.%I WHERE user_id = %L',
                   tbls[i], victim);
    GET DIAGNOSTICS n = ROW_COUNT;
    IF n <> 0 THEN
      RAISE EXCEPTION 'CROSS-USER DELETE on %: attacker deleted % row(s)', tbls[i], n;
    END IF;

    -- UNQUALIFIED delete — the version that actually tests the DELETE policy.
    -- Postgres applies a SELECT policy to an UPDATE/DELETE only when the
    -- command references table columns. Both statements above filter on
    -- user_id and use RETURNING, so a correct SELECT policy hides the row and
    -- the DELETE policy is never consulted: they re-test SELECT. Measured
    -- 2026-08-19 by making ONLY trackers_update_own and trackers_delete_own
    -- permissive — this whole file, and the API contract, both reported clean
    -- while a blind UPDATE rewrote the victim's row and a blind DELETE removed
    -- it. A statement with no WHERE references nothing, so only the DELETE
    -- policy can stop it.
    EXECUTE format('DELETE FROM public.%I', tbls[i]);
    GET DIAGNOSTICS n = ROW_COUNT;
    IF n <> 0 THEN
      RAISE EXCEPTION
        'UNQUALIFIED DELETE on %: attacker removed % row(s) with no WHERE clause — the DELETE policy is permissive and the SELECT policy was masking it',
        tbls[i], n;
    END IF;
  END LOOP;

  -- Unqualified UPDATE, same reasoning. Done on trackers specifically because
  -- it needs a column that can be set to a constant without tripping a NOT
  -- NULL or a check constraint; the blind DELETE above is the general case.
  EXECUTE 'UPDATE public.trackers SET title = ''PWNED''';
  GET DIAGNOSTICS n = ROW_COUNT;
  IF n <> 0 THEN
    RAISE EXCEPTION
      'UNQUALIFIED UPDATE on trackers: attacker rewrote % row(s) with no WHERE clause', n;
  END IF;

  -- 5) FORGED user_id ------------------------------------------------------
  -- The attacker writes a row claiming to be the victim's. WITH CHECK must
  -- refuse it; a table that accepts it lets one user plant data under another.
  FOR i IN 1 .. array_length(tbls, 1) LOOP
    BEGIN
      EXECUTE format('INSERT INTO public.%I (user_id%s) VALUES (%L%s)',
                     tbls[i], cols[i], victim,
                     replace(vals[i], 'victim', 'forged'));
      RAISE EXCEPTION 'FORGED INSERT accepted on %: attacker wrote a row owned by the victim', tbls[i];
    EXCEPTION
      WHEN insufficient_privilege THEN NULL;  -- expected: RLS refused it
      WHEN unique_violation THEN
        -- NOT a pass. RLS evaluates WITH CHECK before the index insert, so
        -- reaching a unique violation means the policy ALLOWED the forged row
        -- and only a constraint stopped it. Swallowing this would hide exactly
        -- the failure the test exists to catch. Measured: all 11 tables
        -- currently raise 42501, so this branch is never taken today.
        RAISE EXCEPTION
          'FORGED INSERT reached the index on %: RLS accepted a row owned by another user and only a unique constraint refused it',
          tbls[i];
    END;
  END LOOP;
  RESET ROLE;

  -- 6) ANONYMOUS -----------------------------------------------------------
  SET LOCAL ROLE anon;
  PERFORM set_config('request.jwt.claims', NULL, true);
  FOR i IN 1 .. array_length(tbls, 1) LOOP
    BEGIN
      EXECUTE format('SELECT count(*) FROM public.%I', tbls[i]) INTO n;
      IF n <> 0 THEN
        RAISE EXCEPTION 'ANON READ on %: unauthenticated caller sees % row(s)', tbls[i], n;
      END IF;
    EXCEPTION
      WHEN insufficient_privilege THEN NULL;  -- no grant at all is also fine
    END;
  END LOOP;
  RESET ROLE;

  RAISE NOTICE 'AUTHORIZATION POLICY/TRIGGER PROBE PASSED — % tables covered, % excluded; product ACL and HTTP acceptance are separate',
    (SELECT count(*) FROM _spec), (SELECT count(*) FROM _excluded);
END
$contract$;

ROLLBACK;
