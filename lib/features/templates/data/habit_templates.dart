import 'package:flutter/material.dart';
import 'package:lifeos/features/templates/models/preset_template.dart';

/// Alışkanlık şablonları — bilinen alışkanlık çerçeveleri ve günlük rutinler.
///
/// Referanslar: James Clear (Atomic Habits), Hal Elrod (Miracle Morning),
/// Tim Ferriss morning routines, BJ Fogg (Tiny Habits), Cal Newport (Deep Work).
class HabitTemplates {
  static List<PresetTemplate> get all => [
    _atomicHabits,
    _miracleMorning,
    _seventyFiveHard,
    _tinyHabits,
    _deepWorkRoutine,
    _morningStack,
    _eveningStack,
    _digitalDetox,
    _consistentSleepSchedule,
    _morningSunlight,
    _lutealHrvRest,
    _periodHeatTherapy,
    _perimenopauseCbti,
    _alcoholFreeDays,
    _dryJanuary,
    _auditSelfCheck,
    _sleepAlcoholLink,
    _urgeSurfing,
    _sittingBreaks,
    _sitStandDesk,
    _ergonomicSetup,
  ];

  static final _atomicHabits = const PresetTemplate(
    id: 'atomic_habits',
    title: 'Atomic Habits — Temel 4',
    subtitle: 'James Clear · %1 günlük gelişim',
    description:
        'Her gün küçük %1 iyileştirme. 4 temel alışkanlık: hareket, '
        'beslenme, öğrenme, derin ilişki. Her biri 2 dakikada başlatılabilir.',
    rationale:
        'Habit stacking + 2-dakika kuralı: yeni alışkanlık önceki '
        'alışkanlığa bağlanırsa süreklilik 3× artar. Küçük başlamak '
        'irade gerektirmiyor → otomatik tetikleyici.',
    icon: Icons.eco_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.beginner,
    duration: '90 gün',
    metadata: {'framework': 'atomic_habits', 'author': 'James Clear'},
    evidence: EvidenceCard(
      level: EvidenceLevel.rct,
      citations: [
        Citation(
          source:
              'Keller J et al. (2021) — British Journal of Health Psychology',
          level: EvidenceLevel.rct,
          finding:
              'Hem rutin hem zaman tabanlı tetikleyiciler otomatikliği artırdı; tutarlı tekrar en güçlü belirleyici.',
          url:
              'https://consensus.app/papers/details/b9aaa8be51fc5b939fddb1429fbbdc66/',
        ),
        Citation(
          source:
              'Gardner B et al. (2019) — Oxford Research Encyclopedia of Psychology',
          level: EvidenceLevel.systematicReview,
          finding:
              'Bağlam-eylem ilişkileri tekrarla öğrenilir; davranış zamanla bilinçli kontrolden ayrılır.',
          url:
              'https://consensus.app/papers/details/13cb44d2b263511eab1113e16b44f4e8/',
        ),
      ],
      caveat:
          'Bireysel varyasyon yüksektir; alışkanlık oluşumu uzun vadeli sürdürülebilirliği tek başına garanti etmez.',
    ),
    items: [
      TemplateItem(
        name: '1. Hareket',
        detail: '2 dk yürüyüş veya 10 push-up',
        note: 'Sabah ilk şey. Asıl iş hareketi başlatmak.',
      ),
      TemplateItem(
        name: '2. Beslenme',
        detail: '1 bardak su · 1 meyve/sebze',
        note: 'İlk besin kalitesini belirler. Tetikleyici: kahve makinesi.',
      ),
      TemplateItem(
        name: '3. Öğrenme',
        detail: '5 sayfa okuma',
        note: 'Aynı yer, aynı saat. Tetikleyici: işten sonra koltuğa otur.',
      ),
      TemplateItem(
        name: '4. İlişki',
        detail: '5 dk eşle/aileyle konuşma',
        note: 'Telefonsuz, kaliteli temas. Tetikleyici: akşam yemeği.',
      ),
    ],
  );

  static final _miracleMorning = const PresetTemplate(
    id: 'miracle_morning',
    title: 'Miracle Morning (SAVERS)',
    subtitle: 'Hal Elrod · Sabah 60 dk rutini',
    description:
        '6 alışkanlık (SAVERS): Silence, Affirmations, Visualization, '
        'Exercise, Reading, Scribing. Her biri 10 dk. Toplam 60 dk sabah.',
    rationale:
        'Erken kalkmak motivasyon değil sistem. 6 alışkanlık tetikleyici '
        'zinciri oluşturur — birini yapmak diğerini başlatır. '
        '2 milyondan fazla kişi uyguladı (kitap satışı).',
    icon: Icons.wb_sunny_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.intermediate,
    duration: '30 gün challenge',
    metadata: {'framework': 'SAVERS', 'totalMinutes': 60},
    evidence: EvidenceCard(
      level: EvidenceLevel.preliminary,
      citations: [
        Citation(
          source: 'Goyal M et al. (2014) — JAMA Internal Medicine',
          level: EvidenceLevel.metaAnalysis,
          finding:
              'Bileşenlerden meditasyon anksiyete/depresyon/ağrıda orta düzey iyileşme sağlar (47 RKÇ).',
          url:
              'https://jamanetwork.com/journals/jamainternalmedicine/fullarticle/1809754',
        ),
      ],
      caveat:
          'SAVERS bileşenlerinin (meditasyon, egzersiz, yazma) tek tek kanıtı vardır; ancak "Miracle Morning" paketinin kendisini test eden RKÇ yoktur. Yoğun sabah rutinlerinde bırakılma oranı yüksektir.',
    ),
    items: [
      TemplateItem(name: 'S — Silence', detail: '10 dk meditasyon/sessizlik'),
      TemplateItem(name: 'A — Affirmations', detail: '10 dk olumlu beyanlar'),
      TemplateItem(
        name: 'V — Visualization',
        detail: '10 dk gün/hedef görselleştirme',
      ),
      TemplateItem(name: 'E — Exercise', detail: '10 dk antrenman/yoga'),
      TemplateItem(name: 'R — Reading', detail: '10 dk gelişim kitabı'),
      TemplateItem(name: 'S — Scribing', detail: '10 dk günlük/yazı'),
    ],
  );

