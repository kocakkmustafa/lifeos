-- Yalnız ATILABİLİR YEREL Postgres için Supabase saplamaları (roller, auth.users, auth.uid()).
-- supabase/drafts/encrypted_sync_tombstone_purge_contract.sql bu saplamalarla koşuldu. Ürün/migration dosyası DEĞİL.
-- Sıra: bu dosya → 20260818090000_encrypted_sync_records.sql → DRAFT_…sql.pending → sözleşme testi.
-- Atılabilir yerel hedef için Supabase saplamaları (yalnız bu test; ürün dosyası DEĞİL).
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'anon') THEN CREATE ROLE anon NOLOGIN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'authenticated') THEN CREATE ROLE authenticated NOLOGIN; END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'service_role') THEN CREATE ROLE service_role NOLOGIN; END IF;
END $$;
GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;
CREATE SCHEMA auth;
GRANT USAGE ON SCHEMA auth TO anon, authenticated, service_role;
CREATE TABLE auth.users (id uuid PRIMARY KEY);
CREATE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS
  $$ SELECT nullif(current_setting('request.jwt.claim.sub', true), '')::uuid $$;
GRANT EXECUTE ON FUNCTION auth.uid() TO anon, authenticated, service_role;
-- Test işlemindeki auth.users INSERT/DELETE postgres olarak yapılır.
