# LifeOS yerel Supabase stack (LIFE-013)

Amaç: sunucu tarafı (migration, RLS, sözleşme testleri, Edge Function'lar) **canlıya dokunmadan** yerelde denenir.
Yeni Supabase projesi açılmaz (K-39; ek ücret), canlı bağlantı bilgisi kullanılmaz. Canlı adımlar ana hesapta (H1) yapılır.

## Kurulum (tek komut)

Ağır iştir (dakikalar, birkaç GB); yanında başka ağır iş koşulmaz:

```
bash supabase/local/lifeos-local-stack.sh up
```

`up` sırasıyla: `supabase/config.toml`'u denetler (dosya depoda izlenir ve tek kaynaktır; betik onu üretmez
ya da üzerine yazmaz; yoksa çıkış kodu 5 ile durur) →
`supabase start` → `supabase db reset --local` (tüm `supabase/migrations/*.sql` sırayla + `supabase/seed.sql`) →
uygulanan listeyi dosyalarla karşılaştırır (`migration_proof.py`, aşağıda).
Docker kapalıysa macOS'ta Docker Desktop'ı açar (en çok 3 dakika bekler). Colima gibi başka bir bağlam için
`LIFEOS_DOCKER_CONTEXT=colima` verilir; etkin Docker bağlamı değişmez ve Docker Desktop açılmaz.

| Komut | İş |
|---|---|
| `up` | kur + sıfırla + migration kanıtı |
| `migrations` | yalnız migration kanıtı (salt okur) |
| `test` | `supabase/tests/*.sql` sözleşmelerini yerel veritabanına koşar (`tool/rls_contract_check.sh`) |
| `functions` | Edge Runtime'ı geçici açar, altı işlevi yerel kimlikle çağırır (`functions_probe.py`), sonra kapatır |
| `sessions` | hangi giriş taze sayılır ve oturumlar kapatılınca ne kesilir, gerçek belirteçlerle (`sessions_probe.py`; `docs/END_SESSIONS.md`) |
| `records` | iki telefonun kayıtları gerçek yerel sunucuda: her tür için ekle, değiştir, sil, geri al, kesilen koşu, eski kopya; ayrı saatler ve kalıcı silme. Her deneme yeni bir hesap açar (`test/core/sync/record_sync_kinds_test.dart`) |
| `prove` | L2-106 kabulü: `up` + `test` + `functions`, boş veritabanından iki tur; iki tur farklıysa düşer |
| `status` / `down` | durum / durdur (yerel volume korunur) |

### Migration kanıtı

Sürüm + ad listesini ve uygulama sırasını (geçmiş satırlarını ekleyen işlemlerin sırası) dosyalarla karşılaştırır.
Eksik, fazla, adı CLI kalıbına uymayan ya da sırası farklı her migration adıyla yazılır. Uygulanmış taslak iki yoldan
bulunur: geçmişteki adı bir `*.pending` dosyasınınkiyle aynıysa, ya da yalnız taslakta tanımlı bir tablo ya da
fonksiyon veritabanında varsa. Aynı kanıt CI'da "Gate extras · sql" işinde de koşar (`tool/ci_local_extra.sh sql`).

### İşlev denemesi

Hiçbir sağlayıcı anahtarı verilmez (`--env-file` yalnız uydurma değerler taşır, çünkü ayarı eksik işlev 503 ile kapalı
kalır; `supabase/functions/.env` okunmaz); beklenen yanıt
belgelenmiş reddir (`store_api_failed`, `provider_unconfigured`). Başarılı mağaza doğrulaması, geçerli Apple/Google
imzası ve model yanıtı bu yüzden yerelde denenmez.

`ai-gateway` ve `mcp` yerel Edge Runtime'da **çalışmaz**: `transport.ts` https olmayan `SUPABASE_URL`'i reddeder,
yerel Edge Runtime ise `http://kong:8000` verir; ikisi 503 ile kapalı kalır. Aynı `index.ts` dosyaları bunun yerine
`deno run` ile, 127.0.0.1:3120'deki geçici bir https aracısının arkasında (işlev portu 3121) denenir. Deno'nun ağ izni
yalnız bu iki porttur. Bu ikisi için platformun `verify_jwt` denetimiyle işlev kodu birlikte denenmiş olmaz.

### `prove` neyi kanıtlamaz

- Yetki matrisinin doğru olduğunu: şema dökümü yalnız iki tur arasında karşılaştırılır, onaylı bir listeyle değil.
- İstemci rollerinin HTTP düzeyindeki yetkilerini (`tool/api_contract_check.sh` ayrı koşar) ve başarılı bir mağaza yazmasını.
- Google push imzasını: `RTDN_PUSH_*` uydurma olduğu için her çağrı daha imza okunmadan reddedilir.
- Canlıyla eşitliği. Aynı project_id ve portlar her çalışma ağacında ortaktır; aynı anda tek oturum kullanır.