  static final _seventyFiveHard = const PresetTemplate(
    id: '75_hard',
    title: '75 Hard Challenge',
    subtitle: 'Andy Frisella · Mental dayanıklılık',
    description:
        '75 gün boyunca her gün: 2× 45 dk antrenman (1 outdoor), diet, '
        '4L su, 10 sayfa nonfic okuma, progress foto. Tek gün kaçırırsan '
        'gün 1\'den başla.',
    rationale:
        'Mental dayanıklılık + disiplin çekirdek programı. Mağlubiyet '
        'kabul edilmiyor — sıfırlama mekanizması davranışı kemikleştiriyor. '
        '#75Hard topluluğu güçlü destek sağlıyor.',
    icon: Icons.local_fire_department_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.expert,
    duration: '75 gün (kesintisiz)',
    metadata: {'restartOnSkip': true, 'difficulty': 'extreme'},
    evidence: EvidenceCard(
      level: EvidenceLevel.cohort,
      citations: [
        Citation(
          source:
              'Lally P et al. (2010) — European Journal of Social Psychology',
          level: EvidenceLevel.cohort,
          finding:
              'Tek bir günü atlamak alışkanlık oluşumunu anlamlı bozmaz; otomatiklik ortalama 66 günde (18-254 aralığı).',
          url: 'https://doi.org/10.1002/ejsp.674',
        ),
        Citation(
          source:
              'Curran M et al. (2024) — Health Psychology and Behavioral Medicine',
          level: EvidenceLevel.cohort,
          finding:
              'Seri (streak) baskısı: katılımcılar yaralanmalara rağmen devam etti — katı seriler sağlık riski yaratabilir.',
          url:
              'https://consensus.app/papers/details/8e6c6fe31b005a9ab52291c22a8753e6/',
        ),
      ],
      caveat:
          '"Tek gün atlarsan baştan başla" kuralının doz-yanıt kanıtı yoktur; bilimsel olarak bir günü kaçırmak alışkanlığı bozmaz, dolayısıyla katı "hep ya da hiç" gerekli değildir.',
      safety:
          'Günlük ilaç (antikoagülan, antiepileptik, insülin) veya kronik hastalık yönetiminde "bir gün atlamak sorun değil" ilkesi UYGULANMAZ. Günde 2 antrenman + sıfırlama baskısı aşırı kullanım yaralanması ve egzersiz/yeme takıntısı riskini artırır.',
    ),
    items: [
      TemplateItem(
        name: '1. İki antrenman',
        detail: '2× 45 dk · 1\'i mutlaka açık hava',
        note: 'En zoru. Sabah + akşam.',
      ),
      TemplateItem(
        name: '2. Bir diyet',
        detail: 'Seçtiğin diyete %100 sadakat',
        note: 'Alkol yok. Cheat yok.',
      ),
      TemplateItem(
        name: '3. 4L su',
        detail: 'Her gün',
        note: '1L kap kullan, gün boyunca yenile.',
      ),
      TemplateItem(
        name: '4. 10 sayfa kurgu-dışı',
        detail: 'Gelişim/iş kitabı',
        note: 'Sesli kitap sayılmaz.',
      ),
      TemplateItem(
        name: '5. Progress foto',
        detail: 'Her gün ayna selfie',
        note: 'Aynı pozisyon, aynı ışık.',
      ),
    ],
  );

  static final _tinyHabits = const PresetTemplate(
    id: 'tiny_habits',
    title: 'Tiny Habits (BJ Fogg)',
    subtitle: 'Stanford davranış lab — ufak adımlar',
    description:
        'Her alışkanlığı ABSOLUTE minimum versiyona indir: "1 push-up", '
        '"1 sayfa", "1 dakika". Sonra zafer dansı (kutlama) yap.',
    rationale:
        'BJ Fogg davranış modeli: B = MAP (Behavior = Motivation × Ability × '
        'Prompt). Motivasyon dalgalı, prompt zayıf — sadece "ability"\'i '
        'maksimuma çıkar (= ufak adım). Kutlama dopamin → kalıcılık.',
    icon: Icons.water_drop_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Sürekli',
    metadata: {'framework': 'Fogg Behavior Model'},
    evidence: EvidenceCard(
      level: EvidenceLevel.expertConsensus,
      citations: [
        Citation(
          source:
              'Keller J et al. (2021) — British Journal of Health Psychology',
          level: EvidenceLevel.rct,
          finding:
              'Mevcut bir rutine bağlanan (yığınlanan) yeni davranışlar daha güçlü otomatiklik gösterdi.',
          url:
              'https://consensus.app/papers/details/b9aaa8be51fc5b939fddb1429fbbdc66/',
        ),
      ],
      caveat:
          'BJ Fogg davranış modeli (B=MAP) köklü bir uzman çerçevesidir; "minik adım + kutlama" reçetesini doğrudan test eden bağımsız RKÇ sınırlıdır. Asıl ampirik destek, yığınlama (anchoring) mekanizmasındadır.',
    ),
    items: [
      TemplateItem(
        name: 'Antrenman',
        detail: '2 push-up sabah tuvalet sonrası',
        note: 'Önce: "Tuvaletten çıkınca". Sonra: "1 push-up = zafer dansı"',
      ),
      TemplateItem(
        name: 'Okuma',
        detail: '1 paragraf yatağa girince',
        note: 'Kitap yastığın yanında. Çıkarmaya gerek yok.',
      ),
      TemplateItem(
        name: 'Diş ipi',
        detail: '1 diş için ipliği geçir',
        note: 'Her gün 1 diş. Yarın 2 diş istek olursa fazlası bonus.',
      ),
      TemplateItem(
        name: 'Su',
        detail: 'Kahveden önce 1 yudum',
        note: 'Kahve = trigger. Su bardağı kahve makinesi yanında.',
      ),
    ],
  );

  static final _deepWorkRoutine = const PresetTemplate(
    id: 'deep_work',
    title: 'Deep Work Routine — Cal Newport',
    subtitle: 'Bilişsel ürün için zaman bloğu',
    description:
        '90 dk kesintisiz odak bloğu × 2-4 günde. Telefon başka oda, '
        'bildirim kapalı, tek görev. Aralarda 30 dk yürüyüş.',
    rationale:
        'Cal Newport (Georgetown CS profesörü): bilişsel ekonomide rekabet '
        'için derin iş şart. Ultradian rhythm: beyin 90 dk\'da en verimli, '
        'sonra mola gerekli. Bilgi işçileri günde 2-4 saat derin iş = '
        'üst seviye performans.',
    icon: Icons.psychology_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.advanced,
    duration: 'Çalışma günleri',
    metadata: {'blockMinutes': 90, 'blocksPerDay': '2-4'},
    evidence: EvidenceCard(
      level: EvidenceLevel.cohort,
      citations: [
        Citation(
          source:
              'Leroy S (2009) — Organizational Behavior and Human Decision Processes',
          level: EvidenceLevel.rct,
          finding:
              'Görev geçişlerindeki "dikkat artığı" sonraki performansı düşürür; bir "Hazır Devam Planı" bu etkiyi azaltır.',
          url: 'https://doi.org/10.1016/j.obhdp.2009.04.002',
        ),
        Citation(
          source:
              'Altmann EM et al. (2014) — J. of Experimental Psychology: General',
          level: EvidenceLevel.rct,
          finding:
              '4.4 saniyelik kısa kesintiler bile sıralama hatalarını yaklaşık üçe katladı.',
          url:
              'https://interruptions.net/literature/Altmann-JExpPsycholGen14.pdf',
        ),
      ],
      caveat:
          'Sık alıntılanan "23 dakikada toparlanma" rakamı hakemli bir yayına değil medya röportajına dayanır — kesintinin maliyeti gerçektir, ama bu kesin sayı güvenilir değildir. "Tam 90 dk ultradian blok" için de kesin kanıt zayıftır.',
    ),
    items: [
      TemplateItem(
        name: 'Bloks 1: 09:00-10:30',
        detail: 'En zor görev',
        note: 'Cortisol peak\'i — bilişsel maksimum.',
      ),
      TemplateItem(
        name: 'Mola: 30 dk yürüyüş',
        detail: 'Açık hava + telefon yok',
        note: 'Default mode network → yaratıcılık.',
      ),
      TemplateItem(
        name: 'Bloks 2: 11:00-12:30',
        detail: 'İkinci yoğun görev',
        note: 'Hala yüksek bilişsel performans.',
      ),
      TemplateItem(
        name: 'Öğle: 12:30-14:00',
        detail: 'Yemek + dinlenme',
        note: 'Power nap (20 dk) ops.',
      ),
      TemplateItem(
        name: 'Bloks 3 (ops): 14:00-15:30',
        detail: 'Daha hafif derin iş',
        note: 'Yazı, planlama, e-posta toplu.',
      ),
    ],
  );

