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
      ];

  static final _atomicHabits = PresetTemplate(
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
    metadata: const {'framework': 'atomic_habits', 'author': 'James Clear'},
    evidence: const EvidenceCard(
      level: EvidenceLevel.rct,
      citations: [
        Citation(
          source: 'Keller J et al. (2021) — British Journal of Health Psychology',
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
    items: const [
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

  static final _miracleMorning = PresetTemplate(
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
    metadata: const {'framework': 'SAVERS', 'totalMinutes': 60},
    evidence: const EvidenceCard(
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
    items: const [
      TemplateItem(name: 'S — Silence', detail: '10 dk meditasyon/sessizlik'),
      TemplateItem(name: 'A — Affirmations', detail: '10 dk olumlu beyanlar'),
      TemplateItem(name: 'V — Visualization', detail: '10 dk gün/hedef görselleştirme'),
      TemplateItem(name: 'E — Exercise', detail: '10 dk antrenman/yoga'),
      TemplateItem(name: 'R — Reading', detail: '10 dk gelişim kitabı'),
      TemplateItem(name: 'S — Scribing', detail: '10 dk günlük/yazı'),
    ],
  );

  static final _seventyFiveHard = PresetTemplate(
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
    metadata: const {'restartOnSkip': true, 'difficulty': 'extreme'},
    evidence: const EvidenceCard(
      level: EvidenceLevel.cohort,
      citations: [
        Citation(
          source: 'Lally P et al. (2010) — European Journal of Social Psychology',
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
    items: const [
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

  static final _tinyHabits = PresetTemplate(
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
    metadata: const {'framework': 'Fogg Behavior Model'},
    evidence: const EvidenceCard(
      level: EvidenceLevel.expertConsensus,
      citations: [
        Citation(
          source: 'Keller J et al. (2021) — British Journal of Health Psychology',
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
    items: const [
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

  static final _deepWorkRoutine = PresetTemplate(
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
    metadata: const {'blockMinutes': 90, 'blocksPerDay': '2-4'},
    evidence: const EvidenceCard(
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
    items: const [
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

  static final _morningStack = PresetTemplate(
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
    metadata: const {'totalMinutes': 60},
    evidence: const EvidenceCard(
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
    items: const [
      TemplateItem(name: '06:30 Uyanış', detail: 'Alarm dışarıda — kalkmak için yürümeli'),
      TemplateItem(name: '06:35 Güneş ışığı', detail: '10 dk dışarı (Huberman protokolü)'),
      TemplateItem(name: '06:45 1 bardak su', detail: 'Sodyum + limon ops.'),
      TemplateItem(name: '06:50 Hareket', detail: '15 dk yoga/yürüyüş/mobility'),
      TemplateItem(name: '07:05 Duş + giyinme', detail: 'Soğuk duş ops. (Huberman)'),
      TemplateItem(name: '07:20 Kahvaltı', detail: 'Protein + lif ağırlıklı'),
      TemplateItem(name: '07:30 Günlük planlama', detail: '3 öncelik + 1 derin iş'),
    ],
  );

  static final _eveningStack = PresetTemplate(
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
    metadata: const {'startBeforeBed': 90},
    evidence: const EvidenceCard(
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
    items: const [
      TemplateItem(name: '21:30 Ekran kapansın', detail: 'Mavi ışık filtresi açık'),
      TemplateItem(name: '21:35 Sıcak duş', detail: 'Cilt damarları açılır'),
      TemplateItem(name: '21:50 Loş ışık', detail: 'Sadece kırmızı/sarı lamba'),
      TemplateItem(name: '22:00 Okuma', detail: 'Fiziksel kitap, kurgu tercih'),
      TemplateItem(name: '22:20 Şükran journal', detail: '3 madde gün için minnet'),
      TemplateItem(name: '22:30 Yatak', detail: 'Aynı saat her gece'),
    ],
  );

  static final _digitalDetox = PresetTemplate(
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
    metadata: const {'social_media_block': true},
    evidence: const EvidenceCard(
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
    items: const [
      TemplateItem(name: 'Gün 1', detail: 'Bütün sosyal app sil (geri yüklenebilir)'),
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

  static final _consistentSleepSchedule = PresetTemplate(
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
    metadata: const {'anchor': 'wake_time'},
    items: const [
      TemplateItem(
        name: 'Kalkma saatini sabitle',
        detail: 'Hafta sonu dahil ±30 dk',
        note: 'Sirkadiyen çapan budur — önce bunu oturt.',
      ),
      TemplateItem(name: 'Yatma saatini sabitle', detail: '±30-60 dk pencere'),
      TemplateItem(name: 'Uyanınca ışık al', detail: '10-30 dk gün ışığı'),
    ],
    evidence: const EvidenceCard(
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

  static final _morningSunlight = PresetTemplate(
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
    metadata: const {'timeOfDay': 'morning', 'minutes': '10-30'},
    items: const [
      TemplateItem(name: 'Zamanlama', detail: 'Uyanıştan sonraki 60 dk içinde'),
      TemplateItem(name: 'Süre', detail: '10-30 dk (bulutlu: 20-30 dk)'),
      TemplateItem(
        name: 'Kural',
        detail: 'Güneş gözlüğü yok',
        note: 'Doğrudan güneşe bakma — pencere camı arkasından zayıftır.',
      ),
    ],
    evidence: const EvidenceCard(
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
          source:
              'Figueiro MG & Rea MS (2012) — Int. Journal of Endocrinology',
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

  static final _lutealHrvRest = PresetTemplate(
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
    metadata: const {'signal': 'HRV', 'phase': 'luteal'},
    items: const [
      TemplateItem(
          name: 'Taban çizgisi kur', detail: 'En az 2-3 tam döngü HRV verisi'),
      TemplateItem(
          name: 'Luteal fazı izle',
          detail: 'HRV taban altına düşerse dinlenme sinyali'),
      TemplateItem(
        name: 'Bütüncül yorumla',
        detail: 'Uyku, semptomlar ve subjektif iyilikle birlikte',
        note: 'HRV tek başına karar verici olmamalı.',
      ),
    ],
    evidence: const EvidenceCard(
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
}
