# LifeOS v2 — "Yaşam Dijital İkizi" Beyin Sistemi · Vizyon + Kilitli Kararlar

> Bu belge maratonun **tek doğru kaynağıdır (source of truth)**. Bağlam sıfırlansa bile buradan devam edilir.
> Durum: ROADMAP HAZIR → inşa. Tarih: 2026-05-31.
> ⚠ Stage-1 araştırması (5 track oybirliği) **D1'i güncelledi: Gemma 3 4B → Gemma 4 E2B/E4B** (3n yedek, 1B düşük-uç). Kesinleşmiş yığın + faz sırası: **`docs/brain/02-roadmap.md`**.

---

## 1. Vizyon (kullanıcının kelimeleriyle, yapılandırılmış)

Telefonda yaşayan, **gizli (arka planda)**, çok-modlu, kullanıcıya-özel bir **kişisel bilgi grafiği beyni** —
bir insanın **hayatı boyunca** tüm yaşam aksiyonlarını, rutinlerini, görevlerini (kısa/uzun dönem),
alışkanlıklarını, hastalıklarını, alerjilerini, ilaç/takviyelerini ve tüm sağlık·eğitim·araç·finans·yaşam
bilgilerini toplar; ilişkileri kurar; **alanlar-arası etkileri** gösterir; karar→sonuç tahmini yapar; ve
**local yapay zeka** ile kullanıcıya özgü öneri/analiz üretir.