  static final _morningStack = const PresetTemplate(
    id: 'morning_routine_60',
    title: 'Sabah Rutini — 60 dk minimal',
    subtitle: 'Pratik · sürdürülebilir',
    description:
        'Süper insan rutinlerine alternatif. 60 dakikada beden + zihin + '
        'plan. Hafta içi sürdürülebilir.',
    rationale:
        'Miracle Morning gibi yoğun rutinler %80 kişi 2 hafta sonra '
        'bırakıyor. Bu rutin 60 dk maksimum, sürdürülebilir + temel '
        'faydaları içerir.',
    icon: Icons.alarm_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Sürekli',
    metadata: {'totalMinutes': 60},
    evidence: EvidenceCard(
      level: EvidenceLevel.cohort,
      citations: [
        Citation(
          source:
              'Leproult R et al. (2001) — J. of Clinical Endocrinology & Metabolism',
          level: EvidenceLevel.rct,
          finding:
              'Sabah parlak ışık kortizol uyanış tepkisini >%50 artırdı; aynı şiddetteki öğleden sonra ışığının etkisi yoktu.',
          url: 'https://academic.oup.com/jcem/article/86/1/151/2841140',
        ),
        Citation(
          source: 'Phillips LA et al. (2024) — Journal of Behavioral Medicine',
          level: EvidenceLevel.rct,
          finding:
              'Kişinin kendi seçtiği hedefler ve kronotiple uyumlu zamanlama daha güçlü alışkanlık oluşturdu (n=317).',
          url:
              'https://consensus.app/papers/details/2a280d4481d25fc7afd253e7d96fb6b1/',
        ),
      ],
      caveat:
          'Sabah ışığının sirkadiyen mekanizması iyi desteklenir; ancak "kaç dakika" gibi kesin reçeteler güçlü RKÇ ile test edilmemiştir. Vardiyalı çalışanlarda sabah vurgusu pratik olmayabilir.',
    ),
    items: [
      TemplateItem(
        name: '06:30 Uyanış',
        detail: 'Alarm dışarıda — kalkmak için yürümeli',
      ),
      TemplateItem(
        name: '06:35 Güneş ışığı',
        detail: '10 dk dışarı (Huberman protokolü)',
      ),
      TemplateItem(name: '06:45 1 bardak su', detail: 'Sodyum + limon ops.'),
      TemplateItem(
        name: '06:50 Hareket',
        detail: '15 dk yoga/yürüyüş/mobility',
      ),
      TemplateItem(
        name: '07:05 Duş + giyinme',
        detail: 'Soğuk duş ops. (Huberman)',
      ),
      TemplateItem(name: '07:20 Kahvaltı', detail: 'Protein + lif ağırlıklı'),
      TemplateItem(
        name: '07:30 Günlük planlama',
        detail: '3 öncelik + 1 derin iş',
      ),
    ],
  );

  static final _eveningStack = const PresetTemplate(
    id: 'evening_routine_45',
    title: 'Akşam Rutini — Uyku Hazırlığı',
    subtitle: 'Matt Walker uyku hijyeni',
    description:
        'Yatmadan 90 dk önce başlayan rutin. Ekran azalır, ışık kısılır, '
        'sıcaklık düşer, zihin yavaşlar.',
    rationale:
        'Why We Sleep (Walker): mavi ışık melatoninin 50% bastırır. Sıcak '
        'duş cilt damarlarını genişletir → çekirdek vücut sıcaklığı düşer = '
        'uyku tetiklenir. Aynı uyku saati = sirkadyan ritim.',
    icon: Icons.bedtime_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Sürekli',
    metadata: {'startBeforeBed': 90},
    evidence: EvidenceCard(
      level: EvidenceLevel.metaAnalysis,
      citations: [
        Citation(
          source: 'Haghayegh S et al. (2019) — Sleep Medicine Reviews',
          level: EvidenceLevel.metaAnalysis,
          finding:
              'Yatmadan ~90 dk önce 40-42.5°C sıcak duş, uyku başlangıç latansını ortalama %36 azalttı (17 çalışma).',
          url:
              'https://www.sciencedirect.com/science/article/abs/pii/S1087079218301552',
        ),
        Citation(
          source: 'Windred DP et al. (2023) — Sleep (Oxford University Press)',
          level: EvidenceLevel.cohort,
          finding:
              'Uyku düzenliliği, mortalite için uyku süresinden daha güçlü öngörücü (60.977 kişi, UK Biobank).',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC10782501/',
        ),
      ],
      caveat:
          'Sıcak duş etkisi orta düzeyde ve herkeste eşit değil. Uyku düzenliliği verisi kohorttur (nedensellik kurulamaz; ortalama yaş 62.8).',
      safety:
          'Ciddi kardiyovasküler hastalık, hipotansiyon veya diyabetik nöropatide sıcak su sıcaklığı dikkatle ayarlanmalıdır.',
    ),
    items: [
      TemplateItem(
        name: '21:30 Ekran kapansın',
        detail: 'Mavi ışık filtresi açık',
      ),
      TemplateItem(name: '21:35 Sıcak duş', detail: 'Cilt damarları açılır'),
      TemplateItem(name: '21:50 Loş ışık', detail: 'Sadece kırmızı/sarı lamba'),
      TemplateItem(name: '22:00 Okuma', detail: 'Fiziksel kitap, kurgu tercih'),
      TemplateItem(
        name: '22:20 Şükran journal',
        detail: '3 madde gün için minnet',
      ),
      TemplateItem(name: '22:30 Yatak', detail: 'Aynı saat her gece'),
    ],
  );

