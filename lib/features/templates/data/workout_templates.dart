import 'package:flutter/material.dart';
import 'package:lifeos/features/templates/models/preset_template.dart';

/// Antrenman ve egzersiz kütüphanesi.
///
/// 5 kategoride 60+ egzersiz + 8 hazır antrenman programı.
/// Referanslar: NSCA "Essentials of Strength Training", Mike Israetel 5×5,
/// Stronglifts, Couch to 5K (NHS), James Krieger volume guidelines.
class WorkoutTemplates {
  // ════════════════════════════════════════════════════════════════════
  // KAS GRUPLARI — Egzersiz Kütüphanesi
  // ════════════════════════════════════════════════════════════════════

  static const chestExercises = <TemplateItem>[
    TemplateItem(
      name: 'Barbell Bench Press',
      detail: 'Yatay Bench · 4×6-10',
      note: 'Compound — göğüsün ana hareketi. Lopata sıkı, ayaklar zeminde.',
      icon: Icons.fitness_center,
      data: {
        'category': 'compound',
        'equipment': 'barbell',
        'primaryMuscle': 'chest',
      },
    ),
    TemplateItem(
      name: 'Incline Dumbbell Press',
      detail: '30° eğim · 4×8-12',
      note: 'Üst göğüs vurgusu. Dumbbell daha geniş hareket açısı verir.',
      icon: Icons.fitness_center,
      data: {
        'category': 'compound',
        'equipment': 'dumbbell',
        'primaryMuscle': 'upper_chest',
      },
    ),
    TemplateItem(
      name: 'Decline Bench Press',
      detail: 'Aşağı eğim · 3×8-10',
      note: 'Alt göğüs. Bench yatay yetmez kalanlar için.',
      icon: Icons.fitness_center,
      data: {
        'category': 'compound',
        'equipment': 'barbell',
        'primaryMuscle': 'lower_chest',
      },
    ),
    TemplateItem(
      name: 'Dumbbell Fly',
      detail: 'Yatay/eğimli · 3×12-15',
      note: 'İzole. Açıyı zorla, dirseği yumuşak tut.',
      icon: Icons.fitness_center,
      data: {
        'category': 'isolation',
        'equipment': 'dumbbell',
        'primaryMuscle': 'chest',
      },
    ),
    TemplateItem(
      name: 'Cable Crossover',
      detail: '3×12-15',
      note: 'Sürekli gerilim — peak kontraksiyon için 1-2 sn squeeze.',
      icon: Icons.fitness_center,
      data: {
        'category': 'isolation',
        'equipment': 'cable',
        'primaryMuscle': 'chest',
      },
    ),
    TemplateItem(
      name: 'Push-up (Klasik)',
      detail: '4×AMRAP',
      note: 'Vücut ağırlığı klasiği. El omuz altında, gövde düz.',
      icon: Icons.fitness_center,
      data: {
        'category': 'bodyweight',
        'equipment': 'none',
        'primaryMuscle': 'chest',
      },
    ),
    TemplateItem(
      name: 'Dip (Göğüs Versiyonu)',
      detail: 'Önde eğil · 3×6-10',
      note: 'Vücudu 30-45° öne eğ — triceps yerine göğüse vurur.',
      icon: Icons.fitness_center,
      data: {
        'category': 'compound',
        'equipment': 'bodyweight',
        'primaryMuscle': 'chest',
      },
    ),
    TemplateItem(
      name: 'Pec Deck Machine',
      detail: '3×12-15',
      note: 'Stabil makine. Form kontrolü kolay, beginner-friendly.',
      icon: Icons.fitness_center,
      data: {
        'category': 'isolation',
        'equipment': 'machine',
        'primaryMuscle': 'chest',
      },
    ),
  ];

  static const backExercises = <TemplateItem>[
    TemplateItem(
      name: 'Deadlift',
      detail: 'Konvansiyonel · 4×5',
      note: 'Tüm vücut compound. Form > ağırlık. Bel pozitif.',
      icon: Icons.fitness_center,
      data: {
        'category': 'compound',
        'equipment': 'barbell',
        'primaryMuscle': 'back',
      },
    ),
    TemplateItem(
      name: 'Pull-up',
      detail: 'Wide grip · 4×AMRAP',
      note: 'Sırt genişliğinin en iyi göstergesi. Tam ROM.',
      icon: Icons.fitness_center,
      data: {
        'category': 'compound',
        'equipment': 'bodyweight',
        'primaryMuscle': 'lats',
      },
    ),
    TemplateItem(
      name: 'Barbell Row',
      detail: 'Bent over · 4×8-10',
      note: 'Gövde 45°, dirseği vücuda yakın çek. Lats vurgusu.',
      icon: Icons.fitness_center,
      data: {
        'category': 'compound',
        'equipment': 'barbell',
        'primaryMuscle': 'mid_back',
      },
    ),
    TemplateItem(
      name: 'Lat Pulldown',
      detail: 'Wide grip · 4×10-12',
      note: 'Pull-up alternatifi. Göğüse doğru çek, sırt kaslarını hisset.',
      icon: Icons.fitness_center,
      data: {
        'category': 'compound',
        'equipment': 'cable',
        'primaryMuscle': 'lats',
      },
    ),
    TemplateItem(
      name: 'Seated Cable Row',
      detail: '3×10-12',
      note: 'Orta sırt kalınlığı. Lopataları sıkıştırarak çek.',
      icon: Icons.fitness_center,
      data: {
        'category': 'compound',
        'equipment': 'cable',
        'primaryMuscle': 'mid_back',
      },
    ),
    TemplateItem(
      name: 'T-Bar Row',
      detail: 'Chest supported · 3×8-10',
      note: 'Mid-back kalınlığı. Bel desteği için göğüs yastığı kullan.',
      icon: Icons.fitness_center,
      data: {
        'category': 'compound',
        'equipment': 'machine',
        'primaryMuscle': 'mid_back',
      },
    ),
    TemplateItem(
      name: 'Face Pull',
      detail: '3×15-20',
      note: 'Posterior delt + rotator cuff. Postür için kritik.',
      icon: Icons.fitness_center,
      data: {
        'category': 'isolation',
        'equipment': 'cable',
        'primaryMuscle': 'rear_delt',
      },
    ),
    TemplateItem(
      name: 'Hyperextension',
      detail: '3×12-15',
      note: 'Lower back + glute. Yavaş kontrol ile.',
      icon: Icons.fitness_center,
      data: {
        'category': 'isolation',
        'equipment': 'bodyweight',
        'primaryMuscle': 'lower_back',
      },
    ),
  ];