### Fonksiyon hakları

`supabase/tests/function_execute_contract.sql`, public, anon ya da authenticated rolünün çağırabildiği bütün fonksiyonları
adıyla listeler (yalnız SECURITY DEFINER olanları değil). İki yerde koşar: yerel stack'te ve `replay.py` içinde. İkincisi
bütün migration'ları, postgres'in açtığı her fonksiyonun anon ve authenticated'a kendiliğinden açık geldiği boş bir
PostgreSQL'de uygular (Supabase'in sunucu varsayılanı; `config.toml` bunu yerelde kapatır). Orada yalnız
`REVOKE ... FROM PUBLIC` yetmez. `replay.py` kapsayıcı istemez: kendi geçici kümesini açar, Unix soketinden konuşur, siler.

### Koşulsuz yazma

`supabase/tests/unconditional_write_contract.sql` (L2-148) uygulama şemalarındaki her fonksiyonun metninde koşulsuz
`UPDATE` ve `DELETE` arar. API bağlantısı `safeupdate` yüklüyse böyle bir komutu reddeder; psql ve pg_cron reddetmez.
`functions` ayrıca alarm fonksiyonlarını PostgREST üzerinden çağırır ve önce modülün yüklü olduğunu gösterir.

### Bütün haklar

`supabase/tests/final_rights_contract.sql` (L2-107) şemadaki her nesneyi ve hakkı satır satır listeler: şema, tablo, görünüm,
sıra, sütun hakkı, fonksiyon, satır kuralı, tetikleyici, dosya kovası, zamanlanmış iş. Listede olmayan yeni nesne de, listede olup
hakkı değişen nesne de testi düşürür. Ardından misafir, oturum açmış hesap ve görev rolü (`service_role`) hakkı olmayan her
işlemi gerçekten dener; hepsi reddedilmelidir. Aynı iki yerde koşar (yerel stack ve `replay.py`). Dosya denemesi yalnız
`storage` tabloları olan veritabanında koşar; `replay.py` onları kendisi kurar. Zamanlanmış işler yalnız `pg_cron` olan yerde
karşılaştırılır. Yeni nesne eklerken satırı aynı değişiklikte ekle ve o nesnenin kendi olumsuz testini yaz.
`supabase/rollbacks/` bir migration'ın geri dönüşünü tutar; CLI bu klasörü okumaz, elle koşulur.

### Durdurma anahtarı

`supabase/tests/service_stop_contract.sql` (L2-223) yapay zekâ, senkron ve dış erişimin tek anahtarını dener: kim çevirebilir,
her bölüm tek başına ve hep birlikte, okunamayan anahtar "durdu" sayılır. Aynı iki yerde koşar. `tool/tests/test_service_stop.py`
ayrı oturumlarda bir sonraki isteği, yeniden başlatmayı ve geri dönüşü dener, sürelerini yazar.

### Aynı anda gelen AI istekleri

`supabase/local/ai_gateway_races.py` (L2-113) kendi geçici kümesinde 15 bağlantıdan aynı anda istek yollar: bir hesabın günlük
sınırı, bütün hesapların ortak bütçesi ve aynı kimlikle tekrar. Sonra aynı soruları kilidi çıkarılmış fonksiyona sorar; orada
üçü de aşılmalıdır, yoksa istekler gerçekten karşılaşmamıştır. `ci_local_extra.sh sql` içinde koşar.

### Yük biçimleri ve kesintiler

`supabase/local/load_shapes.py` (L2-146) kendi geçici kümesinde, her uydurma istemci ayrı bir bağlantı olarak, AI geçidinin
yolunu (ayır, tahmin, sağlayıcı yerine bekleme, kapat) ve şifreli eşitleme yazımını gerçek sunucu fonksiyonlarıyla yürür.
Üç biçim: `steady` (sınırların çok altında, hiçbir şey reddedilmez), `spike` (aynı anda, toplam açık istek sınırının üstünde:
fazlası belgelenmiş yanıtla reddedilir, sınırdan fazla açık istek olmaz; çağrısı süren bir hesabın ikinci isteğine ayrıca bir kez bilerek 3 saniyelik bekleme söylendiği görülür), `ramp` (istemciler tek tek katılır, günün bütçesi
dolunca fazlası reddedilir, bütçe aşılmaz). İki kesinti: `cut` (bağlantı sağlayıcı beklerken kopar; açık istekler kapatma
işiyle bir kez, tahminiyle ücretlenir) ve `crash` (sunucu süreci yük altında öldürülür ve yeniden başlar; öldürme anını bir
bekleme süresi değil sunucunun kendisi söyler: üç çağrı açık tutulur, yanında kapanan çağrılar ve yazımlar görülmüştür; istemcinin
duyduğu ile sunucunun tuttuğu uyuşur, açık kalan her çağrı bir kez kapanır, defterler sıfırda kapanır). Sayılar ve son durumlarla yargılanır, sürelerle değil; süreler ve
kuyruk tepesi `--report <dosya>` ile ayrıca, **SENTETİK** diye yazılır (bu makine, uydurma hesaplar, sağlayıcı yok): barındırılan
hizmetin ölçümü değildir. Ağır iştir: elle koşarken `agir-is-kilidi calistir --` ile. `ci_local_extra.sh sql` içinde koşar.