  static final _digitalDetox = const PresetTemplate(
    id: 'digital_detox',
    title: 'Dijital Detoks — 7 Gün',
    subtitle: 'Sosyal medya bağımlılığı kırma',
    description:
        '7 gün boyunca sosyal medya yok. Bildirim minimize. Telefon başka '
        'oda. Çıktığında dopamin sıfırlanır.',
    rationale:
        'Cal Newport (Digital Minimalism): 30 gün önerse de 7 gün bile '
        'dopamin baseline sıfırlamak için yeterli. Anksiyete + odak %40 '
        'iyileşme raporlandı (Stanford studies).',
    icon: Icons.phone_disabled_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.advanced,
    duration: '7 gün challenge',
    metadata: {'social_media_block': true},
    evidence: EvidenceCard(
      level: EvidenceLevel.systematicReview,
      citations: [
        Citation(
          source: 'He JW et al. (2020) — PLOS ONE (pilot RKÇ)',
          level: EvidenceLevel.rct,
          finding:
              'Yatmadan 30 dk önce ekranı kesmek 4 haftada uyku gecikmesini ~12 dk azalttı, süreyi ~18 dk artırdı (n=38).',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC7010281/',
        ),
        Citation(
          source: 'Böttger T et al. (2023) — Behavioral Sciences',
          level: EvidenceLevel.metaAnalysis,
          finding:
              'Akıllı telefon varlığının bilişsel performansa etkisi küçük (g=-0.14); hafıza etkisi biraz daha büyük (g=-0.23).',
          url: 'https://doi.org/10.3390/bs13090751',
        ),
      ],
      caveat:
          'Çok alıntılanan Ward (2017) "telefonun varlığı zihinsel kapasiteyi düşürür" bulgusu ön-kayıtlı replikasyonda doğrulanamadı; 2024 meta-analizinde etki neredeyse sıfır (d=-0.02). Gerçek etki küçük ve bağlama bağlıdır — abartılı "%40 iyileşme" türü iddialar desteklenmez.',
    ),
    items: [
      TemplateItem(
        name: 'Gün 1',
        detail: 'Bütün sosyal app sil (geri yüklenebilir)',
      ),
      TemplateItem(name: 'Gün 2-3', detail: 'En zor 48 saat. Sıkıntı normal.'),
      TemplateItem(name: 'Gün 4-5', detail: 'Odak ve uyku iyileşmeye başlar'),
      TemplateItem(name: 'Gün 6-7', detail: 'Net zihin. Bağımlılık kırıldı.'),
      TemplateItem(
        name: 'Sonrası',
        detail: 'Geri yüklerken kuralları belirle',
        note: 'Belirli saat aralığı, masaüstü hesabı, vs.',
      ),
    ],
  );

  // ── Yeni: atomik (tek-pratik) kanıt-temelli alışkanlıklar ──

  static final _consistentSleepSchedule = const PresetTemplate(
    id: 'consistent_sleep_schedule',
    title: 'Sabit Uyku Takvimi',
    subtitle: 'Aynı saatte yat-kalk · uykunun #1 kuralı',
    description:
        'Her gün (hafta sonları dahil) yatma ve kalkma saatini ±30-60 dakika '
        'içinde sabit tut. Önceliği KALKMA saatini sabitlemeye ver — '
        'sirkadiyen ritmin çapası budur.',
    rationale:
        'Uyku düzenliliği, mortalite için uyku SÜRESİNDEN bile daha güçlü bir '
        'öngörücü çıktı. Sabit kalkma saati + sabah ışığı ritmi sabitler.',
    icon: Icons.bedtime_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Sürekli',
    metadata: {
      'anchor': 'wake_time',
      'healthSource': 'sleep',
      'sleepMinTarget': 360,
    },
    items: [
      TemplateItem(
        name: 'Kalkma saatini sabitle',
        detail: 'Hafta sonu dahil ±30 dk',
        note: 'Sirkadiyen çapan budur — önce bunu oturt.',
      ),
      TemplateItem(name: 'Yatma saatini sabitle', detail: '±30-60 dk pencere'),
      TemplateItem(name: 'Uyanınca ışık al', detail: '10-30 dk gün ışığı'),
    ],
    evidence: EvidenceCard(
      level: EvidenceLevel.cohort,
      citations: [
        Citation(
          source: 'Windred DP et al. (2023) — Sleep (Oxford University Press)',
          level: EvidenceLevel.cohort,
          finding:
              '60.977 UK Biobank katılımcısı: uyku düzenliliği tüm-nedenli mortalite için uyku süresinden daha güçlü öngörücü (%20-48 daha düşük risk).',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC10782501/',
        ),
        Citation(
          source: 'Sletten TL et al. (2023) — Sleep Health (NSF paneli)',
          level: EvidenceLevel.expertConsensus,
          finding:
              'Ulusal Uyku Vakfı uzman paneli: tutarlı uyku zamanlaması kardiyovasküler, metabolik ve mental sağlıkla ilişkili.',
          url: 'https://pubmed.ncbi.nlm.nih.gov/37684151/',
        ),
      ],
      caveat:
          'Kohort tasarımı — nedensellik kurulamaz; örneklem ortalama yaşı 62.8, genç yetişkinlere tam genellenemez.',
      safety:
          'Vardiyalı çalışanlar ve jet-lag durumunda katı sabit takvim ters etki yapabilir; bu grupta sirkadiyen uyku uzmanına danışın.',
    ),
  );

  static final _morningSunlight = const PresetTemplate(
    id: 'morning_sunlight',
    title: 'Sabah Güneş Işığı',
    subtitle: 'Uyanınca 10-30 dk dışarı · sirkadiyen sıfırlama',
    description:
        'Uyanıştan sonraki 30-60 dakika içinde 10-30 dakika doğal gün ışığına '
        'çık (bulutluysa 20-30 dk). Güneş gözlüğü takma; ama doğrudan güneşe '
        'de bakma.',
    rationale:
        'Sabah parlak ışık kortizol uyanış tepkisini yükseltir ve sirkadiyen '
        'ritmi ileri kaydırır — daha kolay uyanma ve gece daha erken uyku.',
    icon: Icons.wb_twilight_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.beginner,
    duration: '10-30 dk/sabah',
    metadata: {'timeOfDay': 'morning', 'minutes': '10-30'},
    items: [
      TemplateItem(name: 'Zamanlama', detail: 'Uyanıştan sonraki 60 dk içinde'),
      TemplateItem(name: 'Süre', detail: '10-30 dk (bulutlu: 20-30 dk)'),
      TemplateItem(
        name: 'Kural',
        detail: 'Güneş gözlüğü yok',
        note: 'Doğrudan güneşe bakma — pencere camı arkasından zayıftır.',
      ),
    ],
    evidence: EvidenceCard(
      level: EvidenceLevel.cohort,
      citations: [
        Citation(
          source:
              'Leproult R et al. (2001) — J. of Clinical Endocrinology & Metabolism',
          level: EvidenceLevel.rct,
          finding:
              'Sabah parlak ışık kortizol uyanış tepkisini >%50 artırdı; aynı şiddetteki öğleden sonra ışığının etkisi yoktu.',
          url: 'https://academic.oup.com/jcem/article/86/1/151/2841140',
        ),
        Citation(
          source: 'Figueiro MG & Rea MS (2012) — Int. Journal of Endocrinology',
          level: EvidenceLevel.cohort,
          finding:
              'Uyanışta 470 nm ışık kortizol uyanış tepkisini anlamlı artırdı (küçük örneklem, n=18 ergen).',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC3413982/',
        ),
      ],
      caveat:
          'Sirkadiyen mekanizma iyi desteklenir; ancak "10-30 dk doğal ışık" reçetesini doğrudan test eden RCT zayıftır ve Figueiro örneklemi küçüktür.',
      safety:
          'Fotosensitivite bozukluğu (lupus, porfiri) veya fotosensitizan ilaç (bazı antibiyotik/antidepresan) kullananlar parlak ışıktan önce hekime danışmalı.',
    ),
  );