  static const legExercises = <TemplateItem>[
    TemplateItem(
      name: 'Back Squat',
      detail: 'High bar · 5×5',
      note: 'Bacak antrenmanının kralı. Diz parmak ucu hizası, derinlik 90°+.',
      icon: Icons.fitness_center,
      data: {
        'category': 'compound',
        'equipment': 'barbell',
        'primaryMuscle': 'quad',
      },
    ),
    TemplateItem(
      name: 'Front Squat',
      detail: 'Clean grip · 4×6-8',
      note: 'Quad-dominant. Gövde daha dik, kor yüksek talep.',
      icon: Icons.fitness_center,
      data: {
        'category': 'compound',
        'equipment': 'barbell',
        'primaryMuscle': 'quad',
      },
    ),
    TemplateItem(
      name: 'Romanian Deadlift',
      detail: 'Hinge · 4×8-10',
      note: 'Hamstring ve glute. Dizler hafif bükük, kalçayı geri it.',
      icon: Icons.fitness_center,
      data: {
        'category': 'compound',
        'equipment': 'barbell',
        'primaryMuscle': 'hamstring',
      },
    ),
    TemplateItem(
      name: 'Bulgarian Split Squat',
      detail: 'Tek bacak · 3×10-12',
      note: 'Unilateral. Sol-sağ dengesizliği kapatır.',
      icon: Icons.fitness_center,
      data: {
        'category': 'compound',
        'equipment': 'dumbbell',
        'primaryMuscle': 'quad',
      },
    ),
    TemplateItem(
      name: 'Leg Press',
      detail: '4×10-15',
      note: 'Bel desteği, yüksek volume. Form öğrenirken iyi alternatif.',
      icon: Icons.fitness_center,
      data: {
        'category': 'compound',
        'equipment': 'machine',
        'primaryMuscle': 'quad',
      },
    ),
    TemplateItem(
      name: 'Lunge (Walking)',
      detail: '3×10/bacak',
      note: 'Glute ve quad. Stabilite ve denge kazandırır.',
      icon: Icons.fitness_center,
      data: {
        'category': 'compound',
        'equipment': 'dumbbell',
        'primaryMuscle': 'quad',
      },
    ),
    TemplateItem(
      name: 'Leg Curl',
      detail: 'Lying/seated · 3×12-15',
      note: 'Hamstring izole. RDL ile dengelemek için.',
      icon: Icons.fitness_center,
      data: {
        'category': 'isolation',
        'equipment': 'machine',
        'primaryMuscle': 'hamstring',
      },
    ),
    TemplateItem(
      name: 'Leg Extension',
      detail: '3×12-15',
      note: 'Quad izole. Squat sonrası bitirici.',
      icon: Icons.fitness_center,
      data: {
        'category': 'isolation',
        'equipment': 'machine',
        'primaryMuscle': 'quad',
      },
    ),
    TemplateItem(
      name: 'Hip Thrust',
      detail: 'Barbell · 4×10-12',
      note: 'Glute kralı. Üstte 1 sn squeeze, gövde nötr.',
      icon: Icons.fitness_center,
      data: {
        'category': 'compound',
        'equipment': 'barbell',
        'primaryMuscle': 'glute',
      },
    ),
    TemplateItem(
      name: 'Calf Raise',
      detail: 'Standing · 4×15-20',
      note: 'Baldır. Tam ROM, üstte squeeze.',
      icon: Icons.fitness_center,
      data: {
        'category': 'isolation',
        'equipment': 'machine',
        'primaryMuscle': 'calf',
      },
    ),
  ];

  static const shoulderExercises = <TemplateItem>[
    TemplateItem(
      name: 'Overhead Press (Strict)',
      detail: 'Standing · 4×5-8',
      note: 'Omuz compoundu. Kor sıkı, glute sıkı, barı yüze yakın geçir.',
      icon: Icons.fitness_center,
      data: {
        'category': 'compound',
        'equipment': 'barbell',
        'primaryMuscle': 'shoulder',
      },
    ),
    TemplateItem(
      name: 'Dumbbell Shoulder Press',
      detail: 'Seated · 3×8-12',
      note: 'OHP alternatifi. Daha geniş ROM, daha az stres.',
      icon: Icons.fitness_center,
      data: {
        'category': 'compound',
        'equipment': 'dumbbell',
        'primaryMuscle': 'shoulder',
      },
    ),
    TemplateItem(
      name: 'Lateral Raise',
      detail: '4×12-15',
      note: 'Yan delt — omuz genişliği. Hafif tut, formu öne çıkar.',
      icon: Icons.fitness_center,
      data: {
        'category': 'isolation',
        'equipment': 'dumbbell',
        'primaryMuscle': 'side_delt',
      },
    ),
    TemplateItem(
      name: 'Rear Delt Fly',
      detail: 'Bent-over · 3×12-15',
      note: 'Postür için kritik arka delt. Çoğu kişi atlar — atlama.',
      icon: Icons.fitness_center,
      data: {
        'category': 'isolation',
        'equipment': 'dumbbell',
        'primaryMuscle': 'rear_delt',
      },
    ),
    TemplateItem(
      name: 'Arnold Press',
      detail: 'Seated · 3×10-12',
      note: 'Tüm 3 delt başı. Rotasyon ile compound benzeri etki.',
      icon: Icons.fitness_center,
      data: {
        'category': 'compound',
        'equipment': 'dumbbell',
        'primaryMuscle': 'shoulder',
      },
    ),
    TemplateItem(
      name: 'Upright Row',
      detail: '3×10-12',
      note: 'Traps + side delt. Dirsek omuzdan yukarı çıkmasın.',
      icon: Icons.fitness_center,
      data: {
        'category': 'compound',
        'equipment': 'barbell',
        'primaryMuscle': 'traps',
      },
    ),
  ];

