# LifeOS v2 Beyin — Risksiz Yol Haritası (Stage-1 araştırmasından)

> Kaynak: `docs/brain/research/stage1-research.json` (11 ajan, web-doğrulamalı). Bu, inşa İncili'dir.
> Durum: ROADMAP HAZIR → inşa başlıyor. Tarih 2026-05-31.

## 0. Araştırmanın değiştirdiği KİLİT KARARLAR (5 track oybirliği)
- **D1 GÜNCELLENDİ:** ~~Gemma 3 4B~~ → **Gemma 4 E2B (birincil, 2.4GB/~2GB RAM) → E4B (flagship, 4.3GB/~3GB RAM)**; yedek **Gemma 3n E2B/E4B** (runtime feature-flag); düşük-uç metin **Gemma 3 1B (529MB)/270M**. ("Gemma" markası korunur, sürüm 3→4.) Gerekçe: Gemma 3 4B flutter_gemma'da stok değil + genel/yemek-besinde zayıf + Artificial Analysis bizzat "Gemma 4 E4B kullanın" diyor. Gemma 4 native **ses (ASR) + görsel** → Z-rapor STT'yi sadeleştirir.
- **Şifreleme:** mevcut SQLCipher → yeni PKG için **SQLite3MultipleCiphers (sqlite3mc)** (Drift'in güncel yolu). `sqlcipher_flutter_libs` kaldır; iOS sistem-SQLite çakışmasını önle.
- **Tek birleşik model:** Gemma 4 E2B = metin+görsel+ses tek motor (split YOK).

## 1. Kesinleşen teknik yığın (final stack)
| Katman | Seçim |
|---|---|
| Cihaz-içi LLM köprüsü | **flutter_gemma 0.16.3** (verified publisher), `LocalAiService` soyutlaması arkasında, sürüm PIN'li |
| Çok-modlu motor | **Gemma 4 E2B** (varsayılan) / **E4B** (flagship); yedek **Gemma 3n**; düşük-uç **Gemma 3 1B/270M** |
| Embedding / RAG | **EmbeddingGemma 300M** (768→256 Matryoshka, ~190MB, 100+ dil) |
| Yapısal/zamansal graph (SoT+PII) | **Drift + sqlite3mc** + Hive |
| Anlamsal vektör arama | **ObjectBox 4.x HNSW** (M=30, efConstruction≥200, Cosine) — yalnız {uuid, vektör, tip, geçerlilik}, PII YOK |
| STT | Birincil **platform STT** (`speech_to_text ^7.3.0`, cihazda, ücretsiz, Türkçe); uzun rapor **Gemma 4 native ses** (VAD 30sn); yedek sherpa-onnx/whisper small |
| Yemek besin | Vizyon yalnız **sınıf+porsiyon**; değerler DAİMA **food-DB**: TürKomp(gömülü)→USDA FDC→OFF barkod |
| Kripto | CoinGecko Demo (ücretsiz key) + keyless yedek |
| Global hisse/ETF | Finnhub + Twelve Data yedek |
| BIST | Yahoo `query1 .IS` (crumb) + İş Yatırım yedek |
| TEFAS fon | **YENİ** `tefas.gov.tr/api/funds/...` (eski BindHistoryInfo'ya BAĞLANMA) |
| Döviz/TRY | Frankfurter (keyless) |
| Hava | Open-Meteo (keyless) |
| Varlığa-özel haber | Marketaux (100/gün) + Türkçe RSS (Mynet/Bigpara) |
| Dış çağrı gateway | Tek `PublicDataGateway`: dio + dio_cache_interceptor + circuit-breaker + ETag + 429 backoff + Yahoo crumb ön-akışı |
| Hedef motoru | Deterministik HeartSteps additive-ramp (+20dk, 150dk-tavan) + persentil-tabanı; 2 dönem stagnasyon → BCT graded-task; soyut hedef → Gemma 4 |
| Mimari | Clean-arch: AI/STT/vision/food istemcileri→core/services+data; mutabakat/hedef use-case→domain (Drift import YOK); DI→app/di; `architecture_check.sh` CI |

## 2. Faz sırası (bağımlılık-sıralı, her faz derleme+test yeşil)
- **Faz 0 — Temel düzeltmeler (risksiz başlangıç):** D1→Gemma 4 spec/memory güncelle; sqlite3mc notu; `LocalAiService` + `PublicDataGateway` + PKG katman iskeleti (interface'ler, stub impl). *Anahtar/cihaz GEREKMEZ.*
- **Faz 1 — Gerçek-cihaz fizibilite POC:** flutter_gemma pubspec; Gemma 4 E2B/E4B + EmbeddingGemma + 3n yedek indir/çalıştır; 3-5 gerçek telefonda prefill/decode/RAM + Türkçe ses/JSON tutarlılığı ölç. *HF token + cihaz GEREKİR.*
- **Faz 2 — PKG çekirdeği + depolama:** 6 hücre-ailesi (Olay/Ölçüm/Varlık/Kavram/Hedef/Çıkarım) + 4 kenar-türü (Yapısal/Zamansal/Anlamsal/AI-çıkarım), her kenara confidence+source+geçerlilik. Drift(sqlite3mc) `cells`/`edges` + ObjectBox vektör. Migration + test. *Anahtar GEREKMEZ — saf kod.*
- **Faz 3 — Hibrit zekâ + pasif yakalama:** deterministik motorlar (birim-norm, eşik/trend, korelasyon-aday, additive-ramp, survivorship, streak — saf Dart, tam test). Pasif yakalama VARSAYILAN (HealthKit/Health Connect/takvim/konum/foto). *Anahtar GEREKMEZ.*
- **Faz 4 — Çok-modlu yakalama (demo-büyüsü):** Sesli Z-rapor (STT→Gemma function-calling JSON extraction→hücre) + yemek foto (vizyon sınıf+porsiyon→food-DB→onay) + **mutabakat motoru** (4-adım: dedup→toplam/artımlı→survivorship→belirsizse sor; geri-alınabilir+audit). *Faz 1 modelleri GEREKİR.*
- **Faz 5 — GraphRAG içgörü + korelasyon→nedensellik + dinamik hedef (FARKLILAŞMA):** GraphRAG (tohum HNSW top-8/12→1-hop ≤40 hücre→re-rank ≤2-3K token→Gemma 4 maxTokens=4096); korelasyon→nedensellik hibrit (deterministik aday + Gemma zamansal/makullük/sahte-filtre); dinamik hedef + soyut-hedef ilerleme. *Faz 2-4 GEREKİR.*
- **Faz 6 — Dış public veri + gizlilik:** PublicDataGateway + tüm sağlayıcılar; minimal-sorgu broker; varlığa-özel haber özeti. *API key'ler + (karar) proxy GEREKİR.*
- **Faz 7 — Doğrulama, eval, mağaza hazırlık:** 10-20 senaryoluk Türkçe eval (1B vs E2B vs E4B); architecture_check CI + entegrasyon testleri; model-indirme akışı; disclaimer/guardrail.

## 3. Ana riskler → mitigasyon (risksiz yol)
1. **Gemma 4 çok yeni** → E2B birincil ama Gemma 3n runtime-fallback; POC'ta gerçek cihazda doğrula.
2. **3.parti edge sayıları (3GB RAM/10-25 tok/s) resmi değil** → kendi cihaz havuzunda ölç, eşik sabit varsayma.
3. **Yemek-besin doğruluğu klinik-altı** → vizyon yalnız "düzenlenebilir tahmin"; değer food-DB+onay; ASLA "kesin kalori" iddiası.
4. **İlk model indirme yükü (2.4-4.3GB)** → APK/IPA'ya GÖMME; ilk açılışta Wi-Fi+şarj koşullu; başta 1B/E2B+EmbeddingGemma+platform STT, ağır modeller iste-bağlı.
5. **Türkçe üretim İngilizce-altı** → şablon/slot-doldurma + deterministik post-process + kural-doğrulama; serbest üretimi azalt.
6. **BIST/TEFAS resmi API yok, kırılgan** → yeni TEFAS uçları + runtime şema doğrulama + kırılma alarmı + ücretli yedek; (karar) minimal proxy.
7. **Manuel-giriş yorgunluğu %70-80 gün-30 churn** → pasif yakalama VARSAYILAN; kullanıcı "girer" değil "doğrular".
8. **Teknoloji hızlı eskiyor** → tek `LocalAiService` soyutlaması; flutter_gemma PIN + entegrasyon-testiyle yükselt.

## 4. Kullanıcıdan JUST-IN-TIME gerekecekler (faz bazlı, şimdi hepsi değil)
- **Faz 1 (model POC):** HuggingFace auth token (Gemma 4/3n + EmbeddingGemma indirme) + 1-3 gerçek telefon (perf ölçümü).
- **Faz 6 (dış veri):** ücretsiz API key'ler — CoinGecko Demo, Finnhub, Twelve Data, Marketaux (Open-Meteo/Frankfurter/Yahoo/TEFAS keysiz).
- **Kararlar:** (a) Gemma 4 onayı, (b) BIST/TEFAS için PII'siz minimal proxy mı / 0-sunucu mu, (c) yakın-vade ticarileşme (lisans), (d) min cihaz profili.
- **Varsayılan benimseyeceklerim (itiraz yoksa):** model gömme-yerine-indirme; ses **kullanıcı-tetikli** (Z-rapor oturumu); **"ASLA teşhis/al-sat tavsiyesi" + disclaimer** ilkesi; food-DB minimal-sorgu (D5 kapsamında).

## 5. Definition of Done
Tüm 7 faz; gerçek cihazda Gemma 4 ile çalışan PKG beyni; sesli+foto+pasif yakalama; mutabakat; GraphRAG kişiselleştirilmiş öneri + alanlar-arası içgörü; dinamik hedef; dış public veri; Türkçe eval geçer; architecture_check + testler yeşil; mağaza-hazır v2.
