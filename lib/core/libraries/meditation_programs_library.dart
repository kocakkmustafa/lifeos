/// Meditation programs library — globally validated mindfulness and breath
/// practices, drawn from clinical psychology, contemplative traditions, and
/// applied physiology.
///
/// Sources:
/// - Kabat-Zinn J. Full Catastrophe Living (2013) — MBSR
/// - Goyal M et al. JAMA Intern Med 2014;174:357 — meditation meta-analysis
/// - Krygier JR et al. Int J Psychophysiol 2013;89:305 — mindfulness HRV
/// - Salzberg S. Lovingkindness (1995) — Metta meditation
/// - Weil A. Spontaneous Healing (1995) — 4-7-8 breathing
/// - Divine M. Unbeatable Mind (2014) — Box breathing (Navy SEALs)
/// - Khoury B et al. Clin Psychol Rev 2013;33:763 — MBSR meta
/// - Hofmann SG et al. J Consult Clin Psychol 2010;78:169 — mindfulness anxiety/depression
library;

class MeditationProgram {
  final String id;
  final String nameTr;
  final String nameEn;
  final String type; // breathing | body_scan | open_awareness | loving_kindness | walking | mantra
  final int durationMinutes;
  final String level; // beginner | intermediate | advanced
  final String goal; // stress_reduction | sleep | focus | compassion | anxiety
  final String descriptionTr;
  final List<String> stepsTr;
  final String source;
  final String evidenceNote;
  final String? cautionTr;

  const MeditationProgram({
    required this.id,
    required this.nameTr,
    required this.nameEn,
    required this.type,
    required this.durationMinutes,
    required this.level,
    required this.goal,
    required this.descriptionTr,
    required this.stepsTr,
    required this.source,
    required this.evidenceNote,
    this.cautionTr,
  });
}

