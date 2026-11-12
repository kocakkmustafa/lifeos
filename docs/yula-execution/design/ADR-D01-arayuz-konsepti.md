# ADR-D01 — LifeOS arayüz konsepti: Hibrit (omurga K1 "Gün Nehri")

- **Bilet / durum:** LIFE-UX-03 (talimat §7 Aşama 4) · 2026-11-09 · Önerildi (PR incelemesinde kabul edilir) · Ayrı seri: `DECISIONS.md` ADR-0001…0008 icra kararlarıdır; bu belge tasarım kararıdır (ADR-0009 `DECISIONS.md`'de yok, numara çakışmaz).
- **Atıf:** UX-01 = [01-audit.md](./01-audit.md) §n · UX-01/M = [02-mental-model.md](./02-mental-model.md) §n · UX-02 = [03-concepts.md](./03-concepts.md) §n · T§n = talimat. Ayrıntı: [04-design.md](./04-design.md).
- **Kapsam:** yalnız karar ve gerekçe. Renk, marka, kod, şema değişmez (UX-01 §4 tokenları sabit).

## Bağlam

- Açılış Keşfet'tir (`router.dart:59`); Bugün'de gün gezinmesi ve takvim yoktur; Keşfet'teki takvim simgesi Premium kilitli Aylık Özet'e gider (UX-01 §3, §10 #8, `home_screen.dart:64`).
- Takvim B1–B8: 8 maddenin 4'ü YOK (tarihe atlama, erteleme, planlanan–gerçekleşen, izinli bağlantı), 4'ü KISMİ (UX-01/M §3).
- Tasarım testi T§3.4: 7 görevden 2'si "Hayır", 4'ü "Kısmen", yalnız 1'i "Evet" (UX-01/M §5).
- Manuel giriş Bugün'ün ilk ekranında baskındır; hızlı çipler aday/kaynak izi yolundan geçmez (UX-01/M §2, §6-5).
- UX-02 dört konsept ürettirdi; matris: K1 18/30, K2 20/30, K3 20/30, K4 18/30 (UX-02 §5). Matris eşit ağırlıklıdır ve yalnızca ön değerlendirmedir (dolu veri/cihaz kanıtı yok, UX-01 §11).

## Karar

**Hibrit.** Omurga K1 "Gün Nehri"; üç konseptten birer parça katman olarak eklenir:

| Parça | Rol | Nereden |
|---|---|---|
| **Gün Nehri (omurga)** | Tek dikey zaman ekseni; gün↔hafta↔ay↔ufuk aynı eksenin yakınlaştırma düzeyi; tarihe atlama; planlanan–gerçekleşen görünümü; tamamla (v1'de yalnız rutin); **ertele/yeniden planla v1'de salt-okunur, yazım yolu ADR-D02**; açılış ekranı | K1 |
| **Anlat/Sor katmanı** | Nehrin altında kalıcı tek giriş; niyet → uygun yüzey (kayıt onay kartı / yanıt kartı / tarihe atlama); mevcut `CaptureBar` + onay sheet'i çekirdek; **Nehir kaydı seçili güne yazar; hedef tarih kartta açık; bugün değilse "<tarih> gününe kaydedilecek" uyarısı; gelecek güne kayıt yok, yalnız plan** (kurucu kararı, PO 2026-11-09) | K2 |
| **Onay şeridi / kartları** | Nehir içinde; oturum içindeki onay bekleyen aday kayıtlar gizlenmez (kalıcı bekleyen-aday şeması kurucu/ADR-D02 kararıdır); durum etiketleri Planlanan · Algılandı · Onaylı · Gerçekleşen · Cihazdan, "algılandı ≠ gerçekleşen" | K3 |
| **Alanlar derin katmanı** | Finans / Sağlık / Eğitim-İş / Yaşam / Varlıklar; mevcut alan ekranları aynen yeniden kullanılır | K4 (yalnız derin katman) |

Kapsam sınırları: kabuk **tek mekanikle** kurulur: `AppShell` ve `LifeMainTabs` (`life_main_tabs.dart:11-23`) DEĞİŞMEZ; yeni yüzey yeni rota `/nehir` ve kendi iskelesidir (kendi alt çubuğu Bugün · Alanlar · Değişimler · Ben + kalıcı Anlat/Sor; Alanlar/Değişimler/Ben hedefleri mevcut ekranlardır); bayrak router'da yalnız `/nehir` rotasını ve açılış yönlendirmelerini açar (`/today` yönlendirmesi UX-05'e kalır); K4'ün dinamik tuvali/layout motoru **alınmaz**; K3'ün kuyruk-merkezli ana ekranı **alınmaz**. Her şey bayrak arkasındadır (aşağıda).

## Gerekçe (kullanıcı davranışına dayalı)

1. **Test maddelerinin çoğu zaman/tarih görevidir.** T§3.4'ün 7 maddesinden 5'i zaman veya tarih odaklıdır: (1) bugünkü görevler, (2) yarının takvimi, (3) gelecek ayın günü, (4) doğal dille yeni etkinlik (tarih+saat çıkarımı), (5) geçmiş harcama/sağlık kaydı (geçmişe gitme). Kalan ikisi (6 kaynak, 7 düzeltme) her konseptte satır/kart düzeyinde çözülür ve zaman ekseninden bağımsız değildir (UX-01/M §5). Zaman, kullanıcının LifeOS'a en sık sorduğu eksendir; niyet ya da kuyruk değil.
2. **Mevcut ürün bu ekseni hiç taşımıyor.** Gün gezinmesi yok (`todayDateProvider` var, onu değiştiren UI yok; `health_entry_providers.dart:20`), `table_calendar` yalnız bağımlılık olarak durur, kullanım 0 (`pubspec.yaml:76`; tasarım onu kullanmaz), takvim simgesi kilitli özete gidiyor (UX-01 §3, §10 #8). T§3.3 madde 5 "takvimi ikincil/zor bulunan özelliğe dönüştürmek" bugün **ihlal** durumunda (UX-01/M §4 madde 5: "Evet"). Tek K1, B1–B8'in tamamını konseptin gövdesine koyar (UX-02 §1 tablosu).
3. **K1'in zayıf noktaları hibritle kapanır.** K1'in en düşük puanı mühendislik maliyeti 2/5 ve profesyonel derinlik 3/5'tir (UX-02 §5). Derinlik K4'ün derin katmanıyla (K4 derinlik 5/5) mevcut ekranları aynen kullanarak kapanır; "yazarak yarına git/etkinlik ekle" K2'nin kullanım kolaylığı ve erişilebilirlik (4/5) avantajıyla gelir; kaynak/güven/onay şeffaflığı K3'ün kart modeliyle (UX-01/M §4 madde 1, §1-9 "bekleyen aday yüzeyi yok") gelir.
4. **Neden K2 tek başına seçilmedi.** (a) Niyet yönlendiricisi (soru/kayıt/zaman) büyük ölçüde yeni iştir ve L maliyetlidir: `offline_parse_service` yalnız metrik regex'i, `MemoryQuestionParser` yalnız fatura/randevu/garanti ve tanımazsa null (UX-02 §2, ADR-0004 §1, açık sınır f3); bulut AI varsayılan kapalı (`ai_config.dart:3-6`). (b) Takvim niyetle açılan kesittir: kullanıcı "yarın" yazmayı düşünmezse takvime ulaşamaz; UX-02 §2 bunu "takvim ikincil" riski olarak yazar (T§3.3 madde 5). K2 gezinmeyi tek kanala bağlayıp B1–B8'i ikincil bırakır. Toplam 20/30 olsa da kullanım kolaylığı 3/5'tir (K4 ile birlikte en düşük).
5. **Neden K3 tek başına seçilmedi.** (a) Kuyruğu besleyen onay akışı yeni iştir: bekleyen aday listesi/şeması yok (`confirmedFor` yalnız onaylıyı okur, UX-01/M §1-9), Health Connect okuması aday hattından geçmiyor (`health_connect_card.dart:24`), dış kaynak (takvim/e-posta/banka) yok; kuyruk çoğu zaman boş kalır (UX-02 §3 riskleri). (b) Takvim "Zaman" sekmesinde ikincildir ve yalnız kuyruk/onaylı satırları gösterir; kullanıcı kendi planını doğrudan göremez. (c) Onay yorgunluğu ve "yazılımı denetliyorum" hissi (T§3.1 duygusuna aykırı). K3 yalnız kart/etiket modeli olarak alınır.
6. **Neden K4 tek başına seçilmedi.** Mühendislik maliyeti XL (1/5; yeni layout motoru, 5 alan özet sözleşmesi, ölçek/erişilebilirlik testleri yok), erişilebilirlik 2/5 (yeniden düzen odak kaybı; metin ölçeği testi yok, UX-01 §5) ve tahmin edilemez yüzey T§2.1'i (öğrenmeden kullanım) tehdit eder. Yalnızca derin katman fikri alınır; mevcut alan ekranları zaten çalışır (UX-01 §1) ve işlev kaybı yoktur.
7. **Davranış sözleşmeleri korunur.** Onay yolu ADR-0001/0002 (`canPersist`, çift-yazma kapısı), öncelik kartları ADR-0003 (yalnız onaylı), hafıza sorguları ADR-0004 ("bilmiyorum", kaynak), tutar uyarısı ADR-0008, Keşfet lensleri ADR-0007 (Alanlar ana ekranında yaşar). Yeni UI bu sözleşmelere dokunmaz, onları okur.

## Reddedilen alternatifler

- **K1 yalnız** (hibritsiz): "Anlat/Sor" olmadan "yarın 14.00 toplantı" T§3.4-4 yine yalnız CaptureBar yoluna bağlı kalır; alan derinliği olmadan T§3.3-6 riski.
- **K2 yalnız, K3 yalnız, K4 yalnız:** yukarıda (madde 4-6).
- **K1+K4 birlikte ana eksen:** UX-02 §6 "birleştirilmesi zor: ikisi de tuvalin ana ekseni üzerinde hak iddia eder"; bu nedenle K4 yalnız derin katman.
- **Mevcut ekranlara cila (konsept yok):** talimat bunu açıkça dışlar (T§1) ve UX-01/M §6'daki açılış, takvim, tek giriş ve güven göstergesi bulgularını (1, 3, 4, 8) çözmez.

## Sonuçlar ve riskler

- **Maliyet:** toplam L+ ve kademeli (UX-05a…05f, [04-design.md §14](./04-design.md)). En ağır parçalar: birleşik okuma modeli (3 görev modeli, UX-01 §3), erteleme/yeniden planlama yazımı, niyet yönlendirici.
- **Risk 1 — birleşik "görev/etkinlik" okuma modeli:** v1 yalnız görünüm katmanında birleştirir (salt okuma, Drift/Hive'a göç yok). Eğitim görevi Hive'dadır (UX-01 §3, §11); göç bu ADR'nin dışındadır.
- **Risk 2 — ertele/yeniden planla yazımı:** hangi varlığın tarihi değişir (aday kaydı, rutin, eğitim görevi) tanımsızdır; **açık/karar gerekli** (ADR-D02), onaylı kaydın sonradan düzeltilmesi de ADR-0002 açık sınırındadır (UX-01/M §5 #7).
- **Risk 3 — Premium:** Aylık Özet Premium kalır (ödeme hakkı). Takvim temel yüzeyin (gün/hafta/tarih atlama/ay ızgarası) Premium olmaması önerisi **ticari karar: kurucu**; bu ADR karar vermez. Ay ızgarası v1'de mevcut widget'lardan elle çizilir ve uygulanır; yayında kapı durumu kurucu yanıtına göre bağlanır (öneri: kapısız). Kurucuya kalan yalnız bu ticari sorudur.
- **Risk 4 — blur bütçesi / düşük donanım:** otomatik donanım algısı kodda yok (UX-02 §0 S2); statik bütçe kuralı konur (04-design §6, §10); otomatik algı **açık/karar gerekli**.
- **Risk 5 — kullanıcı:** pinch erişilebilir değildir; segment ve düğme alternatifi zorunlu (UX-02 §1 riskleri). Boş nehir "kullanılmayan uygulama" hissi verebilir; boş durum tasarımı 04-design §8.
- **Bağımlılık/şema:** bu karar yeni bağımlılık (ay ızgarası elle çizilir, `table_calendar` kullanılmaz) veya şema istemez. Şema/izin gerektirenler (kalıcı bekleyen aday, aday saati saklama, ertele yazımı, izinli takvim) **açık/karar gerekli**: ADR-D02.

## Geri alma yolu

- Bayrak arkasında (UX-04): yeni `/nehir` rotası yalnız bayrak açıkken devreye girer; /today→/nehir yönlendirmesi LIFE-UX-05'e kalır (prototipte yalnız /, onboarding sonrası ve /home). **Bayrak kapalıyken mevcut ekranlar ve rota tablosu birebir aynıdır** (UX-04'te sayıya değil rota listesinin anlık görüntüsüne ve `LifeMainTabs` eşlemesine bağlı test). Geri alma = bayrağı kapatmak (kullanıcı verisi etkilenmez: yeni şema/migration yok).
- Yeni kod yalnız yeni klasörde (öneri `lib/features/nehir/`) ve mevcut `TodayScreen` vb. dosyalar bayrak kapalıyken değişmeden kalır.

## Açık sorular (UX-02 §6'daki 5 soru)

1. **Açılış ekranı / Keşfet lensleri — KARAR:** bayrak açıkken açılış Gün Nehri'dir (sekme adı "Bugün", içerik Gün Nehri); `/home` rotası kalır ve "Alanlar" sekmesinin ana ekranı olur, ADR-0007 lensleri orada aynen yaşar (rota/anahtar değişmez). Gerekçe: UX-01/M §6-1 (açılış ≠ vizyon) ve lens kartları veri girişi istemez.
2. **Takvim kapsamı — KISMEN KARAR:** v1 yerel takvimdir (kullanıcının onaylı kayıtları, rutinleri, eğitim görevleri; salt okuma birleşimi). **İzinli dış takvim bağlantısı (B8, EventKit/CalendarContract) ADR-D02'ye bırakıldı:** yeni izin, yeni bağımlılık ve gizlilik politikası gerektirir; kurucu/Project kararıdır. Birleşik okuma modeli: görünüm katmanında bileşim; Hive→Drift göçü ayrı iş.
3. **Premium kapıları — ADR-D02'ye bırakıldı (ticari karar: kurucu).** Tasarım Aylık Özet'i Premium bırakır; ay ızgarası/tarih atlama için öneri "Premium değil" yalnız öneridir. Gerekçe: ödeme hakkını tasarım ekibi değiştirmez.
4. **Niyet ayrımı — KARAR (v1):** yerel kural tabanlı yönlendirici; belirsizse tek satırda iki seçenek ("Kaydet" / "Sor") sorulur, soru metni asla kayda dönüşmez (ADR-0004 §1 ile uyumlu). **Bulut AI'ı açmak ADR-D02/kurucu kararıdır** ve bu tasarım açılmasına bağlı değildir (varsayılan kapalı kalır).
5. **Çipler ve "bekleyen aday" modeli — ADR-D02'ye bırakıldı:** çiplerin aday yoluna alınması (UX-01/M §6-5) 05c'de çip→CaptureBar ön doldurma olarak tasarlanır (yeni şema yok). Kalıcı bekleyen-aday listesi yeni şema ister (ADR-0001 4b/ADR-0002 açık sınırları); v1 onay şeridi yalnızca mevcut onay sheet'i akışını ve onaylı/planlanan satırları gösterir. "Onay bekleyen gizlenmez" ilkesi **oturum içinde** geçerlidir; kalıcı bekleyen-aday şeması kurucu/ADR-D02 kararıdır. Bu sınır 04-design §9'da yazılıdır.
