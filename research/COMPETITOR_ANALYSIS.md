# LifeOS v5 — Master Automation Blueprint
## Kapsamlı Araştırma, Rakip Analizi, Özellik Haritası & Otomasyon Planı

> **Bu doküman Claude Code'a verilecek tek kapsamlı referans dosyasıdır.**
> **Tüm ajanlar bu dosyayı okuyarak görevlerini sırasıyla yürütecektir.**

---

## 📋 GÖREV SIRASI (Execution Order)

```
PHASE 0: Kod Okuma & Analiz
PHASE 1: Özellik Ekleme (Rakip Analizi Bazlı)
PHASE 2: UI/UX İyileştirmeleri
PHASE 3: Çoklu Dil Desteği (i18n/l10n)
PHASE 4: Güvenlik Denetimi & Sertleştirme
PHASE 5: Kod Temizliği & Optimizasyon
PHASE 6: App Store / Play Store Deploy Hazırlığı
PHASE 7: GitHub Push, README & Dokümantasyon
PHASE 8: Son Test & QA
```

---

# PHASE 0: KOD OKUMA & ANALİZ

## Görev 0.1 — Tüm Kod Tabanını Oku
```bash
# Tüm dosya yapısını listele
find . -type f -name "*.dart" | head -500
find . -type f -name "*.yaml" | head -50

# Proje yapısını analiz et
cat pubspec.yaml
cat lib/main.dart

# Tüm ekranları, widget'ları, servisleri, modelleri listele
find lib/ -type f -name "*.dart" | sort

# Her klasörü oku ve yapıyı anla
# lib/core/, lib/features/, lib/shared/, lib/data/, lib/domain/, lib/presentation/
```

## Görev 0.2 — Mevcut Mimariyi Dokümante Et
- Clean Architecture katmanlarını tespit et (Data, Domain, Presentation)
- Riverpod provider yapılarını listele
- Drift (SQLite) şemalarını oku
- Mevcut dashboard'ları listele: Finance, Health, Education, Life
- API bağlantılarını tespit et
- Navigation yapısını çıkar
- Eksik/kırık importları tespit et

## Görev 0.3 — Mevcut Hataları Tespit Et
```bash
flutter analyze
flutter test
dart fix --dry-run
```

---

# PHASE 1: ÖZELLİK EKLEMELERİ (Rakip Analizi Bazlı)

## ═══════════════════════════════════════════
## 1A. FİNANS DASHBOARD — RAKİP ANALİZİ (10 Rakip)
## ═══════════════════════════════════════════

### Rakipler ve Öne Çıkan Özellikleri

| # | Uygulama | Platform | Fiyat | Öne Çıkan Özellik |
|---|----------|----------|-------|-------------------|
| 1 | **Monarch Money** | iOS/Android/Web | $14.99/ay | AI asistan, net worth tracker, yatırım dashboard, çift/aile paylaşımı, hedef takibi |
| 2 | **YNAB** | iOS/Android/Web | $14.99/ay | Zero-based budgeting, "every dollar has a job" felsefesi, eğitim içerikleri, workshop'lar |
| 3 | **Copilot Money** | iOS | $14.99/ay | Şık arayüz, güzel grafikler, AI kategorilendirme, yatırım + harcama birleşik görünüm |
| 4 | **Quicken Simplifi** | iOS/Android/Web | $5.99/ay | Cash flow projeksiyonu, kişiselleştirilmiş harcama planı, gerçek zamanlı bütçe ayarlama |
| 5 | **PocketGuard** | iOS/Android | $12.99/ay | "Ne kadar harcayabilirsin?" odağı, borç ödeme planı, otomatik tasarruf |
| 6 | **Empower (Personal Capital)** | iOS/Android/Web | Ücretsiz | Yatırım portfolio analizi, retirement planner, net worth, Investment Checkup |
| 7 | **Goodbudget** | iOS/Android/Web | Ücretsiz/Premium | Dijital zarf sistemi, çift paylaşımı, manuel giriş odağı |
| 8 | **Fina** | iOS/Web | Ücretsiz/Premium | 20.000+ banka entegrasyonu, özelleştirilebilir raporlar, AI insight'lar |
| 9 | **Wallet by BudgetBakers** | iOS/Android | Freemium | 3.500 banka, stok takibi, aile paylaşımı, tahmine dayalı uyarılar |
| 10 | **Expensify** | iOS/Android/Web | Freemium | SmartScan fatura okuma, AI kategorilendirme, iş/kişisel ayırma |

### Eklenmesi Gereken Finans Özellikleri

```yaml
finance_features:
  must_have:
    - name: "Cash Flow Projeksiyonu"
      description: "Gelecek 30/60/90 gün nakit akışı tahmini"
      inspiration: "Quicken Simplifi"
      priority: HIGH

    - name: "Net Worth Tracker"
      description: "Tüm varlıklar ve borçlar tek ekranda, zaman serisi grafiği"
      inspiration: "Monarch Money, Empower"
      priority: HIGH

    - name: "Bütçe Kategorileri + AI Öneriler"
      description: "Harcama kategorileri (market, ulaşım, eğlence...), AI ile otomatik kategori önerisi"
      inspiration: "Copilot Money"
      priority: HIGH

    - name: "Hedef Bazlı Tasarruf"
      description: "Tatil, araç, ev gibi hedefler, ilerleme barı, tahmini bitiş tarihi"
      inspiration: "Monarch Money, YNAB"
      priority: HIGH

    - name: "Abonelik Takibi"
      description: "Aktif abonelikleri listele, yıllık maliyet, yenileme uyarısı"
      inspiration: "Monarch Money, Wallet"
      priority: MEDIUM

    - name: "Fatura & Borç Takibi"
      description: "Ödeme tarihleri, gecikme uyarıları, borç ödeme planı (avalanche/snowball)"
      inspiration: "PocketGuard"
      priority: MEDIUM

    - name: "Gelir-Gider Raporu"
      description: "Aylık/haftalık/yıllık raporlar, trend grafikleri, karşılaştırma"
      inspiration: "Copilot Money, Fina"
      priority: HIGH

    - name: "Zarf Bütçeleme Modu"
      description: "Kategorilere sanal zarf atama, sınır belirleme"
      inspiration: "Goodbudget, YNAB"
      priority: LOW

    - name: "Yatırım Dashboard"
      description: "Portfolio dağılımı, günlük/aylık değişim, kâr/zarar"
      inspiration: "Empower, Fina"
      priority: MEDIUM

    - name: "Çoklu Para Birimi"
      description: "USD, EUR, TRY, GBP... otomatik kur dönüşümü"
      inspiration: "Wallet"
      priority: MEDIUM
```