  static const armExercises = <TemplateItem>[
    TemplateItem(
      name: 'Barbell Curl',
      detail: '4×8-10',
      note: 'Biceps temel. Dirsek sabit, sallama yok.',
      icon: Icons.fitness_center,
      data: {
        'category': 'isolation',
        'equipment': 'barbell',
        'primaryMuscle': 'biceps',
      },
    ),
    TemplateItem(
      name: 'Hammer Curl',
      detail: 'Nötr grip · 3×10-12',
      note: 'Biceps + brachialis. Önkol kalınlığı için.',
      icon: Icons.fitness_center,
      data: {
        'category': 'isolation',
        'equipment': 'dumbbell',
        'primaryMuscle': 'biceps',
      },
    ),
    TemplateItem(
      name: 'Preacher Curl',
      detail: '3×10-12',
      note: 'Bicepsi izole eder. Sallama imkânı yok.',
      icon: Icons.fitness_center,
      data: {
        'category': 'isolation',
        'equipment': 'barbell',
        'primaryMuscle': 'biceps',
      },
    ),
    TemplateItem(
      name: 'Tricep Pushdown',
      detail: 'Rope/V-bar · 4×10-15',
      note: 'Triceps. Dirsek yan tarafta sabit.',
      icon: Icons.fitness_center,
      data: {
        'category': 'isolation',
        'equipment': 'cable',
        'primaryMuscle': 'triceps',
      },
    ),
    TemplateItem(
      name: 'Skull Crusher',
      detail: 'EZ bar · 3×8-12',
      note: 'Triceps long head. Yavaş kontrol, dirsek sabit.',
      icon: Icons.fitness_center,
      data: {
        'category': 'isolation',
        'equipment': 'barbell',
        'primaryMuscle': 'triceps',
      },
    ),
    TemplateItem(
      name: 'Close-Grip Bench',
      detail: '3×6-10',
      note: 'Triceps compound. Eller omuz genişliği.',
      icon: Icons.fitness_center,
      data: {
        'category': 'compound',
        'equipment': 'barbell',
        'primaryMuscle': 'triceps',
      },
    ),
    TemplateItem(
      name: 'Dip (Triceps Versiyonu)',
      detail: 'Dik gövde · 3×AMRAP',
      note: 'Gövde dik tutursan triceps. Beginner için iyi.',
      icon: Icons.fitness_center,
      data: {
        'category': 'compound',
        'equipment': 'bodyweight',
        'primaryMuscle': 'triceps',
      },
    ),
  ];

  static const coreExercises = <TemplateItem>[
    TemplateItem(
      name: 'Plank',
      detail: '3×30-60 sn',
      note: 'İzometrik kor. Kalça yüksek/alçak olmasın.',
      icon: Icons.fitness_center,
      data: {
        'category': 'isolation',
        'equipment': 'bodyweight',
        'primaryMuscle': 'core',
      },
    ),
    TemplateItem(
      name: 'Hanging Leg Raise',
      detail: '3×8-15',
      note: 'Alt karın. Yavaş indir, sallama yok.',
      icon: Icons.fitness_center,
      data: {
        'category': 'isolation',
        'equipment': 'bodyweight',
        'primaryMuscle': 'abs',
      },
    ),
    TemplateItem(
      name: 'Russian Twist',
      detail: 'Plate · 3×20',
      note: 'Oblique. Ayak yerden, plateyi yan-yan çevir.',
      icon: Icons.fitness_center,
      data: {
        'category': 'isolation',
        'equipment': 'plate',
        'primaryMuscle': 'obliques',
      },
    ),
    TemplateItem(
      name: 'Cable Crunch',
      detail: '4×12-15',
      note: 'Üst karın hipertrofi. Diz üstünde, karını topla.',
      icon: Icons.fitness_center,
      data: {
        'category': 'isolation',
        'equipment': 'cable',
        'primaryMuscle': 'abs',
      },
    ),
    TemplateItem(
      name: 'Ab Wheel',
      detail: '3×8-12',
      note: 'Anti-extension. Kalçayı tutmak için kor patlatma.',
      icon: Icons.fitness_center,
      data: {
        'category': 'isolation',
        'equipment': 'wheel',
        'primaryMuscle': 'core',
      },
    ),
    TemplateItem(
      name: 'Pallof Press',
      detail: 'Cable · 3×10/yön',
      note: 'Anti-rotation. Spor performansı için kritik.',
      icon: Icons.fitness_center,
      data: {
        'category': 'isolation',
        'equipment': 'cable',
        'primaryMuscle': 'core',
      },
    ),
  ];

  // ════════════════════════════════════════════════════════════════════
  // HAZIR ANTRENMAN PROGRAMLARI
  // ════════════════════════════════════════════════════════════════════

  static List<PresetTemplate> get programs => [
    _stronglifts5x5,
    _pushPullLegs,
    _upperLower,
    _fullBody3x,
    _ppl6Day,
    _bodyweightBeginner,
    _couchTo5K,
    _intervalRunner,
    _zone2Cardio,
    _mictCardio,
    _dailySteps,
    _perimenopauseStrength,
    _cyclePhaseStrength,
    _pmsAerobic,
  ];

  static final _stronglifts5x5 = const PresetTemplate(
    id: 'stronglifts_5x5',
    title: 'StrongLifts 5×5',
    subtitle: 'Başlangıç güç programı — 3 gün/hafta',
    description:
        'Mehdi Hadim\'in popüler programı. Sadece 5 compound hareket: '
        'Squat, Bench Press, Deadlift, Overhead Press, Barbell Row. '
        'Her seans 45 dk. Her seanstan sonra 2.5 kg artırırsın.',
    rationale:
        'Yeni başlayanlar için optimum. Compound hareketlerle eş zamanlı '
        'tüm kasları aktive eder, sinir sistemini sportif hale getirir, '
        'lineer progression motivasyon sağlar. 6 ayda squat 100 kg üstüne '
        'çıkanlar yaygın.',
    icon: Icons.fitness_center,
    domain: TemplateDomain.workout,
    difficulty: TemplateDifficulty.beginner,
    duration: '12 hafta',
    metadata: {
      'daysPerWeek': 3,
      'sessionMinutes': 45,
      'split': 'A/B alternating',
    },
    evidence: EvidenceCard(
      level: EvidenceLevel.metaAnalysis,
      citations: [
        Citation(
          source:
              'ACSM — Phillips SM et al. (2026) — Medicine & Science in Sports & Exercise',
          level: EvidenceLevel.systematicReview,
          finding:
              '137 sistematik inceleme: kas grubu başına haftada ~10 set ve güç için ≥%70 1RM önerildi.',
          url:
              'https://acsm.org/science-spotlight-acsm-releases-new-position-stand-on-resistance-training/',
        ),
        Citation(
          source: 'Refalo MC et al. (2022) — Sports Medicine',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '15 RKÇ: başarısızlığa kadar gitmek RIR 0-3\'e kıyasla ek hipertrofi sağlamadı; toplam set hacmi ve çabaya yakınlık kritik.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC9935748/',
        ),
      ],
      caveat:
          'Lineer progresyon yalnızca başlangıçta sürer; plato sonrası yük artışı yavaşlar. Progresyon sadece ağırlıkla değil, tekrar/set/dinlenme ile de yapılır.',
      safety:
          'Hipertansiyonda Valsalva (nefes tutma) manevrasından kaçının; yaralanma sonrası düşük yükle kademeli başlayın.',
    ),
    items: [
      TemplateItem(name: 'Workout A: Squat', detail: '5×5'),
      TemplateItem(name: 'Workout A: Bench Press', detail: '5×5'),
      TemplateItem(name: 'Workout A: Barbell Row', detail: '5×5'),
      TemplateItem(name: 'Workout B: Squat', detail: '5×5'),
      TemplateItem(name: 'Workout B: Overhead Press', detail: '5×5'),
      TemplateItem(name: 'Workout B: Deadlift', detail: '1×5'),
    ],
  );

