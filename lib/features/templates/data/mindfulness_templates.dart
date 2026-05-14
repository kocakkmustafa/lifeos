import 'package:flutter/material.dart';
import 'package:lifeos/features/templates/models/preset_template.dart';

/// Meditasyon, nefes egzersizleri ve şükran şablonları.
///
/// Referanslar: Andrew Huberman protocols, Wim Hof Method, Vipassana,
/// Headspace/Calm pedagojisi, Tim Ferriss morning routines.
class MindfulnessTemplates {
  static List<PresetTemplate> get all => [
        ..._breathingPresets,
        ..._meditationPresets,
        ..._gratitudePresets,
      ];

  // ════════════════════════════════════════════════════════════════════
  // NEFES EGZERSİZLERİ
  // ════════════════════════════════════════════════════════════════════

  static final _breathingPresets = [
    _boxBreathing,
    _fourSevenEight,
    _wimHof,
    _physiologicalSigh,
    _coherentBreathing,
  ];

  static final _boxBreathing = PresetTemplate(
    id: 'box_breathing',
    title: 'Box Breathing (4-4-4-4)',
    subtitle: 'Navy SEAL · Anksiyete kontrolü',
    description:
        '4 sn nefes al, 4 sn tut, 4 sn ver, 4 sn boş tut. 5-10 dakika '
        'tekrarla. Stres anlarında, sunum öncesi, uyku öncesi.',
    rationale:
        'Vagus sinirini aktive eder → parasempatik moda geçiş. SEAL\'lar '
        'savaş öncesi kullanır. Kalp hızı 5-10 atış düşer, kortizol baskılanır.',
    icon: Icons.crop_square_outlined,
    domain: TemplateDomain.breathing,
    difficulty: TemplateDifficulty.beginner,
    duration: '5-10 dk',
    metadata: const {'inhale': 4, 'hold1': 4, 'exhale': 4, 'hold2': 4},
    items: const [
      TemplateItem(name: '1. Nefes al', detail: '4 sn burundan'),
      TemplateItem(name: '2. Tut', detail: '4 sn'),
      TemplateItem(name: '3. Nefes ver', detail: '4 sn ağızdan yavaşça'),
      TemplateItem(name: '4. Boş tut', detail: '4 sn'),
      TemplateItem(name: 'Tekrar', detail: '5-10 dakika'),
    ],
  );

  static final _fourSevenEight = PresetTemplate(
    id: '4_7_8_breathing',
    title: '4-7-8 Nefes (Dr. Weil)',
    subtitle: 'Uyku başlatıcı · 60 saniye',
    description:
        '4 sn nefes al, 7 sn tut, 8 sn ver. 4 tekrar = 1 set. Yatakta '
        'uyumadan önce. Dr. Andrew Weil "anksiyete için doğal trankilizan".',
    rationale:
        '8 sn nefes verme parasempatik baskınlaşmayı tetikler. Uzun nefes '
        'vermenin CO2 yumuşak artışı uyku başlangıcını hızlandırır. '
        'Çoğu kişide ilk seansta etkili.',
    icon: Icons.bedtime_outlined,
    domain: TemplateDomain.breathing,
    difficulty: TemplateDifficulty.beginner,
    duration: '60 saniye',
    metadata: const {'inhale': 4, 'hold': 7, 'exhale': 8, 'cycles': 4},
    items: const [
      TemplateItem(name: '1. Nefes al', detail: '4 sn burundan'),
      TemplateItem(name: '2. Tut', detail: '7 sn'),
      TemplateItem(name: '3. Nefes ver', detail: '8 sn ıslıkla ağızdan'),
      TemplateItem(name: 'Tekrar', detail: '4 kez'),
    ],
  );

