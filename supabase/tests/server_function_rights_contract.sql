-- L2-110: what the server functions still do directly with the job role's
-- rights (migration 20261223010000), and the nearest thing they may not do.
-- What goes through owner-rights RPCs is in the store_*, webhook and
-- delete_account_cleanup contracts; the complete list of rights is in
-- final_rights_contract.sql. Synthetic rows only, ends in ROLLBACK.
\set ON_ERROR_STOP on
BEGIN;

INSERT INTO auth.users (id, created_at) VALUES
  ('a1100000-0000-4000-8000-000000000001', now()), ('a1100000-0000-4000-8000-000000000002', now());
INSERT INTO auth.sessions (id, user_id) VALUES
  ('a1100000-0000-4000-8000-000000000011', 'a1100000-0000-4000-8000-000000000001');
UPDATE ai_gateway_private.policy SET enabled = true WHERE singleton;

CREATE FUNCTION pg_temp.refused(statement text) RETURNS void LANGUAGE plpgsql AS $f$
BEGIN
  BEGIN
    EXECUTE statement;
  EXCEPTION WHEN insufficient_privilege THEN RETURN;
  END;
  RAISE EXCEPTION 'accepted: %', statement;
END
$f$;

SET LOCAL ROLE service_role;
SELECT set_config('request.jwt.claims', '{"role":"service_role"}', true);

-- The deletion receipt, statement by statement as delete-account sends it.
DO $receipt$
DECLARE done text;
BEGIN
  INSERT INTO public.account_deletion_receipts (idempotency_key, user_id)
    VALUES ('l2-110-receipt', 'a1100000-0000-4000-8000-000000000001');
  PERFORM user_id, completed_at, tables_processed, warnings
    FROM public.account_deletion_receipts WHERE idempotency_key = 'l2-110-receipt';
  IF NOT FOUND THEN RAISE EXCEPTION 'the receipt cannot be read'; END IF;
  UPDATE public.account_deletion_receipts SET completed_at = now(), tables_processed = 12, warnings = '[]'
   WHERE idempotency_key = 'l2-110-receipt' AND user_id = 'a1100000-0000-4000-8000-000000000001'
   RETURNING idempotency_key INTO done;
  IF done IS DISTINCT FROM 'l2-110-receipt' THEN RAISE EXCEPTION 'the receipt cannot be completed'; END IF;

  PERFORM pg_temp.refused($s$UPDATE public.account_deletion_receipts SET user_id = 'a1100000-0000-4000-8000-000000000002'$s$);
  PERFORM pg_temp.refused($s$UPDATE public.account_deletion_receipts SET requested_at = now()$s$);
  PERFORM pg_temp.refused($s$DELETE FROM public.account_deletion_receipts$s$);
END
$receipt$;
\echo 'PASS receipt: written once, completed once, never moved to another account or removed'

-- The gateway reads its policy, locks it and counts; it cannot change it.
DO $gateway$
DECLARE answer jsonb;
BEGIN
  IF public.ai_gateway_policy() IS NULL THEN RAISE EXCEPTION 'the policy cannot be read'; END IF;
  PERFORM 1 FROM ai_gateway_private.policy WHERE singleton FOR UPDATE;
  -- Consent and plan decide the answer; a missing right would be an error here.
  answer := public.ai_gateway_reserve('a1100000-0000-4000-8000-000000000001', 'a1100000-0000-4000-8000-000000000011',
    'a1100000-0000-4000-8000-000000000021', repeat('a', 64),
    (public.ai_gateway_policy() ->> 'version')::uuid, 'brain_answer');
  IF answer IS NULL THEN RAISE EXCEPTION 'reserve gave no answer'; END IF;

  PERFORM pg_temp.refused('UPDATE ai_gateway_private.policy SET enabled = true');
  PERFORM pg_temp.refused('UPDATE ai_gateway_private.policy SET total_budget_nano_usd = 1');
  PERFORM pg_temp.refused('DELETE FROM ai_gateway_private.policy');
  PERFORM pg_temp.refused('DELETE FROM ai_gateway_private.totals');
  PERFORM pg_temp.refused('INSERT INTO ai_gateway_private.totals (singleton) VALUES (true)');
END
$gateway$;
\echo 'PASS gateway: reads, locks and counts, but cannot switch itself on or raise its budget'

-- External access: no token made, widened or revived, no log line changed.
DO $access$
BEGIN
  PERFORM count(*) FROM mcp_private.access_log;
  PERFORM pg_temp.refused('INSERT INTO mcp_private.tokens DEFAULT VALUES');
  PERFORM pg_temp.refused('UPDATE mcp_private.tokens SET revoked_at = NULL');
  PERFORM pg_temp.refused('UPDATE mcp_private.snapshots SET token_id = token_id');
  PERFORM pg_temp.refused('INSERT INTO mcp_private.access_log DEFAULT VALUES');
  PERFORM pg_temp.refused('DELETE FROM mcp_private.access_log');
END
$access$;
\echo 'PASS external access: the job role makes, widens and revives no token'

RESET ROLE;
ROLLBACK;
