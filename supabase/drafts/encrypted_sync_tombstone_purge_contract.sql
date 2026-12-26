-- LIFE-P1-05k — encrypted_sync tombstone temizliği SÖZLEŞME TESTİ.
-- LOCAL, sentetik, atılabilir hedef. Mevcut kullanıcı veritabanına ASLA.
--
-- Ön koşul: 20260818090000_encrypted_sync_records.sql VE
-- DRAFT_encrypted_sync_tombstone_purge.sql.pending (içeriği, ya da
-- terfi sonrası migration) uygulanmış olmalı. Tüm test BEGIN…ROLLBACK içindedir.
--
-- Çalıştırma: psql -X -v ON_ERROR_STOP=1 -f supabase/drafts/encrypted_sync_tombstone_purge_contract.sql
-- Başarı: son satır "TOMBSTONE PURGE CONTRACT OK". Herhangi bir ASSERT düşerse psql durur.
--
-- Rol geçişi: SET LOCAL ROLE + sentetik JWT iddiası (auth.uid()). Bu, gerçek
-- JWT/HTTP doğrulaması DEĞİLDİR (rls_contract.sql ile aynı sınır).

\set ON_ERROR_STOP on
BEGIN;
-- The helpers below live in pg_temp and are called under client roles. New
-- functions are closed by default (20261223210000): open them for this
-- transaction only.
ALTER DEFAULT PRIVILEGES FOR ROLE postgres GRANT EXECUTE ON FUNCTIONS TO PUBLIC;

CREATE FUNCTION pg_temp.raises(stmt text, expected text) RETURNS boolean
LANGUAGE plpgsql AS $$
BEGIN
  EXECUTE stmt;
  RETURN false;
EXCEPTION WHEN OTHERS THEN
  RETURN SQLSTATE = expected;
END $$;

CREATE FUNCTION pg_temp.ins(uid uuid, n integer,
                            rtype text DEFAULT 'entry',
                            del timestamptz DEFAULT NULL) RETURNS uuid
LANGUAGE plpgsql AS $$
DECLARE rid uuid := gen_random_uuid();
BEGIN
  INSERT INTO public.encrypted_sync_records
    (id, user_id, record_type, schema_version, key_version, nonce_b64,
     ciphertext_b64, content_hash, device_id, updated_at, deleted_at)
  VALUES (rid, uid, rtype, 1, 1, '', repeat('x', n), '', '', now(), del);
  RETURN rid;
END $$;

-- server_deleted_at'i geriye çek (tetikleyici işlem içinde geçici kapatılır; DDL işlemseldir).
CREATE FUNCTION pg_temp.age(rid uuid, ago interval) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
  ALTER TABLE public.encrypted_sync_records DISABLE TRIGGER trg_encrypted_sync_records_server_deleted_at;
  UPDATE public.encrypted_sync_records SET revision = revision + 1, server_deleted_at = now() - ago WHERE id = rid;
  ALTER TABLE public.encrypted_sync_records ENABLE TRIGGER trg_encrypted_sync_records_server_deleted_at;
END $$;

-- ---------------------------------------------------------------------------
-- 1. Tombstone temizliği
-- ---------------------------------------------------------------------------
DO $$
DECLARE
  e uuid := 'eeeeeeee-0000-0000-0000-00000000000e';
  old1 uuid; old2 uuid; t36 uuid; t37 uuid; liar uuid;
  soft_entry uuid; soft_plan uuid; alive uuid;
  n bigint;