  static final _wimHof = PresetTemplate(
    id: 'wim_hof',
    title: 'Wim Hof Method',
    subtitle: 'Hiperventilasyon + nefes tutma',
    description:
        '30-40 derin hızlı nefes → tüm nefesi ver → tut (nefes açlığına '
        'kadar). 3-4 tur. Bağışıklık + soğuk toleransı + enerji.',
    rationale:
        'Hollanda klinik çalışmaları: bağışıklık tepkisi modülasyonu (Kox '
        'et al. PNAS 2014). Kontrollü stres → resilience. Sadece yatakta/'
        'oturarak yap — suda/araba kullanırken YASAK.',
    icon: Icons.air_outlined,
    domain: TemplateDomain.breathing,
    difficulty: TemplateDifficulty.intermediate,
    duration: '10-15 dk',
    metadata: const {'rounds': 4, 'warning': 'not_in_water_or_driving'},
    items: const [
      TemplateItem(
        name: 'Tur 1: 30 hızlı nefes',
        detail: 'Derin al, hafif ver',
        note: 'Hiperventilasyon — baş döner, normal.',
      ),
      TemplateItem(
        name: 'Tüm nefesi ver',
        detail: 'Akciğer boşalsın',
        note: 'Tutma süresini ölç (saatte kronometre).',
      ),
      TemplateItem(
        name: 'Tut (nefes açlığına kadar)',
        detail: '~60-90 sn (deneyimli 3+ dk)',
        note: 'Tepe noktada derin nefes al, 15 sn tut.',
      ),
      TemplateItem(name: 'Tur 2-4', detail: 'Aynı protokol'),
    ],
  );

  static final _physiologicalSigh = PresetTemplate(
    id: 'physiological_sigh',
    title: 'Fizyolojik İç Çekme',
    subtitle: 'Huberman · 30 saniyede stres düşür',
    description:
        '2 kez burundan kısa nefes al (ikincisini ilkinin üzerine), 1 uzun '
        'nefes ağızdan ver. 1-3 tekrar = anlık stres düşüşü.',
    rationale:
        'Stanford Huberman Lab: iç çekme refleksi otonom sistemin doğal '
        'stres bırakma mekanizması. Akciğer alveolleri yeniden açılır, CO2 '
        'hızla atılır. En hızlı stres düşürme yöntemi.',
    icon: Icons.bolt_outlined,
    domain: TemplateDomain.breathing,
    difficulty: TemplateDifficulty.beginner,
    duration: '30 saniye',
    metadata: const {'researcher': 'Huberman Lab'},
    items: const [
      TemplateItem(
        name: 'İlk nefes',
        detail: 'Burundan orta yoğunlukta al',
      ),
      TemplateItem(
        name: 'İkinci nefes (üstüne)',
        detail: 'Burundan kısa ek nefes',
      ),
      TemplateItem(
        name: 'Uzun ver',
        detail: 'Ağızdan tüm nefesi yavaşça ver',
      ),
      TemplateItem(name: '1-3 kez tekrar', detail: 'Genelde 1 yeterli'),
    ],
  );

  static final _coherentBreathing = PresetTemplate(
    id: 'coherent_breathing',
    title: 'Coherent Breathing (5.5/5.5)',
    subtitle: 'HRV artırma · Meditasyon hazırlık',
    description:
        '5.5 sn nefes al, 5.5 sn nefes ver. Dakikada 5.5 nefes. 5-20 dk '
        'her gün. Heart Rate Variability\'yi maksimize eder.',
    rationale:
        'Stephen Elliott araştırması: dakikada 5-6 nefes optimum vagal tonu. '
        'HRV biofeedback kliniklerinin temel protokolü. Anksiyete, '
        'depresyon, hipertansiyon için kanıtlı.',
    icon: Icons.favorite_border_outlined,
    domain: TemplateDomain.breathing,
    difficulty: TemplateDifficulty.beginner,
    duration: '5-20 dk',
    metadata: const {'inhale': 5.5, 'exhale': 5.5, 'breathsPerMinute': 5.5},
    items: const [
      TemplateItem(name: 'Otur veya yat', detail: 'Rahat pozisyon'),
      TemplateItem(name: 'Nefes al', detail: '5.5 sn (sayar app kullan)'),
      TemplateItem(name: 'Nefes ver', detail: '5.5 sn'),
      TemplateItem(name: 'Sürekli 5-20 dk', detail: 'Hiç durmadan'),
    ],
  );

