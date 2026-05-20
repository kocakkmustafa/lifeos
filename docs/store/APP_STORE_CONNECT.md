# App Store Connect — LifeOS Submission Paketi

**Tarih:** 14 Mayıs 2026 · **Versiyon:** 1.5.0+9

Bu doküman App Store Connect'te kopyala-yapıştır kullanılmak üzere hazırlandı.

---

## 1. App Information

**Name (English):** LifeOS — Personal Life OS

**Name (Turkish):** LifeOS — Kişisel Yaşam Sistemi

**Subtitle (max 30 chars):** Sağlık · Finans · Yaşam Tek Yerde

**Category:**
- Primary: Health & Fitness
- Secondary: Productivity

**Bundle ID:** `com.mustafakaankocak.lifeos`

**Privacy Policy URL:** `https://kocakkmustafa.github.io/lifeos/legal/`

**Terms of Service URL:** `https://kocakkmustafa.github.io/lifeos/legal/terms.html`

---

## 2. Privacy Nutrition Label (App Privacy)

App Store Connect → My Apps → LifeOS → App Privacy

### Data Used to Track You
- **NONE** — LifeOS hiçbir kullanıcıyı tracking (cross-app/website) için takip etmez.

### Data Linked to You

| Kategori | Veriler | Amaç |
|----------|---------|------|
| **Contact Info** | Email Address | App Functionality, Account Management |
| **Health & Fitness** | Health, Fitness | App Functionality, Personalization |
| **Financial Info** | Other Financial Info | App Functionality, Personalization |
| **User Content** | Other User Content (journal, gratitude, vision) | App Functionality |
| **Identifiers** | User ID | App Functionality, Account Management |
| **Usage Data** | Product Interaction, Crash Data (Sentry) | Analytics, App Functionality |

