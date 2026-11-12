# LIFE-UX-02 — LifeOS arayüz konseptleri ve değerlendirme matrisi (Aşama 3)

Bilet: LIFE-UX-02 · Talimat: `40 Referanslar/📑 Dört Ürün Arayüz ve Deneyim Talimatı (2026-11-09).md` §7 Aşama 3 · Taban: `develop` `7a17150a` · Kapsam: yalnız tasarım önerisi; kod, tema ve renk değişmedi. Seçim yapılmadı (UX-03).

Atıf kısaltmaları: **UX-01 §n** = [01-audit.md](./01-audit.md) bölüm n; **UX-01/M §n** = [02-mental-model.md](./02-mental-model.md) bölüm n; **T§n** = talimat bölümü; **ADR-n** = `docs/yula-execution/DECISIONS.md`. Atıfsız yer "UX-03'te doğrulanacak" diye işaretlidir.

## 0. Sabitler ve boşluklar

**Dört konseptte de değişmeyenler**

| # | Sabit | Dayanak |
|---|---|---|
| S1 | Renk ve marka değişmez: açık `LifeTokens` (`tokens.dart:22-71`), koyu `LifePalette` (`semantic_colors.dart:22-53`); alan renkleri (sağlık `#49745F`, finans `#8A642C`, eğitim `#586DA0`, yaşam `#876399`, varlık `#547B88`) yalnız tüketilir. Font ailesi, boşluk, yarıçap, hareket süreleri de bu çalışmada önerilmez | UX-01 §4; T§1 |
| S2 | Glass işlevseldir: **derinlik** (ön/arka katman), **odak** (açık katman dışını soluklaştırır) veya **katman anlamı** (geçici/öneri vs kalıcı/onaylı) taşımayan yüzeyde cam kullanılmaz. Blur yalnız `LifeGlass`'ta (`aurora_glass.dart:37,99`); her konsept "Camı azalt" (`reduceGlass`, `appearance_preferences.dart:111-125`) ve "Hareketi azalt" (`reduceMotion`) altında düz, opak, kontrast korunmuş yüzeye döner; blur yalnız `reduceGlass || highContrast` ile kapanır (`aurora_glass.dart:15-20,99-100`; `BackdropFilter.enabled=false`); sistemin "saydamlığı azalt" ayarı `reduceGlass`'a bağlanır (UX-01 §5). **Düşük donanımın otomatik algısı kodda yok, yeni iştir**; maliyeti ortak olup en çok bulanık katman kullanan K4'ün ve K1'in "şimdi" bölgesinin maliyetine yazıldı (§5) | UX-01 §4-5; T§2.3 |
| S3 | Mevcut işlev ve veri korunur: 134 rotanın hiçbiri silinmez; Finans (5 segment + portföy/bütçe/hedef/abonelik) ve Sağlık (11 alt rota) analizleri derin katmanda tam erişilebilir; Drift/Hive verisi ve göç dışı | UX-01 §1,§6; UX-01/M §4-6; T§2.5 |
| S4 | Yerel-öncelikli gizlilik: bulut AI varsayılan kapalı kalır (`ai_config.dart:3-6`); hiçbir konsept otomatik kaynağı onaysız kalıcı yazdırmaz (ADR-0001 §2 `canPersist`); izinli kaynaklar (Health Connect, ileride takvim) kullanıcı izniyle | UX-01 §6; UX-01/M §1-6 |
| S5 | Gerçekleşmemiş olay gerçekleşmiş gösterilmez: her satır **planlanan / algılanan (onay bekliyor) / gerçekleşen (onaylı)** etiketinden birini taşır; öneri kalıcı kayıt değildir (ADR-0002, ADR-0003 §1 yalnız onaylıyı okur) | T§3.2-A |
| S6 | Kaynaksız içgörü yok: her çıkarım kaynak + güven çipi taşır (`memory_facts_screen.dart:463-496`, ADR-0004 §3); kaynak yoksa "bilmiyorum" | UX-01/M §1-9; T§3.3 |
| S7 | Korelasyon ≠ nedensellik: "birlikte görüldü" dili; nedensellik lint'i (PR #235, `75d75acc`) ve `brainCorrelationFootnote` geçerli; tutar uyarısı ADR-0008 | UX-01/M §1-9 |
| S8 | Onaysız geri dönüşü zor işlem yok; yeni görünümlerde kaydedilmemiş form koruması eklenebilir (`PopScope` 0, UX-01 §2) | T§3.3 |

**UX-01'den çıkan boşluklar (UX-01/M §6) ve her konseptin yaklaşımı**