  // ════════════════════════════════════════════════════════════════════
  // MEDİTASYON PROGRAMLARI
  // ════════════════════════════════════════════════════════════════════

  static final _meditationPresets = [
    _mindfulness10Day,
    _vipassana,
    _lovingKindness,
    _bodyScanRelax,
    _morningMeditation10,
  ];

  static final _mindfulness10Day = PresetTemplate(
    id: 'mindfulness_10day',
    title: '10 Günlük Mindfulness',
    subtitle: 'Headspace tarzı başlangıç',
    description:
        '10 gün × 10 dakika. Her gün rehberli farkındalık. Nefes farkındalığı '
        'ile başla, gün gün uzat.',
    rationale:
        'Andy Puddicombe (Headspace kurucusu): meditasyona başlamak için '
        'en düşük eşik 10×10. Beyin değişiklikleri 8 hafta sonra fMRI\'da '
        'görünür (Sara Lazar Harvard). 10 gün başlangıç motivasyonu.',
    icon: Icons.self_improvement_outlined,
    domain: TemplateDomain.meditation,
    difficulty: TemplateDifficulty.beginner,
    duration: '10 gün × 10 dk',
    metadata: const {'sessions': 10, 'minutesPerSession': 10},
    items: const [
      TemplateItem(name: 'Gün 1-3', detail: 'Nefes farkındalığı'),
      TemplateItem(name: 'Gün 4-6', detail: 'Beden tarama'),
      TemplateItem(name: 'Gün 7-9', detail: 'Düşünce ve duygu fark etme'),
      TemplateItem(name: 'Gün 10', detail: 'Tüm tekniklerin entegrasyonu'),
    ],
  );

  static final _vipassana = PresetTemplate(
    id: 'vipassana',
    title: 'Vipassana — Geleneksel',
    subtitle: 'S.N. Goenka · 45 dk × 2 günde',
    description:
        'Geleneksel sessiz meditasyon. Sabah 45 dk, akşam 45 dk. Sesli '
        'rehber yok. Vücut duyumlarına saf gözlem (Vipassana = "öyle '
        'görmek").',
    rationale:
        'Geleneksel Theravada Budist tekniği. 10 günlük inzivada öğrenilir '
        'ama günlük pratik herkes için. Eşitlik (equanimity) geliştirir — '
        'reaktivite düşer, dayanıklılık artar.',
    icon: Icons.spa_outlined,
    domain: TemplateDomain.meditation,
    difficulty: TemplateDifficulty.advanced,
    duration: 'Sürekli (45 dk × 2)',
    metadata: const {'tradition': 'Theravada', 'lineage': 'Goenka'},
    items: const [
      TemplateItem(name: 'Sabah 06:00', detail: '45 dk oturuş'),
      TemplateItem(name: 'Akşam 19:00', detail: '45 dk oturuş'),
      TemplateItem(
        name: 'Tek görev',
        detail: 'Vücudu sistematik tarama',
        note: 'Tepeden tırnağa, tırnaktan tepeye, yargısız gözlem.',
      ),
    ],
  );

