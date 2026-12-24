-- LIFE-P1-05k — encrypted_sync kota + tombstone temizliği SÖZLEŞME TESTİ.
-- LOCAL, sentetik, atılabilir hedef. Mevcut kullanıcı veritabanına ASLA.
--
-- Ön koşul: 20260818090000_encrypted_sync_records.sql VE
-- DRAFT_encrypted_sync_quota_and_tombstone_purge.sql.pending (içeriği, ya da
-- terfi sonrası migration) uygulanmış olmalı. Tüm test BEGIN…ROLLBACK içindedir;
-- limit fonksiyonu işlem içinde geçici değiştirilir ve geri alınır.
--
-- Çalıştırma: psql -X -v ON_ERROR_STOP=1 -f supabase/drafts/encrypted_sync_quota_contract.sql
-- Başarı: son satır "QUOTA CONTRACT OK". Herhangi bir ASSERT düşerse psql durur.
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
  VALUES (rid, uid, rtype, 1, 1, '', repeat('x', n), '', '', now(), del);  -- satır baytı = ciphertext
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

CREATE FUNCTION pg_temp.usage_of(uid uuid, OUT c bigint, OUT b bigint)
LANGUAGE sql AS $$
  SELECT COALESCE(max(record_count), 0), COALESCE(max(stored_bytes), 0)
    FROM public.encrypted_sync_usage WHERE user_id = uid
$$;

INSERT INTO auth.users (id) VALUES
  ('aaaaaaaa-0000-0000-0000-00000000000a'),
  ('bbbbbbbb-0000-0000-0000-00000000000b');
INSERT INTO auth.sessions (id, user_id) SELECT au.id, au.id FROM auth.users au ON CONFLICT (id) DO NOTHING;

-- ---------------------------------------------------------------------------
-- 1. Sayaç bakımı: ekle / büyüt / sil; deleted_at güncellemesi sayacı oynatmaz
-- ---------------------------------------------------------------------------
DO $$
DECLARE
  a uuid := 'aaaaaaaa-0000-0000-0000-00000000000a';
  r1 uuid; r2 uuid; r3 uuid; u record;
BEGIN
  r1 := pg_temp.ins(a, 100); r2 := pg_temp.ins(a, 200); r3 := pg_temp.ins(a, 300);
  SELECT * INTO u FROM pg_temp.usage_of(a);
  ASSERT u.c = 3 AND u.b = 600, format('insert counters wrong: %s/%s', u.c, u.b);

  UPDATE public.encrypted_sync_records SET revision = revision + 1, ciphertext_b64 = repeat('y', 150) WHERE id = r1;
  SELECT * INTO u FROM pg_temp.usage_of(a);
  ASSERT u.c = 3 AND u.b = 650, format('update delta wrong: %s/%s', u.c, u.b);

  UPDATE public.encrypted_sync_records SET revision = revision + 1, deleted_at = now() WHERE id = r2;
  SELECT * INTO u FROM pg_temp.usage_of(a);
  ASSERT u.c = 3 AND u.b = 650, 'soft delete must not move counters (row still counts)';

  DELETE FROM public.encrypted_sync_records WHERE id = r3;
  SELECT * INTO u FROM pg_temp.usage_of(a);
  ASSERT u.c = 2 AND u.b = 350, format('hard delete counters wrong: %s/%s', u.c, u.b);
END $$;

-- ---------------------------------------------------------------------------
-- 2. Kota: yalnız BÜYÜTEN yazım reddedilir (limitler işlemde küçültülür)
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.encrypted_sync_quota_limits(
  OUT max_records bigint, OUT max_bytes bigint, OUT max_record_bytes integer
) AS $$ SELECT 4::bigint, 1000::bigint, 500 $$ LANGUAGE sql IMMUTABLE SET search_path = '';

DO $$
DECLARE
  a uuid := 'aaaaaaaa-0000-0000-0000-00000000000a';
  u record; rid uuid;