**Merkez yapı:** Tek bir merkez hücreye bağlı 5+ alan (nokta). Her nokta bir alanı temsil eder:
**Sağlık · Yaşam · Eğitim · Araç · Finans** (MVP'den önce artabilir).

### 1.1 Ne yapar
- **Her veri = hücre (nöron); ilişkili olanlar otomatik bağlanır (sinaps).** Beyin kullandıkça büyür.
- Zaman içinde **ne değişti, gelişti, geriledi**; hangi hedeflere ulaşıldı; ne hedefleri var — izlenir.
- **Alanlar-arası ilişkiler:** ör. kadın kullanıcının regl döneminde aldığı aksiyonların sağlığını, işini,
  insan ilişkilerini, yaşam kalitesini nasıl etkilediğini gösterir + sağlıklı/doğru öneri verir.
- Karar→sonuç: "ne yaptığında hayatında ne etkilendi", "bir alan diğerlerini nasıl etkiledi".

### 1.2 Günlük kullanım akışı (kullanıcının verdiği örnek)
1. **İlk açılış:** isteğe bağlı, her alanla ilgili **anket**. (1 ay tüm-alan ücretsiz deneme.)
2. Kullanıcı sağlık verisi, diyet, hastalık, alerji, ilaç/takviye girer.
3. **Konum:** salon/iş/okul/kurs gibi yerleri işaretler; ne kadar kaldığını + ne yaptığını yakalarız.
   Örnek: salonda 70 dk → işte/okulda 8 saat → eve. **Dış değişkenler** (hava durumu vb.) de etki analizine girer.
4. **Gün sonu "Z raporu":** kullanıcı **sesli** anlatır (ne yedi/içti, hangi ilaç, antrenman vs.) +
   **yemek görselleri** yükler. **AI her şeyi analiz eder ve kullanıcı yerine günlük rutinlerine işler:**
   su miktarı, kalori, hangi antrenman/ağırlık/set, araç (muayene/vergi), yatırım alım-satım, soyut yaşam notları.
   Görsellerden çıkarım yapılır. **Kullanıcı elle girmese de o gün bizim tarafımızdan işlenir.**
5. **Uzun dönem:** 6 ay/1 yıl önceki portföy, araç, sağlık, diyet/spor, yaşam kalitesi durumu görülebilir.
6. **Hedefler:** başta **"şu anki ben" + "hayalimdeki ben"** öğrenilir → **gerçekçi, makul süreli** hedefler konur.
   Soyut hedefler de (ör. "yalan söylemeyi bırakmak") anlatımdan **çıkarımla** izlenir (ilerledi mi?).
   Kullanıcı sonradan yoga/diyet değiştirebilir → **düzenlenebilir**.
7. **Veri girişi:** günlük, hem Z-raporda **sesle** hem **elle** — **uyumsuzluk olmaz**.
   Mutabakat örneği: gün içinde "2L su" dedi, Z-raporda "3L" → üstüne ekleme yok; **toplam 3L olduğu için +1L** ekleriz.
   (Tüm alanlar için geçerli.)
8. **Dinamik görevler:** ileri-tarihli görev yaklaşınca bildirim + adım-adım nasıl yapılacağı + günlük ayrılacak süre.
   Bugün ilerleme yoksa süre + sonraki günlerin görevleri **güncellenir**. Sistem **tamamen dinamik, statik/katı değil.**
9. **Hata toleransı:** kullanıcı hata yapabilir / bizi hataya sürükleyebilir → **olabildiğince hatasız ve mükemmel** kurarız.

### 1.3 Finans (kullanıcının ek isteği)
- Yatırımlar için **API bağlantıları**: hisse/fon **gerçek değerleriyle** durum takibi.
- **Yalnız kullanıcının sahip olduğu varlıklara** dair haber akışı (başka hisse/fon değil) → **özet** gösterilir.

### 1.4 UX + ticari
- Mümkün olduğunca **ulaşılabilir, kolay, detayla boğmayan**.
- **Kanıtları kullanıcıya göstermek zorunda değiliz** — girişte "tüm veri/kütüphanelerimiz bilimsel temelli,
  geniş kitlelerle/deneylerle kanıtlanmış" denir; her yerde yazmaya gerek yok.
- **1 ay ücretsiz deneme** (tüm alanlar). **3 ödeme planı: Free · Orta erişim · Tam erişim.**

### 1.5 Zorunlu API entegrasyonları
- **Bildirimler** · **Konum API** · **Haber akışı API** · **Hisse/fon ve değerli varlık fiyat API'leri** — kesinlikle bağlanacak.

---

## 2. Kilitli Kararlar (birlikte alındı)

| # | Karar | Detay |
|---|---|---|
| D1 | **AI: cihaz-içi Gemma ailesi** (Gemini değil) | **[Stage-1 güncelledi]** Gemma 4 E2B birincil (2.4GB) → E4B flagship (4.3GB); Gemma 3n yedek; Gemma 3 1B/270M düşük-uç metin. Sıfır API maliyeti + sıfır kişisel veri çıkışı. Gemma 4 native ses+görsel. |
| D2 | **Embedding: EmbeddingGemma ~300M (cihazda)** | Hücreleri vektörleştirip anlamsal bağları kurar. |
| D3 | **Çalıştırma: flutter_gemma + MediaPipe LLM Inference** | Android/iOS/macOS; ilk açılışta model indirme akışı. |
| D4 | **Beyin kullanıcıya görünmez** | Saf arka plan zemini; tek tüketici AI (öneri+analiz). Görsel graph MVP'de yok. |
| D5 | **Gizlilik sınırı** | Kişisel beyin + AI akıl yürütme %100 cihazda. Public veri (fiyat/haber/hava) için broker SADECE minimal sorgu (ticker, kaba konum) yollar; kişisel hiçbir şey gitmez. |
| D6 | **Yayın: v1 beklesin, her şey tek büyük v2** | Mevcut store-ready v1.5 tutulur; beyinle birlikte tek lansman. |
| D7 | **Konum: geofence check-in varsayılan + opsiyonel sürekli takip** | Kullanıcı isterse arka plan sürekli moduna geçebilir. |
| D8 | **Kapsam: tüm vizyon, aşamalı** | Sıralı araştırma → risksiz yol haritası → eksiksiz inşa. |
| D9 | **Otonomi: adım adım izin sorma, bitir** | Paralel ajan/workflow serbest. MCP/login gerekirse kullanıcıya haber ver. Hiçbir detay atlanmaz. |

---

## 3. Mimari Çerçeve (kararlaştırılan)

- **Hibrit zekâ (cihaz-içi fizibilite için ŞART):** ucuz **deterministik motorlar** (istatistik/korelasyon/mutabakat,
  saf-Dart) sayıları yapar; **Gemma yalnız zor işi** yapar (ses→yapı çıkarımı, görsel analiz, kişisel anlatı,
  alanlar-arası akıl yürütme). Aritmetiği LLM'e yaptırmayız.
- **Her hücrede güven + köken:** `kullanıcı-beyanı / AI-çıkarımı (ses-foto) / API`. Düşük güvende AI teyit ister.
- **Dürüst korelasyon (kanıt kültürü devam):** alanlar-arası içgörü gözlem sayısı + güçle derecelenir; sahte nedensellik yok.
- **Gizlilik-korumalı dış-veri broker'ı:** yalnız minimal sorgu (ticker/kaba konum); yerelde cache.
- **Arka plan işleyici:** beyin (embedding+Gemma) Z-rapor sonrası/gece WorkManager/BGTask ile işler; UI bloklanmaz.
- **Depolama:** Drift/SQLCipher'da `cells` + `edges` (+ vektör) tabloları; Hive ile uyumlu; offline-first.
- **Clean-arch:** `domain` Cell/Edge entity + use-case; `data` graph repo + broker; `BrainService` + Riverpod.

---

## 4. Araştırılacaklar (Stage 1 — bana sormadan araştırılıp önerilecek)

1. **On-device AI fizibilitesi (Flutter):** flutter_gemma/MediaPipe, Gemma 3 4B (boyut/RAM/token-hız/gerçek cihaz),
   EmbeddingGemma (entegrasyon/dim/Türkçe), **STT** (whisper.cpp/whisper_dart vs platform speech), **görsel** (Gemma 3 4B
   multimodal ile yemek fotoğrafı → besin; doğruluk sınırı), cihaz-sınıfı tiering + fallback.
2. **Rakip/landscape:** quantified-self + life-tracking + digital-twin + PKG (Gyroscope, Exist.io, Bearable, Welltory,
   Rootine, Reflectly, Stoic, Sunsama, Twin, Rise, vb.) — özellik matrisi, neyi iyi yapıyorlar, bizdeki açıklar, yöntemler.
3. **GraphRAG + on-device PKG mimarisi:** kişisel bilgi grafiği + LLM grounding; Dart/SQLite vektör deposu (sqlite-vec/
   ObjectBox/ benzeri), graph şeması, retrieval deseni.
4. **Dış veri API'leri:** hisse/fon/kripto fiyat (global + **BIST**), varlığa-özel haber, hava — sağlayıcılar, ücretsiz
   katman, rate-limit, Flutter entegrasyonu, gizlilik.
5. **Yakalama hattı:** yemek-fotoğrafı→besin (USDA/Open Food Facts vb.), **mutabakat motoru** tasarımı, **dinamik hedef/görev**
   zamanlama algoritmaları, soyut-hedef ilerleme çıkarımı.

→ Çıktılar `docs/brain/research/` altına yazılır. Sonra `docs/brain/02-roadmap.md` (fazlı, risksiz plan) üretilir.
