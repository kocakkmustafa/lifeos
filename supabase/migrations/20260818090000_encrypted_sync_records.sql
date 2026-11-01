-- 20260818090000_encrypted_sync_records.sql
--
-- LIFEOS-P0-02 (11-LIFEOS-MASTER-ROADMAP.md §6.2, §9): the encrypted-sync
-- wire format. This table replaces the plaintext `trackers` /
-- `tracker_entries` sync path — every row here is a client-side AEAD
-- envelope (see lib/core/crypto/sync_envelope.dart). Postgres never sees
-- plaintext health/finance/routine values, and cannot decrypt them: the
-- root key lives only in each device's Secure Storage
-- (lib/core/crypto/sync_key_service.dart), never uploaded.
--
-- Conventions mirror 20260212_secure_rls.sql / 20260520_advisor_fixes.sql:
--   * RLS ON, owner-only policies (user_id = auth.uid()), idempotent
--     (guarded CREATE POLICY, safe to re-run).
--   * anon explicitly REVOKEd (20260520 found base GRANTs alone leaked
--     anon SELECT even with RLS enabled — belt-and-suspenders here from
--     the start rather than a later advisor-fix migration).
--   * UUID PK, auth.users FK ON DELETE CASCADE (delete-account / 5.1.1v).
--
-- user_id is additionally enforced immutable by trigger, not just RLS's
-- WITH CHECK — defense in depth against a service-role-executed script
-- bug reassigning a row (RLS does not constrain the service role).
--
-- Idempotent — CREATE TABLE IF NOT EXISTS + guarded policy/trigger
-- creation, safe to re-run. APPLY = USER (do not auto-deploy; this
-- migration is not wired into any dual-read code path yet — see
-- LIFEOS-P0-02 task #8).

-- ============================================================
-- 1. encrypted_sync_records
-- ============================================================

CREATE TABLE IF NOT EXISTS public.encrypted_sync_records (
  id UUID PRIMARY KEY,
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  record_type TEXT NOT NULL CHECK (record_type IN ('tracker', 'entry', 'plan', 'tombstone')),
  schema_version INTEGER NOT NULL,
  key_version INTEGER NOT NULL,
  nonce_b64 TEXT NOT NULL,
  ciphertext_b64 TEXT NOT NULL,
  content_hash TEXT NOT NULL,
  device_id TEXT NOT NULL,
  updated_at TIMESTAMPTZ NOT NULL,
  deleted_at TIMESTAMPTZ,
  UNIQUE (user_id, id)
);

COMMENT ON TABLE public.encrypted_sync_records IS
  'Client-side AEAD-encrypted sync records (roadmap §6.2). Server cannot '
  'decrypt: no key material is ever stored here. Added 2026-08-18 (P0-02).';

-- ============================================================
-- 2. Enable RLS
-- ============================================================

ALTER TABLE public.encrypted_sync_records ENABLE ROW LEVEL SECURITY;

-- ============================================================
-- 3. Owner-only policies (idempotent)
-- ============================================================

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'encrypted_sync_records'
      AND policyname = 'encrypted_sync_records_select_own'
  ) THEN
    CREATE POLICY encrypted_sync_records_select_own
      ON public.encrypted_sync_records
      FOR SELECT
      USING (auth.uid() = user_id);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'encrypted_sync_records'
      AND policyname = 'encrypted_sync_records_insert_own'
  ) THEN
    CREATE POLICY encrypted_sync_records_insert_own
      ON public.encrypted_sync_records
      FOR INSERT
      WITH CHECK (auth.uid() = user_id);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'encrypted_sync_records'
      AND policyname = 'encrypted_sync_records_update_own'
  ) THEN
    CREATE POLICY encrypted_sync_records_update_own
      ON public.encrypted_sync_records
      FOR UPDATE
      USING (auth.uid() = user_id)
      WITH CHECK (auth.uid() = user_id);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'encrypted_sync_records'
      AND policyname = 'encrypted_sync_records_delete_own'
  ) THEN
    CREATE POLICY encrypted_sync_records_delete_own
      ON public.encrypted_sync_records
      FOR DELETE
      USING (auth.uid() = user_id);
  END IF;
END $$;

-- ============================================================
-- 4. user_id immutability (defense in depth beyond RLS WITH CHECK —
--    also covers the service role, which RLS does not constrain)
-- ============================================================

-- SECURITY INVOKER + empty search_path (not DEFINER): reviewed 2026-08-19
-- (independent R2 pass) — a BEFORE UPDATE trigger fires regardless of the
-- invoking role's own privileges either way, so DEFINER bought nothing
-- functionally here, while deviating from this project's own established
-- hardening convention (20260520_advisor_fixes.sql: search_path='' on
-- set_updated_at(), documented rationale "boş string = qualified isim
-- zorunlu = injection riski yok"). The body has no unqualified schema
-- references (NEW/OLD field access + RAISE EXCEPTION only), so the empty
-- search_path changes nothing functionally — it only removes a needless
-- privilege-escalation surface.
CREATE OR REPLACE FUNCTION public.encrypted_sync_records_forbid_user_id_change()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.user_id IS DISTINCT FROM OLD.user_id THEN
    RAISE EXCEPTION 'encrypted_sync_records.user_id is immutable (row %, owner %, attempted %)',
      OLD.id, OLD.user_id, NEW.user_id;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY INVOKER SET search_path = '';

DROP TRIGGER IF EXISTS trg_encrypted_sync_records_forbid_user_id_change
  ON public.encrypted_sync_records;

CREATE TRIGGER trg_encrypted_sync_records_forbid_user_id_change
  BEFORE UPDATE ON public.encrypted_sync_records
  FOR EACH ROW
  EXECUTE FUNCTION public.encrypted_sync_records_forbid_user_id_change();

-- ============================================================
-- 5. Indexes
-- ============================================================

-- Incremental pull: `... WHERE user_id = ? AND updated_at > ?` (mirrors the
-- existing sync_service.dart query shape against trackers/tracker_entries).
CREATE INDEX IF NOT EXISTS idx_encrypted_sync_records_user_updated
  ON public.encrypted_sync_records (user_id, updated_at);

CREATE INDEX IF NOT EXISTS idx_encrypted_sync_records_user_type
  ON public.encrypted_sync_records (user_id, record_type);

-- ============================================================
-- 6. Explicit anon revoke (20260520_advisor_fixes.sql precedent: base
--    GRANTs can leak anon SELECT even with RLS enabled)
-- ============================================================

REVOKE ALL ON public.encrypted_sync_records FROM anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.encrypted_sync_records TO authenticated;
