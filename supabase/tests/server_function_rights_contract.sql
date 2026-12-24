-- L2-110: what the server functions still do directly with the job role's
-- rights (migration 20261223010000), and the nearest thing they may not do.
-- What goes through owner-rights RPCs is in the store_*, webhook and
-- delete_account_cleanup contracts; the complete list of rights is in
-- final_rights_contract.sql. Synthetic rows only, ends in ROLLBACK.
\set ON_ERROR_STOP on
BEGIN;
-- The helpers below live in pg_temp and are called under client roles. New
-- functions are closed by default (20261223210000): open them for this
-- transaction only.
ALTER DEFAULT PRIVILEGES FOR ROLE postgres GRANT EXECUTE ON FUNCTIONS TO PUBLIC;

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
\echo 'PASS receipt: written and completed, never moved to another account or removed'

-- The gateway reads its policy, locks it, reserves and counts; it cannot change
-- a value of the policy. Reserving also reads the plan of the account.
DO $gateway$
DECLARE
  answer jsonb;
  who uuid := 'a1100000-0000-4000-8000-000000000001';
  request uuid := 'a1100000-0000-4000-8000-000000000021';
  held bigint;
  spent bigint;
BEGIN
  IF public.ai_gateway_policy() IS NULL THEN RAISE EXCEPTION 'the policy cannot be read'; END IF;
  PERFORM 1 FROM ai_gateway_private.policy WHERE singleton FOR UPDATE;
  SELECT held_nano_usd, spent_nano_usd INTO held, spent FROM ai_gateway_private.totals;
  answer := public.ai_gateway_reserve(who, 'a1100000-0000-4000-8000-000000000011', request, repeat('a', 64),
    (public.ai_gateway_policy() ->> 'version')::uuid, 'ask');
  IF answer ->> 'outcome' IS DISTINCT FROM 'reserved' THEN RAISE EXCEPTION 'reserve: %', answer; END IF;
  IF NOT public.ai_gateway_settle_usage(who, request, (answer ->> 'lease')::uuid,
      '{"inputTokens": 10, "outputTokens": 10}') THEN
    RAISE EXCEPTION 'a reserved request cannot be settled';
  END IF;
  PERFORM 1 FROM ai_gateway_private.totals WHERE held_nano_usd = held AND spent_nano_usd > spent;
  IF NOT FOUND THEN RAISE EXCEPTION 'the use was not counted'; END IF;

  PERFORM pg_temp.refused('UPDATE ai_gateway_private.policy SET enabled = true');
  PERFORM pg_temp.refused('UPDATE ai_gateway_private.policy SET total_budget_nano_usd = 1');
  PERFORM pg_temp.refused('DELETE FROM ai_gateway_private.policy');
  PERFORM pg_temp.refused('UPDATE ai_gateway_private.totals SET singleton = singleton');
  PERFORM pg_temp.refused('DELETE FROM ai_gateway_private.totals');
  PERFORM pg_temp.refused('INSERT INTO ai_gateway_private.totals (singleton) VALUES (true)');
END
$gateway$;
\echo 'PASS gateway: reserves, settles and counts, but changes no value of its policy'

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