## ═══════════════════════════════════════════
## 1B. SAĞLIK DASHBOARD — RAKİP ANALİZİ (10 Rakip + Bevel)
## ═══════════════════════════════════════════

### Rakipler ve Öne Çıkan Özellikleri

| # | Uygulama | Platform | Fiyat | Öne Çıkan Özellik |
|---|----------|----------|-------|-------------------|
| 1 | **Bevel** ⭐ | iOS (Apple Watch) | Ücretsiz + AI $50-80/yıl | Recovery Score, Strain skoru, AI koç, uyku analizi, stres/enerji bankası, beslenme, kuvvet builder, Oura/Strava entegrasyonu |
| 2 | **MyFitnessPal** | iOS/Android | Freemium | Dev besin veritabanı, barkod okuma, AI fotoğraf loglama, makro takibi |
| 3 | **Strava** | iOS/Android | Freemium | GPS aktivite takibi, sosyal ağ, segment yarışları, route builder |
| 4 | **Fitbit** | iOS/Android | Ücretsiz + Premium | 24/7 sağlık metrikleri, uyku skoru, stres yönetimi, guided programlar |
| 5 | **Apple Health** | iOS | Ücretsiz | Merkezi sağlık verisi hub'ı, tıbbi kayıtlar, trend analizi |
| 6 | **Samsung Health** | Android | Ücretsiz | Kapsamlı sağlık takibi, güzel arayüz, ücretsiz |
| 7 | **Whoop** | iOS/Android | $30/ay (band dahil) | Recovery, Strain, Sleep coach, Journal, performans optimizasyonu |
| 8 | **Cronometer** | iOS/Android/Web | Freemium | Detaylı mikro/makro besin takibi, AI loglama |
| 9 | **Calm** | iOS/Android | $69.99/yıl | Meditasyon, uyku hikayeleri, nefes egzersizleri, stres yönetimi |
| 10 | **Sleep Cycle** | iOS/Android | Freemium | Uyku fazı analizi, akıllı alarm, horlama algılama |
| 11 | **Hevy** | iOS/Android | Freemium | Kuvvet antrenmanı takibi, süperset, ilerleme grafikleri, sosyal |

### Bevel Derinlemesine Analiz (Senin Favorin)

```yaml
bevel_analysis:
  strengths:
    - "Recovery Score: Günlük hazırlık durumu, Apple Watch sensörleri ile"
    - "Strain Score: Antrenman yoğunluğu ölçümü (kalp atış bölgeleri)"
    - "Bevel Intelligence: AI sağlık koçu - sorulara kişiselleştirilmiş cevap"
    - "Energy Bank: Gün içi enerji seviyesi, Garmin Body Battery benzeri"
    - "Strength Builder: Kuvvet antrenmanı takibi, süperset desteği, plaka hesaplama"
    - "Health Monitor: RHR, HRV, solunum hızı, cilt sıcaklığı"
    - "Uyku Analizi: Fazlar, skor, akıllı alarm"
    - "Beslenme Takibi: Kalori, makrolar"
    - "Journal: Alışkanlık loglama (hidrasyon, güneş ışığı, ekran süresi)"
    - "Oura + Strava entegrasyonu"
    - "Dark mode, glassmorphism tasarım"
    - "Ücretsiz temel özellikler, AI premium"

  weaknesses:
    - "Sadece Apple ekosistemi (Watch gerekli)"
    - "Bazı veri senkronizasyon sorunları (3. parti veriler)"
    - "Besin loglama basit (MyFitnessPal kadar derin değil)"
    - "Sosyal özellik yok (arkadaş ekleme isteği var)"
    - "Android desteği yok"

  features_to_adopt:
    - "Recovery Score konsepti → LifeOS'a 'Günlük Hazırlık Skoru' olarak ekle"
    - "Energy Bank → Gün içi enerji seviyesi widget'ı"
    - "AI Sağlık Koçu → Sağlık verilerine dayalı öneriler"
    - "Journal + Metric korelasyonu → Alışkanlık-metrik ilişkisi göster"
    - "Clean glassmorphism dashboard tasarımı"
```

### Eklenmesi Gereken Sağlık Özellikleri