  static final _lutealHrvRest = const PresetTemplate(
    id: 'luteal_hrv_rest',
    title: 'Luteal Fazda HRV ile Dinlenme Sinyali',
    subtitle: 'Döngüye duyarlı toparlanma · giyilebilir',
    description:
        'Giyilebilir cihazla HRV takip et. Luteal fazda (yüksek progesteron) '
        'HRV kişisel taban çizginin belirgin altına düşerse o günü yüksek '
        'yoğunluklu antrenman yerine düşük yoğunluklu hareket veya dinlenme '
        'olarak değerlendir.',
    rationale:
        'Yüksek progesteron dönemlerinde HRV (toparlanma göstergesi) düşme '
        'eğilimindedir; bunu antrenman yoğunluğunu uyarlamak için yardımcı bir '
        'sinyal olarak kullanabilirsin — tek başına karar verici değil.',
    icon: Icons.monitor_heart_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.intermediate,
    duration: 'Döngü boyunca',
    metadata: {'signal': 'HRV', 'phase': 'luteal'},
    items: [
      TemplateItem(
        name: 'Taban çizgisi kur',
        detail: 'En az 2-3 tam döngü HRV verisi',
      ),
      TemplateItem(
        name: 'Luteal fazı izle',
        detail: 'HRV taban altına düşerse dinlenme sinyali',
      ),
      TemplateItem(
        name: 'Bütüncül yorumla',
        detail: 'Uyku, semptomlar ve subjektif iyilikle birlikte',
        note: 'HRV tek başına karar verici olmamalı.',
      ),
    ],
    evidence: EvidenceCard(
      level: EvidenceLevel.cohort,
      citations: [
        Citation(
          source: 'Schmalenberger KM et al. (2020) — J. of Clinical Medicine',
          level: EvidenceLevel.cohort,
          finding:
              'İki çalışma (n=40, n=50): progesteron düzeyleri HRV ile anlamlı negatif korelasyon; yüksek progesteron dönemlerinde HRV düşük.',
          url: 'https://pubmed.ncbi.nlm.nih.gov/32106458/',
        ),
      ],
      caveat:
          'Luteal HRV düşüşü ORTALAMA bir örüntüdür, herkes için geçerli değil. Egzersiz yönlendirmesi için doğrudan RKÇ henüz yok; taban çizgisi için 2-3 döngü gerekir.',
      safety:
          'PCOS, amenore veya hormonal kontraseptif kullananlarda döngüye dayalı HRV yorumu yanıltıcı olabilir — bu grupta uygulama önerilmez.',
    ),
  );

  // ── Yeni: alkol / zarar azaltma (eksik-alan araştırmasından) ──

  static final _alcoholFreeDays = const PresetTemplate(
    id: 'alcohol_free_days',
    title: 'Alkol İçilmeyen Günler',
    subtitle: 'Haftada 2-3 temiz gün · azaltma',
    description:
        'Haftada en az 2-3 alkol içilmeyen gün hedefle. Her günü (içtin / '
        'içmedin) kaydet ve hedef gün sayısını kademeli artır.',
    rationale:
        'İçilmeyen gün sayısını artırmak, kısa müdahalelerin haftalık '
        'tüketimi azaltmasındaki temel mekanizmadır; kayıt + hedef + geri '
        'bildirim birlikte daha etkilidir.',
    icon: Icons.no_drinks_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Sürekli',
    metadata: {'trackingKind': 'avoid', 'weeklyTarget': '2-3'},
    items: [
      TemplateItem(name: 'Hedef belirle', detail: 'Haftada 2-3 temiz gün'),
      TemplateItem(name: 'Her günü kaydet', detail: 'İçtin mi, içmedin mi'),
      TemplateItem(
        name: 'Kademeli artır',
        detail: 'Hedef gün sayısını yükselt',
      ),
    ],
    evidence: EvidenceCard(
      level: EvidenceLevel.cohort,
      citations: [
        Citation(
          source: 'O\'Donnell A et al. (2014) — Alcohol and Alcoholism',
          level: EvidenceLevel.systematicReview,
          finding:
              '24 derleme / 56 RKÇ: kısa müdahaleler haftalık alkol tüketimini 19-51 g azalttı; içilmeyen gün sayısını artırmak temel mekanizmaydı.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC3865817/',
        ),
      ],
      caveat:
          '"2-3 gün" için kesin RKÇ kanıtı yok; fayda ağırlıklı olarak riskli içicilerde (AUDIT >8). Tek başına kayıt; hedef + geri bildirimle birleştiğinde daha etkilidir.',
      safety:
          'KRİTİK: Alkol kullanım bozukluğunda ani azaltma yoksunluk krizi (nöbet, deliryum tremens) riski taşır — klinik gözetim zorunludur. Bağımlılık şüphesinde profesyonele danış.',
    ),
  );