| # | Boşluk | K1 Gün Nehri | K2 Tek Giriş | K3 Onay Masası | K4 Dönüşen Alanlar |
|---|---|---|---|---|---|
| G1 | Açılış Keşfet, vizyon Bugün (`router.dart:59`) | Açılış = nehrin "şimdi" noktası | Açılış = Tek Giriş'in sakin hâli (Bugün) | Açılış = kuyruk özeti + bugün | Açılış = tuvalin "Bugün" odağı |
| G2 | Bugün boş veride 8 soruya cevap vermiyor | Nehir her zaman dolu eksen çizer: saat çizgisi + "bugün kayıt yok" | Sakin hâl 8 soruyu cümleyle yanıtlar, boş olsa da | Boş kuyruk = "Fark edilen yok" açık durum | Odak katmanı 8 soruyu başlık satırlarıyla tutar |
| G3 | Takvim ve B1-B8 yok | Konseptin kendisi: gün/hafta/ay/ufuk, atla, ertele | Takvim kesiti niyetle açılır ("yarın") | Yalnız kuyruktaki tarihli adaylar; takvim ikincil kesit | Zaman bir alan katmanı olarak genişler |
| G4 | Tek Anlat/Sor yok | Nehrin altında tek giriş çubuğu | Konseptin kendisi | Giriş = "Ekle" (kuyruğa düşer) | Alt çubukta tek giriş, aktif alan bağlamı ile |
| G5 | Manuel giriş baskın, çipler aday yolu dışı | Çipler nehirde "+" olarak ikincil; hepsi aday yolundan geçer | Çipler niyet önerisine dönüşür | Manuel giriş ikincil "Ekle" | Alan içi ek form derinde; üst düzey giriş yok |
| G6 | "Görev" 3 parça (Hive/Drift/`TaskWithProgress`) | Nehir görünüm-katmanında birleşik; veri birleştirmesi UX-03/Faz sorusu | Sorgu "işlerim"i okuma-bileşimiyle yanıtlar | Görev yalnız aday olursa kuyrukta | Eğitim/İş alanı kendi görev modelini taşır |
| G7 | Dış otomatik kaynak yok (takvim/e-posta/banka) | İzinli takvim şeridi (B8) | Kaynak seçimi sorguda görünür | Ana besleme hattı; boş kalma riski (bkz. K3 riskleri) | Alan başına kaynak durumu |
| G8 | Güven göstergeleri dağınık | Nehirde her satırda kaynak çipi, üstte tek durum şeridi | Her yanıtta kaynak satırı | Her kuyruk kartında kaynak + güven | Alan başlığında kaynak/izin/senkron durumu |
| G9 | Premium kapıları keşfi kırıyor (`/monthly`) | Ay katmanı açık soru (§1 riskler) | Sorgu "bu ay" özeti Premium ise açıklayıcı kilit | Etkilenmez | Alan ayrıntı katmanları kapı konumu açık soru |
| G10 | Belirsizlikler (README, para birimi `$`, dolu veri) | Dolu veri testi UX-03 | Aynı | Aynı | Aynı |

## 1. K1 — "Gün Nehri" (zaman merkezli)

**Ana fikir.** Uygulama tek bir dikey zaman ekseninde yaşar. Ekranın ortasında "şimdi" çizgisi vardır; yukarı kaydırınca geçmiş, aşağı kaydırınca gelecek açılır. Gün, hafta, ay ve uzun ufuk ayrı ekranlar değil, aynı eksenin **yakınlaştırma düzeyleridir** (pinch, alt segment veya çift dokunma). Her satır üç katmandan birindedir: planlanan (kullanıcı/takvim), gerçekleşen (onaylı kayıt), öneri (LifeOS fark etti, kalıcı değil). Tarihe atlamak için üst şeritteki mini ay çubuğu kullanılır.

**İlk 5 saniye.** Kullanıcı bugünün saat çizgisini, bir sonraki iki öğeyi ve "şimdi" işaretini görür; üstte tek satır durum ("yerel · senkron yok / Health Connect bağlı"). Altta tek Anlat/Sor çubuğu. Boş veride bile eksen ve "bugün için plan yok" görünür (UX-01/M §6-2).

**Gezinme**
```
Açılış ─▶ [Gün]  ◀── pinch / segment ──▶  [Hafta] ◀──▶ [Ay] ◀──▶ [Ufuk]
   │        ├─ satıra dokun ─▶ ayrıntı sheet (kaynak, düzelt, ertele)
   │        ├─ mini ay çubuğu ─▶ tarihe atla (yarın = 1 dokunuş)
   │        └─ alt çubuk: Anlat/Sor · Alanlar (çekmece) · Ben
   └─ Alanlar çekmecesi ─▶ mevcut /finance /health /education /life-dashboard /assets
```

**T§3.2 A-F yeri**

