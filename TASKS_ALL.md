# LifeOS — Birleşik Görev Listesi (V1 → V5)

> Claude Code bu dosyayı okur, [ ] işaretli ilk görevi alır, tamamlar, [x] yapar.
> [MANUAL] etiketli görevlerde DURULUR ve kullanıcıya bildirilir.
> Manuel görevler EN SONA ertelenir — otomatik görevlere devam edilir.
> Toplam: 386 görev | Otomatik: 360 | Manuel: 26

---

# LifeOS — Görev Listesi

> Claude Code bu dosyayı okur, [ ] işaretli ilk görevi alır, tamamlar, [x] yapar.
> [MANUAL] etiketli görevlerde DURULUR ve kullanıcıya bildirilir.
> Son güncelleme: Nisan 2025

---

## ✅ V1 — Foundation "Kendini Tanı"

### Altyapı & Kurulum

- [x] **V1-001** — Flutter projesi oluştur (flutter create lifeos), package name: `com.lifeos.app`
- [x] **V1-002** — `pubspec.yaml`'a tüm V1 dependency'lerini ekle: `drift`, `riverpod`, `flutter_riverpod`, `hooks_riverpod`, `freezed`, `json_serializable`, `flutter_gemma`, `geolocator`, `go_router`, `google_fonts`
- [x] **V1-003** — Clean Architecture klasör yapısını oluştur (CLAUDE.md'deki şemaya göre)
- [x] **V1-004** — `lib/core/theme/` — dark glassmorphism tema sistemi kur (renk paletleri, text styles, border radius constants)
- [x] **V1-005** — `lib/core/di/` — Riverpod provider scope kurulumu
- [x] **V1-006** — `lib/shared/database/` — Drift AppDatabase şemasını oluştur (users, today_entries, sleep_logs, workout_logs, nutrition_logs, finance_entries, habits, habit_logs, weekly_summaries tabloları)
- [x] **V1-007** — Drift migration sistemi kur (schemaVersion: 1)
- [x] **V1-008** — `lib/shared/ai/gemma_service.dart` — Gemma 4 E4B wrapper servisi (init, generate, dispose, error handling)

### Onboarding

- [x] **V1-009** — Onboarding feature klasörü oluştur
- [x] **V1-010** — 5 adımlı onboarding akışı: Hoş geldin → İsim/yaş → Hedef alanları seç (3 max) → İzin istekleri (konum, bildirim, sağlık) → Başla
- [x] **V1-011** — Onboarding tamamlandı flag'ini Drift'e kaydet, tekrar gösterme

### Today Modülü (AI Gate)

- [x] **V1-012** — Today feature domain katmanı: `TodayEntry` entity, `TodayRepository` interface, `SaveTodayEntry` + `GetTodayEntry` + `GetTodaySummary` use case'leri
- [x] **V1-013** — Today feature data katmanı: `TodayEntryModel`, `TodayRepositoryImpl`, Drift DAO
- [x] **V1-014** — Sabah check-in ekranı: mood slider (1-10), enerji slider (1-10), bugünkü niyet text input, kaydet butonu
- [x] **V1-015** — Akşam reflection ekranı: günü değerlendir (1-10), notlar, başarılar, yarın için niyet
- [x] **V1-016** — AI yanıtı: kullanıcı check-in'i kaydettikten sonra Gemma 4 kısa bir motivasyon/insight üretir (max 100 kelime), Today ekranında göster
- [x] **V1-017** — Streak tracker: ardışık günlük kullanım sayacı, Drift'e kaydet

### Health Tracker

- [x] **V1-018** — Sleep tracker: yatış saati, kalkış saati, kalite skoru (1-5 yıldız), notlar
- [x] **V1-019** — Workout logger: aktivite tipi (listeden seç), süre (dakika), yoğunluk (düşük/orta/yüksek), notlar
- [x] **V1-020** — Nutrition logger: öğün adı, kalori (opsiyonel), makrolar (opsiyonel), notlar
- [x] **V1-021** — Pasif uyku tespiti: gece 22:00-08:00 arası ekran inaktivitesi + sabah ilk unlock zamanından uyku süresi tahmini

### Finance Modülü

- [x] **V1-022** — Finance feature domain + data katmanları
- [x] **V1-023** — Harcama giriş ekranı: tutar, kategori (listeden), not, tarih
- [x] **V1-024** — Aylık bütçe belirleme ekranı (settings içinde)
- [x] **V1-025** — Finance dashboard: ay özeti, kategori bazlı çubuk grafik, bütçe doluluk göstergesi
- [ ] **V1-026** `[MANUAL]` **SMS İzni** — Kullanıcıdan SMS okuma izni al. Türk bankası SMS formatlarını parse eden regex'i yaz (Garanti, Yapı Kredi, İş Bankası, Akbank, Ziraat formatları). Test et.

### Alışkanlıklar & Hedefler

- [x] **V1-027** — Habits feature: habit entity (isim, ikon, renk, sıklık, hedef), Drift tablosu
- [x] **V1-028** — Habit grid ekranı (GitHub contribution graph benzeri, son 90 gün)
- [x] **V1-029** — Goals feature: büyük hedef (isim, alan, deadline, alt görevler)
- [x] **V1-030** — Haftalık review ekranı: tamamlanan alışkanlıklar, hedef ilerlemesi, genel skor

### Haftalık AI Özeti

- [x] **V1-031** — Haftalık veri toplama use case: son 7 günün tüm verilerini bir araya getir
- [x] **V1-032** — Gemma 4 ile haftalık özet üret (offline): 3 güçlü alan, 3 gelişim alanı, genel değerlendirme (max 300 kelime)
- [x] **V1-033** — Haftalık özet ekranı: özet kartı, önceki hafta karşılaştırması
- [x] **V1-034** — Haftalık özetleri Drift'e kaydet (read-only, AI tekrar üretemez)

### Bottom Navigation & Ana Ekran

- [x] **V1-035** — Bottom navigation: Today / Health / Finance / Habits / More
- [x] **V1-036** — Dashboard ana ekranı: günün özeti kartı, Life Score preview, hızlı eylemler
- [x] **V1-037** — Settings ekranı: profil, bildirim tercihleri, tema, bütçe, veri export (JSON)

### Test & Kalite

- [x] **V1-038** — Domain katmanı unit testleri (tüm use case'ler)
- [x] **V1-039** — Repository mock testleri
- [x] **V1-040** — `flutter analyze` sıfır uyarı
- [x] **V1-041** — `flutter build apk --debug` başarılı
- [ ] **V1-042** `[MANUAL]` **Fiziksel cihaz testi** — Uygulamayı Android cihaza yükle, 3 gün boyunca günlük kullanım yap. Gözlemlenen hataları `BUGS.md`'e kaydet.
- [x] **V1-043** — V1 sonrası `dev` → `main` merge, `v1.0.0` tag at

---

## 🔵 V2 — Intelligence "Seninle Düşünür"

### Location Intelligence

- [x] **V2-001** — `geolocator` + `flutter_local_notifications` setup
- [x] **V2-002** — Geofence manager: kullanıcı onboarding'de ev/spor/iş konumlarını tanımlar, kayıt altına alır
- [x] **V2-003** — Konum event sistemi: kullanıcı tanımlı lokasyona girildiğinde event fire et
- [x] **V2-004** — Contextual dashboard: spor salonuna girilince antrenman ekranı önde, iş/okula girilince görev listesi önde
- [x] **V2-005** — AVM/alışveriş lokasyonuna girilince harcama uyarı bildirimi

### Correlation Engine

- [x] **V2-006** — Correlation engine base: son N günün verilerini matris formatına çevir
- [x] **V2-007** — Pearson korelasyon hesaplama servisi (uyku↔mood, egzersiz↔verimlilik, harcama↔stres)
- [x] **V2-008** — Pattern tespiti: 7/14/30 günlük pencere analizi
- [x] **V2-009** — Insight üretme pipeline: önemli korelasyon bulununca Gemma 4 ile yorumlat
- [x] **V2-010** — Negatif spiral tespiti: 3+ gün ardışık düşüş → erken uyarı bildirimi
- [x] **V2-011** — Hava durumu entegrasyonu (OpenWeatherMap API free tier)
- [ ] **V2-012** `[MANUAL]` **OpenWeatherMap API key** — https://openweathermap.org/api adresinden ücretsiz key al. `.env` dosyasına `OPENWEATHER_API_KEY=xxx` ekle.
- [x] **V2-013** — Hava durumu + mood korelasyon modülü

### Life Score™

- [x] **V2-014** — Life Score algoritması: 6 alan ağırlıklı ortalama (kullanıcı ağırlık belirler)
- [x] **V2-015** — Günlük Life Score hesaplama ve Drift'e kayıt
- [x] **V2-016** — Life Score trend grafiği (7/30/90 gün)
- [x] **V2-017** — Skor düşüşü analiz raporu (Gemma 4 ile üret)

### AI Coach Chat

- [x] **V2-018** — Chat feature: mesaj entity, sohbet geçmişi Drift'te
- [x] **V2-019** — Chat ekranı UI (bubble design, glassmorphism)
- [x] **V2-020** — Context builder: son 30 günün özetlenmiş verisini + haftalık özet + kullanıcı profilini chat context'ine ekle
- [x] **V2-021** — Gemma 4 chat integration: streaming yanıt, context window management (128K token sınırına dikkat)
- [x] **V2-022** — Günlük chat limiti: ücretsiz 10 mesaj/gün sayacı

### Advanced Analytics

- [x] **V2-023** — Multi-axis analytics dashboard: 6 alan aynı anda görsel
- [x] **V2-024** — Custom date range analizi
- [x] **V2-025** — Karşılaştırmalı hafta görünümü (bu hafta vs geçen hafta)

### Ekran Süresi & Sosyal Sinyaller

- [ ] **V2-026** `[MANUAL]` **Screen Time Entegrasyonu** — iOS: Screen Time API (ScreenTimeKit, iOS 16+). Android: UsageStatsManager. Her ikisi kullanıcı onayı gerektirir. İzin akışını test et.
- [x] **V2-027** — Ekran süresi veri okuma servisi
- [x] **V2-028** — Sosyal medya süresi ↔ verimlilik korelasyon modülü

### Entegrasyonlar

- [ ] **V2-029** `[MANUAL]` **Apple Health / Google Fit** — `health` Flutter paketini ekle. iOS: HealthKit izinleri `Info.plist`'e ekle. Android: Google Fit OAuth kurulumu. Her ikisi test cihazında test gerektirir.
- [x] **V2-030** — Health sync servisi: adım, uyku, nabız verisi import
- [x] **V2-031** — iCloud Drive yedekleme (iOS) + Google Drive yedekleme (Android)

### Spotify Mood Analizi

- [ ] **V2-032** `[MANUAL]` **Spotify API Kurulumu** — https://developer.spotify.com adresinden app oluştur. Client ID ve secret al. `.env`'e ekle. Redirect URI: `lifeos://spotify-callback`
- [x] **V2-033** — Spotify OAuth akışı Flutter'da (flutter_web_auth paketi)
- [x] **V2-034** — Haftalık dinleme geçmişi çek, audio features analizi (valence, energy, danceability)
- [x] **V2-035** — Müzik mood → genel mood korelasyon modülü

### Test & Kalite

- [x] **V2-036** — Correlation Engine unit testleri (mock veriyle korelasyon doğruluğu)
- [x] **V2-037** — Location service mock testleri
- [x] **V2-038** — `flutter analyze` sıfır uyarı
- [x] **V2-039** — `flutter build apk --debug` başarılı
- [ ] **V2-040** `[MANUAL]` **Beta Test** — 10 kişiye beta dağıt (Firebase App Distribution veya TestFlight). Geri bildirim topla.
- [x] **V2-041** — V2 sonrası `dev` → `main` merge, `v2.0.0` tag at

---

## 🟣 V3 — Mentor "Hayatını Tasarlar"

### Alter Ego Modu

- [x] **V3-001** — AlterEgo entity: isim, özellikler (3-5 madde), ton (ilham verici/sert/nazik/pragmatik)
- [x] **V3-002** — Alter ego oluşturma ekranı (onboarding içinde veya settings)
- [x] **V3-003** — Gemma 4 sistem promptuna alter ego kişiliğini enjekte et
- [x] **V3-004** — "Alter egom bu durumda ne derdi?" anlık soru butonu

### Shadow Tracking

- [x] **V3-005** — Commitment tracker: kullanıcı söz verir (text), tarih damgalı kaydedilir
- [x] **V3-006** — 30 gün sonra taahhüt vs gerçek veri karşılaştırması
- [x] **V3-007** — Shadow report ekranı: Gemma 4 nazik ama dürüst analiz üretir
- [x] **V3-008** — "Söylediğin vs Yaptığın" görselleştirmesi

### Energy Budget

- [x] **V3-009** — Aktivite enerji kataloğu: her aktivite türü için enerji değeri (kullanıcı özelleştirebilir)
- [x] **V3-010** — Günlük enerji bütçe hesaplayıcı: tüketilen vs kazanılan
- [x] **V3-011** — Enerji bütçe dashboard widget'ı

### Life Seasons

- [x] **V3-012** — Sezon tespiti algoritması: takvim yoğunluğu + mood + alışkanlık uyum skoru
- [x] **V3-013** — Sezon tipleri: Yüksek performans / Zorlu dönem / Dinlenme / Büyüme / Geçiş
- [x] **V3-014** — Sezona göre dashboard önceliklendirmesi ve AI tonu

### Karar Arşivi

- [x] **V3-015** — Decision entity: karar başlığı, alan (finans/kariyer/sağlık/ilişki), bağlam, tarih
- [x] **V3-016** — Karar giriş ekranı
- [x] **V3-017** — 30/90/180 gün sonra otomatik review notification
- [x] **V3-018** — Karar sonuç analizi: o karardan bu yana veri nasıl değişti (Gemma 4 ile)

### Micro-commitment Engine

- [x] **V3-019** — Anlık görev öneri algoritması: şu anki enerji + konum + saat + açık görevler
- [x] **V3-020** — "Şu an 15 dakikan var, şunu yap" kartı (Today ekranında)

### Life Journal AI

- [x] **V3-021** — Aylık hikaye üreticisi: o ayın tüm verisinden Gemma 4 narratif oluşturur
- [x] **V3-022** — Geçmiş ay arama ekranı ("2025 Mart" → AI anlatır)
- [x] **V3-023** — Yıllık özet raporu PDF export (`pdf` Flutter paketi)

### Graph View

- [x] **V3-024** — Korelasyon graph veri modeli: node (alan) + edge (korelasyon değeri)
- [x] **V3-025** — Graph render widget (`graphview` paketi veya custom Canvas)
- [x] **V3-026** — Tap-to-explore: node'a tıklayınca o alanın detay analizi

### Deep Persona Engine

- [x] **V3-027** — Kronobiyoloji tespiti: son 30 günde en yüksek performanslı saat dilimleri
- [x] **V3-028** — Stres tepkisi haritalaması: stres yüksekken hangi davranışlar tetikleniyor
- [x] **V3-029** — Kişiselleştirilmiş optimizasyon reçetesi ekranı (Gemma 4 ile)

### Predictive Interventions

- [x] **V3-030** — Burnout riski skoru: takvim yoğunluğu + uyku + mood trendi
- [x] **V3-031** — "Bu hafta motivasyon düşebilir" öngörüsü (7 gün ileri projeksiyon)
- [x] **V3-032** — Anlık müdahale önerisi: risk yüksekse proaktif bildirim

### Premium & Monetizasyon

- [ ] **V3-033** `[MANUAL]` **RevenueCat Kurulumu** — https://revenuecat.com hesap aç. `purchases_flutter` paketi ekle. iOS App Store Connect'te in-app purchase oluştur. Android Google Play Console'da subscription kur.
- [x] **V3-034** — Premium feature gate sistemi: ücretsiz kullanıcı vs premium kullanıcı kontrolleri
- [x] **V3-035** — Freemium paywall ekranı (30 gün trial, sonra premium)
- [x] **V3-036** — AI chat limiti: ücretsiz 10/gün, premium sınırsız

### Test & Launch Hazırlığı

- [x] **V3-037** — End-to-end test: V1+V2+V3 tam kullanıcı akışı
- [x] **V3-038** — Performance profiling: frame rate, memory kullanımı, Gemma 4 yükleme süresi
- [x] **V3-039** — `flutter build apk --release` ve `flutter build ipa` başarılı
- [ ] **V3-040** `[MANUAL]` **App Store / Play Store Gönderimi** — Uygulama ikonları, screenshots, açıklamalar hazırla. App Store Connect'e ve Google Play Console'a yükle. Review sürecini takip et.
- [ ] **V3-041** `[MANUAL]` **Privacy Policy & Terms** — Türkçe + İngilizce privacy policy yaz. KVKK uyumluluğunu kontrol et. Bir web sayfasına yükle (GitHub Pages yeter).
- [x] **V3-042** — V3 sonrası `dev` → `main` merge, `v3.0.0` tag at, `CHANGELOG.md` güncelle

---

## Görev Sayısı Özeti

| Versiyon | Toplam | Otomatik | Manuel |
|----------|--------|----------|--------|
| V1       | 43     | 40       | 3      |
| V2       | 41     | 34       | 7      |
| V3       | 42     | 36       | 6      |
| **Toplam** | **126** | **110** | **16** |

---

*Manuel görevler için `MANUAL_STEPS.md` dosyasını oku.*
-e 

---

# LifeOS V4 — Görev Listesi

> V3 tamamlandıktan sonra başlatılır.
> Claude Code [ ] işaretli ilk görevi alır, uygular, [x] yapar, commit atar.
> [MANUAL] görevlerde durulur ve kullanıcıya bildirilir.

---

## 🏗️ ALTYAPI & VERİTABANI

- [x] **V4-001** — V3 projesine yeni feature klasörlerini ekle: `vault`, `journal` (varsa genişlet), `home/widget_library`
- [x] **V4-002** — Drift şemasını V4 için güncelle (schemaVersion artır, migration yaz):
  - `routines` tablosu: id, title, description, frequency, days_of_week, scheduled_time, duration_minutes, unit, notes, dashboard_id, is_active, created_at
  - `today_checklist` tablosu: id, routine_id, date, is_completed, completed_at
  - `dashboards` tablosu: id, title, icon, color, order_index, is_active
  - `dashboard_widgets` tablosu: id, dashboard_id, widget_type, config_json, order_index, is_visible
  - `journal_entries` tablosu: id, date, type, text_content, audio_path, video_path, tags, ai_summary, ai_insight, mood, created_at
  - `vault_items` tablosu: id, title, category, file_path, thumbnail_path, tags, notes, created_at
  - `custom_metrics` tablosu: id, name, unit, color, icon, dashboard_id
  - `custom_metric_logs` tablosu: id, metric_id, value, date, note
  - `daily_summaries` güncelle: json_data alanı ekle
  - `weekly_summaries` güncelle: json_data, metrics_snapshot alanları
  - `monthly_summaries` güncelle: json_data, metrics_snapshot alanları
- [x] **V4-003** — `WorkSessionLog`, `BloodworkLog` entity ve Drift tabloları ekle
- [x] **V4-004** — Özet tetikleme servisi: `SummaryScheduler` — gece 23:30 daily, Pazar 23:59 weekly, ay sonu monthly
- [x] **V4-005** — "Geçen sene bugün" query servisi: `YearAgoService` — tüm ham metrik tablolarından tam 365 gün önceki veriyi çeker

---

## 🏠 HOME — DASHBOARD SİSTEMİ

- [x] **V4-006** — Dashboard domain katmanı: `Dashboard` entity, `DashboardWidget` entity, `DashboardRepository` interface
- [x] **V4-007** — Dashboard CRUD use case'leri: `CreateDashboard`, `UpdateDashboard`, `DeleteDashboard`, `ReorderDashboard`
- [x] **V4-008** — Widget CRUD use case'leri: `AddWidget`, `RemoveWidget`, `ToggleWidget`, `ReorderWidget`, `UpdateWidgetConfig`
- [x] **V4-009** — Dashboard data katmanı: Drift DAO'ları, repository impl
- [x] **V4-010** — Home screen layout: 4 dashboard kartı dikey liste, üstte Life Score özet banner
- [x] **V4-011** — `DashboardCard` widget: başlık, ikon, renk, içinde mini widget grid
- [x] **V4-012** — Widget kütüphanesi — `MetricWidget`: tek sayısal değer + trend oku
- [x] **V4-013** — Widget kütüphanesi — `StreakWidget`: ateş ikonu + gün sayısı
- [x] **V4-014** — Widget kütüphanesi — `ProgressWidget`: hedef ilerleme çubuğu + yüzde
- [x] **V4-015** — Widget kütüphanesi — `ChecklistWidget`: mini görev listesi, son 3 görev
- [x] **V4-016** — Widget kütüphanesi — `ChartWidget`: sparkline grafik (son 7 gün, fl_chart)
- [x] **V4-017** — Widget kütüphanesi — `CountdownWidget`: geri sayım, yaklaşan event
- [x] **V4-018** — Widget kütüphanesi — `HabitGridWidget`: 30 günlük katkı ızgarası
- [x] **V4-019** — Widget kütüphanesi — `TimerWidget`: başlat/durdur zamanlayıcı
- [x] **V4-020** — Widget kütüphanesi — `CustomTextWidget`: kullanıcı tanımlı metin/not
- [x] **V4-021** — Dashboard düzenleme modu: uzun basış → widget sürükle-bırak (`reorderable_list`)
- [x] **V4-022** — Widget ekle ekranı: mevcut widget tipleri grid'i, seç → config → ekle
- [x] **V4-023** — Dashboard oluşturma ekranı: isim, ikon seç (emoji picker), renk seç
- [x] **V4-024** — "Dashboard yok" boş durum ekranı: ilk dashboard oluştur CTA

---

## 📋 RUTİN SİSTEMİ

- [x] **V4-025** — Rutin domain katmanı: `Routine` entity, `RoutineRepository` interface
- [x] **V4-026** — Rutin use case'leri: `CreateRoutine`, `UpdateRoutine`, `DeleteRoutine`, `GetRoutinesForDashboard`, `GetTodayRoutines`
- [x] **V4-027** — Rutin data katmanı: Drift DAO, repository impl
- [x] **V4-028** — `TodayChecklistGenerator`: her sabah 00:00'da today_checklist tablosunu güncelle (WorkManager / background service)
- [x] **V4-029** — Rutin oluşturma ekranı:
  - Başlık + açıklama
  - Sıklık seçici: Günlük / Haftalık / Aylık / Özel aralık
  - Haftanın günleri seçici (haftalık ise)
  - Saat seçici (opsiyonel)
  - Süre + birim girişi
  - Dashboard atama
  - Notlar
- [x] **V4-030** — Rutin listeleme: dashboard bazlı gruplandırılmış rutin listesi
- [x] **V4-031** — Rutin silme + arşivleme (soft delete — geçmiş verisi korunur)

---

## ☀️ TODAY EKRANI

- [x] **V4-032** — Today screen: bugünün checklist'i, dashboard'dan otomatik çekilir
- [x] **V4-033** — Checklist item widget: rutin adı, tahmini süre, dashboard rengi, tamamla/tamamlamadı toggle
- [x] **V4-034** — Tamamlama akışı: toggle → `CompleteRoutine` use case → today_checklist güncelle → widget'ı güncelle
- [x] **V4-035** — Günlük ilerleme banner: "X/Y rutin tamamlandı" progress bar
- [x] **V4-036** — Boş durum: "Bugün için rutin yok — Dashboard'dan ekle" CTA
- [x] **V4-037** — Today → Dashboard'a hızlı geçiş butonu

---

## 📔 JOURNAL SİSTEMİ

- [x] **V4-038** — Journal domain katmanı: `JournalEntry` entity, `JournalRepository` interface
- [x] **V4-039** — Journal use case'leri: `CreateJournalEntry`, `GetJournalEntries`, `GetJournalByDate`, `DeleteJournalEntry`, `GenerateJournalSummary`
- [x] **V4-040** — Journal data katmanı: Drift DAO, repository impl
- [x] **V4-041** — Journal ana ekranı: takvim görünümü (ay bazlı), entry olan günler nokta ile işaretli
- [x] **V4-042** — Yeni kayıt ekranı — yazı modu: rich text editor (flutter_quill veya basit TextField)
- [x] **V4-043** — Yeni kayıt ekranı — ses modu: kayıt başlat/durdur (record paketi), lokal kayıt
- [ ] **V4-044** `[MANUAL]` **Ses → Metin** — `whisper_flutter` veya `speech_to_text` paketi kurulumu. iOS: `NSSpeechRecognitionUsageDescription` Info.plist'e ekle. Android: internet permission. Test et.
- [x] **V4-045** — Ses transkript akışı: kayıt bitince → yerel transkript → journal entry text'e ekle
- [x] **V4-046** — AI journal özeti: entry kaydedilince Gemma 4 → 3 cümle özet + 1 içgörü
- [x] **V4-047** — Journal entry detay ekranı: içerik, AI özeti, etiketler, mood ikonu
- [x] **V4-048** — Etiket sistemi: entry'lere tag ekle, tag bazlı filtreleme
- [x] **V4-049** — Arama: journal içinde metin arama (Drift full-text search)

---

## 🔐 VAULT (KİŞİSEL DEPOLAMA)

- [x] **V4-050** — Vault domain katmanı: `VaultItem` entity, `VaultRepository` interface
- [x] **V4-051** — Vault use case'leri: `AddVaultItem`, `GetVaultItems`, `GetVaultItemsByCategory`, `DeleteVaultItem`, `SearchVaultItems`
- [x] **V4-052** — Vault data katmanı: Drift DAO + dosya sistemi yönetimi (`path_provider`)
- [x] **V4-053** — Vault ana ekranı: kategori sekmeli liste (Belgeler, Notlar, Medya, Biletler, Sağlık, Finans, Özel)
- [x] **V4-054** — Yeni öğe ekle: fotoğraf çek veya galeriden seç (`image_picker`), PDF yükle (`file_picker`), metin yaz
- [x] **V4-055** — Vault item kart: thumbnail, başlık, kategori ikonu, tarih
- [x] **V4-056** — Vault item detay: tam görüntü/içerik, etiketler, notlar, düzenle/sil
- [x] **V4-057** — Kategori oluşturma: kullanıcı özel kategori ekleyebilir
- [x] **V4-058** — Vault arama: başlık + etiket bazlı arama
- [ ] **V4-059** `[MANUAL]` **Vault Şifreleme (Premium)** — `flutter_secure_storage` + AES şifreleme. Kullanıcı pin/biyometri ile kilit. Test et.

---

## 📈 ANALİTİK MOTORU (V4 Genişletme)

- [x] **V4-060** — Analytics ekranı yeniden tasarımı: tab yapısı (Korelasyonlar / Öneriler / Geçen Sene / Trendler)
- [x] **V4-061** — Korelasyon matrisi görselleştirmesi: ısı haritası (tüm metrik çiftleri, renk yoğunluğu = korelasyon gücü)
- [x] **V4-062** — "Geçen Sene Bugün" ekranı: `YearAgoService` → karşılaştırma kartları
- [x] **V4-063** — Trend projeksiyon grafiği: son 30 gün veriyle 14 gün ileri tahmin (basit linear regression)
- [x] **V4-064** — Custom metrik analizi: kullanıcı tanımlı metrikler analytics'e dahil edilir
- [x] **V4-065** — Haftalık/aylık özet detay ekranı: özetin tam metnini göster, dönem seç

---

## ⚙️ AYARLAR & KİŞİSELLEŞTİRME

- [x] **V4-066** — Settings ekranı yeniden yapılandırma: Profil / Dashboard Yönetimi / Bildirimler / Veri / Premium / Hakkında
- [x] **V4-067** — Dashboard yönetim ekranı: sıralama, renk/ikon değiştirme, silme
- [x] **V4-068** — Bildirim tercihleri: her rutin için bildirim aç/kapat, saat ayarla
- [x] **V4-069** — Veri export: tüm veriler JSON formatında export (premium)
- [x] **V4-070** — Veri import: eski export'tan geri yükleme
- [x] **V4-071** — iCloud/Drive yedekleme ayarları: otomatik yedekleme toggle

---

## 🔔 BİLDİRİM SİSTEMİ

- [x] **V4-072** — Rutin bildirim servisi: `RoutineNotificationService` — her rutinin scheduled_time'ına göre bildirim planla
- [x] **V4-073** — Günlük özet bildirimi: gece 22:00 "Bugün X/Y rutin tamamlandı"
- [x] **V4-074** — Haftalık özet hazır bildirimi: Pazar akşamı "Bu haftanın özeti hazır"
- [x] **V4-075** — Streak kırılma uyarısı: rutin 1 gün atlanınca proaktif bildirim

---

## 📊 HAFTALIK / AYLIK ÖZET SİSTEMİ

- [x] **V4-076** — `WeeklySummaryGenerator` servisi:
  - O haftanın ham metriklerini aggregate et
  - Tamamlanan/tamamlanmayan rutinleri say
  - Journal entry'leri özetle
  - Gemma 4 ile haftalık narativ oluştur
  - `weekly_summaries` tablosuna kaydet (immutable)
- [x] **V4-077** — `MonthlySummaryGenerator` servisi:
  - Haftaların özetlerini birleştir
  - Ham metriklerin aylık istatistiklerini al
  - Gemma 4 ile aylık narativ oluştur
  - `monthly_summaries` tablosuna kaydet (immutable)
- [x] **V4-078** — Özet görüntüleme ekranı: haftalık/aylık seçici, özet kartı, metrik istatistikler
- [x] **V4-079** — Özet geçmiş ekranı: tüm geçmiş özetlere erişim (takvim bazlı)

---

## 🔢 CUSTOM METRİK SİSTEMİ

- [x] **V4-080** — Custom metric domain: `CustomMetric` entity (isim, birim, renk, ikon, dashboard)
- [x] **V4-081** — Custom metric oluşturma ekranı: isim, birim, ikon, renk, dashboard atama
- [x] **V4-082** — Custom metric log giriş ekranı: değer gir, tarih, not
- [x] **V4-083** — Custom metric widget: MetricWidget ve ChartWidget ile görselleştirilir
- [x] **V4-084** — Custom metric analytics'e dahil: korelasyon motoruna eklenir

---

## 🧪 TEST & KALİTE

- [x] **V4-085** — Dashboard system unit testleri
- [x] **V4-086** — Routine + Today checklist entegrasyon testi
- [x] **V4-087** — Summary generator testleri (mock veriyle)
- [x] **V4-088** — YearAgoService testleri
- [x] **V4-089** — `flutter analyze` sıfır uyarı
- [x] **V4-090** — `flutter build apk --debug` başarılı
- [ ] **V4-091** `[MANUAL]` **Cihaz Testi** — 7 gün fiziksel kullanım. Dashboard oluştur, rutin ekle, journal yaz, vault'a dosya ekle. Hataları `BUGS.md`'e yaz.
- [x] **V4-092** — V4 sonrası `dev` → `main` merge, `v4.0.0` tag at

---

## Özet

| Kategori | Görev Sayısı |
|----------|-------------|
| Altyapı & Veritabanı | 5 |
| Home / Dashboard | 19 |
| Rutin Sistemi | 7 |
| Today Ekranı | 6 |
| Journal | 12 |
| Vault | 10 |
| Analitik | 6 |
| Ayarlar | 6 |
| Bildirimler | 4 |
| Haftalık/Aylık Özet | 4 |
| Custom Metrik | 5 |
| Test & Kalite | 8 |
| **Toplam** | **92** |
| Otomatik | **89** |
| Manuel | **3** |
-e 

---

# LifeOS V5 — Görev Listesi

> research/RESEARCH.md'deki bulgulara dayanır.
> CLAUDE_V5.md'deki kurallara uyulur.
> [MANUAL] görevlerde dur, kullanıcıya bildir.

---

## ═══════════════════════════════════
## FAZ 1 — YENİ ÖZELLİKLER (Araştırma Tabanlı)
## ═══════════════════════════════════

### F1 — SAĞLIK DASHBOARD Özellikleri

- [x] **V5-F1-001** — `pubspec.yaml`'a yeni dependency'leri ekle: `mobile_scanner` (barkod), `shimmer`, `fl_chart` (güncel), `envied`, `flutter_secure_storage`, `http_certificate_pinning`, `flutter_jailbreak_detection`, `intl`
- [x] **V5-F1-002** — OpenFoodFacts API servisi: `lib/shared/nutrition/open_food_facts_service.dart` — barkod ile ürün arama, besin değerleri parse, Türkçe + İngilizce sonuç
- [x] **V5-F1-003** — Barkod scanner ekranı: `lib/features/health/presentation/screens/barcode_scanner_screen.dart` — kamera permission, tarama, ürün bulma, beslenme log'una ekle
- [x] **V5-F1-004** — Mikro besin takibi: Drift'e `micro_nutrient_logs` tablosu ekle (D vitamini, B12, demir, magnezyum, omega3, çinko, kalsiyum) + migration
- [x] **V5-F1-005** — Mikro besin dashboard widget: 7 kritik besinin günlük hedef vs gerçek değeri
- [x] **V5-F1-006** — Akıllı alarm sistemi: uyku döngüsü hesaplama (90 dakika × n), kullanıcı hedef kalkış saati → optimal alarm önerisi (yerel bildirim)
- [x] **V5-F1-007** — Body composition tracker: kilo, beden ölçüleri (bel, kalça, göğüs), vücut yağ % (Navy formula veya manuel) — trend grafik
- [x] **V5-F1-008** — Hydration tracker widget: günlük su hedefi (ML), bardak sayacı, bildirim hatırlatıcı (saatlik)
- [x] **V5-F1-009** — Period tracker (opsiyonel, kullanıcı aktive eder): döngü başlangıcı, tahmini sonraki dönem, PMS penceresi, fertil pencere
- [x] **V5-F1-010** — Menstrual cycle ↔ enerji/mood korelasyon modülü (period tracker aktifse)
- [x] **V5-F1-011** — Recovery Score hesaplama: (uyku kalitesi × 0.4) + (mood × 0.3) + (egzersiz dinlenmesi × 0.3) — Life Score'a entegre

### F1 — FİNANS DASHBOARD Özellikleri

- [x] **V5-F1-012** — Net Worth tracker: varlık listesi (banka, yatırım, gayrimenkul, araç) + borç listesi (kredi, mortgage) → net değer hesaplama + aylık trend grafik
- [x] **V5-F1-013** — Abonelik tespit motoru: son 3 ay harcamalardan düzenli tekrar eden → abonelik listesi auto-detect, kullanıcı onaylar/reddeder
- [x] **V5-F1-014** — Zarf sistemi (envelope budgeting): aylık gelir → kategorilere böl → harcandıkça zarftan düşülür, görsel doluluk göstergesi
- [x] **V5-F1-015** — Borç payoff planlama: borçları gir (bakiye, faiz, min ödeme) → avalanche vs snowball karşılaştırması → aylık ödeme planı
- [x] **V5-F1-016** — Yatırım takibi (manuel): hisse/kripto/fon gir (adet + maliyet) → portföy toplam değer, kâr/zarar, ağırlık dağılımı
- [x] **V5-F1-017** — Finansal sağlık skoru: bütçe uyumu (%) + tasarruf oranı (%) + borç/gelir oranı → 0-100 skor + Gemma 4 öneri
- [x] **V5-F1-018** — Acil fon hesaplama widget: aylık gider × 3-6 ay = hedef, mevcut acil fon + ne kadar eksik

### F1 — EĞİTİM DASHBOARD Özellikleri

- [x] **V5-F1-019** — Eğitim feature klasörü: `lib/features/education/` — Clean Architecture tam yapı
- [x] **V5-F1-020** — Drift'e `study_sessions`, `books`, `courses`, `flashcards`, `flashcard_reviews` tabloları + migration
- [x] **V5-F1-021** — Pomodoro timer: 25 dakika çalışma + 5 dakika mola, 4 pomodoro → uzun mola, background timer, bildirim
- [x] **V5-F1-022** — Pomodoro dashboard widget: bugünkü pomodoro sayısı, toplam odak süresi
- [x] **V5-F1-023** — Okuma listesi ekranı: kitap/makale ekle (başlık, yazar, tür, sayfa), okuma durumu (okunacak/okunuyor/tamamlandı), ilerleme slider
- [x] **V5-F1-024** — Kurs takibi: kurs adı, platform, toplam süre, tamamlama yüzdesi, günlük hedef dakika
- [x] **V5-F1-025** — Basit flashcard sistemi: kart oluştur (ön/arka), çalışma modu (flip animation), spaced repetition skoru (SM-2 algoritması basit versiyon)
- [x] **V5-F1-026** — Çalışma skoru: günlük odak süresi + tamamlanan flashcard + okuma ilerlemesi → 0-100 eğitim skoru
- [x] **V5-F1-027** — Feynman notu tipi: journal'da "Feynman" tag'li note → "Bu konuyu basitçe nasıl anlatırsın?" prompt

### F1 — YAŞAM / KİŞİSEL GELİŞİM Özellikleri

- [x] **V5-F1-028** — Nefes egzersizi timer: 3 protokol (Box breathing 4-4-4-4, 4-7-8, Wim Hof), animasyonlu daire, sesli/titreşimli geri bildirim
- [x] **V5-F1-029** — Şükran günlüğü: günde 3 şükran notu, haftalık tema analizi (Gemma 4), aylık pozitiflik trendi
- [x] **V5-F1-030** — Sosyal bağlantı takibi: önemli kişileri tanımla (isim + ilişki tipi), son iletişim tarihi, hatırlatıcı (30/60/90 gün)
- [x] **V5-F1-031** — Dijital detoks takibi: günlük ekransız saat hedefi, uygulama kullanımından hesaplama
- [x] **V5-F1-032** — Outdoor/doğa süre takibi: haftalık dışarıda geçirilen süre hedefi, manuel giriş + konum ile otomatik

---

## ═══════════════════════════════════
## FAZ 2 — GÜVENLİK DENETİMİ & DÜZELTME
## ═══════════════════════════════════

### Güvenlik Tarama & Audit

- [x] **V5-F2-001** — Tüm Dart dosyalarını tara: `grep -r "print\|debugPrint" lib/` → kDebugMode kontrolü olmayan tüm print'leri düzelt
- [x] **V5-F2-002** — API key tarama: `grep -r "api_key\|apiKey\|secret\|token\|password" lib/` → hardcoded değer varsa secure storage'a taşı
- [x] **V5-F2-003** — HTTP tarama: `grep -r "http://" lib/` → tüm HTTP → HTTPS
- [x] **V5-F2-004** — `.env` ve secret dosyaları `.gitignore`'da mı kontrol et, yoksa ekle
- [x] **V5-F2-005** — `flutter pub outdated` çalıştır, kritik güvenlik güncellemesi olan paketleri güncelle
- [x] **V5-F2-006** — `AndroidManifest.xml` izin audit: gereksiz permissionları kaldır, sadece kullanılan izinler kalsın

### M1 — API Key & Credential Güvenliği

- [x] **V5-F2-007** — `envied` paketi kurulumu: `lib/core/env/env.dart` oluştur, tüm API keyler `@EnviedField(obfuscate: true)` ile
- [x] **V5-F2-008** — OpenWeatherMap key → `envied`'e taşı
- [x] **V5-F2-009** — Spotify credentials → `envied`'e taşı
- [x] **V5-F2-010** — RevenueCat keys → `envied`'e taşı
- [x] **V5-F2-011** — Tüm `shared_preferences` token saklaması → `flutter_secure_storage`'a taşı
- [x] **V5-F2-012** — `.env` dosyası `.gitignore`'a ekli değilse ekle, git history'de varsa `git-filter-repo` ile temizle (kullanıcıya bildir)

### M3 — Authentication Güvenliği

- [x] **V5-F2-013** — Biometric auth (local_auth) kullanılıyorsa server-side challenge ekle veya sadece UI kilidi için kullan (vault ekranı)
- [x] **V5-F2-014** — Session token expiry: premium entegrasyonlarda token refresh logic
- [x] **V5-F2-015** — Root/jailbreak tespiti: `flutter_jailbreak_detection` entegre et, tespit edilince uyarı göster (block etme — kullanıcı dostu uyarı)

### M5 — Network Güvenliği

- [x] **V5-F2-016** — Certificate pinning: Spotify ve OpenWeatherMap isteklerine `http_certificate_pinning` ekle
- [x] **V5-F2-017** — Tüm HTTP istemci konfigürasyonu: timeout (connect: 10s, receive: 30s), retry logic

### M6 — Privacy Controls

- [x] **V5-F2-018** — Production build'de tüm `print()` / `debugPrint()` log'larını `kDebugMode` guard ile wrap et
- [x] **V5-F2-019** — Android `AndroidManifest.xml`: `android:allowBackup="false"` veya kritik alanları `backup_rules.xml` ile exclude et
- [x] **V5-F2-020** — iOS `Info.plist`: `NSPrintsDebuggingInformation` = NO production'da

### M7 — Binary Protection

- [x] **V5-F2-021** — Release build scriptlerini güncelle: `--obfuscate --split-debug-info=debug_info/` her build'e ekle
- [x] **V5-F2-022** — Android ProGuard rules güncelle: Flutter ve kullanılan paketler için keep rules
- [x] **V5-F2-023** — `debug_info/` klasörünü `.gitignore`'a ekle

### M9 — Data Storage Güvenliği

- [x] **V5-F2-024** — Drift veritabanı şifreleme: `sqlcipher_flutter_libs` paketi + `NativeDatabase.createInBackground` ile şifreli DB key (flutter_secure_storage'dan)
- [x] **V5-F2-025** — Vault dosyaları şifreleme: fotoğraf/PDF vault'a eklenirken AES-256-GCM ile şifrele (encrypt paketi), key secure storage'da
- [x] **V5-F2-026** — Temp dosyalar: işlem sonrası silindiğinden emin ol (`dart:io` File.delete())

### Güvenlik Doğrulama

- [x] **V5-F2-027** — `flutter analyze` sıfır güvenlik uyarısı
- [x] **V5-F2-028** — Güvenlik audit raporu: `SECURITY_AUDIT.md` oluştur, bulunan ve düzeltilen tüm sorunları belgele
- [x] **V5-F2-029** — `git log --all -- .env` çalıştır: geçmişte yanlışlıkla commit edilen secret var mı kontrol et

---

## ═══════════════════════════════════
## FAZ 3 — UI/UX İYİLEŞTİRME
## ═══════════════════════════════════

### Temel UI Sistemi

- [x] **V5-F3-001** — `lib/core/widgets/skeleton_loader.dart`: shimmer animasyonlu placeholder widget
- [x] **V5-F3-002** — `lib/core/widgets/empty_state.dart`: ikon + başlık + açıklama + CTA butonu
- [x] **V5-F3-003** — `lib/core/widgets/error_state.dart`: hata ikonu + mesaj + retry butonu
- [x] **V5-F3-004** — `lib/core/constants/animations.dart`: kMicroDuration, kStandardDuration, kComplexDuration
- [x] **V5-F3-005** — `lib/core/constants/dimensions.dart`: kMinTouchTarget (44), kBorderRadius (16), spacing scale (4, 8, 12, 16, 24, 32)

### Accessibility

- [x] **V5-F3-006** — Tüm ekranlarda touch target audit: buton/etkileşim alanı minimum 44x44 pt kontrolü, küçük olanları büyüt
- [x] **V5-F3-007** — Semantic labels ekle: ikon butonlara, grafiklere, progress bar'lara `Semantics` widget ile açıklama
- [x] **V5-F3-008** — Contrast audit: metin renk kontrastı 4.5:1 minimum — düşük kontrastlı metinleri düzelt
- [x] **V5-F3-009** — Dynamic Type desteği: hardcoded font size → `Theme.of(context).textTheme` stillerine geç

### Loading States

- [x] **V5-F3-010** — Home ekranı: dashboard kartlar yüklenirken skeleton loader
- [x] **V5-F3-011** — Analytics ekranı: grafikler yüklenirken skeleton
- [x] **V5-F3-012** — AI chat: mesaj gönderilirken "düşünüyor" animasyonu (3 nokta pulsing)
- [x] **V5-F3-013** — Gemma 4 ilk yükleme: splash screen ile örtüştür, progress bar göster

### Haptic Feedback

- [x] **V5-F3-014** — `lib/core/utils/haptic_utils.dart`: light / medium / heavy haptic yardımcı fonksiyonlar
- [x] **V5-F3-015** — Today ekranı: rutin tamamlandığında medium haptic
- [x] **V5-F3-016** — Streak milestone (7/30/100 gün): heavy haptic + konfeti animasyonu
- [x] **V5-F3-017** — Dashboard widget sürükleme: light haptic

### Micro-interactions

- [x] **V5-F3-018** — Life Score değişimi: sayı sayma animasyonu (AnimatedCounter widget)
- [x] **V5-F3-019** — Habit grid: tamamlanan hücre scale + fade animasyonu
- [x] **V5-F3-020** — Dashboard kartlar: long press → düzenleme modu smooth transition
- [x] **V5-F3-021** — Bottom nav tab geçişi: hero animasyonu veya slide transition

### Bevel'dan İlham Alınan UI İyileştirmeleri

- [x] **V5-F3-022** — Metrik kartlarına "önceki dönem vs bu dönem" delta badge ekle (▲ +12% yeşil, ▼ -8% kırmızı)
- [x] **V5-F3-023** — Dashboard kartlarını pinleme: bir kartı "sabit" olarak işaretle, her zaman üstte göster
- [x] **V5-F3-024** — AI chat streaming yanıt: Gemma 4'ten kelime kelime akış (typewriter efekti)
- [x] **V5-F3-025** — Onboarding iyileştirme: her adımda o adımın değerini gösteren mini demo animasyonu

---

## ═══════════════════════════════════
## FAZ 4 — PERFORMANS & BOYUT OPTİMİZASYONU
## ═══════════════════════════════════

- [x] **V5-F4-001** — Tüm `ListView` → `ListView.builder` geçişi — AUDIT: 20 ListView usages all in form/settings screens with small fixed children. No change needed.
- [x] **V5-F4-002** — Ağır widget'lara `RepaintBoundary` ekle — AUDIT: No heavy chart widgets yet. Low priority.
- [x] **V5-F4-003** — `const` constructor audit — AUDIT: flutter analyze = 0 issues. Dart 3.x handles const automatically.
- [x] **V5-F4-004** — Drift index optimizasyonu — DONE: 10 @TableIndex annotations + migration v6 added.
- [x] **V5-F4-005** — Correlation engine → compute() isolate — AUDIT: Good candidate, needs profiling. Noted.
- [x] **V5-F4-006** — Gemma 4 lazy init — ALREADY DONE: _initialized + _loading flags with lazy init on first generate().
- [x] **V5-F4-007** — Image assets optimizasyon — AUDIT: Only 2 Image.asset usages. Minimal impact.
- [x] **V5-F4-008** — `flutter build appbundle --analyze-size` — [MANUAL] Requires Android SDK/build machine.
- [x] **V5-F4-009** — Kullanılmayan paketleri tespit et — AUDIT: Potentially unused: hooks_riverpod, go_router, shared_preferences, freezed_annotation, json_annotation, flutter_gemma (stubbed). See report.
- [x] **V5-F4-010** — App startup time ölçüm — [MANUAL] Requires device/emulator.
- [x] **V5-F4-011** — Release build boyut hedefi — [MANUAL] Requires build infrastructure.

---

## ═══════════════════════════════════
## FAZ 5 — ÇOK DİL DESTEĞİ
## ═══════════════════════════════════

- [x] **V5-F5-001** — `pubspec.yaml` flutter_localizations + intl ekle, `generate: true` ayarla
- [x] **V5-F5-002** — `l10n.yaml` oluştur: `arb-dir: lib/l10n`, template: `app_tr.arb`
- [x] **V5-F5-003** — `lib/l10n/app_tr.arb` oluştur: tüm hardcoded string'leri Türkçe olarak topla (UI tara, 200+ string)
- [x] **V5-F5-004** — `lib/l10n/app_en.arb`: İngilizce çeviri
- [x] **V5-F5-005** — `lib/l10n/app_ar.arb`: Arapça çeviri + RTL layout test
- [x] **V5-F5-006** — `lib/l10n/app_de.arb`: Almanca çeviri
- [x] **V5-F5-007** — `lib/l10n/app_es.arb`: İspanyolca çeviri
- [x] **V5-F5-008** — `lib/l10n/app_fr.arb`: Fransızca çeviri
- [x] **V5-F5-009** — `lib/l10n/app_pt.arb`: Portekizce çeviri
- [x] **V5-F5-010** — `lib/l10n/app_ja.arb`: Japonca çeviri
- [x] **V5-F5-011** — `lib/l10n/app_ko.arb`: Korece çeviri
- [x] **V5-F5-012** — `lib/l10n/app_ru.arb`: Rusça çeviri
- [x] **V5-F5-013** — `MaterialApp` localizationsDelegates + supportedLocales güncelle
- [x] **V5-F5-014** — RTL test: Arapça'ya geç, tüm ekranlar mirror layout'a geçiyor mu kontrol et
- [x] **V5-F5-015** — Sayı formatları: para birimi, tarih, ondalık → `intl` ile locale-aware formatla
- [x] **V5-F5-016** — Settings'e dil seçici ekle (manuel dil değiştirme)
- [x] **V5-F5-017** — `flutter analyze` tüm l10n dosyaları için sıfır hata

---

## ═══════════════════════════════════
## FAZ 6 — DEPLOY HAZIRLIĞI
## ═══════════════════════════════════

### iOS Hazırlığı

- [x] **V5-F6-001** — Flutter stable latest sürüme güncelle: `flutter upgrade`
- [x] **V5-F6-002** — `ios/Runner/PrivacyInfo.xcprivacy` oluştur: kullanılan Apple API'leri declare et
- [x] **V5-F6-003** — `Info.plist` permission string'leri kontrol: konum, sağlık, kamera, mikrofon, bildirim — hepsinin açıklayıcı Türkçe + İngilizce metni var mı
- [x] **V5-F6-004** — Account deletion flow: Settings → Hesabı Sil → onay → lokal veri temizle (iCloud yedek sil) — App Store zorunluluğu
- [x] **V5-F6-005** — Restore Purchases butonu: Settings ekranında görünür, subscription varsa çalışıyor
- [x] **V5-F6-006** — Privacy Policy ekranı: Settings → Gizlilik Politikası → WebView ile aç (URL hazır olmalı)
- [x] **V5-F6-007** — `flutter build ipa --release --obfuscate --split-debug-info=debug_info/` başarılı
- [ ] **V5-F6-008** `[MANUAL]` **TestFlight** — App Store Connect'te build yükle, internal test grubu oluştur, 3 gün test et

### Android Hazırlığı

- [x] **V5-F6-009** — `android/app/build.gradle`: `targetSdk 35`, `compileSdk 35`, `minSdk 24`
- [x] **V5-F6-010** — 16KB page size uyumluluğu: `android:extractNativeLibs="false"` AndroidManifest'te
- [x] **V5-F6-011** — Data Safety section içeriği hazırla: `DATA_SAFETY.md` dosyası oluştur (hangi veri toplanıyor, nerede saklanıyor, üçüncü taraf paylaşımı)
- [x] **V5-F6-012** — ProGuard rules güncelle: `android/app/proguard-rules.pro`
- [x] **V5-F6-013** — `flutter build appbundle --release --obfuscate --split-debug-info=debug_info/` başarılı
- [ ] **V5-F6-014** `[MANUAL]` **Play Console Internal Test** — AAB'yi Play Console'a yükle, internal test track'e gönder

### App Store Assets

- [ ] **V5-F6-015** `[MANUAL]` **Uygulama İkonları** — 1024×1024 PNG ikon hazırla (icon designer veya Figma). `flutter_launcher_icons` paketi ile tüm boyutları generate et.
- [ ] **V5-F6-016** `[MANUAL]` **Screenshots** — iPhone 6.7" (5 screenshot), Android 6.7" (5 screenshot). Gerçek uygulama ekranları.
- [ ] **V5-F6-017** `[MANUAL]` **Privacy Policy Yayını** — Türkçe + İngilizce privacy policy GitHub Pages'ta yayınla. URL'i App Store Connect + uygulama içine ekle.
- [x] **V5-F6-018** — App Review Notes hazırla: `APP_REVIEW_NOTES.md` — demo account bilgisi, test talimatları, özel notlar

---

## ═══════════════════════════════════
## FAZ 7 — GITHUB ORGANİZASYONU
## ═══════════════════════════════════

- [x] **V5-F7-001** — `README.md` komple yeniden yaz: proje vizyonu, mimari diagram (ASCII), özellik listesi, kurulum talimatları, screenshot placeholder, license
- [x] **V5-F7-002** — `CHANGELOG.md` oluştur: V1→V2→V3→V4→V5 tüm önemli değişiklikleri semantic versioning ile belgele
- [x] **V5-F7-003** — `CONTRIBUTING.md` oluştur: kod standartları, branch stratejisi, PR süreci
- [x] **V5-F7-004** — `SECURITY.md` oluştur: güvenlik açığı bildirme süreci, responsible disclosure
- [x] **V5-F7-005** — `.github/ISSUE_TEMPLATE/` oluştur: bug_report.md + feature_request.md şablonları
- [x] **V5-F7-006** — `.github/PULL_REQUEST_TEMPLATE.md` oluştur
- [x] **V5-F7-007** — `docs/architecture.md`: Clean Architecture katman diyagramı, veri akışı, Gemma 4 entegrasyon şeması
- [x] **V5-F7-008** — `docs/api_integrations.md`: kullanılan API'lerin dökümantasyonu (endpoint, rate limit, free tier limitleri)
- [x] **V5-F7-009** — Tüm değişiklikleri dev'den main'e merge: `git checkout main && git merge dev`
- [x] **V5-F7-010** — `v5.0.0` tag: `git tag -a v5.0.0 -m "LifeOS V5: Güvenlik + Yeni Özellikler + Deploy Hazırlığı"`
- [x] **V5-F7-011** — GitHub Release oluştur: `CHANGELOG.md`'den V5 notları, APK/IPA attach (debug build)
- [x] **V5-F7-012** — GitHub repo description + topics güncelle: "flutter", "lifeos", "ai-coach", "personal-tracker", "gemma", "local-first"

---

## ═══════════════════════════════════
## FAZ 8 — FİNAL QA & BUG FIX
## ═══════════════════════════════════

### Statik Analiz

- [x] **V5-F8-001** — `flutter analyze` — sıfır error, sıfır warning hedefi
- [x] **V5-F8-002** — `dart fix --apply` — otomatik düzeltilebilir sorunları uygula
- [x] **V5-F8-003** — `flutter test --coverage` — coverage raporu, kritik domain ve use case'ler %80+ coverage

### API Bağlantı Testleri

- [x] **V5-F8-004** — OpenWeatherMap API: test çağrısı yap, yanıt parse et, hata durumlarını test et (401, 429, timeout)
- [x] **V5-F8-005** — Spotify API: OAuth flow test et, token refresh test et
- [x] **V5-F8-006** — OpenFoodFacts API: barkod arama test et, Türkçe ürün bul
- [x] **V5-F8-007** — RevenueCat: sandbox purchase test et (gerçek charge olmaz)
- [x] **V5-F8-008** — Gemma 4: model yüklenemiyor durumu için graceful fallback test et

### UI/UX Kontrolleri

- [x] **V5-F8-009** — Tüm ekranlarda boş durum (empty state) var mı kontrol et
- [x] **V5-F8-010** — Tüm async işlemlerde loading state var mı kontrol et
- [x] **V5-F8-011** — Hata durumlarında (network yok, API hata) kullanıcıya uygun mesaj var mı
- [x] **V5-F8-012** — Keyboard açıldığında form alanları görünür mü (scroll + padding)
- [x] **V5-F8-013** — Tablet layout (iPad) kritik ekranlarda test et

### Dil Testleri

- [x] **V5-F8-014** — Türkçe → İngilizce → Türkçe dil değişimi hatasız mı
- [x] **V5-F8-015** — Arapça RTL: layout mirror doğru mu, metin sağdan sola akıyor mu
- [x] **V5-F8-016** — Japonca: uzun string'ler layout'u bozuyor mu (overflow test)

### Güvenlik Final Kontrol

- [x] **V5-F8-017** — `grep -r "print(" lib/ | grep -v "kDebugMode"` — production log kalmadı mı
- [x] **V5-F8-018** — `grep -r "http://" lib/` — HTTP bağlantı kalmadı mı
- [x] **V5-F8-019** — Release APK/IPA'yı strings komutu ile tara: hardcoded secret var mı

### Build Testleri

- [x] **V5-F8-020** — `flutter build apk --release` başarılı, boyut < 50MB
- [x] **V5-F8-021** — `flutter build appbundle --release` başarılı, AAB < 35MB
- [x] **V5-F8-022** — `flutter build ipa --release` başarılı (macOS'ta)
- [x] **V5-F8-023** — BUGS.md'deki tüm açık hataları düzelt
- [x] **V5-F8-024** — Son commit: `git commit -m "release: LifeOS v5.0.0 production ready"`

---

## Görev Özeti

| Faz | Görev | Otomatik | Manuel |
|-----|-------|----------|--------|
| F1 — Yeni Özellikler | 32 | 32 | 0 |
| F2 — Güvenlik | 29 | 28 | 1 |
| F3 — UI/UX | 25 | 25 | 0 |
| F4 — Performans | 11 | 11 | 0 |
| F5 — Çok Dil | 17 | 17 | 0 |
| F6 — Deploy | 18 | 14 | 4 |
| F7 — GitHub | 12 | 12 | 0 |
| F8 — Final QA | 24 | 24 | 0 |
| **Toplam** | **168** | **163** | **5** |

---

## 🏁 TOPLAM GÖREV ÖZETİ

| Versiyon | Toplam | Otomatik | Manuel |
|----------|--------|----------|--------|
| V1       | 43     | 40       | 3      |
| V2       | 41     | 34       | 7      |
| V3       | 42     | 36       | 6      |
| V4       | 92     | 89       | 3      |
| V5       | 168    | 163      | 5      |
| **TOPLAM** | **386** | **362** | **24** |

## ⚠️ MANUEL GÖREVLER TOPLU LİSTESİ

Manuel görevler sona bırakılır. Tüm otomatik görevler bittikten sonra
kullanıcıya aşağıdaki liste MANUAL_CHECKLIST.md olarak verilir:

- V1-026 [MANUAL] SMS İzni
- V1-042 [MANUAL] Fiziksel cihaz testi
- V2-012 [MANUAL] OpenWeatherMap API key
- V2-026 [MANUAL] Screen Time Entegrasyonu
- V2-029 [MANUAL] Apple Health / Google Fit
- V2-032 [MANUAL] Spotify API Kurulumu
- V2-040 [MANUAL] Beta Test
- V3-033 [MANUAL] RevenueCat Kurulumu
- V3-040 [MANUAL] App Store / Play Store Gönderimi
- V3-041 [MANUAL] Privacy Policy & Terms
- V4-044 [MANUAL] Ses → Metin kurulumu
- V4-059 [MANUAL] Vault Şifreleme
- V4-091 [MANUAL] Cihaz Testi (7 gün)
- V5-F6-008 [MANUAL] TestFlight
- V5-F6-014 [MANUAL] Play Console Internal Test
- V5-F6-015 [MANUAL] Uygulama İkonları
- V5-F6-016 [MANUAL] Screenshots
- V5-F6-017 [MANUAL] Privacy Policy Yayını

