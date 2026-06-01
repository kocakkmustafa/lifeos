# LifeOS v2 — Kullanıcının Yapması Gereken MANUEL ADIMLAR (yaşayan liste)

> Ben (Claude) bunları YAPAMAM — senin elinle/hesabınla yapılması gerekenler. İnşa boyunca buraya
> eklenir; **tamamı bittiğinde tek liste halinde sana sunulur.** Şimdilik hiçbiri inşayı bloklamıyor
> (anahtarsız tüm yapıyı kuruyorum).

## ✅ ÇÖZÜLEN BLOKER — on-device Gemma 4 bağımlılık çakışması (zincir tamam, cihaz adımları kaldı)
`flutter_gemma >=0.15.x` (Gemma 4 için gerekli) transitively **`sqlite3 ^3.x`** ister; LifeOS ise
`drift 2.21.0` + `sqlcipher_flutter_libs` üzerinden **`sqlite3 ^2.x`** pinler → **karşılıklı dışlayan**, eklenemiyor.
- **Mevcut durum:** Gemma 4 impl'i güvenli SKELETON olarak yazıldı (`flutter_gemma_local_ai_service.dart`); çakışma
  giderilince tek-dosya değişiklikle devreye girer. Beynin geri kalanı (165+ test) bundan ETKİLENMEZ — stub ile çalışır.
- **✅ ÇÖZÜLDÜ (3-adımlı zincir, sıfır regresyon, A/B-kanıtlı):** Hive→Hive CE (d3f6f15) → freezed 2→3 (4e20fb9) → drift 2.33 + sqlite3 3.3.2 + sqlite3mc + **flutter_gemma 0.16.3 ÇÖZÜLDÜ** (dc307b9). sqlcipher_flutter_libs kaldırıldı; db açılışına `cipher=sqlcipher`+`legacy=4`. SDK floor →3.10 (toolchain 3.11). **on-device Gemma 4 yolu AÇIK.** Skeleton aktivasyonu sürüyor.
- ⚠ **BONUS:** sqlite3 2.x'te `PRAGMA key` host/test'te sessiz no-op'muş (test DB'leri DÜZ METİNDİ) → sqlite3mc ile şifreleme artık her yerde GERÇEKTEN aktif.
- [ ] **MANUEL — EN KRİTİK (cihazda):** mevcut SQLCipher-v4 verili kutu/DB olan bir cihazda uygulamayı aç → `cipher=sqlcipher`+`legacy=4` ile stok-v4 DB'nin şeffaf açıldığını + verinin korunduğunu doğrula. (Host testi geçti; gerçek cihaz verisi ŞART — R1.)
- [ ] **MANUEL (iOS/macOS):** `cd ios && pod install` + `cd macos && pod install` (Podfile.lock hâlâ eski SQLCipher 4.10 + sqlcipher_flutter_libs pod'larını listeliyor → sqlite3mc native'ine geç). `pod deintegrate && pod install` gerekebilir.
- [ ] **MANUEL (CI/native):** `flutter build ios` / `apk` / `macos --release` ile sqlite3mc native'inin (hooks/native-assets) doğru bundle edildiğini doğrula.
- [ ] **MANUEL (opsiyonel):** `android/app/proguard-rules.pro`'daki `net.sqlcipher.**` keep kuralları artık zararsız → temizlenebilir.

## 🧩 flutter_gemma native kurulum (cihazda AI çalıştırma — Adım 1)
> Kaynak: flutter_gemma 0.16.3 README "Setup". Kodu + güvenli config'i HAZIRLADIM; senin elinle kalan = `pod install` + (gerekirse) statik linkleme.
- ✅ **iOS config ÖN-UYGULANDI (kod tarafı):**
  - `Info.plist` → `NSLocalNetworkUsageDescription` eklendi (MediaPipe/LiteRT-LM çıkarımı için). `CADisableMinimumFrameDurationOnPhone` + mic/photo/camera zaten vardı.
  - `Runner.entitlements` → **3 genişletilmiş bellek yetkisi** eklendi (`extended-virtual-addressing` + `increased-memory-limit` + `increased-debugging-memory-limit`). **KRİTİK:** yoksa iOS, 2.4GB+ modeli yüklerken uygulamayı OOM-kill eder. Standart cihaz yetenekleri → ücretsiz hesapla da imzalanır.
  - `platform :ios, '16.0'` zaten ayarlı (MediaPipe GenAI ≥16.0 ister). ✅
  - Mic izin metnindeki eski "Gemini" ifadesi "tamamen cihazda işlenir" olarak düzeltildi (gizlilik doğruluğu).