| Alan | Konumu |
|---|---|
| A Bugün | Eksenin "şimdi" bölgesi; 8 sorunun yanıtı saat çizgisi, görev satırları, "tamamlanan" katmanı ve "fark edilen" öneri katmanı ile |
| B Takvim | Konseptin gövdesi: gün/hafta/ay/ufuk yakınlaştırma, tarihe atlama, tamamla/ertele/yeniden planla kaydırma jestleri, planlanan-gerçekleşen ayrı katman |
| C Anlat/Sor | Eksenin altında sabit giriş; "yarın 14.00 toplantı" doğrudan eksende önizleme olarak belirir, onayla/düzelt |
| D Alanlar | Çekmece: 5 alan satırı; her biri mevcut alan ekranına gider ve eksende alan renk şeridi ile süzgeç olur |
| E Değişimler | "Geçen haftadan beri" bandı eksenin geçmiş yarısında farkları gösterir; içgörü satırı kaynak+güven çipi taşır |
| F Hafıza/izin/ayar | Ben sekmesi (`/settings`) aynen; eksen üstündeki durum şeridi izin/bağlantı özetini gösterir, dokununca F'ye iner |

**Glass'ın işlevsel rolü.** Derinlik: "şimdi" çizgisinin çevresindeki bölge ön katmanda bulanık cam; geçmiş ve gelecek arka katmanda. Katman anlamı: öneri satırları camsı yarı saydam, onaylı satırlar opak. "Camı azalt": öneri satırı kesikli kenarlı opak satır, şimdi bölgesi düz yüzey ve kalın çizgi; blur yok. "Hareketi azalt": yakınlaştırma geçişi anlık kesme.

**Mevcut ekranlardan geçiş.** `TodayScreen` bileşenleri (öncelik kartı, rutin ≤3, özet; `today_screen.dart:74-112`, UX-01 §1) eksenin "bugün" satırlarına taşınır; `WeeklyScreen` (`weekly_screen.dart:33`) ve `/monthly` (`router.dart:139-143`, Premium kilitli) özet ekranlarıdır, görev/etkinlik göstermez (UX-01/M §3 B2/B3 KISMİ): hafta ve ay düzeyini **veri kaynağı/özet olarak besler, takvim yüzeyi yenidir**; `/life/quarterly-plan` ve `/life/vision` (`life_routes.dart:120`) ufuk düzeyine bağlanır (UX-01 §1). `todayDateProvider` (`health_entry_providers.dart:20`) tarih durumunu zaten tutar (UX-01/M §3 B1). Yeni: takvim ekranı kodu yok, `table_calendar` bağımlı ama kullanılmıyor (UX-01 §3).

**Mobil/masaüstü.** Mobilde tek sütun eksen; masaüstünde eksen solda, seçili satırın ayrıntısı sağda.