BEGIN
  -- A şu an 2 kayıt / 350 bayt. 2 kayıt daha sığar (4 kayıt, 350+100+100).
  PERFORM pg_temp.ins(a, 100); PERFORM pg_temp.ins(a, 100);
  -- 5. kayıt sayı sınırını aşar.
  ASSERT pg_temp.raises(format('SELECT pg_temp.ins(%L, 10)', a), '53400'),
    'record-count cap must raise 53400';
  -- Reddedilen yazım sayaç bırakmaz (işlem geri alındı).
  SELECT * INTO u FROM pg_temp.usage_of(a);
  ASSERT u.c = 4 AND u.b = 550, format('rejected insert leaked counters: %s/%s', u.c, u.b);

  -- Tek kayıt üst sınırı.
  ASSERT pg_temp.raises(format('SELECT pg_temp.ins(%L, 501)', 'bbbbbbbb-0000-0000-0000-00000000000b'), '53400'),
    'per-record cap must raise 53400';

  -- Bayt sınırı: B için 450 + 450 sığar (900), +200 → 1100 > 1000.
  PERFORM pg_temp.ins('bbbbbbbb-0000-0000-0000-00000000000b', 450);
  PERFORM pg_temp.ins('bbbbbbbb-0000-0000-0000-00000000000b', 450);
  ASSERT pg_temp.raises(format('SELECT pg_temp.ins(%L, 200)', 'bbbbbbbb-0000-0000-0000-00000000000b'), '53400'),
    'byte cap must raise 53400';
  -- A'nın sayacı B'den bağımsız.
  SELECT * INTO u FROM pg_temp.usage_of(a);
  ASSERT u.c = 4 AND u.b = 550, 'users must be counted independently';
END $$;

-- ---------------------------------------------------------------------------
-- 3. Kotası dolu kullanıcı yer AÇABİLİR: silme, küçültme, yerinde güncelleme
-- ---------------------------------------------------------------------------
DO $$
DECLARE
  a uuid := 'aaaaaaaa-0000-0000-0000-00000000000a';
  rid uuid; u record;
BEGIN
  -- A tam dolu (4/4 kayıt). Yerinde güncelleme (aynı boyut) geçer.
  UPDATE public.encrypted_sync_records SET revision = revision + 1, device_id = 'dev2', updated_at = now()
   WHERE user_id = a;
  UPDATE public.encrypted_sync_records SET revision = revision + 1, deleted_at = now() WHERE user_id = a;
  -- Küçültme geçer.
  UPDATE public.encrypted_sync_records SET revision = revision + 1, ciphertext_b64 = 'z' WHERE user_id = a;
  SELECT * INTO u FROM pg_temp.usage_of(a);
  -- 4 satır × (ciphertext 1 + device_id 'dev2' 4): device_id de sayılır.
  ASSERT u.c = 4 AND u.b = 20, format('shrink counters wrong: %s/%s', u.c, u.b);
  -- Silme geçer ve yer açar; ardından yeni kayıt sığar.
  DELETE FROM public.encrypted_sync_records
   WHERE id = (SELECT id FROM public.encrypted_sync_records WHERE user_id = a LIMIT 1);
  PERFORM pg_temp.ins(a, 10);
  SELECT * INTO u FROM pg_temp.usage_of(a);
  ASSERT u.c = 4, 'insert after delete must fit';
END $$;

-- ---------------------------------------------------------------------------
-- 4. Eski büyük satır (limit sonradan düştü): küçülebilir, büyüyemez
-- ---------------------------------------------------------------------------
DO $$
DECLARE
  c uuid := 'cccccccc-0000-0000-0000-00000000000c';
  rid uuid;
BEGIN
  INSERT INTO auth.users (id) VALUES (c);
  INSERT INTO auth.sessions (id, user_id) SELECT au.id, au.id FROM auth.users au ON CONFLICT (id) DO NOTHING;
  -- Limit geçici yüksek: 600 baytlık "eski" satır yazılır.
  EXECUTE $f$
    CREATE OR REPLACE FUNCTION public.encrypted_sync_quota_limits(
      OUT max_records bigint, OUT max_bytes bigint, OUT max_record_bytes integer
    ) AS $b$ SELECT 100::bigint, 100000::bigint, 100000 $b$ LANGUAGE sql IMMUTABLE SET search_path = ''
  $f$;
  rid := pg_temp.ins(c, 600);
  EXECUTE $f$
    CREATE OR REPLACE FUNCTION public.encrypted_sync_quota_limits(
      OUT max_records bigint, OUT max_bytes bigint, OUT max_record_bytes integer
    ) AS $b$ SELECT 4::bigint, 1000::bigint, 500 $b$ LANGUAGE sql IMMUTABLE SET search_path = ''
  $f$;
  UPDATE public.encrypted_sync_records SET revision = revision + 1, ciphertext_b64 = repeat('x', 550) WHERE id = rid;
  ASSERT pg_temp.raises(
    format('UPDATE public.encrypted_sync_records SET revision = revision + 1, ciphertext_b64 = repeat(''x'', 650) WHERE id = %L', rid),
    '53400'), 'growing an oversized legacy row must raise 53400';