const List<MeditationProgram> kMeditationPrograms = [
  // ── 1. Box Breathing (Navy SEALs) ───────────────────────────────────────
  MeditationProgram(
    id: 'box_breathing',
    nameTr: 'Kutu Nefesi',
    nameEn: 'Box Breathing',
    type: 'breathing',
    durationMinutes: 5,
    level: 'beginner',
    goal: 'stress_reduction',
    descriptionTr:
        '4-4-4-4 saniye ritmi. Navy SEALs ve high-performans operasyonel ekiplerin '
        'akut stres yönetiminde kullandığı teknik. Vagus tonu ve parasempatik aktivasyon '
        'için en hızlı yöntemlerden.',
    stepsTr: [
      'Otur veya yat, omurgayı uzat',
      '4 sn nefes al (burundan)',
      '4 sn tut',
      '4 sn ver (ağızdan veya burundan)',
      '4 sn tut',
      'Bunu 4-8 döngü tekrarla (2-5 dk)',
    ],
    source: 'Divine M. Unbeatable Mind (2014); SOF training manuals',
    evidenceNote:
        'Lehrer P et al. Appl Psychophysiol Biofeedback 2003 — slow breathing '
        '(4-6 brpm) HRV +%30, sistolik BP -7 mmHg.',
  ),

  // ── 2. 4-7-8 Breathing (Weil) ───────────────────────────────────────────
  MeditationProgram(
    id: 'breath_478',
    nameTr: '4-7-8 Nefesi',
    nameEn: '4-7-8 Breathing',
    type: 'breathing',
    durationMinutes: 4,
    level: 'beginner',
    goal: 'sleep',
    descriptionTr:
        'Andrew Weil\'ın "doğal sakinleştirici" diye adlandırdığı teknik. Pranayama '
        'temelli. Özellikle uyku öncesi ve anksiyete krizi anında etkili. 4 sn al, '
        '7 sn tut, 8 sn ver — uzun ekshalasyon parasempatik aktivasyonu güçlendirir.',
    stepsTr: [
      'Dilini üst dişlerin arkasında tut',
      'Tamamen ekshalasyon yap (ağızdan)',
      '4 sn burundan al',
      '7 sn tut',
      '8 sn ağızdan ver (whoosh sesi)',
      '4 döngü ile başla, gerektiğinde 8\'e çıkar',
    ],
    source: 'Weil A. Spontaneous Healing (1995); Breathing Exercises (drweil.com)',
    evidenceNote:
        'Pranayama meta-analiz (Saoji AA et al. J Ayurveda 2019): slow nasal '
        'breathing kaygı semptomlarını (Hamilton-A) anlamlı düşürür.',
  ),

  // ── 3. Body Scan (MBSR) ─────────────────────────────────────────────────
  MeditationProgram(
    id: 'body_scan',
    nameTr: 'Vücut Taraması',
    nameEn: 'Body Scan Meditation',
    type: 'body_scan',
    durationMinutes: 20,
    level: 'beginner',
    goal: 'stress_reduction',
    descriptionTr:
        'Jon Kabat-Zinn\'ın MBSR programının temel pratiği. Dikkati ayak parmaklarından '
        'başlayıp tepe noktasına kadar yavaşça gezdir. Yargılamadan, sadece fark et.',
    stepsTr: [
      'Sırtüstü yat, kollar gövdeden hafif ayrı',
      'Birkaç derin nefes al',
      'Dikkati sol ayak parmaklarına götür — duyguları gözlemle',
      'Yavaşça yukarı çık: ayak, baldır, diz, uyluk',
      'Sağ bacak — aynı sıra',
      'Karın, göğüs, kollar, omuzlar, boyun, yüz',
      'Tepeye ulaştığında 1-2 dk sessiz kal',
    ],
    source: 'Kabat-Zinn J. Full Catastrophe Living (2013) Ch. 5',
    evidenceNote:
        'Khoury B et al. Clin Psychol Rev 2013;33:763 (meta, n=209 studies): '
        'MBSR algılanan stres SMD=-0.74; depresyon -0.63.',
  ),

  // ── 4. Mindfulness of Breath (Anapanasati) ──────────────────────────────
  MeditationProgram(
    id: 'breath_mindfulness',
    nameTr: 'Nefes Farkındalığı',
    nameEn: 'Mindfulness of Breath (Anapanasati)',
    type: 'open_awareness',
    durationMinutes: 10,
    level: 'beginner',
    goal: 'focus',
    descriptionTr:
        '2,500 yıllık Theravada Budist pratiği. Modern formuyla MBSR ve MBCT\'nin '
        'omurgası. Nefese yumuşak dikkat, dikkat dağıldığında yargısız geri dönüş.',
    stepsTr: [
      'Dik ve rahat otur',
      'Gözleri kapat veya yumuşak bakış',
      'Nefesin doğal akışını gözlemle (burunda, göğüste veya karında)',
      'Dikkat dağıldığında, sadece fark et ve nefese geri dön',
      'Yargılama yok — bin kez de gitse, bin kez geri',
      'Belirli süre sonra (10-15 dk) yavaşça gözleri aç',
    ],
    source: 'Kabat-Zinn J. (2013); Goyal M et al. JAMA Intern Med 2014;174:357',
    evidenceNote:
        'JAMA meta (47 RCT): mindfulness meditation moderate evidence for stress, '
        'anxiety, pain (effect size 0.3-0.4).',
  ),

  // ── 5. Loving-Kindness (Metta) ──────────────────────────────────────────
  MeditationProgram(
    id: 'loving_kindness',
    nameTr: 'Sevgi-Şefkat (Metta)',
    nameEn: 'Loving-Kindness Meditation',
    type: 'loving_kindness',
    durationMinutes: 15,
    level: 'beginner',
    goal: 'compassion',
    descriptionTr:
        'Sharon Salzberg\'in batıya kazandırdığı klasik Budist pratiği. Kendine, '
        'sevdiklerine, nötr birine, zorlu birine ve tüm varlıklara şefkat dileme. '
        'Sosyal bağlılık, depresyon ve içsel eleştirmen için güçlü kanıtı var.',
    stepsTr: [
      'Otur, birkaç nefes al',
      'Kendini hayal et — "Mutlu olabilir miyim. Sağlıklı olabilir miyim. Huzurlu olabilir miyim. Kolaylıkla yaşayabilir miyim."',
      'Sevdiğin biri (3-5 dk) — aynı dilekleri ona yönelt',
      'Nötr biri (3 dk)',
      'Zorlu biri (3 dk)',
      'Tüm varlıklar (2 dk)',
    ],
    source: 'Salzberg S. Lovingkindness (1995); Hofmann SG et al. J Clin Psychol 2011',
    evidenceNote:
        'Galante J et al. JCCP 2014;82:1101: LKM, sosyal bağlılık ve pozitif '
        'duyguları artırır (g=0.21-0.55).',
  ),

  // ── 6. Walking Meditation ───────────────────────────────────────────────
  MeditationProgram(
    id: 'walking_meditation',
    nameTr: 'Yürüyüş Meditasyonu',
    nameEn: 'Walking Meditation',
    type: 'walking',
    durationMinutes: 15,
    level: 'beginner',
    goal: 'focus',
    descriptionTr:
        'Thich Nhat Hanh\'ın popülerleştirdiği pratik. Hareketle birleşmiş dikkat. '
        'Ayağın yere temasını, ağırlığın transferini, nefesin yürüyüşle ritmini fark et. '
        'Otururken meditasyon zor gelenler için harika başlangıç.',
    stepsTr: [
      'Sakin bir alan seç (10-20 metre düz mesafe)',
      'Yavaş, kasıtlı adımlarla yürü',
      'Her adımı parçala: kalkış, hareket, iniş, ağırlık aktarımı',
      'Nefesi adımla bağla (3 adım al, 3 adım ver gibi)',
      'Dikkat dağıldığında, yine ayağa geri dön',
      '15 dk yapacaksan kendini yargılama, yavaşlık daha iyi',
    ],
    source: 'Hanh TN. The Long Road Turns to Joy (1996)',
    evidenceNote:
        'Edwards et al. Mindfulness 2018: walking meditation hem MBSR-eşdeğer stres '
        'azaltma hem de fiziksel aktivite faydaları sağlar.',
  ),

  // ── 7. Coherent Breathing (Brown & Gerbarg) ─────────────────────────────
  MeditationProgram(
    id: 'coherent_breathing',
    nameTr: 'Uyumlu Nefes (5.5 brpm)',
    nameEn: 'Coherent Breathing',
    type: 'breathing',
    durationMinutes: 10,
    level: 'intermediate',
    goal: 'stress_reduction',
    descriptionTr:
        'Dakikada 5-6 nefes (her biri ~10 saniye: 5 sn al, 5 sn ver). HRV ve baroreflex '
        'duyarlılığını maksimize eder. Brown ve Gerbarg\'ın "rezonans nefes" '
        'tekniğinin temeli.',
    stepsTr: [
      'Otur veya yat',
      '5 sn burundan al',
      '5 sn ağızdan ver',
      '10 dk sürekli — burnun kuru kalmasına dikkat',
      'Bir HRV cihazıyla feedback alabilirsen daha etkili',
    ],
    source: 'Brown RP, Gerbarg PL. The Healing Power of the Breath (2012)',
    evidenceNote:
        'Lehrer PM et al. — 6 brpm rezonans frekansı baroreflex gain artırır, '
        'HRV +%30-50, sistolik BP -5 ila -10 mmHg.',
  ),

  // ── 8. Yoga Nidra (Body Scan + Sleep) ───────────────────────────────────
  MeditationProgram(
    id: 'yoga_nidra',
    nameTr: 'Yoga Nidra (NSDR)',
    nameEn: 'Yoga Nidra / NSDR',
    type: 'body_scan',
    durationMinutes: 25,
    level: 'beginner',
    goal: 'sleep',
    descriptionTr:
        '"Bilinçli uyku". Andrew Huberman\'ın NSDR (Non-Sleep Deep Rest) olarak '
        'popülerleştirdiği rehberli body scan + breath work + sankalpa kombinasyonu. '
        'Uyku yerine geçemez ama kortizol/dopamin düzenlemesi için en kanıtlı '
        'rehberli pratiklerden.',
    stepsTr: [
      'Sırtüstü, savasana pozisyonu',
      'Birkaç derin nefes',
      'Vücut taraması (her bölge 5-10 sn)',
      'Heat/cold imagery (sıcak güneş, serin meltem)',
      'Sankalpa (niyet) — kısa cümle, 3 kez tekrar',
      '20-30 dk arası — uyumamaya çalış ama uyursan da sorun yok',
    ],
    source: 'Saraswati SS. Yoga Nidra (2009); Huberman A. NSDR protocols (2021)',
    evidenceNote:
        'Datta K et al. Sleep & Vigilance 2017 — yoga nidra GAD ve insomnia '
        'semptomlarını azaltır (Cohen d=0.6-1.0).',
    cautionTr:
        'Major depresyon veya travma öyküsü varsa rehberli formla başla.',
  ),

  // ── 9. SKY Breathing (Sudarshan Kriya) ──────────────────────────────────
  MeditationProgram(
    id: 'sky_breathing',
    nameTr: 'SKY Nefes (Sudarshan Kriya)',
    nameEn: 'Sudarshan Kriya Yoga (SKY)',
    type: 'breathing',
    durationMinutes: 30,
    level: 'advanced',
    goal: 'stress_reduction',
    descriptionTr:
        'Multi-evreli ritmik nefes pratiği. Ujjayi (yavaş), Bhastrika (hızlı) ve '
        'Sudarshan Kriya (üç-hızlı döngü) kombinasyonu. Anksiyete, depresyon ve '
        'PTSD\'de güçlü RCT kanıtı.',
    stepsTr: [
      'Ujjayi nefes (yavaş, ses çıkararak) 5 dk',
      'Bhastrika (hızlı bellow nefes) 3 set',
      'Üç hızlı kriya (yavaş-orta-hızlı döngü)',
      'Sessiz oturuş 10 dk',
    ],
    source: 'Brown RP, Gerbarg PL. (2005) — SKY in PTSD',
    evidenceNote:
        'Seppälä EM et al. J Trauma Stress 2014: SKY ile PTSD semptomları (PCL-M) '
        '8 hafta sonunda anlamlı düştü; effect size large.',
    cautionTr:
        'Aktif psikoz, kontrolsüz hipertansiyon, gebelik 1. trimester — sertifikalı '
        'eğitmenle başla.',
  ),

  // ── 10. Mantra Meditation (Transcendental-style) ────────────────────────
  MeditationProgram(
    id: 'mantra_meditation',
    nameTr: 'Mantra Meditasyon',
    nameEn: 'Mantra Meditation',
    type: 'mantra',
    durationMinutes: 20,
    level: 'beginner',
    goal: 'stress_reduction',
    descriptionTr:
        'Sessiz tekrarlanan tek-heceli ses ya da kelime. TM (Transcendental '
        'Meditation), japa ve christian centering prayer benzeri. Düşüncelerle '
        'mücadele etmeden, mantraya yumuşak dönüş.',
    stepsTr: [
      'Otur, gözlerini kapat',
      'Bir mantra seç ("So-Hum", "Maranatha", anlamlı tek söz)',
      'Sessizce, ritm olmadan tekrar et',
      'Düşünce gelince mantraya geri dön',
      '20 dk × 2/gün ideal',
    ],
    source: 'Maharishi MM (1968); Pennington MB. Centering Prayer (1980)',
    evidenceNote:
        'Orme-Johnson DW et al. JAMA Intern Med 2014 yorum: TM kan basıncı '
        '-4-6 mmHg sistolik, anksiyete -%30 (Eppley K et al. 1989 meta).',
  ),
];