  static final _dryJanuary = const PresetTemplate(
    id: 'dry_january',
    title: 'Geçici Çekimserlik (Dry January)',
    subtitle: '28+ gün alkolsüz · biyolojik reset',
    description:
        'En az 28 gün alkol tüketme. Başlangıç tarihini kaydet, her temiz '
        'günü işaretle. Karaciğer enzimleri, insülin direnci ve kan '
        'basıncındaki kazanımlar ~4. haftada belirginleşme eğilimindedir.',
    rationale:
        '1 aylık çekimserlik insülin direncini, karaciğer enzimlerini ve kan '
        'basıncını iyileştirir; çoğu kişi 6 ay sonra bile daha az içer.',
    icon: Icons.event_available_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.intermediate,
    duration: '28 gün',
    metadata: {'durationDays': 28},
    items: [
      TemplateItem(name: 'Başlangıç', detail: 'Tarihi kaydet'),
      TemplateItem(name: 'Her temiz gün', detail: 'İşaretle, seriyi kur'),
      TemplateItem(name: '28 günü tamamla', detail: 'Kazanımlar ~4. haftada'),
    ],
    evidence: EvidenceCard(
      level: EvidenceLevel.cohort,
      citations: [
        Citation(
          source: 'Mehta G et al. (2018) — BMJ Open',
          level: EvidenceLevel.cohort,
          finding:
              '1 aylık çekimserlik (n=94): insülin direncinde %25 azalma, GGT/ALT/AST düşüşü, kan basıncında ~5 mmHg azalma.',
          url: 'https://pubmed.ncbi.nlm.nih.gov/29730627/',
        ),
        Citation(
          source: 'Strowger M et al. (2025) — Alcohol and Alcoholism',
          level: EvidenceLevel.systematicReview,
          finding:
              '16 çalışma: başarılı katılımcılarda AUDIT skoru 1-6 ay düştü, uyku kalitesi %10 arttı.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC12415855/',
        ),
      ],
      caveat:
          '16 çalışmadan yalnızca 1\'i RKÇ; geri kalanı motive gönüllülerle gözlemsel (hayatta-kalma yanlılığı). "4. hafta" eşiği çalışmalarda doğrudan referanslı değil; kısmi azaltma da fayda sağlayabilir.',
      safety:
          'KRİTİK: Alkol kullanım bozukluğunda yönetilmemiş ani çekimserlik yoksunluk krizi riski taşır — medikal denetim gerekir. AUDIT skoru ≥15 olanlar klinisyene yönlendirilmelidir.',
    ),
  );

  static final _auditSelfCheck = const PresetTemplate(
    id: 'audit_self_check',
    title: 'AUDIT Öz-Değerlendirmesi',
    subtitle: 'Riskli kullanımı erken yakala',
    description:
        'AUDIT-10 testini 3 ayda bir uygula. Skor ≥8 riskli kullanımı, ≥15 '
        'klinik değerlendirme gereğini işaret eder. Haftalık tüketimi standart '
        'birim (10 g saf alkol) cinsinden kaydet.',
    rationale:
        'AUDIT, riskli içiciyi yüksek duyarlılıkla (≥8 kesim, ~%91 duyarlılık) '
        'saptar ve kısa müdahalenin ön koşuludur.',
    icon: Icons.fact_check_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.beginner,
    duration: '3 ayda bir',
    metadata: {'tool': 'AUDIT-10', 'riskCutoff': 8},
    items: [
      TemplateItem(name: 'AUDIT-10 doldur', detail: '10 soruluk standart test'),
      TemplateItem(
        name: 'Skoru yorumla',
        detail: '≥8 riskli · ≥15 klinik değerlendirme',
      ),
      TemplateItem(name: 'Haftalık birim', detail: 'Standart içki cinsinden'),
    ],
    evidence: EvidenceCard(
      level: EvidenceLevel.systematicReview,
      citations: [
        Citation(
          source:
              'Reinert DF, Allen JP (2007) — Alcoholism: Clin. & Exp. Research',
          level: EvidenceLevel.systematicReview,
          finding:
              'AUDIT erkeklerde ~%91 duyarlılık / %86 özgüllük; ≥8 kesim puanı riskli içiciyi doğru saptadı.',
          url:
              'https://auditscreen.org/cmsb/uploads/2007-the-alcohol-use-disorders-identification-test_-an-update-of-research-findings.pdf',
        ),
      ],
      caveat:
          'AUDIT bir TARAMA aracıdır, tanı koymaz. Standart içki birimi ülkeden ülkeye değişir (UK 8 g, US 14 g) — kullanıcıya referans birim açıklanmalıdır.',
      safety:
          'Skoru ≥15 olanlar uygulama içi hedef yerine KLİNİSYENE yönlendirilmelidir. Bağımlılık şüphesinde profesyonel değerlendirme zorunludur.',
    ),
  );

  static final _sleepAlcoholLink = const PresetTemplate(
    id: 'sleep_alcohol_link',
    title: 'Uyku-Alkol İlişkisini İzle',
    subtitle: 'REM bastırması · kişisel eşik',
    description:
        'İçki içilen her gece ertesinde uyku kaliteni 0-10 arası kaydet. '
        '2+ standart içki bile REM uykusunu bastırır; biriken veriyle kişisel '
        'eşiğini bul.',
    rationale:
        'Düşük doz alkol bile REM süresini ve gecikmesini doz-bağımlı kısaltır; '
        'uyku sorunları nüksetme için bağımsız bir risk faktörüdür.',
    icon: Icons.bedtime_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Sürekli',
    metadata: {'metric': 'sleep_quality_0_10'},
    items: [
      TemplateItem(name: 'İçki gecesini işaretle', detail: 'Kaç standart içki'),
      TemplateItem(name: 'Ertesi uyku', detail: 'Kaliteyi 0-10 puanla'),
      TemplateItem(name: 'Eşiğini gör', detail: 'Biriken veriyle örüntü çıkar'),
    ],
    evidence: EvidenceCard(
      level: EvidenceLevel.systematicReview,
      citations: [
        Citation(
          source: 'Cheng P et al. (2024) — Sleep Medicine Reviews',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '27 çalışma meta-analizi: düşük doz alkol (~≤3 içki) bile REM gecikmesini ve REM süresini anlamlı kısalttı (doz-yanıt).',
          url:
              'https://www.sciencedirect.com/science/article/pii/S1087079224001345',
        ),
      ],
      caveat:
          'Öznel uyku skoru polisomnografiyle birebir örtüşmeyebilir. Kişisel eşik cinsiyet, vücut ağırlığı, içki türü ve zamanına göre büyük değişir.',
      safety:
          'Uyku sorunları çok faktörlüdür; ilişki belirlendikten sonra apne/anksiyete gibi nedenler değerlendirilmeli. Karaciğer hastalığı/AUD şüphesinde klinisyene danış.',
    ),
  );

  static final _urgeSurfing = const PresetTemplate(
    id: 'urge_surfing',
    title: 'Urge Surfing — Arzu Farkındalığı',
    subtitle: 'Arzuyu dalga gibi izle',
    description:
        'İçme isteği geldiğinde zamanı, yoğunluğu (0-10) ve tetikleyiciyi '
        'kaydet. Arzuya boyun eğmeden, geçip gidecek bir dalga gibi izle. '
        'Kayıt biriktikçe tetikleyici örüntüleri belirir.',
    rationale:
        'Farkındalık temelli teknikler arzulamayı azaltır; isteği bastırmak '
        'yerine yargısız gözlemlemek "dalga" geçene kadar dayanmayı '
        'kolaylaştırır.',
    icon: Icons.waves_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.intermediate,
    duration: 'Gerektiğinde',
    metadata: {'technique': 'urge_surfing'},
    items: [
      TemplateItem(name: 'İsteği fark et', detail: 'Bastırma, gözlemle'),
      TemplateItem(
        name: 'Kaydet',
        detail: 'Zaman · yoğunluk (0-10) · tetikleyici',
      ),
      TemplateItem(
        name: 'Dalgayı izle',
        detail: 'Geçmesini bekle',
        note: 'Arzu bir dalga gibi yükselir ve düşer.',
      ),
    ],
    evidence: EvidenceCard(
      level: EvidenceLevel.cohort,
      citations: [
        Citation(
          source: 'Bowen S et al. (2014) — JAMA Psychiatry',
          level: EvidenceLevel.rct,
          finding:
              'RKÇ (n=286, 12 ay): farkındalık temelli relaps önleme madde kullanım relapsını ve ağır içme günlerini azalttı (HR 0.47).',
          url:
              'https://www.researchgate.net/publication/260950252_Relative_Efficacy_of_Mindfulness-Based_Relapse_Prevention_Standard_Relapse_Prevention_and_Treatment_as_Usual_for_Substance_Use_Disorders_A_Randomized_Clinical_Trial',
        ),
      ],
      caveat:
          'İlgili meta-analizde yüksek heterojenite (I²=92%) nedeniyle GRADE kalitesi düşük. RKÇ\'lerin çoğu AUD tanılı kişilerle; tek başına dijital uygulamanın klinik etkisi doğrudan kanıtlanmamıştır.',
      safety:
          'Eş zamanlı anksiyete/depresyonda arzuları yalnız gözlemlemek tetikleyici olabilir — klinisyen rehberliği önerilir; sosyal destekle birleştir.',
    ),
  );