```yaml
health_features:
  must_have:
    - name: "Günlük Hazırlık Skoru (Recovery)"
      description: "Uyku, stres, aktivite verilerine dayalı 0-100 skor"
      inspiration: "Bevel, Whoop"
      priority: HIGH

    - name: "Antrenman Yoğunluk Skoru (Strain)"
      description: "Günlük fiziksel aktivite yükü, kalp atış bölgeleri bazlı"
      inspiration: "Bevel, Whoop"
      priority: HIGH

    - name: "Uyku Takibi & Analizi"
      description: "Uyku süresi, kalite skoru, düzenlilik, öneriler"
      inspiration: "Bevel, Sleep Cycle"
      priority: HIGH

    - name: "Beslenme & Kalori Takibi"
      description: "Yemek loglama, kalori/makro takibi, besin veritabanı"
      inspiration: "MyFitnessPal, Cronometer, Bevel"
      priority: HIGH

    - name: "Su Takibi"
      description: "Günlük su tüketimi, hatırlatıcılar, hedef"
      inspiration: "Samsung Health"
      priority: MEDIUM

    - name: "Adım & Aktivite Sayacı"
      description: "Günlük adım, mesafe, aktif dakika"
      inspiration: "Fitbit, Apple Health"
      priority: HIGH

    - name: "Kuvvet Antrenman Takibi"
      description: "Egzersiz logları, set/tekrar, ağırlık ilerleme grafikleri"
      inspiration: "Bevel Strength Builder, Hevy"
      priority: MEDIUM

    - name: "Mental Sağlık Modülü"
      description: "Ruh hali takibi, nefes egzersizi, stres skoru, meditasyon timer"
      inspiration: "Calm, Bevel"
      priority: MEDIUM

    - name: "Vücut Ölçüleri"
      description: "Kilo, bel, göğüs, kol ölçüleri, vücut yağ yüzdesi, trend"
      inspiration: "MyFitnessPal, Samsung Health"
      priority: MEDIUM

    - name: "Sağlık Metrikleri Dashboard"
      description: "Tek ekranda: uyku, adım, kalori, su, ruh hali, hazırlık skoru"
      inspiration: "Bevel home screen"
      priority: HIGH
```

## ═══════════════════════════════════════════
## 1C. EĞİTİM DASHBOARD — RAKİP ANALİZİ (10 Rakip)
## ═══════════════════════════════════════════

### Rakipler ve Öne Çıkan Özellikleri

| # | Uygulama | Platform | Fiyat | Öne Çıkan Özellik |
|---|----------|----------|-------|-------------------|
| 1 | **Duolingo** | iOS/Android/Web | Freemium | Gamification, streak sistemi, 40+ dil, günlük 5-15 dk |
| 2 | **Khan Academy** | iOS/Android/Web | Ücretsiz | Matematik, fen, ekonomi, kişiselleştirilmiş öğrenme yolu |
| 3 | **Coursera** | iOS/Android/Web | Freemium | Üniversite dersleri, sertifikalar, Harvard/MIT/Stanford |
| 4 | **Blinkist/Headway** | iOS/Android | Premium | Kitap özetleri 15 dk, audio + metin, kişisel gelişim |
| 5 | **Quizlet** | iOS/Android/Web | Freemium | Flashcard'lar, interaktif oyunlar, sınav hazırlığı |
| 6 | **Udemy** | iOS/Android/Web | Kurs bazlı | Her konuda kurslar, video dersler, sertifikalar |
| 7 | **Skillshare** | iOS/Android/Web | Premium | Yaratıcı beceriler, proje bazlı öğrenme |
| 8 | **LinkedIn Learning** | iOS/Android/Web | Premium | Kariyer becerileri, LinkedIn profil entegrasyonu |
| 9 | **Elevate** | iOS/Android | Freemium | Beyin antrenmanı, yazma/konuşma/matematik geliştirme |
| 10 | **MasterClass** | iOS/Android/Web | $10/ay | Uzmanlardan öğrenme, sinematik video dersler |

### Eklenmesi Gereken Eğitim Özellikleri

```yaml
education_features:
  must_have:
    - name: "Günlük Öğrenme Hedefi"
      description: "Günde X dakika öğrenme hedefi, streak sistemi"
      inspiration: "Duolingo"
      priority: HIGH

    - name: "Öğrenme Kaynakları Kütüphanesi"
      description: "Kitap/kurs/podcast listesi, ilerleme takibi, notlar"
      inspiration: "Blinkist, Goodreads"
      priority: HIGH

    - name: "Kişisel Gelişim Planı"
      description: "Beceri haritası, öğrenme yolu, milestone'lar"
      inspiration: "Khan Academy, Coursera"
      priority: MEDIUM

    - name: "Kitap Takibi"
      description: "Okunan/okunacak kitaplar, sayfa ilerlemesi, notlar, puanlama"
      inspiration: "Goodreads"
      priority: HIGH

    - name: "Not Alma & Flashcard"
      description: "Öğrenilen konularda not alma, flashcard oluşturma, tekrar hatırlatma"
      inspiration: "Quizlet, Anki"
      priority: MEDIUM

    - name: "Sertifika & Başarı Takibi"
      description: "Tamamlanan kurslar, sertifikalar, beceri rozetleri"
      inspiration: "Coursera, LinkedIn Learning"
      priority: LOW

    - name: "Podcast & Video Takibi"
      description: "Dinlenen/izlenen içerikler, favori listesi, not ekleme"
      inspiration: "Özel"
      priority: MEDIUM

    - name: "Pomodoro Timer"
      description: "Odaklanma timer'ı, çalışma/mola döngüleri, istatistikler"
      inspiration: "Forest, TickTick"
      priority: MEDIUM

    - name: "Haftalık Öğrenme Raporu"
      description: "Haftada kaç saat öğrenme, hangi konulara odaklanma, trend"
      inspiration: "Duolingo"
      priority: HIGH

    - name: "AI Öğrenme Koçu"
      description: "İlgi alanlarına göre kaynak önerisi, motivasyon mesajları"
      inspiration: "Khan Academy, LifeOS AI"
      priority: MEDIUM
```

## ═══════════════════════════════════════════
## 1D. YAŞAM DASHBOARD — RAKİP ANALİZİ (10 Rakip)
## ═══════════════════════════════════════════

### Rakipler ve Öne Çıkan Özellikleri