  static final _pushPullLegs = const PresetTemplate(
    id: 'ppl_3day',
    title: 'Push / Pull / Legs (3 Gün)',
    subtitle: 'Orta seviye — kas grubu bölünmesi',
    description:
        'Klasik 3-bölünme. Push (göğüs/omuz/triceps), Pull (sırt/biceps), '
        'Legs (bacak/karın). Her kas grubu haftada 1 kere tam toparlanma '
        'ile çalışılır.',
    rationale:
        'Her kas grubu için yüksek frekans + uzun toparlanma. Beginner\'ı '
        'aşmış, daha fazla volume isteyen orta seviye için ideal. '
        'Egzersiz çeşitliliği motivasyonu yüksek tutar.',
    icon: Icons.fitness_center,
    domain: TemplateDomain.workout,
    difficulty: TemplateDifficulty.intermediate,
    duration: '8-12 hafta',
    metadata: {'daysPerWeek': 3, 'sessionMinutes': 60, 'split': 'PPL'},
    evidence: EvidenceCard(
      level: EvidenceLevel.metaAnalysis,
      citations: [
        Citation(
          source: 'Grgic J et al. (2018) — Sports Medicine',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '22 çalışma: kuvvet için artan antrenman sıklığı fayda sağladı (ES 0.74→1.08).',
          url: 'https://pubmed.ncbi.nlm.nih.gov/29470825/',
        ),
      ],
      caveat:
          '3 günlük PPL her kas grubunu haftada ~1 kez çalıştırır; ACSM ≥2×/hafta önerir. Hacim eşitlendiğinde sıklığın hipertrofiye bağımsız etkisi sınırlıdır — toplam set sayısı daha belirleyici.',
      safety:
          'Aktif kas/eklem yaralanmasında önce rehabilitasyon; osteoporoz veya KV risk faktöründe hekim onayı.',
    ),
    items: [
      TemplateItem(name: 'Push Day', detail: 'Göğüs · Omuz · Triceps'),
      TemplateItem(name: 'Pull Day', detail: 'Sırt · Biceps'),
      TemplateItem(name: 'Leg Day', detail: 'Bacak · Karın · Glute'),
    ],
  );

  static final _ppl6Day = const PresetTemplate(
    id: 'ppl_6day',
    title: 'PPL 6 Gün — Hipertrofi',
    subtitle: 'İleri seviye — maksimum kas büyümesi',
    description:
        'Push/Pull/Legs 2 kere haftada. Her kas grubu 2× frekans, yüksek '
        'volume. 45-90 dk seanslar.',
    rationale:
        'Schoenfeld et al. araştırmalarında haftada 2× frekans + yeterli '
        'volume = en hızlı hipertrofi. Recovery management iyi olan ileri '
        'seviye için optimum.',
    icon: Icons.fitness_center,
    domain: TemplateDomain.workout,
    difficulty: TemplateDifficulty.advanced,
    duration: '12-16 hafta',
    metadata: {'daysPerWeek': 6, 'sessionMinutes': 75, 'split': 'PPL × 2'},
    evidence: EvidenceCard(
      level: EvidenceLevel.metaAnalysis,
      citations: [
        Citation(
          source: 'Grgic J et al. (2018) — Sports Medicine',
          level: EvidenceLevel.metaAnalysis,
          finding:
              'Her kas grubunu haftada 2× çalıştırmak kuvvet kazanımını artırdı; 6 günlük PPL bu sıklığı sağlar.',
          url: 'https://pubmed.ncbi.nlm.nih.gov/29470825/',
        ),
        Citation(
          source: 'Pelland JC et al. (2025) — Sports Medicine',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '67 çalışma (2.058 kişi): sıklık güç için tutarlı fayda; hipertrofi için etki ihmal edilebilir (hacim belirleyici).',
          url: 'https://pubmed.ncbi.nlm.nih.gov/41343037/',
        ),
      ],
      caveat:
          'Yüksek frekans yalnızca toparlanma yeterliyse fayda verir; hipertrofiyi belirleyen asıl faktör haftalık toplam set hacmidir.',
      safety:
          'İleri seviyeye uygundur; toparlanma kapasitesi aşılırsa aşırı kullanım yaralanması riski artar.',
    ),
    items: [
      TemplateItem(name: 'Pzt: Push (Bench-focused)', detail: 'Heavy compound'),
      TemplateItem(name: 'Sal: Pull (Deadlift-focused)', detail: 'Heavy'),
      TemplateItem(name: 'Çar: Legs (Squat-focused)', detail: 'Heavy'),
      TemplateItem(name: 'Per: Push (OHP-focused)', detail: 'Volume'),
      TemplateItem(name: 'Cum: Pull (Row-focused)', detail: 'Volume'),
      TemplateItem(name: 'Cmt: Legs (Quad/Glute volume)', detail: 'Volume'),
    ],
  );

  static final _upperLower = const PresetTemplate(
    id: 'upper_lower',
    title: 'Upper / Lower (4 Gün)',
    subtitle: 'Güç + hipertrofi dengeli',
    description:
        '4 gün haftada — Upper (üst vücut), Lower (alt vücut). Her grup '
        'haftada 2× çalışılır. Hem güç hem büyüme amaçlı.',
    rationale:
        'Recovery ve volume için altın denge. PPL kadar yorgunluk yok, '
        'full body kadar düşük frekans değil. Çoğu kişinin sweet spot\'u.',
    icon: Icons.fitness_center,
    domain: TemplateDomain.workout,
    difficulty: TemplateDifficulty.intermediate,
    duration: '12 hafta',
    metadata: {'daysPerWeek': 4, 'sessionMinutes': 65, 'split': 'Upper/Lower'},
    evidence: EvidenceCard(
      level: EvidenceLevel.metaAnalysis,
      citations: [
        Citation(
          source: 'Grgic J et al. (2018) — Sports Medicine',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '22 çalışma: haftada 2× sıklık kuvvet için optimal denge; Upper/Lower bunu doğal sağlar.',
          url: 'https://pubmed.ncbi.nlm.nih.gov/29470825/',
        ),
        Citation(
          source:
              'Singer A et al. (2024) — Frontiers in Sports and Active Living',
          level: EvidenceLevel.metaAnalysis,
          finding:
              'Hipertrofi için setler arası ≥90 sn dinlenme yeterli; üzerinde ek fayda kanıtlanmadı.',
          url:
              'https://www.frontiersin.org/journals/sports-and-active-living/articles/10.3389/fspor.2024.1429789/full',
        ),
      ],
      caveat:
          'Sonucu, sıklıktan çok haftalık toplam set hacmi ve çabaya yakınlık (RIR) belirler.',
    ),
    items: [
      TemplateItem(name: 'Pzt: Upper Heavy', detail: '5-8 tekrar'),
      TemplateItem(name: 'Sal: Lower Heavy', detail: '5-8 tekrar'),
      TemplateItem(name: 'Per: Upper Volume', detail: '8-12 tekrar'),
      TemplateItem(name: 'Cum: Lower Volume', detail: '8-15 tekrar'),
    ],
  );

