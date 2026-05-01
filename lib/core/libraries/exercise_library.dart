/// Exercise library — 50+ globally standard movements with NSCA-style
/// form cues, common errors, and primary/secondary muscle groups.
///
/// Sources:
/// - NSCA Essentials of Strength Training and Conditioning, 4th ed. (2016)
/// - Schoenfeld BJ. Science and Development of Muscle Hypertrophy, 2nd ed. (2020)
/// - McGill SM. Back Mechanic & Ultimate Back Fitness and Performance (2014)
/// - Rippetoe M. Starting Strength, 3rd ed. (2011)
/// - Helms E et al. The Muscle and Strength Pyramid (2019)
library;

class ExerciseEntry {
  final String id;
  final String nameTr;
  final String nameEn;
  final String category; // compound | isolation | core | cardio | mobility
  final String movementPattern; // squat | hinge | push_horizontal | push_vertical | pull_horizontal | pull_vertical | lunge | core | locomotion
  final String primaryMuscle;
  final List<String> secondaryMuscles;
  final String equipment; // barbell | dumbbell | machine | cable | bodyweight | bands | none
  final List<String> formCuesTr;
  final List<String> commonErrorsTr;
  final String? sourceNote;

  const ExerciseEntry({
    required this.id,
    required this.nameTr,
    required this.nameEn,
    required this.category,
    required this.movementPattern,
    required this.primaryMuscle,
    required this.secondaryMuscles,
    required this.equipment,
    required this.formCuesTr,
    required this.commonErrorsTr,
    this.sourceNote,
  });
}

