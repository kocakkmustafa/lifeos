# Bulut senkron: kota ve silme politikası (TASLAK)

**Durum:** taslak, üretime UYGULANMADI. Bilet: LIFE-P1-05k (kurucu kararı 2026-11-21: `ENABLE_AI_GATEWAY` ve `ENABLE_CLOUD_SYNC` mağaza build'inde açık). SQL: `supabase/migrations/DRAFT_encrypted_sync_quota_and_tombstone_purge.sql.pending` (`.pending` = migration tarayıcısı almaz). Sözleşme testi: `supabase/tests/encrypted_sync_quota_contract.sql`.

## 1. Neden
`encrypted_sync_records` istemci tarafında şifrelenmiş zarfları tutar; sunucu içeriği göremez. Bu yüzden boyutu/sayıyı **içerikten bağımsız** sınırlamak gerekir. Bayrak mağaza build'inde açılınca tek bir hesap (ya da hatalı bir cihaz döngüsü) tabloyu sınırsız büyütebilir; silinmiş kayıtlar da sonsuza dek kalır. Bu politika ikisini de sınırlar, hiçbir kullanıcı verisini silmez.

## 2. Kota
Kullanıcı başına, `encrypted_sync_records` üzerinde (silinmiş satırlar dahil):

| Sınır | Varsayılan | Not |
|---|---|---|
| Kayıt sayısı | 200.000 | **Başlangıç tahmini**, ölçüm yok |
| Toplam şifreli bayt (`ciphertext_b64`) | 256 MiB | **Başlangıç tahmini** |
| Tek kayıt | 256 KiB | Büyüten yazımda uygulanır |

Değerler `public.encrypted_sync_quota_limits()` içindedir; değiştirmek `CREATE OR REPLACE FUNCTION`dır (ayar tablosu/yüzeyi yok). **Uygulamadan önce** prod'da salt-okur ölçüm şart (SQL dosyanın başında): en büyük kullanıcı limitin %50'sinin altında kalmalı, değilse limitler yükseltilir. Bu sayılar ölçüme dayanmıyor; kurucu/ölçüm onayı olmadan kesinleşmez.

**Kural:** yalnız **büyüten** yazım reddedilir. Silme, soft-delete (`deleted_at`), yerinde güncelleme ve küçültme **her zaman geçer**; kotası dolu ya da sonradan limit düşmüş kullanıcı kendi verisini silip yer açabilir. Eski büyük satır küçülebilir, büyüyemez.

**Hata sözleşmesi (istemci için):** SQLSTATE `53400`, mesaj `sync_quota_exceeded`, `DETAIL` örnekleri `records=5/4 bytes=250/1000` ya da `record_bytes=… limit=…`. İstemcinin bunu kullanıcıya "bulut alanı doldu, bazı kayıtları sil" diye göstermesi **ayrı bilettir**; bu PR istemciye dokunmaz.

**Sayaç:** `public.encrypted_sync_usage(user_id, record_count, ciphertext_bytes)`, tetikleyici bakımlı, hesap silinince `ON DELETE CASCADE`. İstemci yalnız kendi satırını **okur** (kalan alanı gösterebilir); yazamaz. Aynı kullanıcının yazımları sayaç satırında sıraya girer, kota yarışla delinmez; bedeli: her yazımda ek bir satır güncellemesi. Prod'da yük/gecikme ölçümü terfi listesinde.

## 3. Silinmiş kayıt (tombstone) temizliği
Silme = `deleted_at` dolu satır; diğer cihazlar silmeyi bu satırdan öğrenir. `encrypted_sync_purge_tombstones(retention, max_rows)` yalnız `deleted_at` bekleme süresinden eski olanları siler.

- Varsayılan **180 gün**, alt sınır **30 gün** (altı hata verir), tek seferde en çok 5.000 (üst sınır 50.000).
- `record_type = 'tombstone'` (erasure işaretçisi; `lifeos_guard_erased_tracker_record` ile birlikte çalışır) **asla** silinmez.
- Yalnız `postgres`/pg_cron çağırabilir; `anon`, `authenticated`, `service_role` çağıramaz (testle doğrulanır).
- Zamanlama (pg_cron, günlük) migration'ın **içinde değil**, yorum olarak ayrı adımdadır; açmadan önce elle küçük `max_rows` ile denenir.

**Açık risk (istemci bağımlılığı, bu PR'da çözülmedi):** bekleme süresinden uzun süre çevrimdışı kalan bir cihaz silmeyi kaçırır; yerelinde duran kaydı geri yazarsa silinmiş kayıt **dirilebilir**. Çözüm istemci tarafındadır (son başarılı çekmeden beri süre > bekleme süresi ise tam yeniden çekme ya da uyarı) ve ayrı bilet gerektirir. O bilet çözülene kadar zamanlama açılmamalı; kota ise bağımsız olarak açılabilir.

## 4. Kapsam dışı
AI gateway kotaları (`20261016094622_ai_gateway_limits.sql` vb.) ayrıdır. Şifre/anahtar yönetimi, sync protokolü ve istemci kodu değişmez. Hiçbir canlı veri silinmez; taslak yalnız yeni nesneler ekler ve mevcut tabloya bir tetikleyici + kısmi indeks bağlar.

## 5. Doğrulama durumu
- Yerel, atılabilir PostgreSQL 18.6 kümesinde (Supabase saplamalarıyla): `20260818090000` → taslak → `encrypted_sync_quota_contract.sql` **geçti**; taslak ikinci kez uygulanınca hata vermedi (idempotent).
- Test kuralı gerçekten koruyor: "yalnız büyüten yazım reddedilir" kuralı bozulunca test kırmızı oldu.
- **Doğrulanmadı:** Supabase CLI ile `supabase db reset` (tam migration zinciri), `fresh_schema_grant_contract.sql` ACL listesi güncellemesi, gerçek JWT/HTTP yolu, prod şeması (Supabase bağlayıcısı LifeOS projesini görmüyor; `20260818090000`'ın prod'da uygulanıp uygulanmadığı bilinmiyor).

## 6. Terfi
Kontrol listesi SQL dosyasının başındadır. Sıra: prod ölçümü → kurucuya BİLGİ → migration'a çevir (`.pending` kalkar) → uygula → sözleşme testini prod'a değil yerel hedefe koş → istemci hata gösterimi bileti → (istemci bağımlılığı çözülünce) temizlik zamanlaması.

## 7. Geri alma
SQL dosyasının sonunda: tetikleyici, fonksiyonlar, indeks ve sayaç tablosu bırakılır; hiçbir kullanıcı verisi etkilenmez.