`supabase/local/sync_capacity.py` (L2-147) şifreli eşitlemeyi kendi geçici kümesinde 1.000, ardından 1.500 uydurma cihazla yürür
(iki cihaz bir hesap; küçük bir bağlantı havuzundan, her istek kendi hesabının haklarıyla). Yargı son
durumdandır: saklandı denen kayıt yerinde, hiçbir sürüm görülmeden ezilmemiş, değişim numarasını izleyen her cihaz sonunda her
kaydı almış, başka hesabın satırı hiç dönmemiş, sunucunun saydığı miktar gerçek miktar. Süreler **SENTETİK** yazılır.
Burada olmayanlar: ağ, API katmanı, sunucu boyu, Realtime, telefondaki şifreleme, oturum açma ve eşleştirme, tek istekte çok
kayıt, uzun süre; istek karışımı ve havuz varsayımdır. Barındırılan hizmetin kapasite kanıtı değildir. Seçenekler: `--rounds`,
`--report`. Ağır iştir: elle koşarken `agir-is-kilidi calistir --` ile. `ci_local_extra.sh sql` içinde koşar.

## Ayarlar

- **Portlar (LifeOS 3100–3199):** API 3110 · DB 3111 · shadow 3114 · pooler 3115 (kapalı) · işlev denemesi 3120–3121. Yerel DB: `postgresql://postgres:postgres@127.0.0.1:3111/postgres` (yalnız yerel, atılabilir parola; sır değildir).
- **Açık:** DB, REST (API), Auth. **Kapalı (yük için):** Studio, Realtime, Storage, Analytics, local SMTP. Edge Runtime yalnız `functions`, `sessions` ve `prove` süresince açılır.
- `auto_expose_new_tables = false`: yeni tablolar Data API'ye açık gelmez; `fresh_schema_grant_contract.sql` bu varsayımla yazılmıştır (açık GRANT şart).
- Postgres 17 (`major_version`); canlıyla eşleştirme H1'de `SHOW server_version` ile doğrulanır (**doğrulanmadı**).
- `pg_cron` yerel imajda varsa `20260820140000_schedule_webhook_redrive.sql` zamanlar; yoksa NOTICE verir (migration o hâliyle tasarlandı).

## Testlerin canlıya koşmadığının kanıtı

`lifeos-local-stack.sh` her komutta `guard_local_only` çalıştırır: `SUPABASE_DB_URL` 127.0.0.1/localhost değilse çıkış kodu 3 ile durur;
ardından çevredeki bütün `SUPABASE_*` değişkenleri silinir (`SUPABASE_PROJECT_ID` dahil: CLI'a başka stack'i hedefletirdi) ve
DB adresi sabit yerel adrese çekilir. Depo kökünde, `supabase/` ya da `supabase/functions/` altında `SUPABASE_*` tanımlayan bir
`.env*` dosyası varsa (`.env.example` hariç) `down` dışındaki her komut 7 ile durur: CLI bu dosyaları kendisi yükler. Docker hedefi yerel bir soket değilse (tcp://, ssh://) yine 3 ile durur. `up`/`prove` 3110 ya da 3111
başka bir servisteyse, veritabanını kullanan her komut da kapsayıcımız 3111'de değilse 6 ile durur. `down` yalnız `lifeos-local` projesini durdurur.
Betik canlı bağlantı bilgisi okumaz, `supabase link` / `db push` çağırmaz.
Bu kurallar kapsayıcısız test edilir: `tool/tests/test_lifeos_local_stack.py`.

## Bilinenler

- `supabase/drafts/*` (kota taslağı sözleşmesi) ayrı bilettedir (LIFE-018 / #345); `test` komutu yalnız `supabase/tests/` altını koşar.
- `tool/api_contract_check.sh` HTTP düzeyinde (JWT, anon sınırı) ayrıca koşar; anahtarları `supabase status`tan okur.