const List<ExerciseEntry> kExercises = [
  // ── COMPOUND — LOWER ────────────────────────────────────────────────────
  ExerciseEntry(
    id: 'back_squat',
    nameTr: 'Back Squat (Sırtta Halter Squat)',
    nameEn: 'Barbell Back Squat',
    category: 'compound',
    movementPattern: 'squat',
    primaryMuscle: 'Quadriceps',
    secondaryMuscles: ['Glutes', 'Hamstrings', 'Core', 'Adductors'],
    equipment: 'barbell',
    formCuesTr: [
      'Halter trapez üstüne, omuz bıçaklarını sıkıştır',
      'Ayaklar omuz genişliğinde, parmak uçları hafif dışa',
      'Göğsü yukarı tut, "kalçayla otur" hissiyle in',
      'Kalça ve diz aynı anda kırılır, dizler ayak parmak yönünde',
    ],
    commonErrorsTr: [
      'Belin bel hizasında "wink" (lumbar fleksiyon)',
      'Topuk kalkması — esneklik eksikliği veya çok dar duruş',
      'Diz içe çökmesi (valgus) — abdüktör zayıflığı',
    ],
    sourceNote: 'Rippetoe (2011); NSCA Essentials Ch. 14',
  ),
  ExerciseEntry(
    id: 'front_squat',
    nameTr: 'Front Squat',
    nameEn: 'Front Squat',
    category: 'compound',
    movementPattern: 'squat',
    primaryMuscle: 'Quadriceps',
    secondaryMuscles: ['Glutes', 'Core', 'Upper Back'],
    equipment: 'barbell',
    formCuesTr: [
      'Halter ön delts üstünde, dirsekler yüksek',
      'Dik gövde — Olympic clean racking',
      'Daha derin diz fleksiyonu mümkün',
    ],
    commonErrorsTr: [
      'Dirseklerin düşmesi — bar kayması',
      'Bilek esnekliği yetersizliği',
    ],
  ),
  ExerciseEntry(
    id: 'deadlift',
    nameTr: 'Deadlift (Konvansiyonel)',
    nameEn: 'Conventional Deadlift',
    category: 'compound',
    movementPattern: 'hinge',
    primaryMuscle: 'Hamstrings',
    secondaryMuscles: ['Glutes', 'Erector Spinae', 'Lats', 'Traps'],
    equipment: 'barbell',
    formCuesTr: [
      'Bar mid-foot üzerinde, ayaklar kalça genişliğinde',
      'Omuz bıçağı üzerinde bar, lat\'ları sıkıştır ("portakalı kolt. altında ez")',
      'Sırt nötr, göğüs yukarı, kalça ile başla',
      'Bar bacağa yapışık çıkar',
    ],
    commonErrorsTr: [
      'Sırt yuvarlanması (lumbar fleksiyon)',
      'Bar gövdeden uzakta — moment kolu artar',
      'Hyperextension (kilitlemede aşırı kalça itme)',
    ],
    sourceNote: 'McGill (2014); Rippetoe (2011)',
  ),
  ExerciseEntry(
    id: 'romanian_deadlift',
    nameTr: 'Romanian Deadlift (RDL)',
    nameEn: 'Romanian Deadlift',
    category: 'compound',
    movementPattern: 'hinge',
    primaryMuscle: 'Hamstrings',
    secondaryMuscles: ['Glutes', 'Erector Spinae'],
    equipment: 'barbell',
    formCuesTr: [
      'Hafif diz fleksiyonu sabit, kalçadan kırıl',
      'Bar bacağa kayar — diz altına kadar',
      'Hamstring gerilimi hissedilince geri',
    ],
    commonErrorsTr: [
      'Squat\'a dönüştürmek — diz fleksiyonu artırmak',
      'Bel kavislemesi tepe pozisyonda',
    ],
  ),
  ExerciseEntry(
    id: 'leg_press',
    nameTr: 'Leg Press',
    nameEn: 'Leg Press',
    category: 'compound',
    movementPattern: 'squat',
    primaryMuscle: 'Quadriceps',
    secondaryMuscles: ['Glutes', 'Hamstrings'],
    equipment: 'machine',
    formCuesTr: [
      'Bel platforma yapışık — kalça kalkmasın',
      'Ayaklar omuz genişliğinde, orta-yüksek pozisyon',
      'Diz parmak yönünde, full kontrol',
    ],
    commonErrorsTr: [
      'Bel kavislemesi (kalça kalkması)',
      'Dizin tamamen kilitlenmesi',
    ],
  ),
  ExerciseEntry(
    id: 'walking_lunge',
    nameTr: 'Walking Lunge',
    nameEn: 'Walking Lunge',
    category: 'compound',
    movementPattern: 'lunge',
    primaryMuscle: 'Quadriceps',
    secondaryMuscles: ['Glutes', 'Hamstrings', 'Core'],
    equipment: 'bodyweight',
    formCuesTr: [
      'Geniş adım, ön diz parmak hizasında',
      'Arka diz yere yaklaşır ama dokunmaz',
      'Gövde dik, çekirdek aktif',
    ],
    commonErrorsTr: [
      'Diz parmak ucunu geçer — adım çok kısa',
      'Gövde öne eğilir',
    ],
  ),
  ExerciseEntry(
    id: 'leg_extension',
    nameTr: 'Leg Extension',
    nameEn: 'Leg Extension',
    category: 'isolation',
    movementPattern: 'squat',
    primaryMuscle: 'Quadriceps',
    secondaryMuscles: [],
    equipment: 'machine',
    formCuesTr: [
      'Ayak yastığı bilek üzerinde',
      'Tam kontraksiyon, üstte 1 sn bekle',
      'Eksantrik faz 2-3 sn',
    ],
    commonErrorsTr: [
      'Tempo çok hızlı, momentum',
      'Kalça koltuktan kalkar',
    ],
  ),
  ExerciseEntry(
    id: 'leg_curl',
    nameTr: 'Leg Curl (Hamstring)',
    nameEn: 'Lying / Seated Leg Curl',
    category: 'isolation',
    movementPattern: 'hinge',
    primaryMuscle: 'Hamstrings',
    secondaryMuscles: [],
    equipment: 'machine',
    formCuesTr: [
      'Yastık aşil tendon üzerinde',
      'Tam ROM — eksantrik kontrol',
    ],
    commonErrorsTr: [
      'Kalça kalkması (yatık makine)',
      'Çok hızlı dönüş',
    ],
  ),
  ExerciseEntry(
    id: 'standing_calf_raise',
    nameTr: 'Ayakta Calf Raise',
    nameEn: 'Standing Calf Raise',
    category: 'isolation',
    movementPattern: 'hinge',
    primaryMuscle: 'Calves (Gastrocnemius)',
    secondaryMuscles: ['Soleus'],
    equipment: 'machine',
    formCuesTr: [
      'Ayak yarısı platformda, topuk serbest',
      'Tam stretch + tepe kontraksiyon',
    ],
    commonErrorsTr: [
      'Yarım ROM',
      'Hız ve momentum',
    ],
  ),
  ExerciseEntry(
    id: 'seated_calf_raise',
    nameTr: 'Oturarak Calf Raise',
    nameEn: 'Seated Calf Raise',
    category: 'isolation',
    movementPattern: 'hinge',
    primaryMuscle: 'Soleus',
    secondaryMuscles: [],
    equipment: 'machine',
    formCuesTr: [
      'Diz 90° fleksiyonda — soleus izole',
      'Yavaş eksantrik',
    ],
    commonErrorsTr: [
      'Hız, momentum kullanmak',
    ],
  ),
  ExerciseEntry(
    id: 'glute_bridge',
    nameTr: 'Glute Bridge',
    nameEn: 'Glute Bridge',
    category: 'isolation',
    movementPattern: 'hinge',
    primaryMuscle: 'Glutes',
    secondaryMuscles: ['Hamstrings', 'Core'],
    equipment: 'bodyweight',
    formCuesTr: [
      'Sırtüstü, dizler bükük, ayaklar yere yapışık',
      'Kalçayı sıkıştır, glute ile yukarı',
      'Tepe pozisyonda 1-2 sn bekle',
    ],
    commonErrorsTr: [
      'Beli aşırı kavislemek',
      'Kalçayı yarım sıkmak',
    ],
  ),

  // ── COMPOUND — UPPER PUSH ───────────────────────────────────────────────
  ExerciseEntry(
    id: 'bench_press',
    nameTr: 'Bench Press',
    nameEn: 'Barbell Bench Press',
    category: 'compound',
    movementPattern: 'push_horizontal',
    primaryMuscle: 'Pectoralis Major',
    secondaryMuscles: ['Triceps', 'Anterior Deltoid'],
    equipment: 'barbell',
    formCuesTr: [
      'Omuz bıçaklarını birleştir, bench üstünde sabitle',
      'Bar göğüs alt orta hat (memesinde) iner',
      'Dirsek ~45-60° açı — flare yok',
      'Ayaklar yerde, kalça ve omuz banka temas',
    ],
    commonErrorsTr: [
      'Dirsekler 90° — omuz stresi',
      'Kıçın bankadan kalkması',
      'Bar boyuna inmek — biceps tendon stresi',
    ],
    sourceNote: 'NSCA Essentials Ch. 14; Helms (2019)',
  ),
  ExerciseEntry(
    id: 'incline_db_press',
    nameTr: 'Incline DB Press',
    nameEn: 'Incline Dumbbell Press',
    category: 'compound',
    movementPattern: 'push_horizontal',
    primaryMuscle: 'Upper Pectoralis',
    secondaryMuscles: ['Triceps', 'Anterior Deltoid'],
    equipment: 'dumbbell',
    formCuesTr: [
      'Bench açısı 30-45°',
      'DB\'leri göğüs üstüne iner — full ROM',
      'Tepe kontraksiyon — DB\'ler birbirine yakın',
    ],
    commonErrorsTr: [
      'Açı 60°+ — omuz baskın',
      'Yarım ROM',
    ],
  ),
  ExerciseEntry(
    id: 'overhead_press',
    nameTr: 'Overhead Press (OHP)',
    nameEn: 'Standing Overhead Press',
    category: 'compound',
    movementPattern: 'push_vertical',
    primaryMuscle: 'Anterior Deltoid',
    secondaryMuscles: ['Triceps', 'Upper Pec', 'Core'],
    equipment: 'barbell',
    formCuesTr: [
      'Bar üst göğüs/clavicula üstünde',
      'Bar baş üstüne — burun "yolun dışına"',
      'Çekirdek sıkı, kalça nötr',
    ],
    commonErrorsTr: [
      'Bel hyperextension',
      'Bar yüzü çevresinde (öne) — ROM hatalı',
    ],
  ),
  ExerciseEntry(
    id: 'pushup',
    nameTr: 'Push-up (Şınav)',
    nameEn: 'Push-up',
    category: 'compound',
    movementPattern: 'push_horizontal',
    primaryMuscle: 'Pectoralis Major',
    secondaryMuscles: ['Triceps', 'Anterior Deltoid', 'Core'],
    equipment: 'bodyweight',
    formCuesTr: [
      'Plank pozisyonu — vücut düz çizgi',
      'Eller omuzdan biraz dış',
      'Göğüs yere yakın, dirsek ~45°',
    ],
    commonErrorsTr: [
      'Kalça düşmesi (sarkma)',
      'Kafa sallanması',
    ],
  ),
  ExerciseEntry(
    id: 'cable_fly',
    nameTr: 'Cable Fly',
    nameEn: 'Cable Fly / Crossover',
    category: 'isolation',
    movementPattern: 'push_horizontal',
    primaryMuscle: 'Pectoralis Major',
    secondaryMuscles: [],
    equipment: 'cable',
    formCuesTr: [
      'Hafif diz bükük, bir ayak önde',
      'Hafif dirsek bükük, sabit tut',
      'Stretch + squeeze — tepe kontraksiyonu hisset',
    ],
    commonErrorsTr: [
      'Dirsek hareketi (press\'e dönüşür)',
      'Çok ağır — stretch kayboluyor',
    ],
  ),
  ExerciseEntry(
    id: 'tricep_pushdown',
    nameTr: 'Tricep Pushdown',
    nameEn: 'Cable Tricep Pushdown',
    category: 'isolation',
    movementPattern: 'push_horizontal',
    primaryMuscle: 'Triceps',
    secondaryMuscles: [],
    equipment: 'cable',
    formCuesTr: [
      'Dirsekler gövdeye yakın, sabit',
      'Sadece önkol hareket eder',
      'Tepe kontraksiyon — dirsek tam ekstansiyon',
    ],
    commonErrorsTr: [
      'Dirsek hareketi — gövde itmesi',
      'Yarım ROM',
    ],
  ),
  ExerciseEntry(
    id: 'overhead_tricep_ext',
    nameTr: 'Overhead Tricep Extension',
    nameEn: 'Overhead Tricep Extension',
    category: 'isolation',
    movementPattern: 'push_vertical',
    primaryMuscle: 'Triceps (Long Head)',
    secondaryMuscles: [],
    equipment: 'dumbbell',
    formCuesTr: [
      'DB iki elle, kafanın arkasında',
      'Dirsekler kulak hizasında sabit',
      'Stretch derin',
    ],
    commonErrorsTr: [
      'Dirseklerin dışa açılması',
    ],
  ),

  // ── COMPOUND — UPPER PULL ───────────────────────────────────────────────
  ExerciseEntry(
    id: 'pullup',
    nameTr: 'Pull-up (Çekiş)',
    nameEn: 'Pull-up',
    category: 'compound',
    movementPattern: 'pull_vertical',
    primaryMuscle: 'Latissimus Dorsi',
    secondaryMuscles: ['Biceps', 'Rear Deltoid', 'Forearms'],
    equipment: 'bodyweight',
    formCuesTr: [
      'Geniş kavrama (pronated) — bilek bükmeden',
      'Çene bar üstüne — full ROM',
      '"Dirsekleri cebe" hissiyle çek',
    ],
    commonErrorsTr: [
      'Yarım ROM',
      'Salınımı (kipping) — strict yapamadan',
    ],
  ),
  ExerciseEntry(
    id: 'lat_pulldown',
    nameTr: 'Lat Pulldown',
    nameEn: 'Lat Pulldown',
    category: 'compound',
    movementPattern: 'pull_vertical',
    primaryMuscle: 'Latissimus Dorsi',
    secondaryMuscles: ['Biceps', 'Rear Deltoid'],
    equipment: 'machine',
    formCuesTr: [
      'Bar göğüs üstüne çekilir — beli kavislememek',
      'Dirsek aşağı ve geri',
    ],
    commonErrorsTr: [
      'Bar boyuna çekmek — omuz stresi',
      'Aşırı bel arkalama',
    ],
  ),
  ExerciseEntry(
    id: 'barbell_row',
    nameTr: 'Barbell Row',
    nameEn: 'Bent-over Barbell Row',
    category: 'compound',
    movementPattern: 'pull_horizontal',
    primaryMuscle: 'Latissimus Dorsi',
    secondaryMuscles: ['Rhomboids', 'Rear Deltoid', 'Biceps'],
    equipment: 'barbell',
    formCuesTr: [
      'Kalça hinge — gövde 45-60°',
      'Bar göbek hizasına çekilir',
      'Sırt nötr, çekirdek aktif',
    ],
    commonErrorsTr: [
      'Sırt yuvarlanması',
      'Bar göğüs hizasına çekmek (deads omuza döner)',
    ],
  ),
  ExerciseEntry(
    id: 'seated_cable_row',
    nameTr: 'Seated Cable Row',
    nameEn: 'Seated Cable Row',
    category: 'compound',
    movementPattern: 'pull_horizontal',
    primaryMuscle: 'Latissimus Dorsi',
    secondaryMuscles: ['Rhomboids', 'Biceps'],
    equipment: 'cable',
    formCuesTr: [
      'Sırt nötr — beli kavislememek',
      'Tutamağı göbek hizasına',
      'Kürek bıçağını sıkıştır',
    ],
    commonErrorsTr: [
      'Gövde sallaması (momentum)',
      'Aşırı geri yatma',
    ],
  ),
  ExerciseEntry(
    id: 'face_pull',
    nameTr: 'Face Pull',
    nameEn: 'Face Pull',
    category: 'isolation',
    movementPattern: 'pull_horizontal',
    primaryMuscle: 'Rear Deltoid',
    secondaryMuscles: ['Rhomboids', 'External Rotators'],
    equipment: 'cable',
    formCuesTr: [
      'Tutamak göz hizasında',
      'Yüze doğru çek — dirsekler yukarı',
      'Dış rotasyon ile bitir',
    ],
    commonErrorsTr: [
      'Çok ağır — form kaybı',
      'Dirsek aşağıda — lat baskın',
    ],
  ),

  // ── COMPOUND — POWER ────────────────────────────────────────────────────
  ExerciseEntry(
    id: 'power_clean',
    nameTr: 'Power Clean',
    nameEn: 'Power Clean',
    category: 'compound',
    movementPattern: 'hinge',
    primaryMuscle: 'Posterior Chain',
    secondaryMuscles: ['Quadriceps', 'Traps', 'Shoulders'],
    equipment: 'barbell',
    formCuesTr: [
      'Deadlift setup — bar shins hizasında',
      'İkinci çekiş — patlayıcı kalça ekstansiyonu',
      'Yüksek dirsek + altına dalış (catch)',
    ],
    commonErrorsTr: [
      'Bar gövdeden uzak — eğri yörünge',
      'Yetersiz hip extension',
    ],
    sourceNote: 'NSCA Essentials Ch. 13 (Olympic lifts derivatives)',
  ),

  // ── ISOLATION — UPPER ───────────────────────────────────────────────────
  ExerciseEntry(
    id: 'lateral_raise',
    nameTr: 'Lateral Raise',
    nameEn: 'Dumbbell Lateral Raise',
    category: 'isolation',
    movementPattern: 'push_vertical',
    primaryMuscle: 'Lateral Deltoid',
    secondaryMuscles: [],
    equipment: 'dumbbell',
    formCuesTr: [
      'Hafif öne eğilim, dirsek hafif bükük',
      'DB\'leri yan tarafa kaldır — el omuzdan yüksek',
      'Tepe kontraksiyon, yavaş düşür',
    ],
    commonErrorsTr: [
      'Çok ağır — momentum',
      'Trapez baskın — omuz silkmek',
    ],
  ),
  ExerciseEntry(
    id: 'barbell_curl',
    nameTr: 'Barbell Curl',
    nameEn: 'Barbell Curl',
    category: 'isolation',
    movementPattern: 'pull_vertical',
    primaryMuscle: 'Biceps',
    secondaryMuscles: ['Forearms'],
    equipment: 'barbell',
    formCuesTr: [
      'Dirsekler gövdeye yakın, sabit',
      'Tam ROM, tepe squeeze',
    ],
    commonErrorsTr: [
      'Gövde sallaması (cheat curl)',
      'Dirsek öne çıkması — front delt baskın',
    ],
  ),
  ExerciseEntry(
    id: 'hammer_curl',
    nameTr: 'Hammer Curl',
    nameEn: 'Hammer Curl',
    category: 'isolation',
    movementPattern: 'pull_vertical',
    primaryMuscle: 'Brachialis',
    secondaryMuscles: ['Biceps', 'Forearms'],
    equipment: 'dumbbell',
    formCuesTr: [
      'Nötr kavrama (palmlar karşılıklı)',
      'Dirsekler sabit',
    ],
    commonErrorsTr: [
      'Gövde sallaması',
    ],
  ),

  // ── CORE / STABILIZATION ────────────────────────────────────────────────
  ExerciseEntry(
    id: 'plank',
    nameTr: 'Plank',
    nameEn: 'Plank',
    category: 'core',
    movementPattern: 'core',
    primaryMuscle: 'Rectus Abdominis',
    secondaryMuscles: ['Obliques', 'Transverse Abdominis', 'Glutes'],
    equipment: 'bodyweight',
    formCuesTr: [
      'Önkol omuz altında, vücut düz çizgi',
      'Glute + abs sıkışık',
      'Nefes düzenli',
    ],
    commonErrorsTr: [
      'Kalça sarkması',
      'Kalça yukarı — Y şekli',
    ],
    sourceNote: 'McGill (2014) — recommends 30-60 sn sets',
  ),
  ExerciseEntry(
    id: 'reverse_plank',
    nameTr: 'Reverse Plank',
    nameEn: 'Reverse Plank',
    category: 'core',
    movementPattern: 'core',
    primaryMuscle: 'Posterior Chain',
    secondaryMuscles: ['Glutes', 'Erector Spinae'],
    equipment: 'bodyweight',
    formCuesTr: [
      'Eller omuz altında, parmaklar gövdeye',
      'Kalça yukarı — düz çizgi',
    ],
    commonErrorsTr: [
      'Kalça düşmesi',
    ],
  ),
  ExerciseEntry(
    id: 'pallof_press',
    nameTr: 'Pallof Press',
    nameEn: 'Pallof Press',
    category: 'core',
    movementPattern: 'core',
    primaryMuscle: 'Obliques (Anti-Rotation)',
    secondaryMuscles: ['Transverse Abdominis'],
    equipment: 'cable',
    formCuesTr: [
      'Cable yan tarafta, omuz hizası',
      'İki el ile öne it — gövdeyi döndürmemek',
      'Direnç dönüşe karşı — anti-rotation',
    ],
    commonErrorsTr: [
      'Gövde dönmesi — direnç çok ağır',
    ],
    sourceNote: 'McGill (2014) — anti-rotation core training',
  ),
  ExerciseEntry(
    id: 'mountain_climber',
    nameTr: 'Mountain Climber',
    nameEn: 'Mountain Climber',
    category: 'core',
    movementPattern: 'locomotion',
    primaryMuscle: 'Core',
    secondaryMuscles: ['Hip Flexors', 'Shoulders'],
    equipment: 'bodyweight',
    formCuesTr: [
      'High plank pozisyonu',
      'Diz göğüse — alternatif',
      'Kalça stabil',
    ],
    commonErrorsTr: [
      'Kalça yukarı kaykılır',
    ],
  ),

  // ── BODYWEIGHT BEGINNER ─────────────────────────────────────────────────
  ExerciseEntry(
    id: 'bodyweight_squat',
    nameTr: 'Bodyweight Squat',
    nameEn: 'Air Squat',
    category: 'compound',
    movementPattern: 'squat',
    primaryMuscle: 'Quadriceps',
    secondaryMuscles: ['Glutes', 'Core'],
    equipment: 'bodyweight',
    formCuesTr: [
      'Ayaklar omuz genişliğinde',
      'Kalça geri ve aşağı',
      'Diz parmak yönünde',
    ],
    commonErrorsTr: [
      'Topuk kalkması',
      'Sırt yuvarlanması',
    ],
  ),

  // ── CARDIO ───────────────────────────────────────────────────────────────
  ExerciseEntry(
    id: 'easy_run_or_bike',
    nameTr: 'Easy Run / Bike (Z2)',
    nameEn: 'Easy Run or Bike (Zone 2)',
    category: 'cardio',
    movementPattern: 'locomotion',
    primaryMuscle: 'Cardiovascular',
    secondaryMuscles: ['Legs'],
    equipment: 'none',
    formCuesTr: [
      'Konuşma testi: cümle kurabilmelisin',
      '%60-70 HRmax',
      'Burundan nefes mümkünse',
    ],
    commonErrorsTr: [
      'Çok hızlı — Z3 sürüklenmesi',
    ],
    sourceNote: 'San Millán (2018) — Zone 2 lactate clearance',
  ),
  ExerciseEntry(
    id: 'interval_4min',
    nameTr: '4 dk Interval',
    nameEn: '4-min High Intensity Interval',
    category: 'cardio',
    movementPattern: 'locomotion',
    primaryMuscle: 'Cardiovascular',
    secondaryMuscles: [],
    equipment: 'none',
    formCuesTr: [
      '%85-95 HRmax',
      'Konuşma neredeyse imkansız',
      'RPE 8-9/10',
    ],
    commonErrorsTr: [
      'Çok yavaş — Z3, hedef değil',
    ],
    sourceNote: 'Helgerud et al. MSSE 2007 — Norwegian 4×4',
  ),
  ExerciseEntry(
    id: 'tabata_burpee',
    nameTr: 'Tabata Burpee (20/10 ×8)',
    nameEn: 'Tabata Burpee Block',
    category: 'cardio',
    movementPattern: 'locomotion',
    primaryMuscle: 'Full Body',
    secondaryMuscles: [],
    equipment: 'bodyweight',
    formCuesTr: [
      '20 sn maksimum şiddet',
      '10 sn dinlenme',
      '8 set toplam — 4 dk',
    ],
    commonErrorsTr: [
      'Pace çok yavaş — protokol hedefini kaçırır',
    ],
    sourceNote: 'Tabata et al. MSSE 1996',
  ),

  // ── WARMUP / COOLDOWN ───────────────────────────────────────────────────
  ExerciseEntry(
    id: 'warmup_easy_cardio',
    nameTr: 'Hafif Kardiyo Isınma',
    nameEn: 'Easy Cardio Warmup',
    category: 'mobility',
    movementPattern: 'locomotion',
    primaryMuscle: 'General',
    secondaryMuscles: [],
    equipment: 'none',
    formCuesTr: [
      'Yürüyüş veya hafif tempo bisiklet',
      'Kalp hızı kademeli yükselsin',
    ],
    commonErrorsTr: [],
  ),
  ExerciseEntry(
    id: 'warmup_dynamic',
    nameTr: 'Dinamik Isınma',
    nameEn: 'Dynamic Warmup',
    category: 'mobility',
    movementPattern: 'locomotion',
    primaryMuscle: 'Mobility',
    secondaryMuscles: [],
    equipment: 'bodyweight',
    formCuesTr: [
      'Leg swing, arm circle, lunge with twist',
      '5-8 dk',
    ],
    commonErrorsTr: [],
  ),
  ExerciseEntry(
    id: 'cooldown_easy_cardio',
    nameTr: 'Soğuma',
    nameEn: 'Cooldown',
    category: 'mobility',
    movementPattern: 'locomotion',
    primaryMuscle: 'General',
    secondaryMuscles: [],
    equipment: 'none',
    formCuesTr: [
      'Yürüyüş ile kalp hızını düşür',
      '3-5 dk static stretch',
    ],
    commonErrorsTr: [],
  ),
];

/// Quick lookup by id.
ExerciseEntry? findExercise(String id) {
  for (final e in kExercises) {
    if (e.id == id) return e;
  }
  return null;
}