- [ ] **MANUEL (iOS — ŞART):** `cd ios && pod install` (yukarıdaki sqlite3mc pod adımıyla BİRLEŞİK; bir kez yeter). Native LiteRT-LM kütüphaneleri `hook/build.dart` (Native Assets) ile build'de iner — ek adım yok.
- [ ] **MANUEL (iOS — KOŞULLU):** model yüklenirken dyld/framework hatası alırsan `ios/Podfile`'da `use_frameworks!` → `use_frameworks! :linkage => :static` yap + `pod deintegrate && pod install`. (Önceden yapmadım: diğer pod'ları — Supabase/Sentry/sqlite3mc — kırabilir; yalnız gerekirse uygula = risksiz yol.)
- [ ] **MANUEL (Android — Android testine geçince):** `android/app/src/main/AndroidManifest.xml` içine `</application>` ÜSTÜNE GPU için OpenCL native-lib satırları ekle (`libOpenCL.so` + `-car` + `-pixel`, hepsi `required="false"`). Atlanırsa CPU'ya düşer (çalışır, yavaş). Opsiyonel: `build.gradle.kts`'e `ndk { abiFilters += "arm64-v8a" }` (boyut/uyum; x86 emülatörü dışlar). minSdk=26 ✅ yeterli.

## 🔑 Kimlik / Token / API Key
- ✅ **ÇÖZÜLDÜ — Gemma model `.task`/`.litertlm` URL'leri DOLDURULDU.** `GemmaModelSpec.forProfile()` artık flutter_gemma 0.16.3'ün KENDİ test edilmiş kataloğundan (example `Model` enum + `rag/embedding_models.dart`) gerçek URL'leri taşıyor: basic=Gemma 3 1B `.task`, standard=Gemma 4 E2B `.litertlm`, full=Gemma 4 E4B `.litertlm`, embedder=EmbeddingGemma 300M. fileType de `.litertlm`'e düzeltildi (Gemma 4 .task değil). `dart analyze` temiz.
- [ ] **HuggingFace access token** — `--dart-define=HUGGINGFACE_TOKEN=hf_...` ile geçilir. **ÖNEMLİ NÜANS:** ana üretim modelleri **Gemma 4 E2B/E4B UNGATED** (needsAuth:false) → **token'SIZ iner**, yani çekirdek üretim/görsel/ses token gerektirmez. Token YALNIZCA (a) **EmbeddingGemma 300M** (RAG semantik arama, gated) ve (b) **Gemma 3 1B fallback** (≤4GB cihaz, gated) için lazım. Token boşken: ana AI çalışır, sadece RAG-embedding + 1B-fallback devre dışı (servis güvenli boş döner). *Tam deneyim (RAG) için önerilir; çekirdek için zorunlu değil.*
- [ ] **CoinGecko Demo API key** (ücretsiz kayıt) — kripto fiyat. *Faz 6.*
- [ ] **Finnhub API key** (ücretsiz) — global hisse/ETF + haber. *Faz 6.*
- [ ] **Twelve Data API key** (ücretsiz) — global hisse yedek. *Faz 6.*
- [ ] **Marketaux API key** (ücretsiz, 100/gün) — varlığa-özel haber. *Faz 6.*
- (Keysiz — kayıt GEREKMEZ: Open-Meteo, Frankfurter, Yahoo `.IS`, İş Yatırım, yeni-TEFAS.)
- Verme şekli: bana mesajla ilet → `--dart-define` / secure storage ile gömülür (PII'siz, public-veri çağrıları için).

## 📱 Cihaz / Test
- [ ] **Gerçek test telefonu/telefonları** — ideali 3: 1 düşük (~4GB RAM), 1 orta (6-8GB), 1 flagship (12GB+); iPhone 12+ dahil. *Faz 1: Gemma 4 prefill/decode/RAM + Türkçe ses/JSON tutarlılığı ölçümü için.* (1 cihazla da başlanabilir.)

## ⚖️ Karar / Onay (faz geldiğinde netleştireceğim)
- [ ] **BIST/TEFAS için PII'siz minimal proxy** mı, kesin **0-sunucu** mu? (Resmi ücretsiz BIST/TEFAS API'si yok; proxy güvenilirliği artırır, "%100 cihazda" ilkesini bozmaz.) *Faz 6.*
- [ ] (Proxy seçilirse) küçük bir **sunucu/VPS** (PII taşımaz, yalnız public-veri crumb/cron). Mevcut Lightsail/Supabase kullanılabilir.
- [ ] **TürKomp** veri seti ticari-kullanım + atıf lisans teyidi (Tarım Bak./TÜBİTAK MAM). Teyit gelene kadar USDA FoodData Central (açık-veri) ile başlanır.