| # | Uygulama | Platform | Fiyat | Öne Çıkan Özellik |
|---|----------|----------|-------|-------------------|
| 1 | **Habitify** | iOS/Android/Mac/Web | Freemium | Çapraz platform, gün bölümlerine göre alışkanlık, detaylı analitik |
| 2 | **Streaks** | iOS | $4.99 | 12 alışkanlık limiti, minimalist, Apple Health entegrasyonu |
| 3 | **Habitica** | iOS/Android/Web | Freemium | RPG gamification, sosyal parti sistemi, quest'ler |
| 4 | **TickTick** | iOS/Android/Web | Freemium | Habit + task + pomodoro, Eisenhower matrix, takvim görünümü |
| 5 | **Fabulous** | iOS/Android | Premium | Bilimsel rutin oluşturma, koçluk sistemi, sabah/akşam rutinleri |
| 6 | **Way of Life** | iOS/Android | Freemium | Evet/Hayır takibi, detaylı grafik, CSV export, trigger analizi |
| 7 | **Daylio** | iOS/Android | Freemium | Ruh hali günlüğü + aktivite takibi, güzel grafikler |
| 8 | **Strides** | iOS | Freemium | 4 tip tracker (habit, target, average, milestone), pacing |
| 9 | **Griply** | iOS | Premium | Habit + task + goal, all-in-one yaşam planlama |
| 10 | **Finch** | iOS/Android | Freemium | Self-care, sanal evcil hayvan büyütme, nazik motivasyon |

### Eklenmesi Gereken Yaşam Özellikleri

```yaml
life_features:
  must_have:
    - name: "Alışkanlık Tracker"
      description: "Günlük/haftalık alışkanlık takibi, streak, tamamlanma oranı"
      inspiration: "Habitify, Streaks"
      priority: HIGH

    - name: "Günlük Rutin Builder"
      description: "Sabah/akşam rutini oluşturma, sıralı görevler, zamanlayıcı"
      inspiration: "Fabulous"
      priority: HIGH

    - name: "Ruh Hali Günlüğü"
      description: "Günlük ruh hali + not ekleme, grafik, korelasyon analizi"
      inspiration: "Daylio"
      priority: HIGH

    - name: "Hedef Belirleme & Takip"
      description: "SMART hedefler, milestone'lar, ilerleme çubuğu, tahmini bitiş"
      inspiration: "Strides, GoalsOnTrack"
      priority: HIGH

    - name: "Günlük Journaling"
      description: "Serbest metin günlüğü, prompt önerileri, fotoğraf ekleme"
      inspiration: "Day One, Daylio"
      priority: MEDIUM

    - name: "Haftalık/Aylık Review"
      description: "Otomatik haftalık özet, başarılar, iyileştirilecek alanlar"
      inspiration: "Bevel, Notion"
      priority: HIGH

    - name: "Gamification Sistemi"
      description: "XP, seviye, rozetler, streak ödülleri, avatar"
      inspiration: "Habitica, Duolingo"
      priority: MEDIUM

    - name: "Hatırlatıcı & Bildirimler"
      description: "Akıllı hatırlatıcılar, bağlamsal bildirimler, rahatsız etmeyen mod"
      inspiration: "HabitMinder"
      priority: HIGH

    - name: "Günlük Özet Dashboard"
      description: "Bugünün görevi, alışkanlıklar, ruh hali, hatırlatmalar tek ekranda"
      inspiration: "Bevel, Griply"
      priority: HIGH

    - name: "Yaşam Alanları Dengesi"
      description: "İş/sağlık/sosyal/kişisel gelişim dengesi spider chart"
      inspiration: "Fabulous, Özel"
      priority: MEDIUM
```

## ═══════════════════════════════════════════
## 1E. ORTAK ÖZELLİKLER (Tüm Dashboard'lar)
## ═══════════════════════════════════════════

```yaml
common_features:
  ai_coach:
    - name: "AI Yaşam Koçu"
      description: "Tüm verileri analiz ederek kişiselleştirilmiş öneriler sunan AI"
      implementation: "Gemini/GPT API ile, kullanıcı verilerini context olarak gönder"
      priority: HIGH

  data_visualization:
    - name: "Trend Grafikleri"
      description: "Tüm metriklerde 7/30/90/365 gün trend grafikleri"
      priority: HIGH

    - name: "Korelasyon Analizi"
      description: "Uyku-verimlilik, egzersiz-ruh hali gibi cross-metric korelasyonlar"
      priority: MEDIUM

  social:
    - name: "Arkadaş/Partner Paylaşımı"
      description: "Seçili metrikleri partner ile paylaşma, ortak hedefler"
      priority: LOW

  export:
    - name: "Veri Dışa Aktarma"
      description: "CSV, PDF rapor olarak veri export"
      priority: MEDIUM

  widgets:
    - name: "Ana Ekran Widget'ları"
      description: "iOS/Android widget'ları — bugünün özeti, adım, kalori"
      priority: MEDIUM

  onboarding:
    - name: "Akıllı Onboarding"
      description: "İlk kurulumda hedef belirleme, ilgi alanları, kişiselleştirme"
      priority: HIGH

  dark_mode:
    - name: "Karanlık Mod"
      description: "Sistem ayarına göre otomatik, manuel geçiş"
      priority: HIGH

  offline:
    - name: "Çevrimdışı Çalışma"
      description: "Tüm temel özellikler internet olmadan çalışmalı"
      priority: HIGH
```

### Implementasyon Talimatları
```
Her özellik için:
1. lib/features/{dashboard}/{feature}/ klasörü oluştur
2. data/ → model, repository implementation
3. domain/ → entity, repository interface, use case
4. presentation/ → widget, screen, controller/provider
5. Test dosyası oluştur
6. Route'u navigation'a ekle
7. Dashboard'a widget/kart olarak ekle
```

