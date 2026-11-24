# Bulut senkron: kota ve silme politikası (TASLAK)

**Durum:** taslak, üretime UYGULANMADI. Bilet: LIFE-P1-05k (kurucu kararı 2026-11-21: `ENABLE_AI_GATEWAY` ve `ENABLE_CLOUD_SYNC` mağaza build'inde açık). SQL: `supabase/migrations/DRAFT_encrypted_sync_quota_and_tombstone_purge.sql.pending` (`.pending` = migration tarayıcısı almaz). Sözleşme testi: `supabase/drafts/encrypted_sync_quota_contract.sql`; yerel saplama: `supabase/drafts/local_supabase_stubs.sql`. İkisi de taslak olduğundan `tool/rls_contract_check.sh` döngüsünün (`supabase/tests/*.sql`) dışında durur; terfide yalnız sözleşme `supabase/tests/`e taşınır.

## 1. Neden
`encrypted_sync_records` istemci tarafında şifrelenmiş zarfları tutar; sunucu içeriği göremez. Bu yüzden boyutu ve sayıyı **içerikten bağımsız** sınırlamak gerekir. Bayrak mağaza build'inde açılınca tek bir hesap (ya da hatalı bir cihaz döngüsü) tabloyu sınırsız büyütebilir; silinmiş kayıtlar da sonsuza dek kalır. Bu politika ikisini de sınırlar. Taslak mevcut hiçbir satırı silmez ve değiştirmez; **temizlik fonksiyonu** ise (§3) uygulandıktan sonra, bekleme süresini aşmış, kullanıcının daha önce silmiş (soft-delete) olduğu satırları kalıcı siler.

## 2. Kota
Kullanıcı başına, `encrypted_sync_records` üzerinde (silinmiş satırlar dahil):

| Sınır | Varsayılan | Not |
|---|---|---|
| Kayıt sayısı | 200.000 | **Başlangıç tahmini**, ölçüm yok |
| Toplam satır baytı | 256 MiB | **Başlangıç tahmini**; satır baytı = `ciphertext_b64` + `nonce_b64` + `content_hash` + `device_id` (diğer sütunlar sınırsız `TEXT` olduğundan yalnız ciphertext sayılırsa kota delinirdi) |
| Tek kayıt | 256 KiB (satır baytı) | Büyüten yazımda uygulanır |

Değerler `public.encrypted_sync_quota_limits()` içindedir; değiştirmek `CREATE OR REPLACE FUNCTION`dır (ayar tablosu/yüzeyi yok). Dosyayı tekrar uygulamak limitleri **varsayılana sıfırlar**. **Uygulamadan önce** prod'da salt-okur ölçüm şart (SQL dosyasının başında): en büyük kullanıcı limitin %50'sinin altında kalmalı, değilse limitler yükseltilir. Bu sayılar ölçüme dayanmıyor; kurucu/ölçüm onayı olmadan kesinleşmez.

**Kural:** yalnız **büyüten** yazım reddedilir. Fiziksel silme, küçültme, boyutu değiştirmeyen güncelleme ve kotanın üstündeki kullanıcının nötr güncellemesi **her zaman geçer**. Eski büyük satır küçülebilir, büyüyemez.

**Bilinen sınırlama (soft-delete yer açmaz):** `deleted_at` ile işaretlenen satır fiziksel olarak durduğu için sayaçta kalır; kota yalnızca fiziksel silmeyle (RLS silme politikası mevcut) ya da temizlik fonksiyonuyla (§3) boşalır. İstemci soft-delete ile silip temizlik kapalıysa, çok büyük silme hacmi olan bir kullanıcı sonunda kota hatası alır. 200.000 kayıt sınırı bunu pratikte uzak tutar, ama garanti değildir; ölçüm bu riski de yoklamalıdır. Çözüm seçenekleri (istemcide fiziksel silme, ya da silinmiş satırı ayrı saymak) ayrı karardır, bu PR seçmez.

**Hata sözleşmesi (istemci için):** SQLSTATE `53400`, mesaj `sync_quota_exceeded`, `DETAIL` örnekleri `records=5/4 bytes=250/1000` ya da `record_bytes=… limit=…`. İstemcinin bunu "bulut alanı doldu" diye göstermesi **ayrı bilettir**; bu PR istemciye dokunmaz.

**Sayaç:** `public.encrypted_sync_usage(user_id, record_count, stored_bytes)`, tetikleyici bakımlı (INSERT, DELETE, boyut sütunlarında UPDATE, TRUNCATE), hesap silinince `ON DELETE CASCADE`. İstemci yalnız kendi satırını **okur**; yazamaz. Aynı kullanıcının yazımları sayaç satırında sıraya girer; bedeli: her yazımda ek bir satır güncellemesi (prod'da yük/gecikme ölçümü terfi listesinde).

## 3. Silinmiş kayıt (tombstone) temizliği
Silme = `record_type = 'tombstone'` satırı (istemci silmeyi böyle yazar, `deleted_at` dolu); diğer cihazlar silmeyi bu satırdan öğrenir. İstemcinin yazdığı `deleted_at` (saati geri kalmış ya da kötü niyetli olabilir) bekleme süresi için **kullanılmaz**; tetikleyici sunucu saatiyle `server_deleted_at` damgalar (istemci değeri ezilir, silme geri alınınca temizlenir). `encrypted_sync_purge_tombstones(retention, max_rows)` **yalnız `record_type = 'tombstone'`** satırlarını ve yalnız `server_deleted_at` bekleme süresinden **kesin** eski olanları siler; canlı kayıt (entry/tracker/plan) `deleted_at` taşısa bile silinmez.

- Varsayılan = alt sınır = **37 gün** (altı hata verir; sabit tek yerde: `public.encrypted_sync_tombstone_min_retention()`), tek seferde en çok 5.000 (üst sınır 50.000). 37 = istemci çevrimdışı eşiği **30 gün** (`kSyncOfflineGuardThreshold`, `lib/core/sync/sync_offline_guard.dart`, PR #347) + **7 gün pay**. İstemci eşiği değişirse bu sabit birlikte değişir. Tam 37 gün yaşındaki tombstone kalır (kesin büyük olan silinir).
- Temizlik kuralı **depolanan değere** dayanır: `record_type` istemcinin yazdığı alandır; kullanıcı kendi satırının türünü değiştirebilir, etkisi yalnız kendi verisidir (kendi canlı satırını `tombstone` yazan kullanıcı onu kendisi silmiş olur). *(2026-11-24 düzeltmesi: taslak önceleri `record_type <> 'tombstone'` filtresiyle istemcinin silmelerini hiç temizlemiyordu; bu hataydı.)*
- Yalnız `postgres`/pg_cron çağırabilir; `anon`, `authenticated`, `service_role` çağıramaz (testle doğrulanır). Tek seferde tek temizlik çalışır (advisory kilit); eşzamanlı ikinci çağrı 0 döner.
- Var olan silinmiş satırlara uygulamada sunucu damgası "şimdi" verilir: bekleme süresi uygulama anından başlar.
- Zamanlama (pg_cron, günlük) migration'ın **içinde değil**, yorum olarak ayrı adımdadır; açmadan önce elle küçük `max_rows` ile denenir.

**Açık risk (istemci bağımlılığı, bu PR'da çözülmedi):** bekleme süresinden uzun süre çevrimdışı kalan bir cihaz silmeyi kaçırır; yerelinde duran kaydı geri yazarsa silinmiş kayıt **dirilebilir**. İstemci tarafı koruması PR #347'dedir (imleç 30 günden eskiyse sunucuda olmayan, değişmemiş kayıt geri yazılmaz; kalıcı hold). Hold'dan çıkış yolu (tam çekim) ayrı bilettir ve çözülene kadar tutulan kayıtlar yalnız düzenlenince serbest kalır. #347 merge olmadan temizlik zamanlaması açılmamalıdır; kota bağımsız açılabilir, ama §2'deki soft-delete sınırlamasıyla birlikte değerlendirilmelidir.

## 4. Kapsam dışı
AI gateway kotaları (`20261016094622_ai_gateway_limits.sql` vb.) ayrıdır. Şifre/anahtar yönetimi, sync protokolü ve istemci kodu değişmez. Taslak: yeni sayaç tablosu, `server_deleted_at` sütunu (additive), iki fonksiyon ailesi ve mevcut tabloya tetikleyiciler + kısmi indeks ekler.

## 5. Doğrulama durumu
Yerel, atılabilir PostgreSQL 18.6 kümesinde (Supabase saplamalarıyla; ürün veritabanına dokunulmadı):
- `20260818090000` → taslak → `encrypted_sync_quota_contract.sql` **geçti**; taslak ikinci kez uygulanınca hata vermedi.
- Test gerçekten koruyor: kurallar bozulunca test kırmızı oldu (yalnız büyüten reddedilir, satır baytı, sunucu damgalı temizlik; 2026-11-24 temizlik düzeltmesi: filtre geri çevrilirse, `<` yerine `<=`, tombstone koşulu kalkarsa ve sabit 30 güne inerse — dört sabotaj da kırmızı).
- **Eşzamanlılık:** aynı kullanıcıya iki paralel oturum 80'er yazım, limit 100 kayıt: tam 100 satır, sayaç 100, 60 kota hatası, kilitlenme yok (bir kez koşuldu; kalıcı test değil, betik scratch'te).
- Bağımsız (read-only) inceleme, 8 bulgu: **giderildi** — satır baytı (1), sunucu damgalı bekleme süresi (4), limit sıfırlama notu (5), `lock_timeout` (6), TRUNCATE (7); **sınırlama olarak yazıldı, giderilmedi** — soft-delete yer açmaz (2, bkz. §2); **kısmen** — kilit sırası (3: temizlik tek seferde tek çalışır, çok ifadeli işlemde sıra doğrulanmadı) ve test boşlukları (8: eşzamanlılık betikle bir kez koşuldu, `erase_tracker_records` yolu testsiz; belgedeki "veri silmez" ifadesi düzeltildi).

**Doğrulanmadı:** Supabase CLI ile `supabase db reset` (tam migration zinciri); `fresh_schema_grant_contract.sql` ACL listesi güncellemesi; gerçek JWT/HTTP yolu; çok ifadeli işlemde (RPC) aynı kullanıcının satırları arası kilit sırası; `erase_tracker_records` yolundan sayaç düşümü (düz `DELETE`, kod okumasıyla aynı tetikleyiciye düşer, testle desteklenmedi); `select()`'in döndürdüğü yeni `server_deleted_at` sütununun istemci çekme koduyla uyumu (`fromRow` adlandırılmış alanları okuyor, çalıştırılmadı); prod şeması (Supabase bağlayıcısı LifeOS projesini görmüyor; `20260818090000`'ın prod'da uygulanıp uygulanmadığı bilinmiyor).

## 6. Terfi
Kontrol listesi SQL dosyasının başındadır. Sıra: prod ölçümü → kurucuya BİLGİ → migration'a çevir (`.pending` kalkar) → uygula → sözleşme testini yerel hedefte koş → istemci hata gösterimi bileti → istemci diriltme riski çözülünce temizlik zamanlaması.

## 7. Geri alma
SQL dosyasının sonunda: tetikleyiciler, fonksiyonlar, indeks, sayaç tablosu bırakılır ve `server_deleted_at` sütunu kaldırılır. Kullanıcı kayıtlarının kendisi etkilenmez.