  static final _fullBody3x = const PresetTemplate(
    id: 'full_body_3x',
    title: 'Full Body (3 Gün)',
    subtitle: 'Zaman kısıtlı için optimum',
    description:
        'Her seans tüm vücut. 1 compound + 1-2 yardımcı her major kas grubu '
        'için. 60 dk. Pzt-Çar-Cum.',
    rationale:
        'Haftada 3 frekans = hipertrofi için yeterli. Bel zamanı olmayan, '
        '4+ gün gitemeyenlere ideal. Cardio ve mobilite için boş gün kalır.',
    icon: Icons.fitness_center,
    domain: TemplateDomain.workout,
    difficulty: TemplateDifficulty.beginner,
    duration: '8-12 hafta',
    metadata: {'daysPerWeek': 3, 'sessionMinutes': 60, 'split': 'Full Body'},
    evidence: EvidenceCard(
      level: EvidenceLevel.metaAnalysis,
      citations: [
        Citation(
          source: 'Grgic J et al. (2018) — Sports Medicine',
          level: EvidenceLevel.metaAnalysis,
          finding:
              'Full-body 3 gün her kas grubunu haftada 3× çalıştırır — ACSM\'in ≥2× önerisini rahatça karşılar.',
          url: 'https://pubmed.ncbi.nlm.nih.gov/29470825/',
        ),
      ],
      caveat:
          'Hipertrofi için kas başına haftalık ~10 set hacmine ulaşmak önemli; 3 güne yayıldığında seans başına set sayısı yönetilebilir kalır.',
      safety: 'Aktif yaralanmada önce rehabilitasyon; başlangıçta form > yük.',
    ),
    items: [
      TemplateItem(name: 'Day A: Squat + Bench + Row + Curl', detail: '60 dk'),
      TemplateItem(
        name: 'Day B: Deadlift + OHP + Pull-up + Dip',
        detail: '60 dk',
      ),
      TemplateItem(
        name: 'Day C: Front Squat + Incline + Cable Row',
        detail: '60 dk',
      ),
    ],
  );

  static final _bodyweightBeginner = const PresetTemplate(
    id: 'bodyweight_beginner',
    title: 'Vücut Ağırlığı Başlangıç',
    subtitle: 'Salon yok — evde başla',
    description:
        'Push-up, Squat, Lunge, Plank, Pull-up. Ekipman: sadece kapı barı '
        '(opsiyonel). 6 hafta sonra spora geçiş için hazır olursun.',
    rationale:
        'Salon korkusu / pandemic koşulları için. Vücut ağırlığı temeli güçlü '
        'hareket kalıbı oluşturur. Calisthenics geçişi için ideal başlangıç.',
    icon: Icons.fitness_center,
    domain: TemplateDomain.workout,
    difficulty: TemplateDifficulty.beginner,
    duration: '6 hafta',
    metadata: {'daysPerWeek': 3, 'sessionMinutes': 30, 'equipment': 'none'},
    evidence: EvidenceCard(
      level: EvidenceLevel.systematicReview,
      citations: [
        Citation(
          source:
              'ACSM — Phillips SM et al. (2026) — Med. & Sci. in Sports & Exercise',
          level: EvidenceLevel.systematicReview,
          finding:
              'Hipertrofi geniş yük spektrumunda (%30-85 1RM) yeterli çaba ile gerçekleşir — vücut ağırlığı progresyonları da etkilidir.',
          url:
              'https://acsm.org/science-spotlight-acsm-releases-new-position-stand-on-resistance-training/',
        ),
      ],
      caveat:
          'Vücut ağırlığında aşırı yüklenme, harekete zorluk ekleyerek (tek bacak, açı, tempo) sağlanır; yeterli çabaya (RIR 0-3) ulaşmak gerekir.',
    ),
    items: [
      TemplateItem(
        name: 'Push-up Progression',
        detail: 'Diz → Klasik → Diamond',
      ),
      TemplateItem(
        name: 'Squat Progression',
        detail: 'Air → Bulgarian → Pistol',
      ),
      TemplateItem(
        name: 'Plank Progression',
        detail: '30 sn → 90 sn → Side plank',
      ),
      TemplateItem(
        name: 'Pull-up Progression',
        detail: 'Bant → Eccentric → Klasik',
      ),
    ],
  );

  static final _couchTo5K = const PresetTemplate(
    id: 'couch_to_5k',
    title: 'Sedanter → 5K Koşu (C25K)',
    subtitle: 'NHS\'in resmi koşu programı — 9 hafta',
    description:
        'Hiç koşmamış birinden 5K\'ya. Hafta 1: 1 dk koş / 90 sn yürü × 8. '
        'Hafta 9: 30 dk kesintisiz koş. 3 gün haftada.',
    rationale:
        'İngiltere Ulusal Sağlık Servisi tarafından klinik olarak '
        'doğrulanmış. 9 haftada >85% tamamlama oranı. Yaralanma riskini '
        'minimize ederek aerobik kapasiteyi sistematik geliştirir.',
    icon: Icons.directions_run,
    domain: TemplateDomain.cardio,
    difficulty: TemplateDifficulty.beginner,
    duration: '9 hafta',
    metadata: {'daysPerWeek': 3, 'sessionMinutes': 30, 'goal': '5K nonstop'},
    evidence: EvidenceCard(
      level: EvidenceLevel.systematicReview,
      citations: [
        Citation(
          source:
              'Bull FC et al. (2020) — British Journal of Sports Medicine (WHO 2020)',
          level: EvidenceLevel.systematicReview,
          finding:
              'WHO: haftada 150-300 dk orta yoğunluklu aerobik aktivite kardiyometabolik, kanser ve mental sağlık sonuçlarını iyileştirir (GRADE).',
          url: 'https://pubmed.ncbi.nlm.nih.gov/33239350/',
        ),
      ],
      caveat:
          'Kademeli artış yaralanma riskini düşürür; C25K bu yüzden koş/yürü oranını yavaşça artırır.',
      safety:
          'Kontrolsüz hipertansiyon veya yakın kardiyak olay geçmişinde başlamadan önce tıbbi onay alın.',
    ),
    items: [
      TemplateItem(name: 'Hafta 1-2', detail: '1 dk koş / 90 sn yürü × 8'),
      TemplateItem(name: 'Hafta 3-4', detail: '3 dk koş / 90 sn yürü × 5'),
      TemplateItem(name: 'Hafta 5-6', detail: '5-8 dk koş / 3 dk yürü × 3'),
      TemplateItem(name: 'Hafta 7-8', detail: '20-25 dk kesintisiz koş'),
      TemplateItem(name: 'Hafta 9', detail: '30 dk kesintisiz koş (5K)'),
    ],
  );