## 🏪 Mağaza / Platform (Faz 7 — store hazırlık)
- [ ] iOS Info.plist + entitlements: mikrofon (ses Z-rapor), foto kütüphanesi (yemek foto), konum (geofence + opsiyonel sürekli), bildirim, HealthKit. (Metinleri ben hazırlarım, sen Apple panelinde onaylarsın.)
- [ ] Android: Health Connect, konum (background), mikrofon, bildirim izinleri + foreground service (gerekirse).
- [ ] **IAP / abonelik** ürünleri: Free / Orta / Tam — App Store Connect + Play Console'da ürün tanımı + fiyat. (Ben kodu + akışı hazırlarım.)
- [ ] App boyutu: modeller GÖMÜLMEZ (ilk açılışta indirilir) — yine de store metadata/ekran görüntüleri güncellenecek.

## 🔌 MCP / Plugin (gerekirse)
- (Şimdilik gerek yok. Bir MCP/oturum gerektiğinde buraya eklerim + sana söylerim.)

---
## 🔨 Kalan build + ürün kararları (kod hazır, senin kararın/store'un gerekir)
- [ ] **first-run wiring (ÜRÜN KARARI):** `/brain/setup` ekranı hazır + Ayarlar'dan erişilebilir. İlk açılışta OTOMATİK gösterilsin mi? Mevcut bir onboarding (`/recommend`, evidence-library arkı) zaten var → çakışmamak için: brain-setup'ı mevcut onboarding'in İÇİNE bir adım olarak mı, ayrı ilk-açılış mı, yoksa sadece banner/öneri mi? Karar verince küçük bir router-redirect/main wiring eklenir.
- [ ] **IAP satın-alma wiring:** Paywall UI + `TierPolicy` gating hazır. Gerçek satın-alma için `in_app_purchase` plugin'i + ASC/Play'de 3 ürün (Free aslında ürün değil; Orta + Tam abonelik ürünleri) + satın-alma/restore akışı + tier'ın kalıcı saklanması (hangi katmanda olduğu). Store ürünleri tanımlanınca bağlanır.
- [ ] **Capture DI aktivasyonu:** gerçek yakalama impl'leri (record/image_picker/geolocator) yazıldı ama provider varsayılanları hâlâ stub. Native izinler eklenince `audioCaptureServiceProvider`/`photoCaptureServiceProvider`/`locationServiceProvider`'ı app/di'da gerçek impl'lerle override et (her dosyada yöntem yorumda).

---
*Son güncelleme: 2026-06-01 · Durum: backend+AI+entegrasyon+6 UI ekranı KOD-TAM (70+ commit, 212 test); model URL'leri DOLDU (Adım 1 [BEN] tamam); PR #105 açık (main←feat/brain-v2). Kalan = cihazda çalıştırma (pod install + token + cihaz) + manuel/store/ürün adımları.*