---

# PHASE 2: UI/UX İYİLEŞTİRMELERİ

## 2026 Mobil Tasarım Prensipleri

```yaml
design_principles:
  layout:
    - "Thumb-friendly layout: Tüm ana aksiyonlar ekranın alt 2/3'ünde"
    - "Bottom sheet mimarisi: Ayarlar, filtreler, detaylar bottom sheet'te"
    - "Bottom navigation bar: Ana 4 dashboard + AI koç"
    - "Tek sütun, dikey scroll, kart bazlı layout"
    - "Dashboard'da max 5-6 kart (initial view)"
    - "Pull-to-refresh tüm listelerde"

  visual:
    - "Glassmorphism: Sadece overlay ve geçici kartlarda, restraint ile"
    - "Dark mode: OLED dostu, first-class citizen, inverted afterthought değil"
    - "Renk: Her dashboard'a semantik renk (Finans=yeşil, Sağlık=kırmızı, Eğitim=mavi, Yaşam=mor)"
    - "Tipografi: Temiz, okunaklı, max 2 font family"
    - "İkonlar: Lucide veya SF Symbols tarzı, tutarlı stil"
    - "Beyaz alan: Yoğun değil, hava veren layout"
    - "Animasyonlar: Subtle, functional micro-interactions"

  navigation:
    - "Gestures + visible cues: Swipe destekle ama buton da göster"
    - "Predictable, consistent, max 3 tap derinlik"
    - "Tab bar + contextual FAB (ana aksiyon her ekranda)"
    - "Breadcrumb/geri butonu her zaman görünür"

  data_display:
    - "Progressive disclosure: Önce özet, sonra detay"
    - "Sparkline/mini chart kartlarda, tam grafik detay ekranında"
    - "Renk kodlu metrikler: Yeşil=iyi, sarı=dikkat, kırmızı=kötü"
    - "Sayılar büyük, etiketler küçük"
    - "Grafik türleri: Line (trend), Bar (karşılaştırma), Donut (dağılım)"

  accessibility:
    - "Min tap target: 44x44pt"
    - "Contrast ratio: Min 4.5:1"
    - "Screen reader desteği (Semantics widget)"
    - "Dinamik font boyutu desteği"
    - "Renk körü dostu paletler"

  performance:
    - "Lazy loading tüm listelerde"
    - "Skeleton shimmer loading states"
    - "Optimistic UI updates"
    - "Image caching"
    - "60fps hedef, jank yok"
```

### Dashboard Ana Ekran Yapısı (Bevel İlhamı)

```
┌─────────────────────────┐
│  LifeOS    📅  🔔  ⚙️    │  ← App Bar (minimal)
├─────────────────────────┤
│  Günaydın, Kaan! 👋      │  ← Kişiselleştirilmiş karşılama
│  Bugünün skoru: 78/100   │  ← Overall wellness score
├─────────────────────────┤
│  ┌─────┐ ┌─────┐        │
│  │ 💰  │ │ ❤️  │        │  ← Quick stat cards (2x2 grid)
│  │₺2.4K│ │ 8.2K│        │
│  │kalan │ │adım │        │
│  └─────┘ └─────┘        │
│  ┌─────┐ ┌─────┐        │
│  │ 📚  │ │ ✅  │        │
│  │45dk │ │ 5/8 │        │
│  │öğrn │ │ task│        │
│  └─────┘ └─────┘        │
├─────────────────────────┤
│  AI Koç Önerisi:         │  ← AI suggestion card
│  "Bugün 30dk yürüyüş..."│
├─────────────────────────┤
│  Alışkanlıklar  ───►     │  ← Habit progress strip
│  ○ ● ● ○ ● ○ ● ○       │
├─────────────────────────┤
│ 💰  ❤️  📚  🏠  🤖      │  ← Bottom Nav
│ Fin Sağ Eğt Yaş  AI     │
└─────────────────────────┘
```

---

# PHASE 3: ÇOKLU DİL DESTEĞİ (i18n / l10n)

```yaml
localization:
  implementation:
    - "flutter_localizations ve intl paketlerini ekle"
    - "l10n.yaml dosyası oluştur"
    - "lib/l10n/ klasöründe .arb dosyaları"
    - "MaterialApp'te localizationsDelegates ve supportedLocales ekle"

  supported_languages:
    - "tr - Türkçe (varsayılan)"
    - "en - English"
    - "de - Deutsch"
    - "fr - Français"
    - "es - Español"
    - "ar - العربية (RTL)"
    - "pt - Português"
    - "ru - Русский"
    - "ja - 日本語"
    - "zh - 中文"
    - "ko - 한국어"
    - "hi - हिन्दी"

  steps:
    1: "pubspec.yaml'a flutter_localizations ve intl ekle"
    2: "l10n.yaml oluştur: arb-dir, template-arb-file, output-localization-file"
    3: "lib/l10n/app_tr.arb → tüm string'ler"
    4: "lib/l10n/app_en.arb → İngilizce çeviriler"
    5: "Diğer diller için .arb dosyaları"
    6: "flutter gen-l10n çalıştır"
    7: "Tüm hardcoded string'leri AppLocalizations.of(context)! ile değiştir"
    8: "Tarih/saat formatlarını locale'e göre ayarla"
    9: "Sayı formatlarını locale'e göre ayarla (1,000.00 vs 1.000,00)"
    10: "RTL desteği (Arapça) için Directionality kontrol et"
```

---

# PHASE 4: GÜVENLİK DENETİMİ & SERTLEŞTİRME

## 4.1 — Hacker Gözünden Güvenlik Denetimi