  static final _lovingKindness = PresetTemplate(
    id: 'loving_kindness',
    title: 'Loving-Kindness (Metta)',
    subtitle: 'Empati + öz-şefkat',
    description:
        '"Mutlu olayım, sağlıklı olayım, huzurlu olayım, kolay yaşayayım." '
        'Önce kendine, sonra sevdiklerine, sonra nötr kişilere, sonra zor '
        'kişilere, sonra tüm varlıklara.',
    rationale:
        'Barbara Fredrickson Loving-Kindness Lab: 7 hafta pratik → pozitif '
        'duygular %32 artış, vagal ton iyileşmesi, sosyal bağlılık güçlenmesi. '
        'Depresyon için klinik ek protokol.',
    icon: Icons.favorite_outline,
    domain: TemplateDomain.meditation,
    difficulty: TemplateDifficulty.intermediate,
    duration: '15-20 dk',
    metadata: const {'tradition': 'Theravada', 'effect': 'compassion'},
    items: const [
      TemplateItem(
        name: '1. Kendine',
        detail: '3-5 dk',
        note: 'Önce kendine şefkat — diğerleri için temel.',
      ),
      TemplateItem(name: '2. Sevdiğin biri', detail: '3 dk'),
      TemplateItem(name: '3. Nötr biri', detail: '3 dk (komşu, marketçi)'),
      TemplateItem(name: '4. Zor biri', detail: '3 dk'),
      TemplateItem(name: '5. Tüm varlıklar', detail: '3-5 dk'),
    ],
  );

  static final _bodyScanRelax = PresetTemplate(
    id: 'body_scan',
    title: 'Vücut Tarama (Body Scan)',
    subtitle: 'Yoga Nidra · derin rahatlama',
    description:
        '20-45 dk yatarak. Tepeden tırnağa sistematik dikkat. Uyku için '
        'mükemmel, gergin kasları çözer.',
    rationale:
        'MBSR (Mindfulness-Based Stress Reduction) ana tekniği. Jon '
        'Kabat-Zinn klinik çalışmaları: kronik ağrı, anksiyete, uyku '
        'bozuklukları için kanıtlı.',
    icon: Icons.airline_seat_recline_normal_outlined,
    domain: TemplateDomain.meditation,
    difficulty: TemplateDifficulty.beginner,
    duration: '20-45 dk',
    metadata: const {'position': 'lying', 'effect': 'relaxation'},
    items: const [
      TemplateItem(name: 'Yatay pozisyon', detail: 'Sırt üstü, eller serbest'),
      TemplateItem(name: 'Ayak parmakları → baş', detail: 'Her bölgeyi 30-60 sn'),
      TemplateItem(name: 'Yargısız gözlem', detail: 'Hissetmeden değil hissedeli'),
      TemplateItem(name: 'Bitir', detail: 'Tüm vücut bir bütün olarak'),
    ],
  );

  static final _morningMeditation10 = PresetTemplate(
    id: 'morning_meditation_10',
    title: 'Sabah Meditasyonu — 10 dk',
    subtitle: 'Günü kurmak için',
    description:
        'Yataktan kalkar kalkmaz 10 dk. 5 dk nefes farkındalığı + 3 dk '
        'gün niyetleri + 2 dk şükran.',
    rationale:
        'Sabah meditasyonu hipotalamik-pituitary-adrenal aksı düzenler. '
        'Gün boyu reaktif düşünce azalır, niyetli aksiyon artar. Tim '
        'Ferriss "5+ saat yapma" — sadece 10 dk yeter.',
    icon: Icons.brightness_5_outlined,
    domain: TemplateDomain.meditation,
    difficulty: TemplateDifficulty.beginner,
    duration: '10 dk',
    metadata: const {'timeOfDay': 'morning'},
    items: const [
      TemplateItem(name: '5 dk', detail: 'Nefes farkındalığı'),
      TemplateItem(name: '3 dk', detail: 'Gün niyetleri (3 öncelik)'),
      TemplateItem(name: '2 dk', detail: '3 şükran'),
    ],
  );

  // ════════════════════════════════════════════════════════════════════
  // ŞÜKRAN / JOURNAL PROMPTLARI
  // ════════════════════════════════════════════════════════════════════

  static final _gratitudePresets = [
    _basicGratitude,
    _morningPages,
    _stoicReflection,
  ];