BEGIN
  INSERT INTO auth.users (id) VALUES (e);
  INSERT INTO auth.sessions (id, user_id) SELECT au.id, au.id FROM auth.users au ON CONFLICT (id) DO NOTHING;
  -- Temizlik YALNIZ record_type='tombstone' satırlarını siler ve yalnız sunucu
  -- damgası 37 günden KESİN eski olanları (30 g istemci eşiği + 7 g pay).
  old1 := pg_temp.ins(e, 50, 'tombstone', now());          -- 38 gün
  old2 := pg_temp.ins(e, 50, 'tombstone', now());          -- 200 gün
  t36  := pg_temp.ins(e, 50, 'tombstone', now());          -- 36 gün: kalır
  t37  := pg_temp.ins(e, 50, 'tombstone', now());          -- tam 37 gün: kalır (kesin büyük değil)
  -- İstemci deleted_at'i 400 gün öncesi yazar (saati geri kalmış/kötü niyetli):
  -- sunucu damgası "şimdi" olduğundan temizlik bunu SİLMEMELİ.
  liar := pg_temp.ins(e, 50, 'tombstone', now() - interval '400 days');
  ASSERT (SELECT server_deleted_at FROM public.encrypted_sync_records WHERE id = liar) > now() - interval '1 minute',
    'server_deleted_at must be server time, not the client deleted_at';
  -- Canlı kayıt türleri deleted_at taşısa ve çok eski olsa bile ASLA silinmez.
  soft_entry := pg_temp.ins(e, 50, 'entry', now());
  soft_plan  := pg_temp.ins(e, 50, 'plan', now());
  alive      := pg_temp.ins(e, 50, 'entry', NULL);

  PERFORM pg_temp.age(old1,       interval '38 days');
  PERFORM pg_temp.age(old2,       interval '200 days');
  PERFORM pg_temp.age(t36,        interval '36 days');
  PERFORM pg_temp.age(t37,        interval '37 days');
  PERFORM pg_temp.age(soft_entry, interval '400 days');
  PERFORM pg_temp.age(soft_plan,  interval '300 days');

  ASSERT public.encrypted_sync_tombstone_min_retention() = interval '37 days',
    'single-source floor must be 37 days (30 client + 7 margin)';
  ASSERT pg_temp.raises('SELECT public.encrypted_sync_purge_tombstones(interval ''36 days'')', 'P0001'),
    'retention under 37 days must raise';
  ASSERT pg_temp.raises('SELECT public.encrypted_sync_purge_tombstones(interval ''180 days'', 0)', 'P0001'),
    'max_rows 0 must raise';
  ASSERT pg_temp.raises('SELECT public.encrypted_sync_purge_tombstones(interval ''180 days'', 50001)', 'P0001'),
    'max_rows over 50000 must raise';

  n := public.encrypted_sync_purge_tombstones(interval '37 days', 1);
  ASSERT n = 1, format('max_rows=1 must purge exactly 1, purged %s', n);
  ASSERT NOT EXISTS (SELECT 1 FROM public.encrypted_sync_records WHERE id = old2),
    'oldest tombstone goes first';
  n := public.encrypted_sync_purge_tombstones();   -- varsayılan = 37 gün
  ASSERT n = 1, format('remaining 38-day tombstone must be purged, purged %s', n);

  ASSERT NOT EXISTS (SELECT 1 FROM public.encrypted_sync_records WHERE id IN (old1, old2)),
    '38-day and 200-day tombstones must be gone';
  ASSERT EXISTS (SELECT 1 FROM public.encrypted_sync_records WHERE id = t36),
    '36-day tombstone must stay';
  ASSERT EXISTS (SELECT 1 FROM public.encrypted_sync_records WHERE id = t37),
    'exactly 37-day tombstone must stay (strictly older only)';
  ASSERT EXISTS (SELECT 1 FROM public.encrypted_sync_records WHERE id = liar),
    'client-backdated deleted_at must not trigger purge';
  ASSERT EXISTS (SELECT 1 FROM public.encrypted_sync_records WHERE id IN (soft_entry, soft_plan)),
    'non-tombstone rows must never be purged, even with a very old deleted_at stamp';
  ASSERT EXISTS (SELECT 1 FROM public.encrypted_sync_records WHERE id = alive),
    'live row must stay';

  ASSERT (SELECT count(*) FROM public.encrypted_sync_records WHERE user_id = e) = 6, 'only the two old tombstones may go';
  ASSERT public.encrypted_sync_purge_tombstones() = 0, 'second purge must be a no-op';
  ASSERT public.encrypted_sync_purge_tombstones(interval '37 days') = 0,
    'explicit 37-day retention must not purge a tombstone aged exactly 37 days';
END $$;

-- ---------------------------------------------------------------------------
-- 2. server_deleted_at damgası: istemci değeri ezilir, geri alma sıfırlar
-- ---------------------------------------------------------------------------
DO $$
DECLARE
  g uuid := '99999999-0000-0000-0000-000000000009';
  r uuid; s1 timestamptz; s2 timestamptz;
BEGIN
  INSERT INTO auth.users (id) VALUES (g);
  INSERT INTO auth.sessions (id, user_id) SELECT au.id, au.id FROM auth.users au ON CONFLICT (id) DO NOTHING;
  r := pg_temp.ins(g, 10, 'entry', NULL);
  ASSERT (SELECT server_deleted_at FROM public.encrypted_sync_records WHERE id = r) IS NULL, 'live row has no server stamp';
  UPDATE public.encrypted_sync_records SET revision = revision + 1, deleted_at = now() WHERE id = r;
  SELECT server_deleted_at INTO s1 FROM public.encrypted_sync_records WHERE id = r;
  ASSERT s1 IS NOT NULL, 'first soft-delete must stamp server_deleted_at';
  -- İstemci damgayı geriye yazmaya çalışır: yok sayılır.
  UPDATE public.encrypted_sync_records
     SET revision = revision + 1, server_deleted_at = now() - interval '999 days', deleted_at = now() - interval '999 days'
   WHERE id = r;
  SELECT server_deleted_at INTO s2 FROM public.encrypted_sync_records WHERE id = r;
  ASSERT s2 = s1, 'client must not move server_deleted_at';
  -- Silme geri alınınca damga temizlenir.
  UPDATE public.encrypted_sync_records SET revision = revision + 1, deleted_at = NULL WHERE id = r;
  ASSERT (SELECT server_deleted_at FROM public.encrypted_sync_records WHERE id = r) IS NULL, 'undelete clears server stamp';
END $$;

ROLLBACK;
\echo TOMBSTONE PURGE CONTRACT OK
