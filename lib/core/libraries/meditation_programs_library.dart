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
/// - Goenka SN. The Discourse Summaries (1987); Hart W. The Art of Living (1987) — Vipassana
/// - Segal ZV, Williams JMG, Teasdale JD. MBCT for Depression (2002; 2013) — UK NICE CG90
/// - Hof W. The Wim Hof Method (2020); Kox M et al. PNAS 2014;111:7379
/// - Iyengar BKS. Light on Pranayama (1981); Jerath R et al. Med Hypotheses 2006;67:566
/// - Neff KD. Self-Compassion (2011); Germer CK, Neff KD. MSC Workbook (2018)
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

  // ── 11. Vipassana (Goenka 10-day) ───────────────────────────────────────
  MeditationProgram(
    id: 'vipassana_goenka',
    nameTr: 'Vipassana (Goenka Geleneği)',
    nameEn: 'Vipassana Meditation (Goenka)',
    type: 'open_awareness',
    durationMinutes: 60,
    level: 'intermediate',
    goal: 'stress_reduction',
    descriptionTr:
        'S.N. Goenka\'nın sistematize ettiği klasik Theravada Vipassana yöntemi. '
        '380+ ülke merkezinde ücretsiz 10-günlük inzivalarla yayılmış global '
        'pratik. Beden duyumlarının (sensation) yargısız gözlemi — anicca '
        '(geçicilik) yasası. Önce Anapana (nefes farkındalığı), sonra body sweep.',
    stepsTr: [
      'İlk 3 gün: Anapana — burnun altındaki nefes ve duyumlar',
      '4. gün: body sweep — tepe noktasından ayak parmaklarına dikkatli tarama',
      'Her duyumu (ağrı, kaşıntı, rahatlık) yargılamadan gözlemle',
      'Reaktivite yerine equanimity — duyum geçici (anicca)',
      'Günlük 2 × 60 dk formal pratik (sabah + akşam)',
    ],
    source: 'Goenka SN. The Discourse Summaries (1987); Hart W. The Art of Living (1987)',
    evidenceNote:
        'Chiesa A. J Altern Complement Med 2010: Vipassana stres, sigara bırakma, '
        'hapishane rehab. Krueger et al. Mindfulness 2014: düzenli pratisyenlerde '
        'kortikal kalınlık ve insula gri madde artışı (MRI).',
    cautionTr:
        'Major psikiyatrik bozukluk (psikoz, ciddi depresyon, travma) varsa '
        '10-day intensive uygun değil — clinical-supervised rehberli formla başla.',
  ),

  // ── 12. MBCT (Mindfulness-Based Cognitive Therapy) ──────────────────────
  MeditationProgram(
    id: 'mbct',
    nameTr: 'MBCT (Bilişsel Farkındalık Terapisi)',
    nameEn: 'Mindfulness-Based Cognitive Therapy (MBCT)',
    type: 'open_awareness',
    durationMinutes: 45,
    level: 'intermediate',
    goal: 'anxiety',
    descriptionTr:
        'Segal, Williams ve Teasdale\'in 2002\'de geliştirdiği 8-haftalık standart '
        'program. MBSR\'ın depresyon nüksü önleme adaptasyonu. UK NHS/NICE 3+ '
        'depresif epizodu olan hastalar için resmi olarak öneriliyor (CG90). '
        'Düşünceleri "geçici olaylar" olarak gözlemleme — rumination breaker.',
    stepsTr: [
      '8 hafta × haftada 1 grup seansı (2-2.5 saat)',
      'Günlük 45 dk ev pratiği (body scan, breath awareness)',
      'Hafta 1-4: temel mindfulness becerileri',
      'Hafta 5-6: zorlu duygulara açılma, 3-minute breathing space',
      'Hafta 7-8: relaps önleme planı, kendi kendine devam',
      'Sertifikalı eğitmenle yapılması ideal',
    ],
    source: 'Segal ZV, Williams JMG, Teasdale JD. Mindfulness-Based Cognitive Therapy for Depression (2002; 2nd ed. 2013)',
    evidenceNote:
        'Kuyken W et al. JAMA Psychiatry 2016 (n=1,258 individual data meta): '
        'MBCT antidepresan idame tedavisi kadar etkili relaps önlemede (HR 0.69). '
        'UK NICE Clinical Guideline CG90 resmi öneri (2009; 2022 güncel).',
    cautionTr:
        'Aktif majör depresif epizot içindeyken başlamaya uygun değil — '
        'remisyondaki hastalar için tasarlandı. Klinik gözetim gerekir.',
  ),

  // ── 13. Wim Hof Method ──────────────────────────────────────────────────
  MeditationProgram(
    id: 'wim_hof_method',
    nameTr: 'Wim Hof Yöntemi',
    nameEn: 'Wim Hof Method (WHM)',
    type: 'breathing',
    durationMinutes: 20,
    level: 'intermediate',
    goal: 'stress_reduction',
    descriptionTr:
        'Hollandalı "Iceman" Wim Hof\'un sistematize ettiği 3-bileşen: kontrollü '
        'hiperventilasyon nefes (30-40 derin nefes + retention), soğuk maruziyeti '
        '(cold shower/ice bath), zihinsel commitment. PNAS 2014 sonrası otonomik '
        'sinir sistemi ve immün cevap üzerinde kanıtlanmış etki. 10M+ pratisyen.',
    stepsTr: [
      'Otur veya yat (sırtüstü güvenli yerde)',
      '30-40 derin nefes (al-tam ver yerine al-yarım ver)',
      'Son nefesi ekshale et, nefes tut (kapasiteye göre 1-3 dk)',
      'Derin al, 15 sn tut, ver',
      '3-4 round tekrar et',
      'Bitirip soğuk duş (2-3 dk, gradual başla)',
    ],
    source: 'Hof W. The Wim Hof Method (2020); Kox M et al. PNAS 2014;111:7379',
    evidenceNote:
        'Kox PNAS 2014: WHM uygulayanlar endotoksin (E.coli) injection sonrası '
        'proinflamatuar cevabı (TNF-α, IL-6) anlamlı bastırdı — willful ANS '
        'kontrolü kanıtı. Buijze et al. PLOS One 2016: soğuk duş hastalık günlerini '
        '-%29 azalttı.',
    cautionTr:
        'Suda ASLA yapma (drowning riski). Epilepsi, kontrolsüz hipertansiyon, '
        'kardiyovasküler hastalık, gebelik: kontraendike.',
  ),

  // ── 14. Nadi Shodhana (Alternate Nostril Breathing) ─────────────────────
  MeditationProgram(
    id: 'nadi_shodhana',
    nameTr: 'Nadi Shodhana (Burun Değişimli Nefes)',
    nameEn: 'Nadi Shodhana / Alternate Nostril Breathing',
    type: 'breathing',
    durationMinutes: 10,
    level: 'beginner',
    goal: 'focus',
    descriptionTr:
        'Hatha Yoga klasik pranayama tekniği. Sağ-sol burun deliklerini sırayla '
        'kapatarak nefes alıp verme. Sympathetic-parasympathetic dengeyi '
        'optimize eder. Iyengar ve Pattabhi Jois geleneklerinin temel pratiği. '
        'Akademik literatürde "alternate nostril breathing" olarak yer alır.',
    stepsTr: [
      'Dik otur, omurga uzun, omuzlar gevşek',
      'Sağ elin başparmağı sağ burun deliğini kapatır',
      'Sol burundan 4 sn al',
      'Sağ elin yüzük parmağı sol burnu kapatır, başparmak açılır',
      'Sağ burundan 4-8 sn ver',
      'Sağdan al, kapat, soldan ver — 1 round tamam',
      '5-10 dk yumuşak ritimle devam et',
    ],
    source: 'Iyengar BKS. Light on Pranayama (1981); Pattabhi Jois K. Yoga Mala (1962)',
    evidenceNote:
        'Jerath R et al. Med Hypotheses 2006: yavaş yogic breathing parasempatik '
        'tonu artırır, vagal aktivasyon. Sinha et al. J Clin Diagn Res 2013 (RCT): '
        'nadi shodhana sistolik BP -7 mmHg. Telles S et al. Indian J Physiol '
        'Pharmacol 1994: spatial memory ve fine motor coordination iyileşmesi.',
    cautionTr:
        'Sinüzit veya burun konjesyonu varsa yapma. Hamilelikte rahat ratio (4-4) '
        'tercih, retention (kumbhaka) yok.',
  ),

  // ── 15. Mindful Self-Compassion (MSC) ───────────────────────────────────
  MeditationProgram(
    id: 'self_compassion_msc',
    nameTr: 'Öz-Şefkat (MSC)',
    nameEn: 'Mindful Self-Compassion (MSC)',
    type: 'loving_kindness',
    durationMinutes: 20,
    level: 'beginner',
    goal: 'compassion',
    descriptionTr:
        'Kristin Neff (UT Austin) ve Christopher Germer\'in (Harvard) '
        'geliştirdiği 8-haftalık formal program. Self-Compassion Scale dünyanın '
        'en çok kullanılan psikometrik ölçümlerinden. 25+ ülkede sertifikasyon '
        'programı (Center for MSC). Üç bileşen: self-kindness, common humanity, '
        'mindfulness. İçsel eleştirmen ve perfektionizm için kanıtlanmış.',
    stepsTr: [
      'Acı/zorluk anında dur, fark et — "şu an zor"',
      'Common humanity hatırla — "Yalnız değilim, herkes bunu yaşar"',
      'Self-kindness — elini kalbine veya yanağına koy, şefkatli ses',
      'Self-Compassion Break (3 dk): mindfulness + common humanity + kindness',
      'Loving-kindness yönelt — "Mutlu olabilir miyim, şefkatli olabilir miyim"',
      'Günlük 20 dk formal + ihtiyaç anında 3-dk break',
    ],
    source: 'Neff KD. Self-Compassion (2011); Germer CK, Neff KD. The Mindful Self-Compassion Workbook (2018)',
    evidenceNote:
        'MacBeth A, Gumley A. Clin Psychol Rev 2012 (meta, 20 studies): '
        'self-compassion ile depresyon/anksiyete/stres güçlü negatif korelasyon '
        '(r=-0.54). Ferrari M et al. Mindfulness 2019 (meta, 27 RCT): MSC '
        'öz-şefkat, well-being, body image\'da etkili (Hedges\' g=0.5-0.7).',
    cautionTr:
        'Travma öyküsü olanlarda "backdraft" — bastırılmış duyguların yüzeye '
        'çıkışı. Trauma-sensitive eğitmenle başla.',
  ),
];