  static final _basicGratitude = PresetTemplate(
    id: 'gratitude_3',
    title: '3 Şükran Pratiği',
    subtitle: 'Klasik · 5 dakika · kanıtlı',
    description:
        'Her gece 3 şey için minnet yaz. SPESİFİK ol — "ailem" değil, '
        '"akşam yemeğinde annemin gülüşü". Detay = duygu yoğunluğu.',
    rationale:
        'Sonja Lyubomirsky (How of Happiness): 6 hafta pratik → mutluluk '
        '%25 artış. Robert Emmons UC Davis çalışmaları: depresyon ve '
        'anksiyetede klinik düşüş.',
    icon: Icons.favorite_outline,
    domain: TemplateDomain.gratitude,
    difficulty: TemplateDifficulty.beginner,
    duration: '5 dk/gece',
    metadata: const {'evidenceLevel': 'A'},
    items: const [
      TemplateItem(
        name: '1. Küçük an',
        detail: 'Bugün gülümseten an',
        note: 'Spesifik detay — duygu, ses, görüntü.',
      ),
      TemplateItem(
        name: '2. Bir kişi',
        detail: 'Bir insan ve etkisi',
        note: 'Onun davranışı seni nasıl etkiledi?',
      ),
      TemplateItem(
        name: '3. Kendine ait bir şey',
        detail: 'Beden, yetenek, fırsat',
        note: 'Verili kabul ettiklerini fark et.',
      ),
    ],
  );

  static final _morningPages = PresetTemplate(
    id: 'morning_pages',
    title: 'Morning Pages — Julia Cameron',
    subtitle: 'Bilinç akışı · 3 sayfa el yazısı',
    description:
        'Sabah uyanır uyanmaz 3 sayfa el yazısı. Filtresiz, durmadan, '
        'hiçbir şeyi düzenlemeden. Bilinçaltını temizler.',
    rationale:
        'The Artist\'s Way (Julia Cameron): el yazısı + sansürsüz = '
        'kortikal "iç sansürcü" kapanır. Yaratıcı blok kırılır. 30 yıl '
        'sürede milyonlar tarafından test edildi.',
    icon: Icons.edit_outlined,
    domain: TemplateDomain.gratitude,
    difficulty: TemplateDifficulty.intermediate,
    duration: '20-30 dk',
    metadata: const {'pages': 3, 'medium': 'handwriting'},
    items: const [
      TemplateItem(
        name: 'Uyanır uyanmaz',
        detail: 'Yataktan çıkmadan veya hemen sonra',
      ),
      TemplateItem(
        name: '3 sayfa',
        detail: 'A4 veya defter — el yazısı',
        note: 'Bilgisayar yasak. Filtre kapanmıyor.',
      ),
      TemplateItem(
        name: 'Durma',
        detail: 'Yazacak şey yoksa "yazacak şey yok yazıyorum"',
      ),
      TemplateItem(
        name: 'Okuma',
        detail: '8 hafta sonra geri dön → kalıpları gör',
      ),
    ],
  );

  static final _stoicReflection = PresetTemplate(
    id: 'stoic_evening',
    title: 'Stoik Akşam Yansıması',
    subtitle: 'Marcus Aurelius · 3 soru',
    description:
        'Marcus Aurelius\'un Meditations\'tan: Bugün ne kötü yaptım? Ne '
        'iyi? Yarın için ne öğrendim? 10 dk yazılı veya zihinden.',
    rationale:
        'Stoacılar 2000 yıldır kullanıyor. Modern CBT (Cognitive Behavioral '
        'Therapy) bu pratikten doğdu. Düşünce-davranış farkındalığı için '
        'altın standart.',
    icon: Icons.brightness_3_outlined,
    domain: TemplateDomain.gratitude,
    difficulty: TemplateDifficulty.intermediate,
    duration: '10 dk/akşam',
    metadata: const {'philosophy': 'stoicism', 'source': 'Meditations'},
    items: const [
      TemplateItem(
        name: '1. Ne kötü yaptım?',
        detail: 'Yargısız, sadece gözlem',
        note: 'Suçluluk değil, fark etme.',
      ),
      TemplateItem(
        name: '2. Ne iyi yaptım?',
        detail: 'Kendine güç verdiğin an',
      ),
      TemplateItem(
        name: '3. Yarın için?',
        detail: 'Bugünden ne öğrendim',
      ),
    ],
  );
}