END $$;

-- ---------------------------------------------------------------------------
-- 4b. Kotanın ÜSTÜNDEKİ kullanıcı (limit sonradan düştü): nötr güncelleme,
--     soft-delete, küçültme ve silme geçer; yalnız büyüten yazım reddedilir.
-- ---------------------------------------------------------------------------
DO $$
DECLARE
  f uuid := 'ffffffff-0000-0000-0000-00000000000f';
  r1 uuid; r2 uuid; r3 uuid; u record;
BEGIN
  INSERT INTO auth.users (id) VALUES (f);
  INSERT INTO auth.sessions (id, user_id) SELECT au.id, au.id FROM auth.users au ON CONFLICT (id) DO NOTHING;
  EXECUTE $f$
    CREATE OR REPLACE FUNCTION public.encrypted_sync_quota_limits(
      OUT max_records bigint, OUT max_bytes bigint, OUT max_record_bytes integer
    ) AS $b$ SELECT 100::bigint, 100000::bigint, 100000 $b$ LANGUAGE sql IMMUTABLE SET search_path = ''
  $f$;
  r1 := pg_temp.ins(f, 400); r2 := pg_temp.ins(f, 400); r3 := pg_temp.ins(f, 400);
  EXECUTE $f$
    CREATE OR REPLACE FUNCTION public.encrypted_sync_quota_limits(
      OUT max_records bigint, OUT max_bytes bigint, OUT max_record_bytes integer
    ) AS $b$ SELECT 4::bigint, 1000::bigint, 500 $b$ LANGUAGE sql IMMUTABLE SET search_path = ''
  $f$;
  SELECT * INTO u FROM pg_temp.usage_of(f);
  ASSERT u.b = 1200, 'setup: user must be over the byte cap (1200 > 1000)';

  -- Kotanın üstünde: nötr güncelleme ve soft-delete GEÇER.
  UPDATE public.encrypted_sync_records SET revision = revision + 1, device_id = device_id, updated_at = now() WHERE id = r1;  -- boyut aynı
  UPDATE public.encrypted_sync_records SET revision = revision + 1, deleted_at = now() WHERE id = r2;
  -- Yeni kayıt (büyüten) REDDEDİLİR.
  ASSERT pg_temp.raises(format('SELECT pg_temp.ins(%L, 1)', f), '53400'),
    'over-quota user must not be able to grow';
  -- Hâlâ üstünde küçültme geçer (1200 → 1100, ama 1000'in üstü).
  UPDATE public.encrypted_sync_records SET revision = revision + 1, ciphertext_b64 = repeat('x', 300) WHERE id = r1;
  SELECT * INTO u FROM pg_temp.usage_of(f);
  ASSERT u.b = 1100, format('shrink while over quota: %s', u.b);
  -- Silme yer açar; 1000'in altına inince yeni kayıt sığar.
  DELETE FROM public.encrypted_sync_records WHERE id = r3;
  PERFORM pg_temp.ins(f, 100);
  SELECT * INTO u FROM pg_temp.usage_of(f);
  ASSERT u.c = 3 AND u.b = 800, format('after freeing space: %s/%s', u.c, u.b);
END $$;

-- ---------------------------------------------------------------------------
-- 5. Yetki: istemci sayacı yalnız KENDİSİ için okur; yazamaz; fonksiyon çağıramaz
-- ---------------------------------------------------------------------------
DO $$
DECLARE n integer;
BEGIN
  EXECUTE 'SET LOCAL ROLE authenticated';
  PERFORM set_config('request.jwt.claim.sub', 'bbbbbbbb-0000-0000-0000-00000000000b', true);
  -- L2-124: the sync tables also ask for a live sign-in (session_id = the account here).
  PERFORM set_config('request.jwt.claims', json_build_object('sub', 'bbbbbbbb-0000-0000-0000-00000000000b', 'role', 'authenticated', 'session_id', 'bbbbbbbb-0000-0000-0000-00000000000b')::text, true);
  SELECT count(*) INTO n FROM public.encrypted_sync_usage;
  ASSERT n = 1, format('authenticated must see exactly its own usage row, saw %s', n);
  ASSERT pg_temp.raises('INSERT INTO public.encrypted_sync_usage (user_id) VALUES (gen_random_uuid())', '42501'),
    'authenticated must not INSERT usage';
  ASSERT pg_temp.raises('UPDATE public.encrypted_sync_usage SET record_count = 0', '42501'),
    'authenticated must not UPDATE usage';
  ASSERT pg_temp.raises('DELETE FROM public.encrypted_sync_usage', '42501'),
    'authenticated must not DELETE usage';
  ASSERT pg_temp.raises('SELECT public.encrypted_sync_purge_tombstones()', '42501'),
    'authenticated must not call purge';
  ASSERT pg_temp.raises('SELECT public.encrypted_sync_apply_usage()', '42501'),
    'authenticated must not call the trigger function';
  EXECUTE 'RESET ROLE';
  EXECUTE 'SET LOCAL ROLE anon';
  ASSERT pg_temp.raises('SELECT count(*) FROM public.encrypted_sync_usage', '42501'),
    'anon must have no access to usage';
  EXECUTE 'RESET ROLE';
  EXECUTE 'SET LOCAL ROLE service_role';
  ASSERT pg_temp.raises('SELECT public.encrypted_sync_purge_tombstones()', '42501'),
    'service_role must not call purge';
  ASSERT pg_temp.raises('SELECT count(*) FROM public.encrypted_sync_usage', '42501'),
    'service_role must have no access to usage';
  EXECUTE 'RESET ROLE';
END $$;

-- İstemci yazımı uçtan uca sayılır (RLS yolu, tetikleyici DEFINER ile çalışır).
DO $$
DECLARE
  d uuid := 'dddddddd-0000-0000-0000-00000000000d';
  u record;
BEGIN
  INSERT INTO auth.users (id) VALUES (d);
  INSERT INTO auth.sessions (id, user_id) SELECT au.id, au.id FROM auth.users au ON CONFLICT (id) DO NOTHING;
  EXECUTE 'SET LOCAL ROLE authenticated';
  PERFORM set_config('request.jwt.claim.sub', d::text, true);
  -- L2-124: the sync tables also ask for a live sign-in (session_id = the account here).
  PERFORM set_config('request.jwt.claims', json_build_object('sub', d::text, 'role', 'authenticated', 'session_id', d::text)::text, true);
  INSERT INTO public.encrypted_sync_records
    (id, user_id, record_type, schema_version, key_version, nonce_b64,
     ciphertext_b64, content_hash, device_id, updated_at)
  VALUES (gen_random_uuid(), d, 'entry', 1, 1, 'n', repeat('q', 40), 'h', 'dev', now());
  EXECUTE 'RESET ROLE';
  SELECT * INTO u FROM pg_temp.usage_of(d);
  ASSERT u.c = 1 AND u.b = 45, format('client write must be counted (40+1+1+3): %s/%s', u.c, u.b);
END $$;

-- ---------------------------------------------------------------------------
-- 6. Tombstone temizliği (kota bu bölümde engel olmasın: limitler geniş)
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.encrypted_sync_quota_limits(
  OUT max_records bigint, OUT max_bytes bigint, OUT max_record_bytes integer
) AS $$ SELECT 100000::bigint, 100000000::bigint, 100000 $$ LANGUAGE sql IMMUTABLE SET search_path = '';

DO $$
DECLARE
  e uuid := 'eeeeeeee-0000-0000-0000-00000000000e';
  old1 uuid; old2 uuid; t36 uuid; t37 uuid; liar uuid;
  soft_entry uuid; soft_plan uuid; alive uuid;
  n bigint; u record;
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

  SELECT * INTO u FROM pg_temp.usage_of(e);
  ASSERT u.c = 6, format('purge must lower row counter: %s', u.c);
  ASSERT public.encrypted_sync_purge_tombstones() = 0, 'second purge must be a no-op';
  ASSERT public.encrypted_sync_purge_tombstones(interval '37 days') = 0,
    'explicit 37-day retention must not purge a tombstone aged exactly 37 days';
END $$;

-- ---------------------------------------------------------------------------
-- 6b. server_deleted_at damgası: istemci değeri ezilir, geri alma sıfırlar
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

-- ---------------------------------------------------------------------------
-- 6c. Satır baytı: yalnız ciphertext değil, nonce/hash/device_id de sayılır
-- ---------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.encrypted_sync_quota_limits(
  OUT max_records bigint, OUT max_bytes bigint, OUT max_record_bytes integer
) AS $$ SELECT 100::bigint, 1000::bigint, 500 $$ LANGUAGE sql IMMUTABLE SET search_path = '';

DO $$
DECLARE
  h uuid := '88888888-0000-0000-0000-000000000008';
  r uuid; u record;
BEGIN
  INSERT INTO auth.users (id) VALUES (h);
  INSERT INTO auth.sessions (id, user_id) SELECT au.id, au.id FROM auth.users au ON CONFLICT (id) DO NOTHING;
  r := pg_temp.ins(h, 1);                      -- ciphertext 1 bayt, diğer alanlar boş
  SELECT * INTO u FROM pg_temp.usage_of(h);
  ASSERT u.b = 1, format('setup row bytes: %s', u.b);
  UPDATE public.encrypted_sync_records SET revision = revision + 1, nonce_b64 = 'abcde', content_hash = 'h' WHERE id = r;
  SELECT * INTO u FROM pg_temp.usage_of(h);
  ASSERT u.b = 7, format('nonce/hash must be counted (1+5+1): %s', u.b);
  -- device_id şişirme: ciphertext sabit, satır 600 bayt → tek kayıt sınırı (500) aşılır.
  ASSERT pg_temp.raises(
    format('UPDATE public.encrypted_sync_records SET revision = revision + 1, device_id = repeat(''d'', 600) WHERE id = %L', r), '53400'),
    'oversized device_id must be rejected (row cap)';
  -- Sınır altında büyütme sayaca yansır (UPDATE OF device_id tetikler).
  UPDATE public.encrypted_sync_records SET revision = revision + 1, device_id = repeat('d', 200) WHERE id = r;
  SELECT * INTO u FROM pg_temp.usage_of(h);
  ASSERT u.b = 207, format('device_id growth must be counted (1+5+1+200): %s', u.b);
  ASSERT pg_temp.raises(
    format('UPDATE public.encrypted_sync_records SET revision = revision + 1, nonce_b64 = repeat(''n'', 600) WHERE id = %L', r), '53400'),
    'oversized nonce_b64 must be rejected (row cap)';
END $$;

-- ---------------------------------------------------------------------------
-- 6d. TRUNCATE sayaçları sıfırlar (şişkin sayaç kullanıcıyı kilitlemesin)
-- ---------------------------------------------------------------------------
DO $$
DECLARE n bigint;
BEGIN
  ASSERT (SELECT count(*) FROM public.encrypted_sync_usage WHERE record_count > 0) > 0, 'setup: some usage must exist';
  TRUNCATE public.encrypted_sync_records;
  SELECT count(*) INTO n FROM public.encrypted_sync_usage WHERE record_count <> 0 OR stored_bytes <> 0;
  ASSERT n = 0, 'TRUNCATE must reset every usage counter';
END $$;

-- ---------------------------------------------------------------------------
-- 7. Hesap silme kaskadı: sayaç tablosu da gider, FK hatası yok
-- ---------------------------------------------------------------------------
DO $$
DECLARE
  a uuid := 'aaaaaaaa-0000-0000-0000-00000000000a';
BEGIN
  PERFORM pg_temp.ins(a, 10);   -- TRUNCATE sonrası: silinecek gerçek satır + sayaç olsun
  ASSERT EXISTS (SELECT 1 FROM public.encrypted_sync_usage WHERE user_id = a AND record_count = 1), 'setup: usage row for cascade';
  DELETE FROM auth.users WHERE id = a;
  ASSERT NOT EXISTS (SELECT 1 FROM public.encrypted_sync_records WHERE user_id = a), 'records must cascade';
  ASSERT NOT EXISTS (SELECT 1 FROM public.encrypted_sync_usage WHERE user_id = a), 'usage must cascade';
END $$;

ROLLBACK;
\echo QUOTA CONTRACT OK
