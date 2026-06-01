# LifeOS v2 — Kullanıcının Yapması Gereken MANUEL ADIMLAR (yaşayan liste)

> Ben (Claude) bunları YAPAMAM — senin elinle/hesabınla yapılması gerekenler. İnşa boyunca buraya
> eklenir; **tamamı bittiğinde tek liste halinde sana sunulur.** Şimdilik hiçbiri inşayı bloklamıyor
> (anahtarsız tüm yapıyı kuruyorum).

## ⚠ BİLİNEN BLOKER — on-device Gemma 4 bağımlılık çakışması (KARAR GEREKİR)
`flutter_gemma >=0.15.x` (Gemma 4 için gerekli) transitively **`sqlite3 ^3.x`** ister; LifeOS ise
`drift 2.21.0` + `sqlcipher_flutter_libs` üzerinden **`sqlite3 ^2.x`** pinler → **karşılıklı dışlayan**, eklenemiyor.
- **Mevcut durum:** Gemma 4 impl'i güvenli SKELETON olarak yazıldı (`flutter_gemma_local_ai_service.dart`); çakışma
  giderilince tek-dosya değişiklikle devreye girer. Beynin geri kalanı (165+ test) bundan ETKİLENMEZ — stub ile çalışır.
- **✅ KARAR VERİLDİ (kullanıcı): drift 2.33 + sqlite3mc göçü** (araştırma: çakışma "drift çok eski" sorunu — drift 2.33 + sqlite3 3.3 + flutter_gemma 0.16.3 birlikte çözülür; stok SQLCipher ayarları → veri şeffaf korunur). Tam plan: `docs/brain/research/gemma-dep-resolution.md`. **Bir agent göçü yürütüyor (tam doğrulama + başarısızsa revert).**
- [ ] **MANUEL (göç sonrası):** Flutter SDK **≥3.6.0** olmalı (flutter_gemma şartı) — değilse `flutter upgrade`.
- [ ] **MANUEL (cihazda):** mevcut şifreli verisi olan bir cihazda **gerçek-veri göç testi** (SQLCipher→sqlite3mc, `cipher=sqlcipher`+`legacy=4`). Test env'de taze DB ile doğrulandı; gerçek kullanıcı verisi cihazda teyit edilmeli.
- [ ] **MANUEL (native):** flutter_gemma için Android minSdk/NDK + iOS min sürüm/Podfile ayarları (agent raporundan).

## 🔑 Kimlik / Token / API Key
- [ ] **HuggingFace access token** — Gemma 4 (E2B/E4B) + EmbeddingGemma + Gemma 3n model indirme için (gated modeller). *Faz 1 (cihaz POC) için gerekir.*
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
*Son güncelleme: 2026-05-31 · Durum: foundation inşası sürüyor.*
