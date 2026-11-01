-- 20260819100000_account_deletion_receipts.sql
--
-- LIFEOS-P0-03 (11-LIFEOS-MASTER-ROADMAP.md §9): "delete-account function'ı
-- ... remote deletion idempotency key kullan". This table is the
-- delete-account Edge Function's own dedup/audit record — NOT a
-- client-readable resource. By the time a retry matters, the caller's auth
-- user row is often already gone (deleteUser already succeeded, the
-- response just never reached the client), so this table intentionally has
-- NO FK to auth.users — a receipt must stay queryable by idempotency_key
-- after the user it describes no longer exists.
--
-- Access model: RLS ON, ZERO policies for anon/authenticated (default-deny
-- covers it; explicit REVOKE below is belt-and-suspenders, mirroring
-- 20260520_advisor_fixes.sql's "base GRANTs can leak anon SELECT even with
-- RLS enabled" finding). Only the Edge Function's service-role client
-- (which bypasses RLS entirely) ever reads or writes this table.
--
-- Idempotent — CREATE TABLE IF NOT EXISTS + guarded policy state, safe to
-- re-run. APPLY = USER.

-- ============================================================
-- 1. account_deletion_receipts
-- ============================================================

CREATE TABLE IF NOT EXISTS public.account_deletion_receipts (
  idempotency_key TEXT PRIMARY KEY CHECK (char_length(idempotency_key) BETWEEN 8 AND 128),
  user_id UUID NOT NULL,
  requested_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  completed_at TIMESTAMPTZ,
  tables_processed INTEGER,
  warnings JSONB NOT NULL DEFAULT '[]'::jsonb
);

COMMENT ON TABLE public.account_deletion_receipts IS
  'delete-account Edge Function''s idempotency ledger (LIFEOS-P0-03). No FK '
  'to auth.users by design — a receipt must stay readable by the function '
  'after the user row it describes has been deleted. Not client-accessible.';

-- ============================================================
-- 2. Enable RLS, no policies (default-deny) — belt-and-suspenders below
-- ============================================================

ALTER TABLE public.account_deletion_receipts ENABLE ROW LEVEL SECURITY;

-- ============================================================
-- 3. Explicit grant/revoke — only service_role (bypasses RLS) touches
--    this. NOTE: RLS-bypass and table-level GRANTs are separate Postgres
--    permission layers — service_role does NOT get SELECT/INSERT/UPDATE
--    on a newly created table for free (verified against the local
--    stack: without this GRANT, the Edge Function's service-role client
--    got "permission denied for table account_deletion_receipts" on
--    every call, a hard failure caught by actually running this against
--    `supabase start` + `functions serve`, not just a code review).
-- ============================================================

REVOKE ALL ON public.account_deletion_receipts FROM anon;
REVOKE ALL ON public.account_deletion_receipts FROM authenticated;
GRANT SELECT, INSERT, UPDATE ON public.account_deletion_receipts TO service_role;

-- ============================================================
-- 4. Index for a future retention/cleanup job (not built yet — old
--    receipts are harmless but unbounded growth isn't the goal)
-- ============================================================

CREATE INDEX IF NOT EXISTS idx_account_deletion_receipts_requested_at
  ON public.account_deletion_receipts (requested_at);