  static final _intervalRunner = const PresetTemplate(
    id: 'interval_runner',
    title: 'Interval Training (HIIT)',
    subtitle: 'Hız + VO2max — 4 hafta',
    description:
        '4×4 Norveç protokolü. 4 dk hızlı (zone 4-5) / 3 dk yavaş × 4 set. '
        '3 gün haftada. Yağ yakımı + dayanıklılık kombo.',
    rationale:
        'Tabata + Norveç protokolü. Sürekli kardiyo\'dan 2× daha fazla '
        'VO2max artışı (Helgerud et al. 2007). Zaman verimi en yüksek '
        'cardio formu.',
    icon: Icons.directions_run,
    domain: TemplateDomain.cardio,
    difficulty: TemplateDifficulty.advanced,
    duration: '4-8 hafta',
    metadata: {'daysPerWeek': 3, 'sessionMinutes': 28, 'protocol': '4x4'},
    evidence: EvidenceCard(
      level: EvidenceLevel.metaAnalysis,
      citations: [
        Citation(
          source:
              'Helgerud J et al. (2007) — Medicine & Science in Sports & Exercise',
          level: EvidenceLevel.rct,
          finding:
              'RKÇ: 4×4 dk (%90-95 KAH) interval 8 haftada VO2max\'ı ~%13 artırdı; sürekli orta yoğunluk ~%3.2.',
          url:
              'https://www.researchgate.net/publication/6407035_Aerobic_High-Intensity_Intervals_Improve_VO2max_More_Than_Moderate_Training',
        ),
        Citation(
          source: 'Oliveira PS et al. (2024) — Sports Medicine',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '17 çalışma: polarize/yüksek-yoğunluk dağılımı VO2peak artışında küçük-anlamlı üstünlük (SMD 0.24).',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC11329428/',
        ),
      ],
      caveat:
          'Kanıtın %89\'u erkek katılımcılardan; sedanter bireylerde test sınırlı. Yeni başlayanlar önce 8-12 hafta aerobik temel oluşturmalı, ilk 2-4 hafta %75-85 KAH ile başlamalı.',
      safety:
          'Kontrolsüz hipertansiyon, yakın kardiyak olay, hipertrofik kardiyomiyopati veya Long QT sendromunda tıbbi gözetim olmadan HIIT YAPILMAMALIDIR.',
    ),
    items: [
      TemplateItem(name: 'Isınma', detail: '5 dk hafif tempo'),
      TemplateItem(name: 'Set 1', detail: '4 dk %85-95 MHR / 3 dk %70'),
      TemplateItem(name: 'Set 2', detail: '4 dk %85-95 MHR / 3 dk %70'),
      TemplateItem(name: 'Set 3', detail: '4 dk %85-95 MHR / 3 dk %70'),
      TemplateItem(name: 'Set 4', detail: '4 dk %85-95 MHR / 3 dk %70'),
      TemplateItem(name: 'Soğuma', detail: '5 dk yavaş'),
    ],
  );

  // ── Yeni: sürdürülebilir aerobik kardiyo şablonları (kanıt-temelli) ──

  static final _zone2Cardio = const PresetTemplate(
    id: 'zone2_cardio',
    title: 'Sürdürülebilir Aerobik (Zone 2)',
    subtitle: 'Konuşma testi temposu · dayanıklılık temeli',
    description:
        'Haftada 3-5 gün, 45-90 dk konuşabileceğin tempoda (%60-70 maks. '
        'nabız) tempolu yürüyüş, bisiklet veya hafif koşu. Toplam haftalık '
        '180-240 dk hedefle.',
    rationale:
        'Düşük-orta yoğunluklu aerobik egzersiz mitokondri sağlığı ve '
        'kardiyovasküler dayanıklılığın temelini kurar; "konuşabildiğin ama '
        'şarkı söyleyemediğin" tempo pratik kılavuzdur.',
    icon: Icons.favorite_outline,
    domain: TemplateDomain.cardio,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Haftada 180-240 dk',
    metadata: {'intensityPct': '60-70', 'weeklyMinutes': '180-240'},
    items: [
      TemplateItem(
        name: 'Tempo',
        detail: 'Konuşma testi geçer — %60-70 maks. nabız',
      ),
      TemplateItem(name: 'Süre', detail: 'Seans 45-90 dk'),
      TemplateItem(name: 'Sıklık', detail: 'Haftada 3-5 gün'),
    ],
    evidence: EvidenceCard(
      level: EvidenceLevel.cohort,
      citations: [
        Citation(
          source: 'Paluch AE et al. (2022) — Lancet Public Health',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '15 kohort (n=47.471): düzenli orta yoğunluklu aerobik aktivite kardiyovasküler mortaliteyi belirgin azalttı.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC9289978/',
        ),
        Citation(
          source: 'Storoschuk KL et al. (2025) — Sports Medicine',
          level: EvidenceLevel.systematicReview,
          finding:
              '167 kaynaklı derleme: fayda genel aerobik egzersizden gelir; "Zone 2" özgün etiketinin mitokondri için optimal olduğu desteklenmiyor.',
          url: 'https://pubmed.ncbi.nlm.nih.gov/40560504/',
        ),
      ],
      caveat:
          'Fayda "Zone 2" markasından değil, sürdürülebilir orta yoğunluklu aerobik egzersizden kaynaklanır; daha yüksek yoğunluklar mitokondriyal adaptasyonda tutarlı biçimde üstün olabilir.',
      safety:
          'Unstabil kardiyak durumlarda kontrendike; aşırı sıcakta uzun seanslar ve aç karnına antrenman ısı/hipoglisemi riski taşır.',
    ),
  );