```yaml
security_audit:
  owasp_mobile_top_10:
    M1_improper_credential_usage:
      check:
        - "Hardcoded API key var mı? (grep -r 'api_key\|apiKey\|API_KEY\|secret' lib/)"
        - "Shared preferences'ta şifre/token düz metin mi?"
        - "HTTP (HTTPS değil) endpoint var mı?"
        - ".env dosyası .gitignore'da mı?"
      fix:
        - "flutter_secure_storage kullan (KeyChain/KeyStore)"
        - "API key'leri .env'den oku, dart-define ile build'e ekle"
        - "Tüm endpoint'ler HTTPS olmalı"
        - "Hiçbir secret source code'da bulunmamalı"

    M2_supply_chain:
      check:
        - "flutter pub outdated çalıştır"
        - "Deprecated/unmaintained paketler var mı?"
        - "Paket publisher'ları verified mi?"
      fix:
        - "Tüm paketleri güncel stable'a yükselt"
        - "pubspec.lock'u commit et"
        - "Bilinen açığı olan paketleri değiştir"

    M3_insecure_auth:
      check:
        - "Biometric doğrulama sadece client-side mı?"
        - "Token expiration ve refresh mekanizması var mı?"
        - "Şifre politikası (min uzunluk, karmaşıklık) var mı?"
      fix:
        - "local_auth + server-side doğrulama"
        - "JWT refresh token mekanizması"
        - "Minimum 8 karakter, büyük/küçük harf, rakam"

    M4_insufficient_io_validation:
      check:
        - "Kullanıcı input'ları sanitize ediliyor mu?"
        - "SQL injection riski var mı (Drift raw query)?"
        - "XSS riski var mı (WebView kullanılıyorsa)?"
      fix:
        - "Tüm input'larda validation"
        - "Parameterized queries (Drift zaten yapıyor ama kontrol et)"
        - "WebView'da JavaScript kısıtla"

    M5_insecure_communication:
      check:
        - "SSL pinning uygulanmış mı?"
        - "Sertifika doğrulaması atlanmış mı (badCertificateCallback)?"
      fix:
        - "SSL pinning ekle (dio_http2_adapter veya custom)"
        - "badCertificateCallback'i production'da devre dışı bırak"

    M6_privacy:
      check:
        - "Gereksiz permission isteniyor mu?"
        - "Log'larda kişisel veri yazılıyor mu?"
        - "Analytics'e PII gönderiliyor mu?"
      fix:
        - "Minimum permission prensibi"
        - "Production'da debugPrint kapatma"
        - "PII hash'leme veya anonimleştirme"

    M7_insufficient_binary_protection:
      check:
        - "Obfuscation açık mı?"
        - "Root/jailbreak detection var mı?"
      fix:
        - "flutter build --obfuscate --split-debug-info"
        - "freeRASP veya flutter_jailbreak_detection ekle"

  additional_security:
    data_at_rest:
      - "SQLite (Drift) veritabanı şifrelemesi: sqlcipher_flutter_libs"
      - "Hassas dosyaları application support directory'de tut"
      - "Auto backup'tan hassas dosyaları hariç tut"

    data_in_transit:
      - "Tüm API çağrıları HTTPS"
      - "Certificate pinning"
      - "Request/response encryption (hassas veriler için)"

    app_integrity:
      - "Code obfuscation"
      - "Tamper detection"
      - "Debug mode detection (production'da)"
      - "Emulator detection (opsiyonel)"

    session_management:
      - "Auto logout (inaktivite sonrası)"
      - "Secure token storage"
      - "Session invalidation on password change"

    screenshot_protection:
      - "Hassas ekranlarda screenshot engelleme (Android FLAG_SECURE)"
      - "iOS: applicationWillResignActive'da ekranı gizle"
```

## 4.2 — Güvenlik Implementasyon Adımları

```bash
# 1. Bağımlılık güvenlik taraması
flutter pub outdated
dart pub audit  # varsa

# 2. Statik analiz
flutter analyze --fatal-infos --fatal-warnings

# 3. Hardcoded secret taraması
grep -rn "api_key\|apiKey\|secret\|password\|token" lib/ --include="*.dart"
grep -rn "http://" lib/ --include="*.dart"  # HTTP endpoint'leri bul

# 4. Permission kontrolü
# Android: android/app/src/main/AndroidManifest.xml
# iOS: ios/Runner/Info.plist

# 5. ProGuard kuralları (Android)
# android/app/proguard-rules.pro

# 6. Güvenli paketler ekle
# pubspec.yaml:
#   flutter_secure_storage: ^9.0.0
#   flutter_jailbreak_detection: ^1.0.0
#   freerasp: ^6.0.0  # veya güncel versiyon
```

---

# PHASE 5: KOD TEMİZLİĞİ & OPTİMİZASYON

```yaml
code_cleanup:
  steps:
    1_remove_dead_code:
      - "Kullanılmayan import'ları kaldır: dart fix --apply"
      - "Kullanılmayan dosyaları tespit et ve sil"
      - "TODO/FIXME/HACK yorumlarını çöz veya issue'ya çevir"
      - "Commented-out code'u sil"

    2_naming_conventions:
      - "Dart convention: camelCase variables, PascalCase classes"
      - "Dosya isimleri: snake_case.dart"
      - "Tutarlı prefix/suffix: Screen, Widget, Provider, Repository, Model"

    3_architecture_cleanup:
      - "Her feature kendi klasöründe (feature-first)"
      - "Barrel exports: her klasöre index.dart"
      - "Circular dependency'leri kır"
      - "Provider scope'larını kontrol et"

    4_performance:
      - "const constructor'lar ekle (mümkün olan her yere)"
      - "ListView.builder (ListView değil) kullan"
      - "RepaintBoundary stratejik noktalarda"
      - "Image boyutlarını optimize et"
      - "Gereksiz rebuild'leri önle (select, where gerekli)"
      - "Drift query optimizasyonu (index'ler)"

    5_error_handling:
      - "Try-catch tüm API çağrılarında"
      - "ErrorWidget.builder özelleştir"
      - "Crashlytics/Sentry entegrasyonu"
      - "Kullanıcı dostu hata mesajları (teknik detay değil)"

    6_app_size_optimization:
      - "flutter build --split-debug-info --obfuscate"
      - "Kullanılmayan asset'leri sil"
      - "Image compression (pubspec'te asset boyutları)"
      - "Tree shaking aktif (varsayılan)"
      - "Deferred loading (lazy import) büyük modüller için"
```