  // ── Yeni: duruş / ergonomi / hareketsizlik (eksik-alan araştırmasından) ──

  static final _sittingBreaks = const PresetTemplate(
    id: 'sitting_breaks',
    title: '30 Dakikada Bir Hareket Molası',
    subtitle: 'Otururken her 30 dk · 2-5 dk yürü',
    description:
        'Her 20-30 dakikalık kesintisiz oturmadan sonra 2-5 dakika hafif '
        'tempolu yürü. Ayakta durmak tek başına yeterli değil — yürümek hem '
        'glikozu hem insülini düşürür.',
    rationale:
        'Yemek sonrası kısa yürüyüş molaları kan şekeri ve insülin yükselişini '
        'azaltır; etki en çok metabolik riski olanlarda belirgindir.',
    icon: Icons.directions_walk_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.beginner,
    duration: 'İş günü boyunca',
    metadata: {'interval': '20-30min', 'breakDuration': '2-5min'},
    items: [
      TemplateItem(name: 'Zamanlayıcı kur', detail: 'Her 30 dk hatırlatma'),
      TemplateItem(name: '2-5 dk yürü', detail: 'Hafif tempo'),
      TemplateItem(
        name: 'Hareket et',
        detail: 'Sadece ayakta durmak yeterli değil',
      ),
    ],
    evidence: EvidenceCard(
      level: EvidenceLevel.cohort,
      citations: [
        Citation(
          source: 'Buffey AJ et al. (2022) — Sports Medicine',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '7 RKÇ (n=461): hafif tempolu yürüyüş molası yemek-sonrası glikoz ve insülini azalttı; yürümek ayakta durmaktan üstün.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC9325803/',
        ),
      ],
      caveat:
          'Neredeyse tüm RKÇ tek-günlük laboratuvar tasarımı; bu sıklığın uzun-vadeli klinik etkisi büyük çalışmalarla kanıtlanmadı (WHO 2020: kantitatif mola aralığı için yetersiz kanıt). Fayda en çok metabolik riski olanlarda.',
      safety:
          'Ortostatik hipotansiyonda yavaş kalk (özellikle yaşlılar / antihipertansif kullananlar). Diz/kalça osteoartritinde yürüyüş yerine uyarlanmış hareket tercih edilebilir.',
    ),
  );

  static final _sitStandDesk = const PresetTemplate(
    id: 'sit_stand_desk',
    title: 'Yükseklik Ayarlı Masa',
    subtitle: 'Oturma süresini azalt · ağrı',
    description:
        'Oturma-kalkma masasını AKTİF kullanarak günlük oturma süreni ~68-88 '
        'dakika azalt. Masanın tek başına işe yaraması için davranışsal '
        'hatırlatıcılarla destekle.',
    rationale:
        'Ergonomik müdahaleler bel/sırt/boyun ağrısını küçük ama anlamlı ölçüde '
        'azaltır; ancak masa tek başına değil, hatırlatıcı + hareketle birlikte '
        'fayda verir.',
    icon: Icons.desktop_windows_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Sürekli',
    metadata: {'reduceSitting': '68-88min'},
    items: [
      TemplateItem(name: 'Otur-kalk değiştir', detail: 'Gün içinde dönüşümlü'),
      TemplateItem(name: 'Hatırlatıcı kur', detail: 'Masa tek başına yetmez'),
      TemplateItem(name: 'Hareketle birleştir', detail: 'Yürüyüş molalarıyla'),
    ],
    evidence: EvidenceCard(
      level: EvidenceLevel.systematicReview,
      citations: [
        Citation(
          source: 'Santos W et al. (2025) — Journal of Clinical Medicine',
          level: EvidenceLevel.systematicReview,
          finding:
              '24 RKÇ (n=4.086): ergonomik müdahaleler bel (OR 0.53), üst sırt (0.61) ve boyun (0.59) ağrısını azalttı; etki büyüklükleri küçük.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC12073017/',
        ),
      ],
      caveat:
          'Davranışsal hatırlatıcı olmadan sit-stand masalar oturma süresinde kalıcı azalma sağlamaz. Etki büyüklükleri küçük (OR ~0.5-0.6); çoğu RKÇ takibi <6 ay.',
      safety:
          'Uzun süre hareketsiz AYAKTA durmak da alt-ekstremite yorgunluğu ve varis riski taşır; genel fiziksel aktivitenin yerini tutmaz.',
    ),
  );

  static final _ergonomicSetup = const PresetTemplate(
    id: 'ergonomic_setup',
    title: 'Ergonomik Çalışma İstasyonu',
    subtitle: 'Monitör · dirsek · bilek · sandalye',
    description:
        'Monitörün üst kenarı göz hizasında veya biraz altında, 50-70 cm '
        'uzakta; dirsekler ~90°, bilekler nötr; sandalye bel desteğiyle '
        'kalçalar ~90-100°. Egzersizle birleştir.',
    rationale:
        'Çok bileşenli ergonomik düzenleme boyun ağrısını azaltır; spesifik '
        'açı/mesafe parametreleri uzman konsensüsü + biyomekanik modellemeye '
        'dayanır.',
    icon: Icons.chair_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Bir kez kur + sürdür',
    metadata: {'monitor': 'eye_level', 'elbows': '90deg'},
    items: [
      TemplateItem(
        name: 'Monitör',
        detail: 'Üst kenar göz hizası, 50-70 cm uzak',
      ),
      TemplateItem(name: 'Dirsek/bilek', detail: '~90°, bilek nötr'),
      TemplateItem(name: 'Sandalye', detail: 'Bel desteği, kalça ~90-100°'),
    ],
    evidence: EvidenceCard(
      level: EvidenceLevel.systematicReview,
      citations: [
        Citation(
          source: 'Santos W et al. (2025) — Journal of Clinical Medicine',
          level: EvidenceLevel.systematicReview,
          finding:
              '24 RKÇ: çok bileşenli ergonomik müdahaleler boyun ağrısını azalttı (OR 0.59); etki küçük, fonksiyonel yetersizlikte anlamlı iyileşme yok.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC12073017/',
        ),
      ],
      caveat:
          'Spesifik parametreler (monitör yüksekliği, dirsek açısı) RKÇ\'den değil uzman konsensüsü ve biyomekanik modellemeden gelir; bireysel anatomi evrensel reçeteyi sınırlar. Ergonomi tek başına, egzersiz olmadan ağrı için daha az etkilidir.',
      safety:
          'Servikal omurga rahatsızlığı olanlar önemli çalışma istasyonu değişikliklerinden önce fizyoterapiste danışmalıdır.',
    ),
  );