  static final _mictCardio = const PresetTemplate(
    id: 'mict_cardio',
    title: 'Orta Yoğunluklu Sürekli Kardiyo (MICT)',
    subtitle: 'HIIT alternatifi · kalp dostu',
    description:
        'Haftada 3-5 gün, 30-60 dk sürekli orta yoğunlukta (%60-75 maks. '
        'nabız) tempolu yürüyüş, yüzme veya bisiklet. HIIT tolere '
        'edemeyenler ve kardiyak rehabilitasyon için uygun.',
    rationale:
        'Sürekli orta yoğunluklu egzersiz, HIIT ile yaşam kalitesi ve mental '
        'sağlıkta benzer fayda sağlar ve uyum oranı yüksektir.',
    icon: Icons.pool_outlined,
    domain: TemplateDomain.cardio,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Haftada 3-5 × 30-60 dk',
    metadata: {'intensityPct': '60-75'},
    items: [
      TemplateItem(name: 'Tempo', detail: '%60-75 maks. nabız, sürekli'),
      TemplateItem(name: 'Süre', detail: '30-60 dk'),
      TemplateItem(name: 'Sıklık', detail: 'Haftada 3-5 gün'),
    ],
    evidence: EvidenceCard(
      level: EvidenceLevel.metaAnalysis,
      citations: [
        Citation(
          source: 'Yu H et al. (2023) — Scientific Reports',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '25 çalışma: MICT ile HIIT yaşam kalitesi ve mental sağlıkta benzer etki; her ikisinde de %70+ uyum.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC10457360/',
        ),
        Citation(
          source:
              'Bull FC et al. (2020) — British Journal of Sports Medicine (WHO)',
          level: EvidenceLevel.systematicReview,
          finding:
              'WHO: haftada 150-300 dk orta yoğunluklu aerobik aktivite önerilir.',
          url: 'https://pubmed.ncbi.nlm.nih.gov/33239350/',
        ),
      ],
      caveat:
          'Birim zamanda HIIT\'e göre daha az VO2max artışı sağlar; zaman kısıtlı bireyler için HIIT daha verimli olabilir.',
      safety:
          'Unstabil kardiyak hastalık / kontrolsüz hipertansiyonda yüksek etkili MICT (koşu) kontrendike — yüzme/su içi tercih edin; kardiyak hastalarda tıbbi gözetim.',
    ),
  );

  static final _dailySteps = const PresetTemplate(
    id: 'daily_steps',
    title: 'Günlük Adım Hedefi',
    subtitle: '7.000-10.000 adım · mortalite azaltımı',
    description:
        'Günde en az 7.000 adım hedefle. 60 yaş altı için 8.000-10.000, '
        '60 yaş üstü için 6.000-8.000 adım optimal. Telefonun veya saatin '
        'adımsayarı yeterli.',
    rationale:
        'Adım sayısı düşük eşikli ve ölçmesi kolay bir günlük aktivite '
        'hedefidir; mortalite faydası yaklaşık 7-10 bin adımda platoya ulaşır.',
    icon: Icons.directions_walk_outlined,
    domain: TemplateDomain.cardio,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Her gün',
    metadata: {
      'target': '7000-10000',
      'healthSource': 'steps',
      'stepTarget': 7000,
    },
    items: [
      TemplateItem(
        name: 'Hedef',
        detail: '7.000+ (60- yaş: 8-10k · 60+ yaş: 6-8k)',
      ),
      TemplateItem(
        name: 'Tempo bonusu',
        detail: '>100 adım/dk hızlı yürüyüş ek fayda',
      ),
      TemplateItem(name: 'Ölçüm', detail: 'Telefon/saat adımsayar'),
    ],
    evidence: EvidenceCard(
      level: EvidenceLevel.metaAnalysis,
      citations: [
        Citation(
          source: 'Paluch AE et al. (2022) — Lancet Public Health',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '15 kohort: 7.000-10.000 adım tüm-nedenli mortaliteyi en düşük çeyreğe göre ~%40-53 azalttı; 10.000 üzerinde ek fayda gözlenmedi.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC9289978/',
        ),
        Citation(
          source:
              'Jayedi A et al. (2023) — European Journal of Preventive Cardiology',
          level: EvidenceLevel.metaAnalysis,
          finding:
              'Optimal adım sayısı yaşa bağlı: yaşlılarda ~6-8 bin, gençlerde ~8-10 bin.',
          url: 'https://academic.oup.com/eurjpc/article/30/18/1975/7226309',
        ),
      ],
      caveat:
          '"10.000 adım" hedefi bilimsel değil pazarlama kaynaklıdır; adım sayısı egzersiz yoğunluğunu yansıtmaz.',
      safety:
          'Eklem sorunlarında günlük adımı düşük etkili aktivitelerle (yüzme, bisiklet) tamamlayın.',
    ),
  );

  // ── Yeni: kadın fizyolojisi (eksik-alan araştırmasından) ──

  static final _perimenopauseStrength = const PresetTemplate(
    id: 'perimenopause_resistance',
    title: 'Perimenopozda Direnç Antrenmanı',
    subtitle: 'Kas + kemik koruma · haftada 2-3×',
    description:
        'Perimenopoz veya menopoz sonrası dönemde kas kitlesi ve kemik '
        'yoğunluğunu korumak için haftada 2-3 kez, ≥%70 1RM yüklerde, tüm '
        'büyük kas gruplarını hedef alan kademeli direnç antrenmanı. En az '
        '48 hafta sürdür; günlük 1.2-1.6 g/kg protein ile destekle.',
    rationale:
        'Östrojen düşüşü kemik kaybını hızlandırır; yeterince zorlu '
        '(≥%70 1RM) direnç antrenmanı kemik mineral yoğunluğunu artırır ve '
        'kas kaybını yavaşlatır.',
    icon: Icons.fitness_center,
    domain: TemplateDomain.workout,
    difficulty: TemplateDifficulty.intermediate,
    duration: 'Haftada 2-3 × ≥48 hafta',
    metadata: {
      'intensity': '>=70% 1RM',
      'frequency': '2-3/week',
      'population': 'perimenopause',
    },
    items: [
      TemplateItem(name: 'Yük', detail: '≥%70 1RM, kademeli artış'),
      TemplateItem(
        name: 'Sıklık',
        detail: 'Haftada 2-3 gün · tüm büyük kas grupları',
      ),
      TemplateItem(
        name: 'Süre',
        detail: 'En az 48 hafta (kemik adaptasyonu yavaştır)',
      ),
      TemplateItem(name: 'Destek', detail: 'Günlük 1.2-1.6 g/kg protein'),
    ],
    evidence: EvidenceCard(
      level: EvidenceLevel.systematicReview,
      citations: [
        Citation(
          source:
              'Zhao R et al. (2025) — Journal of Orthopaedic Surgery and Research',
          level: EvidenceLevel.systematicReview,
          finding:
              '17 RKÇ (690 kişi): ≥%70 1RM, 3×/hafta, ≥48 hafta direnç antrenmanı lomber/femoral/kalça kemik yoğunluğunu anlamlı artırdı (ES 0.30-0.89).',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC12107943/',
        ),
      ],
      caveat:
          'Kanıtın büyük bölümü menopoz SONRASI kadınlardan; perimenopoza özgü RKÇ daha sınırlı. Osteoporoz/eklem sorununda daha düşük yoğunlukla başla.',
      safety:
          'Tanısız osteoporoz veya kemik kırılganlığı şüphesinde ≥%70 1RM\'e başlamadan önce DEXA taraması yaptır. Kontrolsüz hipertansiyon/KVH\'da program tıbbi gözetimde uyarlanmalı.',
    ),
  );