---

# PHASE 6: APP STORE / PLAY STORE DEPLOY HAZIRLIĞI

## 6.1 — Google Play Store (Android)

```yaml
play_store:
  prerequisites:
    - "Google Play Developer Account ($25 tek seferlik)"
    - "Privacy Policy URL (hosted)"
    - "App icon: 512x512px PNG, şeffaf arka plan yok"
    - "Feature graphic: 1024x500px"
    - "Screenshots: min 2, önerilen 4-8 (1080x1920 veya 1080x2160)"
    - "Short description: max 80 karakter"
    - "Full description: max 4000 karakter"

  technical_requirements_2026:
    - "targetSdkVersion: 35 (Android 15)"
    - "compileSdkVersion: 35"
    - "Android App Bundle (AAB) formatı — APK kabul edilmez"
    - "Play App Signing aktif"
    - "64-bit desteği (arm64-v8a)"
    - "Data Safety beyanı doldurulacak"
    - "Permissions Declaration Form (hassas izinler için)"
    - "Play Integrity API entegrasyonu"

  build_commands:
    - "flutter build appbundle --release --obfuscate --split-debug-info=build/symbols"
    - "Output: build/app/outputs/bundle/release/app-release.aab"

  keystore:
    - "keytool -genkey -v -keystore lifeos-upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload"
    - "android/key.properties dosyası oluştur"
    - "Keystore'u GÜVENLİ YEDEKLE — kaybedersen app güncellenemez"

  rejection_prevention:
    - "Privacy policy URL zorunlu"
    - "Açıklama uygulamanın gerçek özelliklerini yansıtmalı"
    - "İzinler açıklanmalı (neden kamera, konum, vb.)"
    - "Crash olmadan çalışmalı (Android 7+ test et)"
    - "Store listing eksiksiz olmalı"
    - "Marka ihlali olmamalı"
```

## 6.2 — Apple App Store (iOS)

```yaml
app_store:
  prerequisites:
    - "Apple Developer Program ($99/yıl)"
    - "Mac + Xcode gerekli"
    - "Provisioning profile ve certificates"
    - "App Store Connect hesabı"

  technical_requirements_2026:
    - "iOS/iPadOS 26 SDK ile build (Nisan 2026 sonrası)"
    - "64-bit mimari zorunlu"
    - "iPad desteği (Universal app önerili)"
    - "Privacy manifest (PrivacyInfo.xcprivacy)"
    - "App Privacy Labels (veri toplama beyanı)"
    - "Demo hesap (giriş gerektiren uygulamalar için)"

  build_commands:
    - "flutter build ipa --release --obfuscate --split-debug-info=build/symbols"
    - "Xcode'dan Archive → Validate → Distribute"

  review_guidelines:
    safety:
      - "Kullanıcı verileri güvenli, privacy policy gerekli"
      - "Çocuk güvenliği (COPPA uyumluluğu gerekirse)"
    performance:
      - "Crash yok, tam fonksiyonel, beta/placeholder değil"
      - "Yükleme süreleri makul"
    design:
      - "Apple Human Interface Guidelines'a uygun"
      - "İkon, splash screen, UI tutarlılığı"
    legal:
      - "GDPR/CCPA uyumluluğu"
      - "In-app purchase Apple IAP üzerinden"
      - "Apple %15-30 komisyon"

  common_rejection_reasons:
    - "Bug/crash"
    - "Eksik privacy policy"
    - "Eksik demo hesap bilgisi"
    - "Misleading açıklama"
    - "UI guideline ihlali"
```

## 6.3 — Ortak Deploy Hazırlıkları

```yaml
deploy_common:
  ci_cd:
    - "GitHub Actions veya Codemagic ile otomatik build"
    - "Fastlane ile otomatik sign + upload"
    - "Shorebird ile OTA güncellemeler (opsiyonel)"
    - "Semantic versioning: major.minor.patch"

  privacy:
    - "Privacy Policy sayfası (web)"
    - "Terms of Service sayfası (web)"
    - "GDPR uyumluluğu: veri silme isteği desteği"
    - "CCPA uyumluluğu"
    - "Data Safety / App Privacy Labels eksiksiz"

  assets:
    - "App icon tüm boyutlar (adaptive icon Android, app icon set iOS)"
    - "Splash screen"
    - "Store screenshots (her dil için ayrı set ideal)"
    - "Promotional video (opsiyonel ama önerilir)"
```

---

# PHASE 7: GITHUB & DOKÜMANTASYON