  // ── Kadın fizyolojisi: dismenore & perimenopoz pratikleri ──────────────
  static final _periodHeatTherapy = const PresetTemplate(
    id: 'period_heat_therapy',
    title: 'Adet Ağrısına Lokal Isı',
    subtitle: 'Dismenore · ibuprofen kadar etkili',
    description:
        'Adet ağrısı (dismenore) günlerinde alt karın/bel bölgesine ~40°C '
        'lokal ısı uygula: günde 8-12 saat sıcak su torbası, ısı sargısı veya '
        'termofor, özellikle ağrının en yoğun olduğu ilk 1-2 gün. Döngüye-bağlı '
        'bir alışkanlık olarak takip et.',
    rationale:
        'Lokal ısı tedavisi primer dismenore ağrısını plaseboya göre anlamlı '
        'azaltır; RKÇ\'lerde etkisi ibuprofen kadar güçlü, asetaminofenden '
        'üstün bulunmuştur. İlaç gerektirmeyen, yan etkisi çok düşük bir '
        'öz-bakım seçeneği.',
    icon: Icons.local_fire_department_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Adet günleri',
    metadata: {'phase': 'menstrual'},
    evidence: EvidenceCard(
      level: EvidenceLevel.systematicReview,
      citations: [
        Citation(
          source: 'Jo J, Lee SH (2018) — Scientific Reports 8:16252',
          level: EvidenceLevel.systematicReview,
          finding:
              '6 RKÇ meta-analizi: ısı tedavisi menstrüel ağrıyı plasebo ve analjeziklere kıyasla azalttı.',
          url: 'https://www.nature.com/articles/s41598-018-34303-z',
        ),
        Citation(
          source: 'Akin MD et al. (2001) — Obstetrics & Gynecology 97(3)',
          level: EvidenceLevel.rct,
          finding:
              'Sürekli düşük-düzey topikal ısı (~12 saat/gün) primer dismenorede ibuprofen 400 mg kadar etkiliydi.',
          url: 'https://pubmed.ncbi.nlm.nih.gov/11239634/',
        ),
      ],
      caveat:
          'Meta-analizdeki çalışmaların sayısı az ve kalitesi değişken; etki genelde kısa sürelidir (uygulama sırasında).',
      safety:
          'Cilt yanığını önlemek için kaynağı doğrudan cilde değil ince kumaş üzerine koy, uyurken yüksek ısıda bırakma. Ağrı her ay ısı/ilaçla geçmeyecek kadar şiddetliyse, adet dışı pelvik ağrı, anormal kanama veya yeni başlayan şiddetli ağrı varsa sekonder nedenler (endometriozis vb.) için hekime/jinekoloğa başvur.',
    ),
    items: [
      TemplateItem(
        name: '~40°C lokal ısı',
        detail: 'Alt karın/bel, ince kumaş üzerine',
      ),
      TemplateItem(
        name: 'İlk 1-2 gün öncelikli',
        detail: 'Ağrının en yoğun zamanı',
      ),
      TemplateItem(name: 'Döngüye bağla', detail: 'Ağrılı günleri işaretle'),
    ],
  );

  static final _perimenopauseCbti = const PresetTemplate(
    id: 'perimenopause_cbti',
    title: 'Perimenopoz Uykusu için CBT-I',
    subtitle: 'Uyku-kısıtlama + uyaran-kontrolü',
    description:
        'Perimenopozda uyku sorunu (özellikle sıcak basmasıyla bölünen uyku) '
        'için bilişsel-davranışçı uyku protokolü uygula: sabit kalkış saati, '
        'yatakta yalnızca uykulu hissedince uzanma, 20 dk uyuyamazsan yataktan '
        'kalk, yatak-zamanını gerçek uyku süresine göre daralt. Uyku/sıcak '
        'basması günlüğüyle takip et.',
    rationale:
        'MsFLASH RKÇ\'si: CBT-I sıcak basması olan peri/postmenopozal kadınlarda '
        'uykusuzluk şiddetini belirgin azalttı (ISI -9.9 puan; %70-84\'ü '
        '"uykusuzluk yok" düzeyine geldi). Sıcak basması SIKLIĞINI değil, '
        'uykuyu ve semptomun yaşamı bozma etkisini iyileştirir.',
    icon: Icons.bedtime_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.intermediate,
    duration: '6-8 hafta',
    metadata: {'phase': 'perimenopause'},
    evidence: EvidenceCard(
      level: EvidenceLevel.rct,
      citations: [
        Citation(
          source:
              'McCurry SM et al. (2016) — JAMA Internal Medicine 176(7) (MsFLASH)',
          level: EvidenceLevel.rct,
          finding:
              'n=106 RKÇ: telefon-tabanlı CBT-I ile ISI skoru 9.9 puan düştü; %70-84\'ü uykusuzluk-yok aralığında. Sıcak basması sıklığı değişmedi.',
          url: 'https://pubmed.ncbi.nlm.nih.gov/27213646/',
        ),
      ],
      caveat:
          'Tek merkezli MsFLASH RKÇ\'si; CBT-I sıcak basmasının sıklığını değil uykuyu iyileştirir. En iyi sonuç için terapist desteği/yapılandırılmış program gerekebilir.',
      safety:
          'Uyku-kısıtlama gündüz uykululuğunu artırabilir; araç kullanıyorsan dikkat et. Şiddetli/dirençli vazomotor semptomlar, gece terlemesiyle birlikte kilo kaybı veya düzensiz/yeniden başlayan kanama varsa hekime başvur; menopozal hormon tedavisi bir seçenek olabilir, doktorunla değerlendir.',
    ),
    items: [
      TemplateItem(name: 'Sabit kalkış saati', detail: 'Hafta sonu dahil'),
      TemplateItem(
        name: 'Uykulu değilsen yataktan kalk',
        detail: '20 dk kuralı',
        note: 'Yatağı yalnızca uykuyla ilişkilendir (uyaran-kontrolü).',
      ),
      TemplateItem(
        name: 'Uyku/sıcak basması günlüğü',
        detail: 'Her gün kısa not',
      ),
    ],
  );
}