**Riskler**
- Mühendislik: planlanan/gerçekleşen/öneri üçlüsünü besleyecek birleşik "görev/etkinlik" okuma modeli yok (3 görev modeli, UX-01 §3); takvim entegrasyonu EventKit/CalendarContract kodda yok (UX-01 §3).
- Mühendislik: sürekli kaydırılan uzun liste performansı ve yakınlaştırma düzeylerinde veri yoğunluğu; golden/ölçek testi yok (UX-01 §8).
- Kullanıcı: pinch erişilebilir değildir; segment ve düğme alternatifi şart; yoğun gün/hafta aşırı satır üretir.
- Kullanıcı/ödeme: `/monthly` Premium kilitli (UX-01 §10 #8); ay katmanı kilitliyse zaman merkezli kurgu bozulur, karar UX-03'te.

**Çözdüğü UX-01 bulguları.** UX-01/M §6 madde 1, 2, 3, 8; UX-01 §3 (takvim yok); UX-01/M §5 test 2-3 ("Hayır").

## 2. K2 — "Tek Giriş" (niyet merkezli)

**Ana fikir.** Ana yüzey tek bir Anlat/Sor alanıdır. Kullanıcı yazar veya konuşur; sistem niyeti okur ve **uygun yüzeyi o anda açar**: soru ise yanıt kartı (kaynaklı), kayıt ise onay kartı, "yarın" ise takvim kesiti, "bu ay harcama" ise finans özeti. Niyet belirsizse tek bir netleştirme sorusu sorar; yalnız soru soran kullanıcı kayıt akışına sokulmaz (T§3.2-C). Sakin hâl (giriş boşken) Bugün'dür: günün özeti, öncelik ve doğrulanmış/önerilen ayrımı.

**İlk 5 saniye.** Ortada tek büyük giriş ("Anlat ya da sor") ve altında 3 örnek cümle; üstünde bugünün üç satırlık özeti. Kullanıcı "buraya yazarsam ne olur" sorusunu örneklerden anlar.

**Gezinme**
```
Açılış ─▶ [Sakin Bugün + Giriş]
             │ yaz/söyle
             ▼
   niyet ─▶ soru   ─▶ yanıt kartı (kaynak, "bilmiyorum" durumu)
         ├▶ kayıt  ─▶ onay kartı (eksik alan sorusu, düzelt, kaydet)
         ├▶ zaman  ─▶ takvim kesiti (gün/hafta, ertele)
         └▶ alan   ─▶ alan özeti ─▶ "Ayrıntı" ─▶ mevcut alan ekranı
   alt çubuk: Giriş · Alanlar · Ben     (Keşfet lensleri = giriş altındaki öneri çipleri)
```

**T§3.2 A-F yeri**

| Alan | Konumu |
|---|---|
| A Bugün | Giriş boşken sakin hâl; 8 soru cümle satırlarıyla ("2 görev, ilki 14:00; 1 yenileme 5 gün içinde") |
| B Takvim | Niyetle açılan kesit ("yarın", "gelecek hafta", tarih); kesitte gün/hafta geçişi ve atla. Erişim: sakin hâlde üst şeritteki tarih çipi **1 dokunuş** (kalıcı giriş noktası), yazarak/söyleyerek 1 adım, "Alanlar > Zaman" derin sayfası 2 dokunuş; ana yüzey takvim değil, giriştir (ikincil kalma riski, aşağıda) |
| C Anlat/Sor | Konseptin kendisi: ses/yazı, niyet ayrımı, eksik alan sorusu, düzeltme, yalnız soruysa kayıt yok |
| D Alanlar | Alt çubuk "Alanlar": 5 satır; ayrıca niyetle ("finans özeti") doğrudan açılır; ayrıntıda mevcut alan ekranları |
| E Değişimler | "Ne değişti?" hazır soru çipi ve sakin hâl satırı; her yanıtta kaynak + güven |
| F Hafıza/izin/ayar | Ben sekmesi; ayrıca "ne biliyorsun?" niyeti hafıza ekranını (`/settings/ai-memory`) açar |

**Glass'ın işlevsel rolü.** Odak: giriş açıldığında arka plan bulanıklaşıp soluklaşır, açılan sonuç kartı tek ön katman olur. Katman anlamı: önizleme/öneri kartı camsı, onaylanan kayıt opak karta dönüşür. "Camı azalt": arka planı bulanıklaştırmak yerine %60 opak örtü + kenar çizgisi; "Hareketi azalt": kart açılışı anlık, odak halkası statik.

**Mevcut ekranlardan geçiş.** `CaptureBar` (`capture_bar.dart:465,477,483`) ve onay sheet'i (`capture_confirm_sheet.dart`) giriş çekirdeği olur; `MemoryAskEntry` (`memory_ask_section.dart:17`) ve İçgörü "Kayıtlarına sor" tek kanala birleşir (UX-01 §1,§7; UX-01/M §6-4); `/ai-journal`, `/quick-add` derin yol olarak kalır. Niyet ayrımı (soru/kayıt/zaman) **büyük ölçüde yeni iştir**: `offline_parse_service.dart` Gemini yokken su/kahve gibi metrikleri çıkaran regex ayrıştırıcıdır, niyet ayırmaz (`:1-40`); soru tarafı `MemoryQuestionParser`'dır (`lib/domain/memory/memory_question_parser.dart:10`, tanımazsa null; yalnız fatura/randevu/garanti, ADR-0004 §1, açık sınır f3); kayıt tarafı ADR-0002 §6 aday ayrıştırıcısıdır. Üçünün üstüne tek yönlendirici yazılır.

**Mobil/masaüstü.** Mobilde alt-odaklı giriş (başparmak); masaüstünde ortada komut-paleti benzeri giriş ve sağda sonuç yüzeyi.

**Riskler**
- Mühendislik: bulut AI varsayılan kapalı (`ai_config.dart:3-6`); niyet sınıflaması yerelde kural tabanlı kalır, kapsam dar olabilir (UX-01 §6; UX-01/M §1-6); çok turlu mentör E2E açık (UX-01 §11).
- Mühendislik: genel finans sorusu ("bu ay ne kadar harcadım") yerel sorgu kapsamında olmayabilir (ADR-0004 §1; UX-01/M §1-7 "doğrulanmadı").
- Kullanıcı: "boş giriş çubuğu" bazı kullanıcılar için keşfedilebilirlik sorunu (ne yazacağını bilmeme); yanlış niyet sezgisi güveni kırar.
- Kullanıcı (T§3.3 "takvimi ikincil/zor bulunan özelliğe dönüştürmek"): takvim ana yüzey değil, niyetle açılan kesittir; kullanıcı "yarın"ı yazmayı akla getirmezse takvime ulaşamaz. Hafifletme: kalıcı tarih çipi (1 dokunuş) ve "Yarın / Bu hafta" hazır çipleri; yine de B1-B8 işlevleri kesit içinde sınırlıdır.
- Kullanıcı: yalnız-konuşma yaklaşımı gürültülü ortamda/dokunma tercihlerinde sorun; dokunma yolları (çipler, Alanlar) eşdeğer kalmalı.

**Çözdüğü UX-01 bulguları.** UX-01/M §6 madde 4, 5, 8; UX-01/M §3 C (KISMİ); UX-01/M §5 test 4, 6, 7; UX-01 §7 (3 ayrı soru yüzeyi).

## 3. K3 — "Onay Masası / Sakin Kuyruk" (otomatik algılanan merkezli)

**Ana fikir.** Ana nesne kullanıcının girdiği kayıt değil, **LifeOS'un algıladığı şeylerdir**: Health Connect okumaları, yerel/AI aday çıkarımları, yaklaşan yenilemeler (fatura −7..+14, garanti 0..+30, ADR-0003 §3; bunlar zaten onaylı kayıtlardır, kuyrukta "planlanan" olarak görünür, onay beklemez), tutarsızlıklar ve ertelenen hedefler. Bunlar tek bir kuyrukta kartlara dönüşür; kullanıcı kartı **onaylar, düzeltir, erteler veya reddeder**. Manuel giriş ikincil "Ekle" eylemidir ve o da kuyruğa düşer. Onaylanan şey "gerçekleşen" olur; onaylanmayan "algılandı" olarak kalır, asla gerçekleşmiş gösterilmez.

**İlk 5 saniye.** Üstte "Bugün için N şey var / hiçbir şey fark edilmedi" cümlesi; altında en fazla 3 kart (acil olan en üstte) ve her kartta tek ana eylem. Boş kuyruk açık durumdur: "Yeni bir şey fark edilmedi" ve son onaylanan işlerin bir satırı.

**Gezinme**
```
Açılış ─▶ [Masa: üst özet + kart yığını]
             ├─ kart ─ onayla ─▶ gerçekleşen (kayıt + kaynak izi)
             ├─ kart ─ düzelt ─▶ düzeltme sheet'i (EditRecord)
             ├─ kart ─ ertele / reddet
             └─ kart gövdesi ─▶ kaynak sheet'i (ham metin, tür, kaynak, güven)
   alt çubuk: Masa · Zaman (kesit) · Alanlar · Ben     "Ekle" = üst köşede ikincil
```

**T§3.2 A-F yeri**

| Alan | Konumu |
|---|---|
| A Bugün | Masa'nın üst bölgesi: bugünün onaylı işleri "gerçekleşen/planlanan" satırı, altında algılananlar kuyruğu |
| B Takvim | Alt çubukta kalıcı "Zaman" sekmesi (**1 dokunuş**): kuyruk ve onaylıların tarih kesiti (gün/hafta/ay), tarihe atla; ana yüzey masadır, takvim ikincil konumdadır |
| C Anlat/Sor | "Ekle" ve soru alanı kuyruğun üstünde tek giriş; yazılan kayıt önce karta dönüşür, soru yanıt kartı olur |
| D Alanlar | "Alanlar" sekmesi: 5 alan satırı + her alanın kuyruk sayacı; ayrıntılar mevcut alan ekranları |
| E Değişimler | Kuyruğun doğal türü: "yeni olası ilişki", "tutarsızlık", "ertelenen hedef" kartları, kaynak + güven çipli |
| F Hafıza/izin/ayar | Kaynak durumu şeridi (hangi izinler açık) kuyruğun üstünde; hafıza ve izin ayrıntısı Ben'de |

**Glass'ın işlevsel rolü.** Katman anlamı: **bekleyen kart camsı, onaylanan opak** (cam = "henüz benim değil" anlamı); yığın derinliği = aciliyet (en acil kart en önde). Onaylayınca cam→opak geçişi durumun değiştiğini gösterir. "Camı azalt": bekleyen kart kesikli kenarlı opak, onaylı düz dolgu; derinlik yerine sıra ve numara. "Hareketi azalt": kart kayması yok, anlık kaldırma.

**Mevcut ekranlardan geçiş.** **Mevcut (gerçek aday hattı):** `capture_confirm_sheet.dart`, `CaptureCandidates` tablosu (UX-01 §6), ADR-0001/0002 onay yolu; öncelik kartları zaten **onaylı** adaylardır (ADR-0003) ve kuyrukta "gerçekleşen/planlanan" tarafına aittir, "algılandı" tarafına değil. **Mevcut ama aday değil:** `HealthConnectCard` yalnız bağlan/izin kartıdır (`health_connect_card.dart:24`); Health Connect okumaları aday hattından geçmez (`health_sync_provider.dart`); `/finance/subscriptions` yenileme. **Yeni iş:** HC okuması için onay/düzeltme akışı, tutarsızlık tespiti, ertelenen hedef algısı. Etiketler: *algılandı (onay bekliyor)* = bekleyen aday/HC okuması, *planlanan* = onaylı gelecek tarihli aday, *gerçekleşen* = onaylı geçmiş kayıt. Eksik: "bekleyen aday" listesi/kutusu yok (UX-01/M §1-9, `confirmedFor` yalnız onaylıyı okur); çipler aday yolundan geçmiyor (UX-01/M §6-5).

**Mobil/masaüstü.** Mobilde dikey kart yığını (kaydırarak onay); masaüstünde sol kuyruk listesi, sağda seçili kartın kaynak ve düzeltme paneli.

**Riskler**
- Kullanıcı (T§3.3 takvim ikincil): ana yüzey kuyruk; takvim "Zaman" sekmesinde kalıcı ve 1 dokunuşta, ama yalnız kuyruk/onaylı satırları gösterir; kullanıcının kendi planlarını doğrudan görmek isteyeni kuyruğa bağımlı bırakır.
- Mühendislik: kuyruğu besleyecek dış kaynak az (takvim/e-posta/banka yok; yalnız sağlık okuma, bildirim, OCR; UX-01/M §6-7); bulut AI kapalı; kuyruk çoğu zaman boş kalabilir.
- Mühendislik: bekleyen aday modeli ve reddedilen/ertelenen durumu için şema ve ADR-0002 açık sınırları (kısmi sink hatası, "kaydedildi" sayısı; UX-01 §11); `capture_candidates` yedek/dışa aktarmada yok (ADR-0006 b).
- Kullanıcı: onay yorgunluğu; çok kart = yeni bir yapılacaklar yükü; yanlış otomatik algılama güveni zedeler.
- Kullanıcı: kullanıcı "kendi hayatımı görüyorum" yerine "yazılımın işini denetliyorum" hissedebilir (T§3.1 duygusu).

**Çözdüğü UX-01 bulguları.** UX-01/M §6 madde 5, 7, 8; UX-01/M §1-9 "bekleyen aday yüzeyi yok"; UX-01 §7 (manuel giriş baskın); UX-01/M §4 madde 1.

## 4. K4 — "Dönüşen Alanlar" (bağlamsal çalışma alanı)

**Ana fikir.** Tek bir tuvalde beş alan (Finans, Sağlık, Eğitim/İş, Yaşam, Varlıklar) ve Zaman, göreve göre **genişleyen veya daralan katmanlardır**. Kullanıcı "bu hafta"ya odaklanınca Zaman katmanı genişler, diğer alanlar ilgili satırlara daralır; "harcama" üzerine odaklanınca Finans genişler, Zaman yalnız ödeme tarihlerini taşır. Odak, dokunma, sorgu veya bağlam (örn. yaklaşan fatura) ile değişir. En derin katmanda mevcut alan ekranları tam hâliyle açılır.

**İlk 5 saniye.** Beş alan renkli (mevcut alan renkleri) katman olarak tek ekranda: bir tanesi (Bugün odağı) geniş, diğerleri başlık + tek satır özetli şerit. Kullanıcı "dokunduğum şey genişler" kuralını ilk dokunuşta öğrenir.

**Gezinme**
```
Açılış ─▶ [Tuval: Bugün odak geniş | 5 alan şerit]
             ├─ şerit'e dokun ─▶ o alan genişler, diğerleri daralır (odak devri)
             ├─ geniş alan ─▶ derin katman (mevcut /finance, /health … ekranı, geri = tuval)
             ├─ alt çubuk: Giriş (alan bağlamlı) · Odak çipleri · Ben
             └─ geri/uzun basma ─▶ başlangıç düzenine dön ("sıfırla")
```

**T§3.2 A-F yeri**

| Alan | Konumu |
|---|---|
| A Bugün | Başlangıç odağı: geniş "Bugün" katmanı; 8 soru başlık satırlarıyla; diğer alanların bugüne ait satırları şeritte |
| B Takvim | Zaman katmanı; genişleyince gün/hafta/ay görünümü; diğer alan odaklıyken tarihli satırlar (ödeme, randevu, garanti) şeritte |
| C Anlat/Sor | Alt çubukta tek giriş; **aktif alan bağlamı** niyeti süzer ("bu ay ne kadar" Finans odaklıyken Finans'a bakar) |
| D Alanlar | Konseptin gövdesi: 5 alan katmanı; derin katman = mevcut ekranlar ve alt rotalar (UX-01 §1) |
| E Değişimler | Her alan şeridinin başlığında "değişen" satırı; genişleyince kaynak + güven çipli içgörü bölümü; çapraz-alan örüntüler özel katman |
| F Hafıza/izin/ayar | Ben sekmesi; alan başlığında o alanın veri kaynağı/izin durumu (örn. Sağlık: Health Connect bağlı) |

**Glass'ın işlevsel rolü.** Derinlik: genişleyen katman öne gelir (daha az bulanık, yüksek kontrast), daralan katmanlar arkada bulanık cam; odak ilişkisi bulanıklık seviyesiyle okunur. "Camı azalt": daralan katmanlar opak ve %70 düşük kontrastlı düz şerit, odaktaki alan kalın çerçeveli; "Hareketi azalt": genişleme animasyonsuz anlık yeniden düzen (ekran okuyucu için duyuru).

**Mevcut ekranlardan geçiş.** `HomeScreen` lens kartları (`home_screen.dart:105`, ADR-0007) ve `TodayDomainPanel` (`today_screen.dart:77`; 5 `LifeDomain` çipi `today_domain_panel.dart:19-28`, seçili alan `selectedTodayDomainProvider`) tuvalin şeritleridir (ADR-0005'in Faturalar/Randevular/Garantiler odak türleri bu 5 alandan ayrı bir kavramdır, karıştırılmamalı); alan ekranları (`finance_screen.dart:25`, `health_screen.dart:26`, `education_screen.dart:22`, `life_dashboard_screen.dart:25`, `assets_list_screen.dart:16`) derin katman olarak olduğu gibi yeniden kullanılır; alt bar `LifeBottomTabBar` (`atoms.dart:956`) uyarlanır (UX-01 §2). Alanların kendi iç sekmeleri (UX-01 §10 #9) derin katmanda kalır, işlev kaybı yok.

**Mobil/masaüstü.** Mobilde dikey akordeon benzeri genişleme; masaüstünde yatay "bölme" düzeni (geniş alan solda, diğerleri sağda şerit).

**Riskler**
- Mühendislik: dinamik yeniden düzen için yeni layout motoru; her alan için "özet satırı" sözleşmesi (5 alan × veri kaynakları) yok; golden test altyapısı yok (UX-01 §8).
- Mühendislik: derin katmanda mevcut ekranları gömme/dönüş (ekran başına alt bar/iç sekmeler farklı, UX-01 §2) gezinme tutarsızlığı yaratabilir.
- Kullanıcı/erişilebilirlik: yeniden düzenlenen yüzey tahmin edilemez; metin ölçeği büyüdüğünde şeritler taşar (UX-01 §5 ölçek testi yok); ekran okuyucu odak kaybı.
- Kullanıcı: "ne nerede" öğrenme yükü; kullanıcı alan kuralını anlamazsa kaybolur (T§2.1 ihlali).

**Çözdüğü UX-01 bulguları.** UX-01/M §6 madde 1, 8, 9; UX-01 §10 (Alanlar farklı gezinme kalıbı); UX-01/M §3 D1-D5; UX-01/M §4 madde 6 (analiz kaldırılmaz).

## 5. Değerlendirme matrisi

Puanlar 1-5 (5 = en iyi; maliyette 5 = en ucuz). Gerekçeler koda/ekrana dayanır; dolu veri ve cihaz kanıtı eksik olduğundan (UX-01 §11) puanlar ön değerlendirmedir.

| Konsept | Kullanım kolaylığı | Özgünlük | Erişilebilirlik | Profesyonel derinlik | Mühendislik maliyeti | Mevcut ürünle uyum | Toplam |
|---|---|---|---|---|---|---|---|
| K1 Gün Nehri | 4/5 Yarın tek kaydırma; B1-B8 boşluğu doğrudan kapanır (UX-01 §3) | 3/5 Zaman ekseni tanıdık takvim mantığına yakın | 3/5 Pinch/kaydırma motor beceri ister; segment+düğme alternatifi gerekir | 3/5 Finans/sağlık analizi çekmecede; eksen onları göstermez | 2/5 Takvim ekranı ve birleşik görev okuma modeli yok (`table_calendar` kullanım 0; 3 görev modeli) | 3/5 `today_screen` ve `todayDateProvider` yeniden kullanılır; `weekly_screen`/`/monthly` yalnız özet (Premium kilitli, `router.dart:141-142`), takvim yüzeyi yeni | **18/30** |
| K2 Tek Giriş | 3/5 Sakin hâl + örnek cümleler sade; ama yarına bakmak tarih çipi (1 dokunuş) ya da yazmayı gerektirir, takvim kalıcı yüzey değil | 4/5 Niyetin ekranı belirlemesi (T§2.2) yerleşik şablon dışı | 4/5 Ses/yazı/çip eşdeğer yollar; metin ölçeği tek giriş alanında yönetilir | 3/5 Derinlik "Ayrıntı" bağlantısıyla; yerel sorgu kapsamı dar (ADR-0004 §1) | 2/5 `CaptureBar`, `MemoryAskEntry`, onay sheet'i var; ama niyet yönlendirici (soru/kayıt/zaman) neredeyse tamamen yeni: `offline_parse_service` yalnız metrik regex'i, `MemoryQuestionParser` tanımazsa null | 4/5 ADR-0001/0002/0004 onay-kaynak sözleşmeleriyle uyumlu; takvim yönü zayıf (T§3.3) | **20/30** |
| K3 Onay Masası | 4/5 Tek eylemli kartlar; "ne gireceğim" yok (UX-01/M §2 baskın manuel giriş çözülür); takvim "Zaman" sekmesinde 1 dokunuş ama ikincil | 4/5 Kuyruk-merkezli günlük deneyim; takip uygulaması kalıbı dışı | 4/5 Büyük tek hedefli kartlar; kaydırma jesti yedeği düğme | 3/5 Alan analizi "Alanlar" sekmesinde; kuyruk yüzeysel kalabilir | 2/5 Bekleyen aday modeli, HC okuma onayı ve tutarsızlık tespiti yeni; besleme kaynakları az (UX-01/M §6-7) | 3/5 Aday onay yolu hazır (`capture_confirm_sheet`, `CaptureCandidates`) ama `HealthConnectCard` yalnız izin kartı, HC okuması aday hattında değil; kuyruk boş kalabilir | **20/30** |
| K4 Dönüşen Alanlar | 3/5 "Dokun, genişler" öğrenilir ama dinamik yeniden düzen şaşırtabilir | 4/5 Tek tuvalde dönüşen katmanlar, sekme/dashboard değil | 2/5 Yeniden düzen odak/ekran okuyucu kaybı riski; ölçek testi yok (UX-01 §5) | 5/5 5 alan ayrıntısı mevcut ekranlarla eksiksiz erişilir | 1/5 Yeni layout motoru, 5 alan için özet sözleşmesi, derin katman gömme | 3/5 Alan ekranları aynen; ama ekran başına farklı alt bar (UX-01 §2) uyum ister | **18/30** |

**Maliyet ve yeniden kullanım**

| Konsept | Ölçek | Yeniden kullanılan parçalar | Yeni yazılacak |
|---|---|---|---|
| K1 | L | `TodayScreen` bileşenleri, `todayDateProvider`, `WeeklyScreen`/`/monthly` (yalnız özet veri kaynağı), `LifeGlass` | Eksen/yakınlaştırma görünümü, takvim yüzeyi (hafta/ay özet ekranları yalnız veri kaynağı), tarih atlama, düşük donanım algısı (ortak, S2), ertele/yeniden planla, birleşik okuma modeli, izinli takvim bağlantısı (B8; ayrı ADR) |
| K2 | L | `CaptureBar`, `capture_confirm_sheet`, `MemoryAskEntry`, `MemoryQuestionParser`, ADR-0002 ayrıştırıcı, `LifeGlass` (`offline_parse_service` yalnız metrik regex'i; niyet için kullanılmaz) | Niyet yönlendirici (soru/kayıt/zaman), sonuç yüzeyi çerçevesi, takvim kesiti, netleştirme sorusu akışı |
| K3 | L | Mevcut: onay sheet'i, `CaptureCandidates`, öncelik kartları (ADR-0003, zaten onaylı), `LifeGlass` | Yeni: bekleyen aday şeması/listesi, HC okuma onay akışı (`HealthConnectCard` yalnız izin kartı), kart yığını, ertele/reddet durumu, tutarsızlık dedektörü, "Zaman" kesiti |
| K4 | XL | Alan ekranları (5), `TodayDomainPanel`, lens kartları, `LifeBottomTabBar`, `LifeGlass` | Dinamik tuval/layout motoru, alan özet sözleşmesi, odak devri, derin katman geçişi, ölçek/erişilebilirlik testleri, düşük donanım otomatik algısı (çoklu bulanık katman; S2) |

## 6. Karşılaştırma notu

- **Ayrışma:** K1 gezinmeyi zamana, K2 niyete, K3 sistemin algıladığına (kuyruk), K4 çalışma bağlamına bağlar; ilk ekran, birincil eylem ve "Anlat/Sor"un yeri her birinde farklıdır.
- **Ortak çekirdek:** dördünün de ihtiyacı aynı: tek giriş, kaynak+güven çipi, planlanan/algılanan/gerçekleşen ayrımı, Alanlar'a derin erişim.
- **Hibrit adayları (öneri değil, birleşebilirlik):** K2+K1 (sakin hâl + takvim kesiti), K2+K3 (giriş + bekleyen kart), K4'ün alan-bağlamlı girişi K2 ile; K1+K3 aynı zaman ekseninde "algılandı" katmanı olarak birleşebilir.
- **Birleştirilmesi zor:** K4 ile K1 (ikisi de tuvalin ana ekseni üzerinde hak iddia eder).
- **Matris:** yalnız puanlar ve gerekçeler yukarıdadır; sıralama, seçim veya öneri bu belgede yoktur.

**UX-03'te karara bağlanacak 5 açık soru**
1. Açılış ekranı hangisi olacak (Keşfet mi Bugün mü, `router.dart:59`) ve Keşfet lens kartları (ADR-0007) kalacak mı, başka yüzeye mi taşınacak?
2. Takvim: yerel mi, izinli dış takvim bağlantısı (EventKit/CalendarContract, B8) mı; kapsam ve gizlilik ADR'si; birleşik "görev/etkinlik" okuma modeli Hive/Drift ayrımıyla nasıl kurulacak?
3. `/monthly` ve diğer Premium kapıları (UX-01 §10 #8) hangi konseptte hangi katmanda yer alacak; ödeme hakları korunarak keşfedilebilirlik nasıl sağlanacak?
4. Niyet ayrımı (soru/kayıt/zaman) bulut AI kapalıyken yalnız yerel kurallarla yeterli mi; yetersizse bulut AI açma kararı kurucuya mı gider?
5. Çiplerin ve manuel formların aday/kaynak izi yoluna alınması (UX-01/M §6-5, ADR-0002) ve "bekleyen aday" modeli bu çalışmanın içinde mi, ayrı bir veri işi mi?

*UX-03 kararı: seçim, hibrit kararı ve ADR yazımı UX-03'e aittir.*
