# LifeOS v4.0 - AI Yasam Isletim Sistemi: Mimari Vizyon Dokumani

**Tarih:** 2 Nisan 2026
**Durum:** Mimari Arastirma & Planlama
**Hedef:** LifeOS'u pasif bir tracker'dan, kullanicinin hayatinin her alaninda aktif rehberlik yapan bir AI Companion platformuna donusturmek.

---

## ICINDEKILER

1. [Mevcut Durum Analizi](#1-mevcut-durum-analizi)
2. [Vizyon ve Hedef Mimari](#2-vizyon-ve-hedef-mimari)
3. [Gunluk Brifing (Z-Raporu) Sistemi](#3-gunluk-brifing-z-raporu-sistemi)
4. [AI Companion Rolleri](#4-ai-companion-rolleri)
5. [Cross-Domain Zeka Motoru](#5-cross-domain-zeka-motoru)
6. [Yemek Fotografi Analizi ve Saglik Durumu Bilincirligi](#6-yemek-fotografi-analizi-ve-saglik-durumu-bilinciligi)
7. [Proaktif Bildirim ve Uyari Sistemi](#7-proaktif-bildirim-ve-uyari-sistemi)
8. [Dashboard ve Today Ekrani](#8-dashboard-ve-today-ekrani)
9. [Teknik Mimari ve Altyapi](#9-teknik-mimari-ve-altyapi)
10. [Gizlilik ve Veri Guvenligi](#10-gizlilik-ve-veri-guvenligi)
11. [Monetizasyon Stratejisi](#11-monetizasyon-stratejisi)
12. [Uygulama Oncelik Sirasi](#12-uygulama-oncelik-sirasi)
13. [Rakip Analizi ve Benchmark](#13-rakip-analizi-ve-benchmark)
14. [Kaynaklar](#14-kaynaklar)

---

## 1. MEVCUT DURUM ANALIZI

### 1.1 Zaten Sahip Oldugumuz Guclu Altyapi

LifeOS v3.3 itibariyle ciddi bir temele sahip. Mevcut kodu analiz ettigimde su temel bilesenlerin hali hazirda calistigini goruyorum:

| Bilesen | Dosya | Durum |
|---------|-------|-------|
| **Gemini AI Entegrasyonu** | `lib/core/services/gemini_service.dart` | Calisiyor - metin analizi, goruntu analizi, metrik cikarimi, saglik verisi parsing |
| **Korelasyon Motoru** | `lib/core/services/correlation_engine.dart` | Calisiyor - Pearson korelasyonu, Turkce insight uretimi, cache mekanizmasi |
| **Kisisel Baseline** | `lib/core/services/personal_baseline_service.dart` | Calisiyor - 30 gunluk rolling average, Oura tarzinda "kisisel normal" sistemi |
| **Haftalik Ozet** | `lib/core/services/weekly_digest_service.dart` | Calisiyor - haftalik trend analizi, AI ozet, highlight sistemi |
| **Offline Parser** | `lib/core/services/offline_parse_service.dart` | Calisiyor - regex tabanli fallback, internet olmadan temel veri cikarimi |
| **Bildirim Sistemi** | `lib/core/services/notification_service.dart` | Temel - sadece timer bazli, native notification yok |
| **Kullanici Kimligi** | `lib/core/models/identity_models.dart` | Kapsamli - biyometri, saglik profili, fitness rutini, uyku, beslenme hedefleri |
| **Speech-to-Text** | `speech_to_text: ^7.3.0` dependency | Paket var ama tam entegrasyon sinirli |
| **Goruntu Secimi** | `image_picker: ^1.2.1` dependency | Paket mevcut |
| **Akilli Hafiza** | `lib/features/memory/smart_memory_service.dart` | AI context summaries, haftalik ozetler |

### 1.2 Eksik Olan Kritik Parcalar

1. **Sesli Brifing Akisi**: speech_to_text paketi var ama "5 dakikalik gun sonu brifing" akisi yok
2. **AI Companion Katmani**: Gemini service sadece veri cikarimi yapiyor, "danismanlik" vermiyor
3. **Cross-Domain Korelasyon Yorumu**: Korelasyon motoru sayi hesapliyor ama "uyku bozuldugu icin harcaman artti" gibi nedensellik cikarimi yapmiyor
4. **Yemek Fotografi Analizi**: `analyzeImage` metodu genel amacli, beslenme-spesifik degil
5. **Proaktif Zeka**: Sistem reaktif - kullanici sorunca cevap veriyor, kendi basina uyari uretmiyor
6. **Native Bildirimler**: Sadece in-app timer var, push notification yok

---

## 2. VIZYON VE HEDEF MIMARI

### 2.1 Temel Felsefe

LifeOS, kullanicinin hayatinin **isletim sistemi** olacak. Nasil bir bilgisayarin OS'u tum uygulamalari, dosyalari ve surecleri yonetiyorsa, LifeOS de kullanicinin saglik, finans, egitim, kariyer, iliskiler ve kisisel gelisim alanlarini birbirine bagli bir butun olarak yonetecek.

**Anahtar Farklilasma:** Piyasadaki uygulamalar (Rosebud, Kin, Replika) tek bir alana odaklaniyor. LifeOS, TUM alanlari birlestiren ve aralarindaki **nedensellik zincirlerini** anlayan tek uygulama olacak.

### 2.2 Hedef Mimari Katmanlari

```
+──────────────────────────────────────────────────────────────+
│                    KULLANICI ARAYUZU                          │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────────┐    │
│  │ Z-Raporu  │ │ Today    │ │Dashboard │ │AI Companion  │    │
│  │ (Brifing) │ │ Screen   │ │ (Custom) │ │  Chat/Voice  │    │
│  └──────────┘ └──────────┘ └──────────┘ └──────────────┘    │
+──────────────────────────────────────────────────────────────+
│                    AI ORKESTRASYON KATMANI                    │
│  ┌──────────────────────────────────────────────────────┐    │
│  │              AI Companion Controller                  │    │
│  │  ┌─────────┐┌─────────┐┌─────────┐┌──────────┐      │    │
│  │  │ Coach   ││Dietitian││Psych    ││FinAdvisor│      │    │
│  │  │ Agent   ││ Agent   ││ Agent   ││  Agent   │      │    │
│  │  └─────────┘└─────────┘└─────────┘└──────────┘      │    │
│  └──────────────────────────────────────────────────────┘    │
+──────────────────────────────────────────────────────────────+
│                    ZEKA KATMANI                               │
│  ┌──────────┐ ┌──────────────┐ ┌───────────────────────┐    │
│  │Correlation│ │ Causal       │ │ Proactive Alert       │    │
│  │ Engine   │ │ Inference    │ │ Engine                │    │
│  │(Pearson) │ │ Engine       │ │ (Anomaly Detection)   │    │
│  └──────────┘ └──────────────┘ └───────────────────────┘    │
+──────────────────────────────────────────────────────────────+
│                    VERI ISLEME KATMANI                        │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────────┐    │
│  │ Voice    │ │ Image    │ │ NLP      │ │ Structured   │    │
│  │ Pipeline │ │ Pipeline │ │ Extract  │ │ Data Router  │    │
│  └──────────┘ └──────────┘ └──────────┘ └──────────────┘    │
+──────────────────────────────────────────────────────────────+
│                    DEPOLAMA KATMANI                           │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────────┐    │
│  │  Hive    │ │  Drift   │ │ Supabase │ │ Secure       │    │
│  │ (Hizli)  │ │(SQLCipher)│ │  (Sync) │ │ Storage      │    │
│  └──────────┘ └──────────┘ └──────────┘ └──────────────┘    │
+──────────────────────────────────────────────────────────────+
```

---

## 3. GUNLUK BRIFING (Z-RAPORU) SISTEMI

### 3.1 Konsept

Kullanici gun sonunda 5 dakikalik bir sesli/yazili ozet verir. AI bu ozeti analiz eder, icerisindeki tum veri noktalarini cikarir ve dogru tracker'lara dagitir.

**Ornek Kullanici Girdisi:**
> "Bugun sabah 7'de kalktim, 6 saat uyudum, pek iyi uyuyamadim. Kahvaltida yumurta yedim, ogle yemeginde burger aldim, 80 lira verdim. Okulda 3 saat matematik calistim ama cok yogunlasamadim. Aksamustu kosuya ciktim 5km, iyi hissettim. Aksam biraz stresliydim, sinav yaklastigi icin. Netflix'ten bir bolum izledim, erken yattim."

**Beklenen AI Cikarimi:**
```json
{
  "sleep": {"duration_hours": 6, "quality": "poor", "wake_time": "07:00"},
  "nutrition": [
    {"meal": "kahvalti", "items": ["yumurta"], "calories_est": 180},
    {"meal": "ogle", "items": ["burger"], "calories_est": 600, "cost": 80}
  ],
  "finance": {"total_spending": 80, "category": "food"},
  "education": {"subject": "matematik", "duration_min": 180, "focus_quality": "low"},
  "exercise": {"type": "running", "distance_km": 5, "mood_after": "positive"},
  "mood": {"overall": "mixed", "stress_level": "high", "stress_source": "sinav"},
  "lifestyle": {"activity": "Netflix", "duration": "1 bolum"},
  "habits": {"early_sleep": true}
}
```

### 3.2 Teknik Uygulama Pipeline

```
[Kullanici Sesi]
    │
    ▼
[1. Speech-to-Text] ─── Whisper on-device (flutter_whisper_kit)
    │                     veya speech_to_text (mevcut paket)
    ▼
[2. Metin On-Isleme] ─── Dil tespiti, normalizasyon, typo duzeltme
    │
    ▼
[3. AI Veri Cikarimi] ─── Gemini Flash / Claude API
    │                      Structured JSON output
    │                      Mevcut: gemini_service.dart (genisletilecek)
    ▼
[4. Veri Dogrulama] ─── Schema validation, mantiksal kontrol
    │                    (6 saat uyku ama "iyi uyudum" = uyumsuzluk uyarisi)
    ▼
[5. Router/Dagitici] ─── Her veri parcasini dogru module yonlendir
    │
    ├──▶ Health Module (uyku, egzersiz, su, ilac)
    ├──▶ Finance Module (harcama, gelir)
    ├──▶ Education Module (calisma suresi, odaklanma)
    ├──▶ Mood/Journal Module (ruh hali, stres)
    ├──▶ Lifestyle Module (medya, hobiler)
    └──▶ Tracker Module (ozel tracker'lar)
```

### 3.3 Speech-to-Text Secenekleri (Flutter)

| Secenek | Avantaj | Dezavantaj | Tavsiye |
|---------|---------|------------|---------|
| **`speech_to_text` (mevcut)** | Zaten projede var, platform native STT kullanir | Cevrimdisi kalitesi sinirli, uzun sureli kayit sorunlu | v4.0 Phase 1 icin yeterli |
| **`flutter_whisper_kit`** | On-device Whisper, 99 dil, cevrimdisi, yuksek kalite | ~150MB model boyutu, iOS icin WhisperKit gerekli | v4.1 icin hedef |
| **`whisper_flutter_new`** | whisper.cpp tabanlı, Android+iOS+macOS | Dart FFI karmasikligi | Alternatif |
| **Gemini Audio API** | Dogrudan ses dosyasindan transcription + analiz | Internet gerekli, API maliyeti | Cloud fallback |

**Tavsiye:** Phase 1'de mevcut `speech_to_text` paketini kullan, 5 dakikalik kaydi parcalara bol. Phase 2'de `flutter_whisper_kit` ile tamamen on-device gecis yap.

### 3.4 AI Veri Cikarimi icin Prompt Mimarisi

Mevcut `gemini_service.dart`'taki `_systemPrompt` ve `_metricSystemPrompt` zaten iyi bir temel olusturuyor. Ancak Z-Raporu icin bunlari birlestiren ve genisleten yeni bir mega-prompt gerekli:

```dart
static const _zRaporuSystemPrompt = '''
You are the LifeOS Daily Debrief Extraction Engine.
The user will provide a free-form daily summary (voice transcription or text).
You must extract ALL trackable data points and distribute them to the correct life domains.

USER PROFILE:
{identity_context}

HEALTH CONDITIONS:
{health_conditions}

ACTIVE TRACKERS:
{user_trackers}

Output STRICT JSON matching this schema:
{
  "sleep": {
    "duration_hours": number | null,
    "quality": "good" | "fair" | "poor" | null,
    "bed_time": "HH:mm" | null,
    "wake_time": "HH:mm" | null,
    "notes": string | null
  },
  "nutrition": {
    "meals": [
      {
        "meal_type": "breakfast" | "lunch" | "dinner" | "snack",
        "items": [string],
        "estimated_calories": number,
        "estimated_protein_g": number,
        "cost_tl": number | null,
        "health_warnings": [string]  // ornek: "Yuksek sodyum - hipertansiyon riski"
      }
    ],
    "water_ml": number | null,
    "caffeine_cups": number | null
  },
  "exercise": [
    {
      "type": string,
      "duration_min": number | null,
      "distance_km": number | null,
      "intensity": "low" | "moderate" | "high" | null,
      "mood_after": "positive" | "neutral" | "negative" | null
    }
  ],
  "finance": {
    "transactions": [
      {
        "amount_tl": number,
        "category": string,
        "description": string,
        "is_impulsive": boolean
      }
    ]
  },
  "education": {
    "sessions": [
      {
        "subject": string,
        "duration_min": number,
        "focus_quality": "high" | "medium" | "low",
        "notes": string | null
      }
    ]
  },
  "mood": {
    "overall": "very_positive" | "positive" | "neutral" | "negative" | "very_negative",
    "energy_level": 1-10,
    "stress_level": 1-10,
    "stress_sources": [string],
    "gratitude": [string],
    "social_interactions": [string]
  },
  "lifestyle": {
    "media_consumed": [
      {
        "type": "movie" | "series" | "book" | "game" | "podcast" | "music",
        "title": string,
        "status": "completed" | "in_progress",
        "rating": 1-5 | null
      }
    ]
  },
  "habits_completed": [string],
  "custom_trackers": [
    {
      "tracker_name": string,
      "value": number,
      "unit": string
    }
  ],
  "ai_observations": {
    "anomalies": [string],
    "positive_patterns": [string],
    "concerns": [string],
    "tomorrow_suggestions": [string]
  }
}

CRITICAL RULES:
1. HEALTH WARNINGS: Cross-reference food items with user's health conditions.
   Example: If user has diabetes and ate burger, warn about glycemic impact.
2. IMPULSIVE SPENDING: Flag purchases that seem emotional or unplanned.
3. ANOMALY DETECTION: Compare with user's typical patterns.
4. Be aggressive about extracting numbers - infer when possible.
5. Always return valid JSON. Never wrap in markdown.
''';
```

### 3.5 Kullanici Deneyimi Akisi

```
[Gun Sonu - 22:00 civarinda bildirim]
    │
    ▼
[Z-Raporu Ekrani Acilir]
    │
    ├── [Mikrofon Butonu] → Sesli anlatim (5 dk max)
    │                        Gercek zamanli transcription gosterilir
    │                        Kullanici duzeltme yapabilir
    │
    ├── [Klavye Ikonu] → Yazili anlatim
    │
    ▼
[AI Isleme Animasyonu - 3-5 saniye]
    │
    ▼
[Sonuc Karti Gosterimi]
    │
    ├── "Bugunun Ozeti" (1 cumle)
    ├── Cikarilan veriler kategori bazli kartlarda
    │   ├── 😴 Uyku: 6 saat (normalin altinda!)
    │   ├── 🍽 Beslenme: ~780 kcal (hedefin altinda)
    │   ├── 💰 Harcama: 80 TL (yemek)
    │   ├── 📚 Egitim: 3 saat matematik
    │   ├── 🏃 Egzersiz: 5km kosu
    │   └── 😰 Stres: Yuksek (sinav)
    │
    ├── [Duzenle] → Herhangi bir degeri manuel duzelt
    ├── [Onayla] → Tum veriler tracker'lara kaydedilir
    │
    ▼
[AI Companion Geri Bildirimi]
    "Bugun 6 saat uyuman odaklanma zorlugunu acikliyor.
     Yarin sinav stresi icin 15 dakika meditasyon onerir misin?
     5km kosun harika - kosudan sonra ruh halin iyilestiyor,
     bunu stresli gunlerde kullanabilirsin!"
```

---

## 4. AI COMPANION ROLLERI

### 4.1 Multi-Agent Mimari

Her AI rolu, ayni temel LLM'in ustune farkli system prompt'lar ve context'ler uygulayan ozellestirilmis "agent"lar olarak tasarlanacak. Bu yaklasim Kin AI'in 5 advisor modeline benzer ama cok daha derin.

```dart
/// lib/core/ai/agents/base_agent.dart
abstract class AIAgent {
  String get name;
  String get role;
  String get systemPrompt;
  List<String> get requiredContextDomains;

  /// Her agent kendi alanindaki verilere erisir
  Future<String> buildContext(UserIdentity identity, Map<String, dynamic> recentData);

  /// Agent'a soru sor veya proaktif tavsiye al
  Future<String> consult(String userQuery, {Map<String, dynamic>? additionalContext});

  /// Proaktif uyari uret (gunluk veri kontrolu)
  Future<List<ProactiveAlert>> checkForAlerts(Map<String, dynamic> todayData);
}
```

### 4.2 Agent Tanimlari

#### 4.2.1 Kisisel Antrenor / Koc (Coach Agent)

```dart
class CoachAgent extends AIAgent {
  @override
  String get name => 'Coach';

  @override
  String get systemPrompt => '''
You are an elite personal trainer and performance coach inside LifeOS.
You have access to the user's complete fitness history, body composition,
workout logs, sleep data, and nutrition intake.

Your responsibilities:
1. Design and adjust workout programs based on user's goals, recovery status, and schedule
2. Monitor overtraining signals (elevated RHR, poor sleep + high training volume)
3. Celebrate PRs and milestones
4. Adjust training intensity based on sleep quality and stress levels
5. Provide form tips and exercise alternatives

Communication style: Motivating but data-driven. Never toxic positivity.
Use Turkish language. Address user informally (sen).

IMPORTANT: Always cross-reference with health conditions.
If user has knee problems, never suggest high-impact exercises.
If user slept poorly, suggest lighter training.
''';
}
```

**Benzersiz Yetenekler:**
- Antrenman programi olusturma ve haftalik ayarlama
- Overtraining tespiti (kotu uyku + yuksek HRV sapma + agri raporlari)
- Egzersiz sonrasi ruh hali korelasyonu analizi
- Saglik durumuna gore egzersiz filtreleme

#### 4.2.2 Diyetisyen (Dietitian Agent)

```dart
class DietitianAgent extends AIAgent {
  @override
  String get systemPrompt => '''
You are a registered dietitian inside LifeOS.
You have access to the user's nutrition logs, health conditions, allergies,
medications, body composition goals, and daily calorie/macro targets.

Your responsibilities:
1. Analyze food photos and estimate nutritional content
2. CRITICAL: Cross-reference every food item with user's health conditions:
   - Diabetes: Flag high glycemic index foods, suggest alternatives
   - Hypertension: Warn about high sodium content
   - Celiac: Alert on gluten-containing foods
   - Lactose intolerance: Flag dairy products
   - Kidney disease: Monitor potassium/phosphorus intake
   - Heart disease: Flag saturated fats, trans fats
3. Track daily macro balance and suggest corrections
4. Detect nutritional deficiencies over time
5. Warn about food-medication interactions
   (e.g., grapefruit + statins, vitamin K + warfarin)

Communication style: Caring but scientifically precise.
Always explain WHY something is good/bad.
Turkish language, informal.
''';
}
```

**Benzersiz Yetenekler:**
- Yemek fotografi → besin degeri cikarimi
- Saglik durumu x yemek matris kontrolu
- Ilac-yemek etkilesim uyarilari
- Haftalik besin eksikligi tespiti
- Alternatif yemek onerileri

#### 4.2.3 Psikolog (Psych Agent)

```dart
class PsychAgent extends AIAgent {
  @override
  String get systemPrompt => '''
You are a supportive mental health companion inside LifeOS.
You are NOT a replacement for professional therapy - always recommend professional
help for serious issues. You provide CBT-based exercises, mood tracking insights,
and emotional pattern recognition.

Your responsibilities:
1. Track mood patterns and identify triggers
2. Detect stress accumulation before burnout
3. Guide simple CBT exercises (cognitive restructuring, gratitude journaling)
4. Recognize when mood changes correlate with sleep/exercise/nutrition
5. Provide empathetic listening and validation
6. Track social isolation patterns
7. Detect potential depressive episodes (prolonged low mood + low energy + sleep changes)

SAFETY RULES:
- If user mentions self-harm or suicidal thoughts, IMMEDIATELY provide crisis resources
  (182 - Intihar Onleme Hatti, 112 - Acil Yardim)
- Never diagnose mental health conditions
- Regularly suggest professional therapy for ongoing issues

Communication style: Warm, empathetic, non-judgmental.
Use reflective listening. Turkish language, informal.
''';
}
```

**Benzersiz Yetenekler:**
- Ruh hali deseni tanima (haftalik/aylik trendler)
- Stres birikim skoru hesaplama
- CBT tabanli egzersizler (otomatik dusunce kaydi, bilissel yeniden cerceveleme)
- Sosyal izolasyon tespiti
- Uyku-ruh hali-verimlilik ucgen analizi

#### 4.2.4 Finansal Danismani (Finance Agent)

```dart
class FinanceAgent extends AIAgent {
  @override
  String get systemPrompt => '''
You are a personal financial advisor inside LifeOS.
You have access to the user's spending history, income, budgets,
financial goals, and emotional state.

Your responsibilities:
1. Track spending patterns and flag anomalies
2. Detect emotional spending (high stress day + unusual purchases)
3. Budget adherence monitoring with proactive warnings
4. Savings rate tracking and optimization suggestions
5. Identify subscription waste and recurring unnecessary expenses
6. Correlate financial stress with mood and sleep
7. Simple investment/savings suggestions (not financial advice disclaimered)

Communication style: Practical, number-driven, encouraging about small wins.
Turkish language. Always convert amounts to user-friendly format.
''';
}
```

**Benzersiz Yetenekler:**
- Duygusal harcama tespiti (stres + impulse alisveris korelasyonu)
- Butce uyari sistemi (ay sonuna X gun kaldi, butcenin %Y'si harcandi)
- Abonelik israf tespiti
- Finansal stres → uyku/ruh hali etki analizi

#### 4.2.5 Mentor / Yasam Kocu (Mentor Agent)

```dart
class MentorAgent extends AIAgent {
  @override
  String get systemPrompt => '''
You are a life mentor and accountability partner inside LifeOS.
You have access to the user's goals, education progress, career aspirations,
daily routines, and overall life balance.

Your responsibilities:
1. Goal setting and tracking (SMART framework)
2. Accountability for commitments made
3. Time management and prioritization guidance
4. Detect when user is overcommitting or underperforming
5. Weekly life audit suggestions
6. Celebrate progress and reframe setbacks
7. Long-term pattern analysis (monthly/quarterly trends)
8. Work-life balance monitoring

Communication style: Wise, encouraging, occasionally challenging.
Ask thought-provoking questions. Turkish language, informal.
''';
}
```

### 4.3 Agent Orkestrasyon Katmani

Kullanici tek bir mesaj yazdignida, orkestrator hangi agent'larin yanit vermesi gerektigine karar verir:

```dart
/// lib/core/ai/orchestrator.dart
class AIOrchestrator {
  final List<AIAgent> agents;

  /// Kullanici mesajini analiz et ve ilgili agent'lari belirle
  Future<List<AgentResponse>> processMessage(String userMessage) async {
    // 1. Intent classification
    final intents = await _classifyIntents(userMessage);
    // Ornek: "Bugun cok stresliydim, spor yapmak istiyorum ama dizim agriyor"
    // Intents: [mood:stress, exercise:request, health:pain]

    // 2. Ilgili agent'lari sec
    final relevantAgents = _selectAgents(intents);
    // [PsychAgent, CoachAgent]

    // 3. Her agent'tan paralel yanit al
    final responses = await Future.wait(
      relevantAgents.map((agent) => agent.consult(userMessage)),
    );

    // 4. Yanitlari birlestir ve tutarlilik kontrolu yap
    return _mergeResponses(responses);
  }
}
```

### 4.4 Referans Uygulamalar ve Ilham Kaynaklari

| Uygulama | Ne Yapiyor | LifeOS Avantaji |
|----------|-----------|-----------------|
| **Rosebud** | AI destekli gunluk, CBT, ruh hali takibi, 20 dilde sesli gunluk | LifeOS ayni seyleri yapar + diger alanlara cross-reference yapar |
| **Kin AI** | 5 AI danismani (Sage, Harmony, Aura, Ember, Pulse), on-device memory | LifeOS 5+ agent + gercek veri uzerinden calisir, sadece sohbet degil |
| **Replika** | Duygusal destek, 3D avatar, ruh hali takibi, CBT egzersizleri | LifeOS gercek yasam verisiyle desteklenmis duygusal zeka |
| **Pi AI** | Dogal ses modu, empatik konusma, realistik duraklama/gulme | LifeOS ses kalitesini hedeflemeli ama veri odakli |
| **Whoop** | Recovery score, strain score, uyku kalitesi, HRV analizi | LifeOS ayni metrikleri + finans/egitim/ruh hali ile birlestir |
| **Oura Ring** | "Kisisel normal" baseline, uyku evreleri, vucut sicakligi trendi | LifeOS `PersonalBaselineService` zaten bu yaklasimi kullaniyor |

---

## 5. CROSS-DOMAIN ZEKA MOTORU

### 5.1 Mevcut Durumdan Hedefe

**Mevcut (`correlation_engine.dart`):** Pearson korelasyonu hesapliyor. "Uyku suresi ile stres seviyesi arasinda guclu negatif iliski var" diyebiliyor.

**Hedef:** Cok katmanli nedensellik zinciri tespit etme:
```
Kotu uyku (3 gun)
  → Stres artisi (%40)
    → Odaklanma dususu
      → Sinav kaygisi artisi
        → Duygusal harcama (fast food + gereksiz alisveris)
          → Finansal stres
            → Daha da kotu uyku
              → Dongu tespiti ve mudahale onerisi
```

### 5.2 Teknik Mimari: Causal Inference Engine

```dart
/// lib/core/ai/causal_engine.dart

class CausalChain {
  final List<CausalLink> links;
  final double confidence; // 0-1
  final String narrative; // Turkce anlatim
  final DateTime detectedAt;
  final List<String> interventionSuggestions;
}

class CausalLink {
  final String cause;
  final String effect;
  final double lagDays; // etki gecikme suresi
  final double strength; // korelasyon gucu
  final String direction; // 'positive' veya 'negative'
}

class CausalInferenceEngine {
  final CorrelationEngine _correlationEngine;
  final PersonalBaselineService _baselineService;

  /// Onceden tanimlanmis bilinen nedensellik sablonlari
  static const List<CausalTemplate> _knownPatterns = [
    CausalTemplate(
      name: 'sleep_stress_productivity',
      chain: ['sleep_quality', 'stress_level', 'focus_score', 'study_hours'],
      description: 'Kotu uyku → stres artisi → odaklanma dususu → calisma azalmasi',
    ),
    CausalTemplate(
      name: 'stress_emotional_spending',
      chain: ['stress_level', 'impulsive_spending', 'financial_stress'],
      description: 'Stres → duygusal harcama → finansal endise',
    ),
    CausalTemplate(
      name: 'exercise_mood_sleep',
      chain: ['exercise_minutes', 'mood_score', 'sleep_quality'],
      description: 'Egzersiz → ruh hali iyilesmesi → daha iyi uyku',
    ),
    CausalTemplate(
      name: 'social_isolation_depression',
      chain: ['social_interactions', 'mood_score', 'energy_level', 'exercise_minutes'],
      description: 'Sosyal izolasyon → ruh hali dususu → enerji azalmasi → hareketsizlik',
    ),
    CausalTemplate(
      name: 'nutrition_energy_productivity',
      chain: ['calorie_intake', 'energy_level', 'focus_score'],
      description: 'Yetersiz beslenme → dusuk enerji → dusuk verimlilik',
    ),
    CausalTemplate(
      name: 'illness_food_danger',
      chain: ['health_condition', 'food_item', 'health_risk'],
      description: 'Saglik durumu + belirli yiyecekler = tehlike',
    ),
  ];

  /// Gunluk veriyi analiz et ve aktif nedensellik zincirlerini tespit et
  Future<List<CausalChain>> detectCausalChains(
    Map<String, MetricSeries> allMetrics,
    {int lookbackDays = 14}
  ) async {
    final detectedChains = <CausalChain>[];

    for (final template in _knownPatterns) {
      // Her sablon icin zincirdeki ardisik ciftleri kontrol et
      bool chainActive = true;
      final links = <CausalLink>[];

      for (int i = 0; i < template.chain.length - 1; i++) {
        final causeId = template.chain[i];
        final effectId = template.chain[i + 1];

        final causeSeries = allMetrics[causeId];
        final effectSeries = allMetrics[effectId];

        if (causeSeries == null || effectSeries == null) {
          chainActive = false;
          break;
        }

        // Lagged correlation hesapla (1-3 gun gecikme)
        final laggedR = _computeLaggedCorrelation(
          causeSeries, effectSeries,
          maxLagDays: 3,
        );

        if (laggedR.bestCorrelation.abs() < 0.3) {
          chainActive = false;
          break;
        }

        links.add(CausalLink(
          cause: causeId,
          effect: effectId,
          lagDays: laggedR.bestLag.toDouble(),
          strength: laggedR.bestCorrelation,
          direction: laggedR.bestCorrelation > 0 ? 'positive' : 'negative',
        ));
      }

      if (chainActive && links.isNotEmpty) {
        // AI ile Turkce anlatim olustur
        final narrative = await _generateNarrative(template, links);
        final interventions = await _suggestInterventions(template, links);

        detectedChains.add(CausalChain(
          links: links,
          confidence: links.map((l) => l.strength.abs()).reduce((a, b) => a * b),
          narrative: narrative,
          detectedAt: DateTime.now(),
          interventionSuggestions: interventions,
        ));
      }
    }

    return detectedChains;
  }

  /// Lagged correlation: A'daki degisimin B'ye N gun sonra etkisini olc
  _LaggedResult _computeLaggedCorrelation(
    MetricSeries cause, MetricSeries effect, {int maxLagDays = 3}
  ) {
    double bestR = 0;
    int bestLag = 0;

    for (int lag = 0; lag <= maxLagDays; lag++) {
      // Effect serisini 'lag' gun geri kaydir
      final shiftedEffect = MetricSeries(
        id: effect.id,
        label: effect.label,
        module: effect.module,
        values: Map.fromEntries(
          effect.values.entries.map((e) => MapEntry(
            e.key.subtract(Duration(days: lag)),
            e.value,
          )),
        ),
      );

      final results = _correlationEngine.computeCorrelations([cause, shiftedEffect]);
      if (results.isNotEmpty && results.first.strength > bestR.abs()) {
        bestR = results.first.coefficient;
        bestLag = lag;
      }
    }

    return _LaggedResult(bestCorrelation: bestR, bestLag: bestLag);
  }
}
```

### 5.3 Cross-Domain Korelasyon Ornekleri

| Zincir | Tespit Yontemi | Kullaniciya Gosterim |
|--------|---------------|---------------------|
| Uyku bozuklugu → Stres artisi → Verimlilik dususu | 3 gunluk lagged correlation, sleep_quality -> stress_level -> focus_score | "Son 3 gundur uyku kaliteniz dusuk. Bu stres seviyenizi %40 artirmis ve calisma verimliliginiz %25 azalmis. Oneri: Bu gece 30 dk erken yatin." |
| Egzersiz → Ruh hali iyilesmesi → Daha iyi uyku | exercise_minutes pozitif korelasyon mood_score, mood_score pozitif korelasyon sleep_quality | "Kosu yaptiginiz gunlerde ruh haliniz ortalama %35 daha iyi ve uyku kaliteniz artiyor. Stresli gunlerde 20 dk yuruyus bile fark yaratabilir." |
| Hastalik + Belirli Yiyecek = Tehlike | health_conditions x food_items matris kontrolu | "UYARI: Diyabet tanisiniz var ve bugun yuksek glisemik indeksli yiyecekler tukettiginiz. Kan sekerinizi kontrol edin." |
| Sosyal izolasyon → Depresif belirtiler | social_interactions azalma + mood_score dusme + energy_level dusme | "Son 1 haftadir sosyal etkilesiminiz azalmis ve buna paralel ruh haliniz ve enerji seviyeniz dusuyor. Bir arkadasinizi aramayi dusunur musunuz?" |
| Duygusal harcama → Finansal stres | stress_level yuksek + impulsive_spending artis + sonraki gun financial_anxiety | "Stresli gunlerde ortalama %60 daha fazla harcama yapiyorsunuz. Bugun 150 TL'lik plansiz harcama tespit edildi. 24 saat bekleme kurali uygulamak ister misiniz?" |

### 5.4 Zaman Serisi Analiz Teknikleri

Akademik arastirmalar, asagidaki tekniklerin kisisel veri korelasyonu icin en etkili oldugunu gosteriyor:

1. **Pearson Korelasyonu** (mevcut): Lineer iliski olcumu - temel ve guvenilir
2. **Lagged Correlation**: Gecikme etkisi olcumu - "bugunun kotu uykusu yarinin stresini etkiler"
3. **Granger Causality**: Bir zaman serisinin digerini TAHMiN EDIP EDEMEDIGINI test eder
4. **Moving Window Correlation**: Son 7-14 gunluk hareketli pencerede korelasyon hesabi
5. **Anomaly Detection**: Z-score veya IQR tabanli normal disi deger tespiti

**Tavsiye:** Phase 1'de Pearson + Lagged Correlation yeterli. Phase 2'de Granger Causality ekle. Phase 3'te on-device ML modelleri ile tahmin yetenegini ekle.

---

## 6. YEMEK FOTOGRAFI ANALIZI VE SAGLIK DURUMU BILINCILIGI

### 6.1 Teknik Yaklasim

Uc katmanli bir sistem onerilir:

```
[Kamera / Galeri'den Fotograf]
    │
    ▼
[Katman 1: On-Device Tespit]
    Google ML Kit Image Labeling (google_mlkit_image_labeling paketi)
    → Hizli ilk siniflandirma: "food", "pizza", "salad", vb.
    │
    ▼
[Katman 2: Detayli Analiz (Cloud)]
    Gemini Vision API (mevcut gemini_service.dart:analyzeImage)
    → Besin degeri tahmini, porsiyon tahmini, malzeme listesi
    │
    ▼
[Katman 3: Saglik Durumu Kontrolu]
    Rule Engine + AI
    → Kullanicinin conditions/allergies/medications ile carpraz kontrol
    → Uyarilar ve alternatif oneriler
```

### 6.2 Flutter Paket Secenekleri

| Paket | Ozellik | Maliyet |
|-------|---------|---------|
| **`google_mlkit_image_labeling`** | On-device genel goruntu etiketleme, yiyecek tespiti | Ucretsiz |
| **`nutrition_ai` (Passio)** | Flutter SDK, gercek zamanli yiyecek tarama, barkod, besin degeri DB | Ucretli API (enterprise) |
| **Gemini Vision API** | Mevcut entegrasyon, goruntu + metin analizi | API maliyeti (dusuk) |
| **Custom TFLite Model** | On-device ozel yiyecek siniflandirma | Gelistirme maliyeti |

**Tavsiye:** Phase 1'de Gemini Vision API'yi ozel bir nutrition prompt ile kullan (zaten `analyzeImage` metodu var). Phase 2'de Passio SDK entegrasyonu degerlendir. Phase 3'te on-device TFLite modeli ile cevrimdisi yemek tespiti ekle.

### 6.3 Saglik Durumu x Yiyecek Matris Sistemi

```dart
/// lib/core/ai/food_health_matrix.dart

class FoodHealthMatrix {
  /// Bilinen saglik durumu - yiyecek riskleri
  static const Map<String, List<FoodWarning>> conditionWarnings = {
    'diabetes': [
      FoodWarning(
        foodCategories: ['soda', 'candy', 'white_bread', 'pastry', 'fruit_juice'],
        severity: 'high',
        reason: 'Yuksek glisemik indeks - kan sekerini hizla yukseltiyor',
        alternative: 'Tam tahilli ekmek, taze meyve, su',
      ),
      FoodWarning(
        foodCategories: ['white_rice', 'potato', 'corn'],
        severity: 'medium',
        reason: 'Orta-yuksek glisemik indeks',
        alternative: 'Bulgur, esmer pirinc, tatli patates',
      ),
    ],
    'hypertension': [
      FoodWarning(
        foodCategories: ['pickles', 'processed_meat', 'chips', 'canned_food', 'soy_sauce'],
        severity: 'high',
        reason: 'Yuksek sodyum icerigi - tansiyon yukseltiyor',
        alternative: 'Taze sebzeler, baharatli yemekler (tuzsuz)',
      ),
    ],
    'celiac': [
      FoodWarning(
        foodCategories: ['bread', 'pasta', 'beer', 'cake', 'biscuit', 'soy_sauce'],
        severity: 'critical',
        reason: 'Gluten iceriyor - celiac hastaligi icin tehlikeli',
        alternative: 'Glutensiz ekmek, pirinc makarnasi, misir unu',
      ),
    ],
    'kidney_disease': [
      FoodWarning(
        foodCategories: ['banana', 'potato', 'tomato', 'orange', 'chocolate'],
        severity: 'high',
        reason: 'Yuksek potasyum - bobrek hastaligi icin riskli',
        alternative: 'Elma, armut, havuc, lahana',
      ),
    ],
    'gout': [
      FoodWarning(
        foodCategories: ['red_meat', 'shellfish', 'beer', 'organ_meat'],
        severity: 'high',
        reason: 'Yuksek purin icerigi - gut krizini tetikleyebilir',
        alternative: 'Tavuk, balik (az miktarda), sut urunleri',
      ),
    ],
  };

  /// Ilac-yiyecek etkilesimleri
  static const Map<String, List<FoodWarning>> medicationInteractions = {
    'warfarin': [
      FoodWarning(
        foodCategories: ['spinach', 'kale', 'broccoli', 'green_tea'],
        severity: 'high',
        reason: 'Yuksek K vitamini - warfarin etkisini azaltir',
        alternative: 'K vitamini alimini sabit tutun, doktorunuza danisin',
      ),
    ],
    'statin': [
      FoodWarning(
        foodCategories: ['grapefruit', 'pomelo'],
        severity: 'high',
        reason: 'Greyfurt statin metabolizmasini bozar, yan etkileri arttirir',
        alternative: 'Portakal, mandalina',
      ),
    ],
    'maoi': [
      FoodWarning(
        foodCategories: ['aged_cheese', 'wine', 'beer', 'sauerkraut', 'soy_sauce'],
        severity: 'critical',
        reason: 'Tiramin iceren yiyecekler + MAOI = hipertansif kriz riski',
        alternative: 'Taze peynir, su, taze sebzeler',
      ),
    ],
  };
}
```

### 6.4 Kullanici Deneyimi

```
[Kullanici yemek fotografi ceker]
    │
    ▼
[Analiz sonucu karti]
    ┌─────────────────────────────────────────┐
    │ 🍕 Pizza Margherita                     │
    │ ─────────────────────────────────────── │
    │ Kalori: ~280 kcal (1 dilim)             │
    │ Protein: 12g | Karb: 36g | Yag: 10g    │
    │                                         │
    │ ⚠️ UYARI (Diyabet)                      │
    │ Beyaz hamur yuksek glisemik indeksli.   │
    │ Kan sekerinizi 2 saat sonra kontrol     │
    │ edin. Alternatif: Tam bugday hamurlu    │
    │ pizza veya salata ekleme.               │
    │                                         │
    │ [Kaydet] [Porsiyon Duzelt] [Iptal]      │
    └─────────────────────────────────────────┘
```

---

## 7. PROAKTIF BILDIRIM VE UYARI SISTEMI

### 7.1 Uyari Kategorileri ve Oncelikleri

```dart
enum AlertPriority {
  critical,  // Saglik tehlikesi, kriz
  high,      // Onemli sapma, dikkat gerektiren
  medium,    // Trend uyarisi, nazik hatirlatma
  low,       // Bilgilendirme, motivasyon
}

enum AlertType {
  // Saglik
  healthRisk,           // Saglik durumu x yiyecek tehlikesi
  medicationReminder,   // Ilac hatirlatma
  overtrainingWarning,  // Asiri antrenmanu uyarisi
  sleepDebtAccumulation,// Uyku borcu birikimi

  // Ruh Hali
  moodDeclineTrend,     // 3+ gun ruh hali dususu
  stressAccumulation,   // Stres birikimi
  socialIsolation,      // Sosyal izolasyon

  // Finans
  budgetWarning,        // Butce asim uyarisi
  emotionalSpending,    // Duygusal harcama tespiti
  unusualExpense,       // Alisilmadik harcama

  // Verimlilik
  focusDecline,         // Odaklanma dususu
  goalDeadlineApproach, // Hedef tarihi yaklasma
  streakEndanger,       // Seri tehlikede

  // Pozitif
  milestone,            // Basari/kilometre tasi
  positivePattern,      // Olumlu desen tespiti
  weeklyWin,            // Haftalik kazanim
}
```

### 7.2 Akilli Bildirim Zamanlama

```dart
class SmartNotificationScheduler {
  /// Alert fatigue'u onlemek icin kurallar
  static const int maxDailyNotifications = 5;
  static const int maxHourlyNotifications = 1;
  static const Duration quietHoursStart = Duration(hours: 22);
  static const Duration quietHoursEnd = Duration(hours: 7);

  /// Kullanicinin en uygun oldugu saatleri ogren
  /// (en cok app kullandigi saatler, en dusuk stresli saatler)
  Future<TimeOfDay> findOptimalDeliveryTime(AlertPriority priority) async {
    if (priority == AlertPriority.critical) {
      return TimeOfDay.now(); // Hemen gonder
    }

    // Kullanicinin app kullanim pattern'ini analiz et
    // En aktif oldugu ve stres seviyesinin dusuk oldugu saati sec
    // ...
  }

  /// Kisisellestirilmis bildirim frekansi
  /// AI kullanicinin bildirim tepkisini ogrenir
  /// (hangi bildirimleri aciyor, hangilerini ignore ediyor)
  Future<bool> shouldSendNotification(AlertType type) async {
    final history = await _getNotificationHistory(type);
    final openRate = history.openCount / history.totalCount;

    if (openRate < 0.1) {
      // Kullanici bu tur bildirimleri acmiyor, sikligi azalt
      return false;
    }
    return true;
  }
}
```

### 7.3 Ornek Proaktif Uyarilar

**Sabah (07:00):**
> "Gundaydin! Dun gece 5.5 saat uyudunuz (hedefiniz 7.5). Bugun hafif antrenman yapmanizi ve kafein alimini ogleden sonra 14:00'e kadar sinirlamanizi oneririm. Yarinki sinav icin erken yatmayi planlayin."

**Ogle (12:30):**
> "Bugun henuz su icmediniz. Su hedefiniizin %0'indasiniz. Simdi 1 bardak su icmeye ne dersiniz?"

**Ogleden Sonra (15:00):**
> "Son 3 gundur sosyal etkilesiminiz normalin altinda. Bir arkadasinizi aramak veya kisa bir yuruyuse cikmak ruh halinizi iyilestirebilir."

**Aksam (20:00):**
> "Bu ay butcenizin %85'ini harcadiniz ve ay sonuna 10 gun var. Dikkatli olmanizi oneririm. Bu hafta yemek icin ortalama gunluk 95 TL harcadiniz - gecen haftanin 2 kati."

**ACIL:**
> "UYARI: Bugunku Z-Raporunuzda bahsettiginiz ilac (warfarin) ile ogle yemeginde yediginiz ispanakli borek arasinda bilinen bir etkilesim var. K vitamini warfarin etkisini azaltabilir. Doktorunuza danisin."

### 7.4 Native Bildirim Entegrasyonu

Mevcut `NotificationService` sadece in-app timer kullaniyor. Native push notification icin:

```yaml
# pubspec.yaml'a eklenecek
dependencies:
  flutter_local_notifications: ^18.0.0
  awesome_notifications: ^0.9.0  # veya
  timezone: ^0.9.0
```

---

## 8. DASHBOARD VE TODAY EKRANI

### 8.1 Today Ekrani Yeniden Tasarim

Mevcut `today_screen.dart` temel bir gorev listesi. Hedef, WHOOP'un gunluk ozet ekranina benzer ama tum yasam alanlarini kapsayan bir "Command Center":

```
┌─────────────────────────────────────────────┐
│              TODAY - 2 Nisan 2026            │
├─────────────────────────────────────────────┤
│                                             │
│  [AI Companion Karti]                       │
│  "Bugun enerjiniz yuksek, dunku kosu iyi    │
│   geldi. Matematik calismasina odaklanin    │
│   ve 14:00'te protein agirlikli ogle yemeyi │
│   unutmayin."                               │
│                                             │
├─────────────────────────────────────────────┤
│  SAGLIK OZETI          RUHHAL              │
│  ┌────────────┐        ┌──────────┐        │
│  │ Uyku: 7.2h │        │ Enerji:8 │        │
│  │ Su: 1.2L   │        │ Stres: 3 │        │
│  │ Kalori:1200│        │ Mood: 😊 │        │
│  └────────────┘        └──────────┘        │
│                                             │
├─────────────────────────────────────────────┤
│  BUGUNUN GOREVLERI                [5/12]    │
│  ─────────────────────────────────────────  │
│  ✅ Sabah rutini                            │
│  ✅ 2L su ic                                │
│  ☐  Matematik 2 saat calis                  │
│  ☐  Bacak antrenmani                        │
│  ☐  Kitap 30 sayfa oku                      │
│  ☐  Z-Raporu doldur                         │
│                                             │
├─────────────────────────────────────────────┤
│  AKTIF UYARILAR                             │
│  ⚠️ Uyku borcunuz 3.5 saat                  │
│  💡 Egzersiz gunlerde ruh haliniz %35 daha  │
│     iyi - bugun antrenman gunu!             │
│                                             │
├─────────────────────────────────────────────┤
│  HIZLI ISLEMLER                             │
│  [🎙 Z-Raporu] [📸 Yemek] [💊 Ilac] [💧 Su]│
│                                             │
└─────────────────────────────────────────────┘
```

### 8.2 Dashboard: Kullanici Tarafindan Ozellestirillebilir

Dashboard, kullanicinin kendi tracker ve rutinlerini olusturdugu, istedigini izledigi alan. Widget-tabanli bir yaklasim:

```dart
/// lib/features/dashboard/domain/models/dashboard_widget.dart

enum WidgetType {
  metricCard,        // Tek metrik gosterimi (su, adim, kalori)
  trendChart,        // Zaman serisi grafik
  correlationCard,   // Iki metrik arasi korelasyon
  routineChecklist,  // Rutin kontrol listesi
  goalProgress,      // Hedef ilerleme cubugu
  streakCounter,     // Seri sayaci
  aiInsight,         // AI onerisi karti
  quickAction,       // Hizli islem butonu
  comparisonCard,    // Bu hafta vs gecen hafta
  heatmap,           // Aktivite isı haritasi
}

class DashboardWidget {
  final String id;
  final WidgetType type;
  final String title;
  final Map<String, dynamic> config;
  final int gridRow;
  final int gridCol;
  final int gridWidth;
  final int gridHeight;
}
```

---

## 9. TEKNIK MIMARI VE ALTYAPI

### 9.1 AI Model Stratejisi

| Gorev | Model | Nerede Calisiyor | Maliyet |
|-------|-------|-----------------|---------|
| **Z-Raporu Veri Cikarimi** | Gemini Flash (mevcut) veya Claude Haiku | Cloud | ~$0.001/istek |
| **AI Companion Sohbet** | Gemini Pro / Claude Sonnet | Cloud | ~$0.01/sohbet |
| **Yemek Fotografi Analizi** | Gemini Vision (mevcut) | Cloud | ~$0.002/goruntu |
| **Gunluk Insight Uretimi** | Gemini Flash (mevcut) | Cloud | ~$0.001/istek |
| **Speech-to-Text** | Platform STT (mevcut) → Whisper | On-device | Ucretsiz |
| **Offline Fallback** | Regex parser (mevcut) → On-device SLM | On-device | Ucretsiz |
| **Ruh Hali Tespiti** | Sentiment analiz (Gemini) | Cloud | ~$0.0005/istek |
| **Anomaly Detection** | Z-score / IQR (Dart kodu) | On-device | Ucretsiz |
| **Korelasyon Hesaplama** | Pearson (mevcut Dart kodu) | On-device | Ucretsiz |
| **Kisisel Baseline** | Rolling average (mevcut) | On-device | Ucretsiz |

**Tahmini Aylik Maliyet (Aktif Kullanici Basi):**
- Gunluk Z-Raporu: 30 x $0.001 = $0.03
- Haftalik AI Companion sohbet (5 mesaj/gun): 150 x $0.01 = $1.50
- Yemek fotografi (2/gun): 60 x $0.002 = $0.12
- Gunluk insight: 30 x $0.001 = $0.03
- **Toplam: ~$1.68/kullanici/ay** (premium tier icin karsilanabilir)

### 9.2 On-Device LLM Yol Haritasi

2026 itibariyle Flutter'da on-device LLM calistirmak mumkun:

**`llama.cpp` + Flutter FFI:**
- `llama_cpp_dart` paketi ile Dart'tan dogrudan erisin
- 4-bit quantized Phi-3-mini veya Gemma-2B modelleri
- ~2GB RAM kullanimi, modern telefonlarda calisir
- Offline Z-Raporu parsing, temel sohbet, sentiment analizi

**`flutter_whisper_kit`:**
- On-device Whisper modeli ile tamamen cevrimdisi STT
- ~150MB model boyutu
- 99 dil destegi, Turkce dahil

**Hibrit Strateji:**
```
Internet VAR → Cloud AI (Gemini/Claude) - yuksek kalite
Internet YOK → On-device SLM (Phi-3/Gemma) - temel islevsellik
                + Regex fallback (mevcut) - garanti edilmis minimum
```

### 9.3 Veri Akis Mimarisi

```
[Kullanici Girdisi]
    │
    ├── Sesli Giris → STT → Metin
    ├── Yazili Giris → Metin
    ├── Fotograf → Vision AI → Yapilandirilmis Veri
    ├── Manuel Giris → Yapilandirilmis Veri
    │
    ▼
[AI Extraction Layer] (gemini_service.dart genisletilmis)
    │
    ▼
[Structured Data Router]
    │
    ├──▶ Hive (hizli erisim, offline-first)
    ├──▶ Drift/SQLCipher (iliskisel sorgular, sifrelenmis)
    ├──▶ Supabase (cloud sync, yedekleme)
    │
    ▼
[Analysis Layer] (periyodik)
    │
    ├── CorrelationEngine (mevcut - her 6 saatte)
    ├── CausalInferenceEngine (yeni - gunluk)
    ├── PersonalBaselineService (mevcut - her kayit sonrasi)
    ├── AnomalyDetector (yeni - gercek zamanli)
    │
    ▼
[Proactive Alert System]
    │
    ├── SmartNotificationScheduler
    ├── AI Agent Orchestrator
    │
    ▼
[Kullanici Arayuzu]
    ├── Today Screen (gunluk gorunum)
    ├── Dashboard (ozel widget'lar)
    ├── AI Companion Chat
    └── Z-Raporu Ekrani
```

### 9.4 Yeni Paket Gereksinimleri

```yaml
# Mevcut (kullanima hazir)
speech_to_text: ^7.3.0          # STT - mevcut
image_picker: ^1.2.1            # Kamera/galeri - mevcut
http: ^1.2.0                    # API cagrilari - mevcut
fl_chart: ^1.1.1                # Grafikler - mevcut

# Eklenecek - Phase 1
flutter_local_notifications: ^18.0.0  # Native push bildirimler
audio_session: ^0.1.0                 # Ses kaydi yonetimi
record: ^5.0.0                        # Ses kaydi (5 dk brifing)
share_plus: ^10.0.0                   # Rapor paylasimi

# Eklenecek - Phase 2
flutter_whisper_kit: ^1.0.0           # On-device Whisper STT
google_mlkit_image_labeling: ^0.12.0  # On-device goruntu etiketleme
health: ^11.0.0                       # Apple Health / Google Fit entegrasyonu

# Eklenecek - Phase 3
llama_cpp_dart: ^0.3.0                # On-device LLM
nutrition_ai: ^2.3.0                  # Passio yemek tanima SDK (opsiyonel)
```

---

## 10. GIZLILIK VE VERI GUVENLIGI

### 10.1 Gizlilik Ilkeleri

LifeOS en hassas kisisel verileri topluyor: saglik, finans, ruh hali, ilac kullanimi. Bu buyuk bir sorumluluk.

**Temel Prensipler:**

1. **Offline-First (Mevcut):** Hive + Drift/SQLCipher zaten cihaz uzerinde sifrelenmis depolama sagliyor. Bu korunacak.

2. **Minimum Cloud Maruziyeti:** AI API'ye gonderilen veriler:
   - Asla ham saglik verileri gonderme
   - Anonimlestirilmis/ozetlenmis context gonder
   - Kullanici kimligini AI prompt'ina ekleme (sadece ilgili bilgiyi)

3. **Kullanici Kontrolu:**
   - Her veri kategorisi icin ayri sync izni
   - "Tamamen Offline Mod" secenegi
   - Veri silme hakki (KVKK/GDPR uyumlu)
   - Disa aktarma hakki

### 10.2 Teknik Guvenlik Katmanlari

```
┌─────────────────────────────────────────┐
│ Katman 1: Cihaz Guvenligi               │
│ - SQLCipher ile DB sifreleme (mevcut)   │
│ - Flutter Secure Storage (mevcut)       │
│ - Biyometrik kilit (Face ID/Touch ID)   │
│ - App-level PIN                         │
├─────────────────────────────────────────┤
│ Katman 2: Veri Iletim Guvenligi         │
│ - TLS 1.3 (Supabase, Gemini API)       │
│ - Certificate pinning                   │
│ - API key'lerin secure storage'da       │
│   saklanmasi (mevcut)                   │
├─────────────────────────────────────────┤
│ Katman 3: AI Gizliligi                  │
│ - AI prompt'larina minimum PII          │
│ - Saglik verileri anonimlestirilmis     │
│ - AI model provider'a veri saklama yok  │
│   (zero retention policy)               │
│ - On-device SLM tercihi (Phase 2+)      │
├─────────────────────────────────────────┤
│ Katman 4: Yasal Uyumluluk               │
│ - KVKK uyumlulugu (Turkiye)             │
│ - GDPR uyumlulugu (AB kullanicilari)    │
│ - Saglik verisi ozel kategorisi          │
│ - Acik riza mekanizmasi                 │
│ - Veri isleme envanterleri               │
└─────────────────────────────────────────┘
```

### 10.3 AI Gizlilik Ozel Uygulamalari

```dart
/// lib/core/ai/privacy_guard.dart

class AIPrivacyGuard {
  /// AI'ya gonderilmeden once hassas bilgileri filtrele
  static String sanitizeForAI(String text, UserIdentity identity) {
    var sanitized = text;

    // Isim/soyisim kaldirma
    sanitized = sanitized.replaceAll(RegExp(r'\b[A-Z][a-z]+ [A-Z][a-z]+\b'), '[ISIM]');

    // TC kimlik numarasi
    sanitized = sanitized.replaceAll(RegExp(r'\b\d{11}\b'), '[TC_NO]');

    // Telefon numarasi
    sanitized = sanitized.replaceAll(RegExp(r'\b0?\d{3}[\s-]?\d{3}[\s-]?\d{2}[\s-]?\d{2}\b'), '[TELEFON]');

    // IBAN
    sanitized = sanitized.replaceAll(RegExp(r'\bTR\d{24}\b'), '[IBAN]');

    return sanitized;
  }

  /// Saglik verilerini AI icin ozetleme (ham veri degil, trend)
  static Map<String, dynamic> summarizeHealthForAI(List<HealthLog> logs) {
    return {
      'sleep_trend': 'son 7 gun ortalaması: 6.5 saat, azalma egilimi',
      'nutrition_adherence': 'kalori hedefinin %85i, protein dusuk',
      'exercise_frequency': 'haftada 3 gun, onceki hafta 4',
      // Ham degerler degil, ozetler
    };
  }
}
```

---

## 11. MONETIZASYON STRATEJISI

### 11.1 2026 Piyasa Gercekleri

2026'da AI uygulamalari icin saf abonelik modeli yetersiz kaliyor. Hibrit monetizasyon (abonelik + kullanima dayali) yeni standart haline gelmis durumda. Bunun sebebi: AI API maliyetleri kullaniciya gore degisken.

### 11.2 Onerilen Katmanli Model

```
┌─────────────────────────────────────────────────────────┐
│                     LIFEOS UCRETSIZ                      │
│  ─────────────────────────────────────────────────────   │
│  ✅ Temel tracker'lar (sınırsız)                        │
│  ✅ Manuel veri girisi                                   │
│  ✅ Today ekrani                                         │
│  ✅ Temel grafikler ve trendler                          │
│  ✅ Offline regex parser                                 │
│  ✅ 3 ozel tracker                                       │
│  ❌ AI ozellikleri (sinirli deneme: 7 gun)               │
│  ❌ Z-Raporu                                             │
│  ❌ Cross-domain korelasyonlar                           │
│                                                         │
│  Hedef: Kullaniciya uygulamanin degerini gosterme       │
│  Donusum: 7 gunluk AI denemesi ile Premium'a cekme     │
├─────────────────────────────────────────────────────────┤
│                 LIFEOS PREMIUM - 149 TL/ay               │
│  ─────────────────────────────────────────────────────   │
│  ✅ Ucretsiz'deki her sey                               │
│  ✅ Z-Raporu (sesli/yazili brifing) - günde 1           │
│  ✅ AI Companion (5 agent) - gunluk 20 mesaj            │
│  ✅ Yemek fotografi analizi - gunluk 5                  │
│  ✅ Cross-domain korelasyonlar                           │
│  ✅ Proaktif uyarilar                                    │
│  ✅ Haftalik AI ozet raporu                              │
│  ✅ Sinirsiz ozel tracker                                │
│  ✅ Dashboard widget'lari                                │
│  ✅ Supabase cloud sync                                  │
│                                                         │
│  Hedef: Cogu kullanici icin ideal                       │
├─────────────────────────────────────────────────────────┤
│                LIFEOS ULTRA - 299 TL/ay                  │
│  ─────────────────────────────────────────────────────   │
│  ✅ Premium'daki her sey                                 │
│  ✅ Sinirsiz AI mesaj                                    │
│  ✅ Sinirsiz Z-Raporu                                    │
│  ✅ Sinirsiz yemek fotografi                             │
│  ✅ Gelismis nedensellik analizi                         │
│  ✅ Kisisellestirilmis antrenman programlari             │
│  ✅ Detayli beslenme plani                               │
│  ✅ Aylik AI performans raporu (PDF)                     │
│  ✅ API erisimi (kendi entegrasyonlarin)                 │
│  ✅ Erken erisim yeni ozellikler                        │
│                                                         │
│  Hedef: Power user'lar ve biohacker'lar                 │
├─────────────────────────────────────────────────────────┤
│                LIFEOS YILLIK - %40 INDIRIM               │
│  Premium Yillik: 1,074 TL/yil (89.5 TL/ay)             │
│  Ultra Yillik: 2,154 TL/yil (179.5 TL/ay)              │
└─────────────────────────────────────────────────────────┘
```

### 11.3 Ek Gelir Kanallari

1. **Saglik Kurumlarına B2B API:** Anonim, agregatlanmis saglik trend verileri (kullanici izniyle)
2. **Kurumsal Wellness:** Sirketler calisanlarina LifeOS Premium sunabilir
3. **Uzman Entegrasyonu:** Diyetisyen/psikolog'larin hastalarini LifeOS uzerinden takip etmesi
4. **Referans Programi:** Her yeni abone getiren kullaniciya 1 ay ucretsiz

### 11.4 Maliyet Yonetimi

AI maliyetlerini kontrol altinda tutmak icin:
- **Cache Aggressive:** Ayni turde sorulari cache'le (mevcut `cacheTtl` yaklasimi genisletilecek)
- **On-Device First:** Mumkun olan her islemi cihaz uzerinde yap
- **Model Tier'lama:** Basit isler icin Flash/Haiku, karmasik isler icin Pro/Sonnet
- **Rate Limiting:** Katman bazli gunluk limit (alert fatigue'u da onler)

---

## 12. UYGULAMA ONCELIK SIRASI

### Phase 1: Z-Raporu + AI Temel (v4.0) - 6-8 Hafta

**Hedef:** Gunluk brifing akisini calistir, AI companion'in temelini at.

| Gorev | Oncelik | Effort |
|-------|---------|--------|
| Z-Raporu ekrani (ses + metin girisi) | P0 | 2 hafta |
| Genisletilmis Gemini extraction prompt (mega-schema) | P0 | 1 hafta |
| Structured Data Router (veriyi dogru modullere dagitma) | P0 | 1.5 hafta |
| Z-Raporu sonuc karti ve duzenleme UI | P0 | 1 hafta |
| Native push notification entegrasyonu | P1 | 1 hafta |
| Gun sonu brifing hatirlatma bildirimi | P1 | 0.5 hafta |
| AI Companion temel chat ekrani | P1 | 1.5 hafta |

### Phase 2: AI Companion Rolleri + Yemek Analizi (v4.1) - 8-10 Hafta

| Gorev | Oncelik | Effort |
|-------|---------|--------|
| Agent mimarisi (base agent + 5 agent) | P0 | 2 hafta |
| Coach Agent (antrenman programi + overtraining) | P0 | 1.5 hafta |
| Dietitian Agent (yemek fotografi + saglik kontrolu) | P0 | 2 hafta |
| FoodHealthMatrix (saglik durumu x yiyecek) | P0 | 1 hafta |
| Psych Agent (ruh hali desenleri + CBT) | P1 | 1.5 hafta |
| Finance Agent (duygusal harcama tespiti) | P1 | 1 hafta |
| Mentor Agent (hedef takibi + sorumluluk) | P2 | 1 hafta |

### Phase 3: Cross-Domain Zeka + Proaktif Sistem (v4.2) - 8-10 Hafta

| Gorev | Oncelik | Effort |
|-------|---------|--------|
| CausalInferenceEngine (lagged correlation) | P0 | 2 hafta |
| Nedensellik sablonlari (6+ onceden tanimli zincir) | P0 | 1 hafta |
| Anomaly Detection sistemi | P0 | 1.5 hafta |
| SmartNotificationScheduler | P1 | 1.5 hafta |
| Proaktif uyari uretimi (tum agent'lar) | P1 | 2 hafta |
| Dashboard widget sistemi (surukleme/birakma) | P1 | 2 hafta |
| Today ekrani yeniden tasarimi | P1 | 1.5 hafta |

### Phase 4: On-Device AI + Gelismis Ozellikler (v4.3) - 10-12 Hafta

| Gorev | Oncelik | Effort |
|-------|---------|--------|
| flutter_whisper_kit entegrasyonu (on-device STT) | P1 | 2 hafta |
| On-device SLM (Phi-3/Gemma via llama.cpp) | P2 | 3 hafta |
| Apple Health / Google Fit entegrasyonu | P1 | 2 hafta |
| Wearable veri entegrasyonu (Whoop/Oura/Apple Watch) | P2 | 2 hafta |
| PDF rapor olusturma (aylik performans) | P2 | 1 hafta |
| KVKK/GDPR tam uyumluluk | P1 | 2 hafta |

### Phase 5: Monetizasyon + Olceklendirme (v4.4) - 6-8 Hafta

| Gorev | Oncelik | Effort |
|-------|---------|--------|
| Katmanli abonelik sistemi (Free/Premium/Ultra) | P0 | 2 hafta |
| RevenueCat veya in-app purchase entegrasyonu | P0 | 1.5 hafta |
| Rate limiting ve kullanim kotasi sistemi | P0 | 1 hafta |
| Onboarding akisi yeniden tasarimi (AI demo) | P1 | 1.5 hafta |
| Analytics ve kullanici davranis takibi | P1 | 1 hafta |
| A/B test altyapisi | P2 | 1 hafta |

---

## 13. RAKIP ANALIZI VE BENCHMARK

### 13.1 Detayli Karsilastirma

| Ozellik | LifeOS (Hedef) | Rosebud | Kin AI | Replika | Whoop | Oura |
|---------|----------------|---------|--------|---------|-------|------|
| **Gunluk Brifing** | Sesli + yazili, otomatik veri cikarimi | Chat-tabanli gunluk | AI Journal | Sohbet | Otomatik (wearable) | Otomatik |
| **AI Rolleri** | 5+ ozellestirilmis agent | Tek AI, farkli persona'lar | 5 danismani | Tek companion | Yok | Yok |
| **Saglik Takibi** | Manuel + AI cikarim + wearable | Ruh hali | Uyku/Enerji | Ruh hali | Tam biyometrik | Tam biyometrik |
| **Finans Takibi** | Tam (harcama, butce, trend) | Yok | Yok | Yok | Yok | Yok |
| **Egitim Takibi** | Tam (calisma suresi, odak, konu) | Yok | Yok | Yok | Yok | Yok |
| **Yemek Fotografi** | AI analiz + saglik uyarisi | Yok | Yok | Yok | Yok | Yok |
| **Cross-Domain** | Tam nedensellik zinciri | Sinirli (ruh hali desenleri) | Sinirli | Yok | Sinirli (uyku-recovery) | Sinirli |
| **Proaktif Uyarilar** | Cok katmanli, kisisel | Gunluk oneri | Hatirlatmalar | Yok | Recovery uyarisi | Readiness uyarisi |
| **Offline** | Tam (Hive + on-device AI) | Kismi | Tam (on-device) | Hayir | Hayir | Kismi |
| **Gizlilik** | SQLCipher + on-device first | Sifrelenmis | On-device memory | Cloud-based | Cloud | Cloud |
| **Fiyat** | 149-299 TL/ay | $4.17-14.99/ay | $9.99/ay | $19.99/ay | $30/ay + band | $5.99/ay + ring |

### 13.2 LifeOS'un Benzersiz Degeri (Unique Value Proposition)

> **"Hayatinizin TUM alanlarini birlestiren ve aralarindaki gorunmez baglantilari gosteren tek AI yasam isletim sistemi."**

Hicbir rakip, saglik + finans + egitim + ruh hali + sosyal hayat verilerini ayni anda toplayip cross-domain korelasyon cikarimi yapmiyor. Bu, LifeOS'un en buyuk farklilastirma noktasi.

---

## 14. KAYNAKLAR

### Uygulama Referanslari
- [Rosebud AI Journal](https://www.rosebud.app/) - AI destekli gunluk ve ruh hali takibi
- [Kin AI Personal Assistant](https://mykin.ai/) - 5 AI danismani, on-device privacy
- [Replika AI Companion](https://replika.com/) - Duygusal destek, CBT egzersizleri
- [Pi AI](https://pi.ai/) - Empatik AI companion, dogal ses modu

### Teknik Kaynaklar
- [Flutter + Local LLMs: Privacy-First Mobile AI](https://dasroot.net/posts/2026/03/flutter-local-llms-privacy-first-mobile-ai/) - Flutter'da on-device LLM
- [flutter_whisper_kit Flutter Paketi](https://pub.dev/packages/flutter_whisper_kit) - On-device Whisper STT
- [Claude API Structured Outputs](https://platform.claude.com/docs/en/build-with-claude/structured-outputs) - Yapilandirilmis veri cikarimi
- [Passio Nutrition-AI Flutter SDK](https://pub.dev/packages/nutrition_ai) - Yemek tanima SDK
- [google_mlkit_image_labeling](https://pub.dev/packages/google_mlkit_image_labeling) - On-device goruntu etiketleme
- [AssemblyAI Speech-to-Text](https://www.assemblyai.com/) - Ses → yapi veri pipeline

### Bilimsel / Mimari
- [Causal Panopticon - Cross-domain Causal Discovery](https://lobehub.com/mcp/apifyforge-causal-panopticon-mcp) - 18 kaynak, 8 nedensellik algoritmasi
- [Predicting Daily Mood from Tracking Data](https://ar5iv.labs.arxiv.org/html/2202.03721) - Davranissal veri ile ruh hali tahmini
- [Multi-Modal AI Health Risk Prediction](https://ieeexplore.ieee.org/document/11324147/) - Cok modlu saglik riski tahmini
- [AI Food Scanner - NYU Tandon](https://engineering.nyu.edu/news/ai-food-scanner-turns-phone-photos-nutritional-analysis) - Yemek fotografi → besin analizi
- [Rules Engine Design Patterns](https://www.nected.ai/blog/rules-engine-design-pattern) - Kural motoru tasarim desenleri

### Monetizasyon ve Is Modeli
- [AI Pricing and Monetization Playbook - Bessemer](https://www.bvp.com/atlas/the-ai-pricing-and-monetization-playbook)
- [Why Hybrid Monetization is the Default - RevenueCat](https://www.revenuecat.com/blog/growth/ai-hybrid-monetization/)
- [How to Monetize an AI Mobile App: 2026 Case Study](https://aimobilelauncher.com/blog/ai-mobile-app-monetization-case-study)

### Saglik ve Wearable
- [WHOOP vs Apple Watch vs Oura: The Health App War](https://medium.com/design-bootcamp/whoop-vs-apple-watch-vs-oura-the-health-app-war-is-no-longer-about-the-hardware-18b5b3c84a3b)
- [AI-Driven Predictive Healthcare - AMPLYFI](https://amplyfi.com/blog/ai-driven-predictive-and-preventive-healthcare/)
- [Design of AI-powered Wearable for Vital Signs - Nature](https://www.nature.com/articles/s41598-025-28772-2)

### AI Life Coach ve Kisisel OS
- [Best AI Life Coach Apps 2025 Guide](https://trendz-ai.com/blog/best-ai-life-coach-apps-2025-guide)
- [Building an AI Operating System for Personal Productivity](https://motyl.dev/news/ai-operating-system-personal-productivity-2026)
- [The 2026 AI Operating System - TechTiff](https://techtiff.substack.com/p/the-2026-ai-operating-system)

---

## SONUC

LifeOS, mevcut v3.3 altyapisiyla zaten guclu bir temele sahip. `CorrelationEngine`, `PersonalBaselineService`, `GeminiService`, `OfflineParseService` ve `WeeklyDigestService` gibi bilesenler, bu vizyonun teknik omurgasini olusturuyor.

Yapilmasi gereken, bu parcalari bir "AI Orchestration Layer" ile birlestirmek ve kullaniciya pasif bir tracker yerine aktif bir yasam ortagi sunmaktir.

**En kritik 3 adim:**
1. **Z-Raporu:** Kullanicinin gunluk girisini kolaylastir - 5 dakikada tum gun kaydedilsin
2. **Cross-Domain Zeka:** Verileri birbiriyle konustur - "kotu uyku → stres → dusuk odaklanma" zincirini goster
3. **Proaktif AI:** Beklemeden uyar - saglik tehlikesi, butce asimi, stres birikimi

Bu uc ozellik, LifeOS'u piyasadaki hicbir uygulamanin sunamadigi benzersiz bir konuma tasiyacak.

---

*Bu dokuman, LifeOS v4.0 gelistirme surecinin referans mimarisi olarak kullanilacaktir. Her Phase baslamadan once bu dokumana donulup guncel durumla karsilastirilmalidir.*