  static final _cyclePhaseStrength = const PresetTemplate(
    id: 'cycle_phase_strength',
    title: 'Döngü Fazına Göre Kuvvet (Keşifsel)',
    subtitle: 'Tartışmalı · zorunlu değil, yardımcı araç',
    description:
        'Döngü takibi yapıyorsan, yüksek yoğunluklu kuvvet antrenmanlarını '
        'geç foliküler ve ovulasyon fazına (yakl. gün 10-14) yerleştirmeyi '
        'DENEYEBİLİRSİN. Bu zorunlu bir protokol değil, kişisel bir denemedir.',
    rationale:
        'Bazı çalışmalar geç foliküler fazda kuvvet için küçük-orta avantaj '
        'bulsa da, yüksek kaliteli çalışmaların çoğu anlamlı fark bulmamıştır '
        '— kuralmış gibi değil, kişisel deneme olarak ele al.',
    icon: Icons.calendar_month_outlined,
    domain: TemplateDomain.workout,
    difficulty: TemplateDifficulty.advanced,
    duration: 'Döngü boyunca (deneysel)',
    metadata: {'phase': 'late_follicular', 'status': 'experimental'},
    items: [
      TemplateItem(name: 'Döngünü takip et', detail: 'Faz farkındalığı'),
      TemplateItem(name: 'Yoğun kuvveti dene', detail: 'Yaklaşık gün 10-14'),
      TemplateItem(
        name: 'Kendi verinle değerlendir',
        detail: 'Sana işe yarıyor mu, gözlemle',
      ),
    ],
    evidence: EvidenceCard(
      level: EvidenceLevel.preliminary,
      citations: [
        Citation(
          source: 'Niering M et al. (2024) — Sports (Basel)',
          level: EvidenceLevel.systematicReview,
          finding:
              '22 çalışma (433 kişi): geç foliküler fazda izometrik maksimal kuvvet için orta etki (SMD=0.60) bulundu.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC10818650/',
        ),
        Citation(
          source:
              'Colenso-Semple LM et al. (2023) — Frontiers in Sports & Active Living',
          level: EvidenceLevel.systematicReview,
          finding:
              '5 meta-analizin umbrella derlemesi: yüksek kaliteli çalışmaların %90\'ı kuvvette faz-bazlı anlamlı fark BULMADI.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC10076834/',
        ),
      ],
      caveat:
          'TARTIŞMALI: umbrella review mevcut verinin döngüye dayalı reçete için yeterli olmadığını belirtir. Çoğu çalışma 28-gün varsayımı + ovulasyon doğrulanmamış; etki küçük, yöntem kalitesi düşük, bireysel varyasyon yüksek.',
      safety:
          'PCOS, amenore, düzensiz döngü veya hormonal kontraseptif kullananlarda döngüye dayalı planlama yanıltıcı olabilir ve uygulanmamalıdır.',
    ),
  );

  // ── PMS için aerobik egzersiz ──────────────────────────────────────────
  static final _pmsAerobic = const PresetTemplate(
    id: 'pms_aerobic',
    title: 'PMS için Aerobik Egzersiz',
    subtitle: 'Haftada 3-5 gün · 30 dk',
    description:
        'Haftada 3-5 gün, 30 dakika orta yoğunlukta aerobik egzersiz (tempolu '
        'yürüyüş, hafif koşu, yüzme, bisiklet) yap ve bunu tüm döngü boyunca '
        'süreklilik gerektiren bir rutin olarak sürdür. Premenstrüel (luteal) '
        'günlerde ruh hali/fiziksel semptom skorunu egzersizle birlikte '
        'günlüğe işle.',
    rationale:
        'Düzenli aerobik egzersiz genel PMS semptom yükünü (psikolojik, '
        'fiziksel, davranışsal) kontrol gruplarına göre azaltır. DÜRÜST not: '
        'çalışmaların çoğu yüksek yanlılık riskli ve heterojen, etki abartılı '
        'olabilir — yine de düşük riskli, genel sağlığa faydalı bir müdahale.',
    icon: Icons.directions_run,
    domain: TemplateDomain.workout,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Sürekli (haftada 3-5)',
    metadata: {'phase': 'all'},
    evidence: EvidenceCard(
      level: EvidenceLevel.rct,
      citations: [
        Citation(
          source: 'Pearce E et al. (2020) — BJGP Open 4(3)',
          level: EvidenceLevel.systematicReview,
          finding:
              '7 RKÇ (n=265) meta-analizi: egzersiz global PMS skorunu azalttı (SMD -1.08). Ancak %87 yüksek yanlılık riski, I²=%87.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC7465566/',
        ),
      ],
      caveat:
          'Seviye DÜRÜSTÇE rct\'ye çekildi: kanıt bir sistematik derlemeden gelse de çalışmaların %87\'si yüksek yanlılık riskli ve heterojenite çok yüksek (I²=%87); gerçek etki daha küçük olabilir.',
      safety:
          'Şiddetli ruh hali bozukluğu, işleve engel olan PMDD belirtileri (yoğun depresyon, intihar düşüncesi) varsa egzersiz tek başına yeterli değildir; hekime başvur. Hormonal kontraseptifler PMS/PMDD\'yi değiştirebilir.',
    ),
    items: [
      TemplateItem(name: 'Haftada 3-5 gün', detail: '30 dk orta yoğunluk'),
      TemplateItem(name: 'Tüm döngü boyunca', detail: 'Sadece luteal değil'),
      TemplateItem(
        name: 'Semptomu günlüğe işle',
        detail: 'Luteal günlerde ruh hali',
      ),
    ],
  );
}