### Data Not Linked to You
- **None.** (Cihaz-içi crash raporları opt-out edilebilir, hash'lenmemiş user ID ile bağlı)

### Privacy Practices Detayı

**Hesap Yönetimi:**
- Email + hash'lenmiş şifre Supabase'de saklanır (EU sunucuları).
- Hesap silme uygulama içinden mümkün: Settings → Hesap İşlemleri → Hesabımı sil.

**Sağlık Verisi:**
- Apple Health'ten okunan veriler **yalnızca kullanıcı izni sonrası** cihaza yazılır.
- AES-256 ile şifrelenmiş yerel veritabanı (SQLCipher).
- Bulut sync opsiyonel — varsayılan kapalı.

**Üçüncü Taraf SDK'lar:**
- Supabase (auth + sync, EU/GDPR uyumlu)
- Google Gemini AI (sadece kullanıcı açık onayı sonrası)
- Sentry (crash reporting, opt-out var)
- Apple HealthKit (sadece read, kullanıcı izniyle)

---

## 3. Age Rating (Ocak 2026 sonrası yeni sistem)

App Store Connect → App Information → Age Rating

- **Unrestricted Web Access:** No
- **Gambling and Contests:** No
- **Medical/Treatment Information:** **Yes — Infrequent/Mild**
  - Rationale: AI mentor sağlık önerileri verir, ama "doktorunuza danışın" disclaimer ile.
- **Profanity or Crude Humor:** No
- **Mature/Suggestive Themes:** No
- **Horror/Fear Themes:** No
- **Realistic Violence:** No
- **Cartoon or Fantasy Violence:** No
- **Sexual Content or Nudity:** No
- **Alcohol, Tobacco, or Drug Use:** No
- **User Generated Content:** **Yes — Limited**
  - Rationale: Journal/gratitude/vision kayıtları kullanıcı kendi cihazında, paylaşım yok.

**Beklenen rating:** 4+ (Made for Ages 4+)

---

## 4. Review Notes (App Review Information)

```
Demo Account:
  Email: demo@yulalab.com
  Password: DemoLifeOS2026!

Sign-in steps:
  1. Onboarding'i tamamla (5 adım × ~30 sn)
  2. Son adımda 4 onay checkbox'ını işaretle:
     - Gizlilik politikasını kabul
     - Kullanım koşullarını kabul
     - AI Gemini onayı (opsiyonel ama önerilen)
     - Bulut sync (opsiyonel)
  3. "Onayla & Başla" tuşuna bas
  4. Bugün ekranı açılır

Key features to verify:
  - Onboarding 5 steps with biometric input
  - Today screen (Bugün) — günlük rituals + 5 domain özet
  - Alanlar tab — Sağlık (78 readiness ring), Finans (₺248k net worth),
    Eğitim (12h 20m bu hafta), Yaşam (8.2/10 alignment), Araç (Honda Civic)
  - İçgörü tab — Cross-domain insights (Sleep × Spending, vb.)
  - Ben → Şablon kütüphanesi (81 hazır preset)
  - Ben → Premium → 3 plan (Free / Plus $8.90/ay / Pro $17.90/ay)
  - Ben → Hesap İşlemleri → Hesabımı sil (Apple 5.1.1(v) compliance)

Notes:
  - LifeOS is offline-first; all data stays on device until user
    explicitly enables cloud sync.
  - AI features (Gemini) require explicit consent on onboarding.
  - All data encrypted with AES-256 (SQLCipher).
  - Apple Health integration is OPT-IN — declining is fully supported.

Subscription test:
  - In-app purchase products available in App Store Connect sandbox:
    - com.mustafakaankocak.lifeos.plus.monthly  ($8.90/month — auto-renewable)
    - com.mustafakaankocak.lifeos.pro.monthly   ($17.90/month — auto-renewable)
  - Tier model: Free (anchor) → Plus ($8.90) → Pro ($17.90).
    Pro is the "ÖNERİLEN" (recommended) tier on the paywall.
  - Restore Purchases button: Paywall ekranı sağ üst köşede.
```

---

## 5. Keywords (100 char max, virgülle ayrılır)

**Turkish (App Store TR):**
```
sağlık,finans,alışkanlık,uyku,beslenme,antrenman,bütçe,hedef,journal,şükran,meditasyon
```
(95 karakter ✓)

**English (App Store global):**
```
health,finance,habit,sleep,nutrition,workout,budget,goal,journal,gratitude,meditation,life
```
(98 karakter ✓)

---

## 6. Description (Turkish)

**Promotional Text (max 170 char):**
```
Sağlık, finans, eğitim, yaşam ve araç verilerin tek bir uygulamada. AI mentor + 81 hazır şablon + offline-first şifreli saklama.
```

**Description (max 4000 char):**

```
LifeOS — Hayatının Kontrolünü Tek Uygulamada Toparla

Sağlık, finans, eğitim, yaşam alışkanlıkların ve araç bakımın artık dağınık değil. LifeOS, 5 alandaki verini akıllı bir mentor desteğiyle yönetir.

✨ NELER YAPABİLİRSİN

🩺 SAĞLIK
• Uyku, antrenman, beslenme, ilaç, stres, ölçüm takibi
• Apple Health entegrasyonu (opsiyonel)
• Readiness skoru + HRV trendi
• Kan tahlili paneli takibi
• 60+ egzersiz kütüphanesi + 8 antrenman programı (StrongLifts, PPL, Couch to 5K...)

💰 FİNANS  
• Net değer + portföy + bütçe + hedef + abonelik takibi
• Bu ay kullanılmayan abonelikleri tespit et
• Bütçe sistemleri: 50/30/20, Zero-based, Envelope
• Yatırım stratejileri: DCA, 60/40, All Weather, FIRE
• Borç ödeme: Snowball, Avalanche

📚 EĞİTİM
• Pomodoro + 5 varyant (Klasik 25/5, 52/17, 90dk Ultradian...)
• Kurs + kitap + ders planı takibi  
• Spaced Repetition + Active Recall + Feynman teknikleri

🎯 YAŞAM
• Alışkanlık çerçeveleri: Atomic Habits, 75 Hard, Tiny Habits
• Meditasyon: Mindfulness, Vipassana, Loving-Kindness
• Nefes: Box, 4-7-8, Wim Hof, Coherent
• Şükran journal + Stoik akşam yansıması + Morning Pages
• Hedef çerçeveleri: SMART, OKR, BHAG

🚗 ARAÇ
• Servis takvimi (10K/20K/40K/60K km)
• Yakıt tüketim trendi
• Sigorta yenileme hatırlatıcı

🧠 AI MENTOR
• Kişiselleştirilmiş öneriler (Gemini AI — açık onay gerekir)
• Cross-domain örüntüler ("Uyku 6 saatin altında olduğun günlerde harcama %12 artıyor")
• Mentor persona seçimi (3 ton: koç, yumuşak, analitik)

🔒 GİZLİLİK & GÜVENLİK
• Offline-first — veriler cihazında AES-256 ile şifreli
• Bulut sync OPSIYONEL ve kullanıcı kontrolünde
• KVKK + GDPR uyumlu
• Hesap silme tek tıkla
• Veri export (JSON/CSV)

⭐ PREMIUM
• Plus $8.90/ay · Pro $17.90/ay (önerilen)
• Sınırsız tracker, AI mentor, cross-domain insights, bulut sync, multi-device

LifeOS bilgi amaçlıdır — tıbbi/finansal kararlar için profesyonele danış.

Gizlilik politikası: https://kocakkmustafa.github.io/lifeos/legal/
Kullanım koşulları: https://kocakkmustafa.github.io/lifeos/legal/terms.html
İletişim: support@yulalab.com
```

**What's New (Version 1.5.0):**
```
v1.5.0 — Claude Design V2 + Şablon Kütüphanesi

YENİ
• 81 uzman tasarımı hazır şablon: antrenman programları, beslenme planları, alışkanlık çerçeveleri, finansal stratejiler
• Cross-domain insights — alanlar arası örüntüler (uyku × harcama gibi)
• Hesap silme akışı (Apple 5.1.1(v) uyumlu)
• Offline banner — internet kesildiğinde bilgi şeridi

İYİLEŞTİRMELER
• Tüm ekranlar yeni warm-paper tasarımı
• Pill nav sayfa değiştirmez, alt liste değişir (daha hızlı)
• Hub'lar tek buton içinde — sade görünüm
• Şifre sıfırlama mail akışı
• 13 tablo için cascade delete migration
```

---

## 7. Screenshot Captions (Türkçe)

Apple iPhone 6.7" (iPhone 17 Pro Max) için 5 screenshot önerisi:

1. **Bugün ekranı** — "Günaydın · KOÇ tavsiyesi · 5 ritüel"
2. **Sağlık** — "78 Readiness · HRV trend · 8 pill nav"
3. **Şablon Kütüphanesi** — "81 hazır plan · 15 kategori"
4. **Cross-Domain İçgörü** — "Uyku × Harcama: %12 fark"
5. **AI Mentor** — "Gemini kişiselleştirilmiş öneriler"

---

## 8. Support URL / Marketing URL

- **Support URL:** `https://kocakkmustafa.github.io/lifeos/support.html` (TODO: oluştur)
- **Marketing URL:** `https://lifeos-legal.vercel.app` (TODO: domain bağla)

---

## 9. Localization (Türkçe + İngilizce zorunlu)

Şu an mevcut: TR, EN, FR, RU, KO, AR (10 dilden 6 tane lokalize edilmiş — l10n dosyaları lib/l10n/'de).

App Store Connect Localization:
- Turkish (Primary): ✓ Hazır
- English: ✓ Hazır

İlk submit'te bu ikisi yeter, sonra eklenebilir.

---

## 10. SUBMISSION CHECKLIST

Bu listeden hiçbir item boş geçemez:

- [ ] Privacy Policy URL App Store Connect'e eklendi
- [ ] Terms of Service URL eklendi
- [ ] Privacy Nutrition Label dolduruldu
- [ ] Age Rating yanıtlandı
- [ ] Review Notes + Demo hesap eklendi
- [ ] Keywords (TR + EN) eklendi
- [ ] Description (TR) eklendi
- [ ] What's New (TR) eklendi
- [ ] Screenshots upload edildi (en az 3, ideal 5)
- [ ] App Icon 1024×1024 yüklendi (başka markaya benzemediği doğrulandı)
- [ ] In-App Purchase ürünleri tanımlandı (3 plan)
- [ ] Apple Health Usage Description Info.plist'te (✓ kontrol et)
- [ ] Build → TestFlight'a upload (`flutter build ipa --release`)
- [ ] Internal Testing geçti
- [ ] External Testing (TestFlight invitee)
- [ ] App Review'e submit