```yaml
github:
  steps:
    1_clean_repo:
      - "Sensitive data kaldır (API key, secret hiçbir commit'te olmamalı)"
      - "git filter-branch veya BFG ile geçmiş commit'lerden secret temizle"
      - ".gitignore güncelle: .env, *.jks, key.properties, *.keystore, build/"

    2_branch_strategy:
      - "main: Production-ready kod"
      - "develop: Aktif geliştirme"
      - "feature/*: Özellik branch'leri"
      - "Tüm değişiklikleri develop → main PR ile merge et"

    3_readme_update:
      content:
        - "Proje açıklaması ve vizyon"
        - "Özellik listesi (4 dashboard)"
        - "Ekran görüntüleri / GIF'ler"
        - "Teknoloji stack'i (Flutter, Riverpod, Drift, Clean Architecture)"
        - "Kurulum adımları"
        - "Mimari diyagram"
        - "Katkıda bulunma rehberi"
        - "Lisans bilgisi"
        - "Desteklenen diller listesi"

    4_additional_docs:
      - "CHANGELOG.md: Versiyon bazlı değişiklik kaydı"
      - "CONTRIBUTING.md: Katkı rehberi"
      - "SECURITY.md: Güvenlik politikası"
      - "LICENSE: Lisans dosyası"
      - ".github/ISSUE_TEMPLATE/: Bug report, feature request şablonları"

    5_commit_and_push:
      - "git add -A"
      - "git commit -m 'v5.0.0: Complete overhaul - features, security, i18n, UI/UX'"
      - "git tag v5.0.0"
      - "git push origin main --tags"
```

---

# PHASE 8: SON TEST & QA

```yaml
final_qa:
  automated_tests:
    - "flutter test — tüm unit testler geçmeli"
    - "flutter analyze — 0 hata, 0 uyarı"
    - "flutter build apk --release — başarılı build"
    - "flutter build ipa --release — başarılı build (Mac'te)"

  manual_tests:
    - "Her dashboard ekranını aç, veri gir, kaydet, geri oku"
    - "Tüm navigation yollarını test et"
    - "Dark mode toggle"
    - "Dil değiştirme"
    - "İnternet kesintisinde offline çalışma"
    - "Büyük veri setinde performans"
    - "Farklı ekran boyutları (küçük telefon, tablet)"

  api_tests:
    - "Tüm API endpoint'leri çalışıyor mu?"
    - "Timeout/error durumları handle ediliyor mu?"
    - "Auth token expire olduğunda refresh çalışıyor mu?"

  security_tests:
    - "flutter pub outdated — güncel paketler"
    - "Hassas veri log'larda görünmüyor"
    - "Release build'de debug bilgisi yok"
    - "API key'ler source code'da yok"

  store_readiness:
    - "Store listing eksiksiz"
    - "Screenshots güncel"
    - "Privacy policy URL erişilebilir"
    - "AAB/IPA dosyası oluşturuluyor"
```

---

# 🤖 CLAUDE CODE OTOMASYON TALİMATLARI

## Agent Yönlendirme

```
AJAN-1 (Araştırmacı): Bu dosyayı oku, mevcut kodu analiz et
AJAN-2 (Feature Developer): Phase 1'deki tüm özellikleri sırayla implement et
AJAN-3 (UI/UX Designer): Phase 2'deki tasarım prensiplerini uygula
AJAN-4 (i18n Specialist): Phase 3'teki dil desteğini ekle
AJAN-5 (Security Auditor): Phase 4'teki güvenlik denetimini yap
AJAN-6 (Code Cleaner): Phase 5'teki temizliği yap
AJAN-7 (DevOps): Phase 6'daki deploy hazırlığını yap
AJAN-8 (Documentation): Phase 7'deki GitHub işlemlerini yap
AJAN-9 (QA): Phase 8'deki testleri çalıştır
```

## Kritik Kurallar

```
1. HER PHASE'İ SIRASI İLE YAP — Atlamadan
2. Her adımda ÖNCE mevcut kodu oku, yapıyı anla
3. Clean Architecture koru: Data → Domain → Presentation
4. Her özellik için TEST yaz
5. Her commit açıklayıcı mesaj içermeli
6. API key/secret ASLA source code'da olmamalı
7. Her dashboard bağımsız çalışmalı
8. Offline-first: Tüm temel özellikler internetsiz çalışmalı
9. Performance: 60fps, <2s ekran yükleme
10. Erişilebilirlik: Her widget Semantics ile sarılı
```

## Tahmini Özellik Sayısı

```
Finans Dashboard: 10 yeni özellik
Sağlık Dashboard: 10 yeni özellik
Eğitim Dashboard: 10 yeni özellik
Yaşam Dashboard: 10 yeni özellik
Ortak Özellikler: 10 yeni özellik
Dil Desteği: 12 dil
Güvenlik: 20+ kontrol noktası
UI/UX: Tüm ekranlar yeniden tasarım
─────────────────────────────
TOPLAM: ~50+ yeni özellik, 12 dil, tam güvenlik, deploy-ready
```

---

## 📌 SONUÇ

Bu otomasyon dosyası şunları kapsar:

1. ✅ **4 Dashboard için 10'ar Rakip Analizi** (40 rakip toplam + Bevel özel analiz)
2. ✅ **Her rakibin öne çıkan özellikleri, fiyatlandırması, güçlü/zayıf yönleri**
3. ✅ **50+ yeni özellik önerisi** (kullanıcı ve profesyonel araştırma bazlı)
4. ✅ **2026 UI/UX tasarım prensipleri** (Bevel, Apple, Google, endüstri standartları)
5. ✅ **Dashboard layout wireframe**
6. ✅ **App Store & Play Store 2026 yayınlama koşulları** (Flutter-specific)
7. ✅ **OWASP Mobile Top 10 güvenlik denetimi** (Flutter-specific)
8. ✅ **Kod temizliği & optimizasyon checklist**
9. ✅ **Çoklu dil desteği (12 dil)**
10. ✅ **GitHub repo düzeni & dokümantasyon**
11. ✅ **CI/CD & otomasyon pipeline**
12. ✅ **Son QA & test protokolü**

> **Bu dosyayı Claude Code'a ver. Tüm Phase'leri sırasıyla yürütecektir.**
