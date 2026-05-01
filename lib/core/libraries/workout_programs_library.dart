/// Workout program library — globally recognized, evidence-based protocols.
///
/// Each program references its primary source (book, peer-reviewed study,
/// or recognized practitioner). Programs included here are those with the
/// strongest body of evidence and adoption (ACSM, NSCA, recognized authors).
///
/// Sources:
/// - ACSM Guidelines for Exercise Testing and Prescription, 11th ed. (2021)
/// - NSCA Essentials of Strength Training and Conditioning, 4th ed. (2016)
/// - Rippetoe M. Starting Strength, 3rd ed. (2011)
/// - Wendler J. 5/3/1: The Simplest and Most Effective Training System (2009)
/// - Helms E, Aragon A, Fitschen P. The Muscle and Strength Pyramid (2019)
/// - Schoenfeld BJ et al. JSCR 2017 — frequency meta-analysis
/// - Tabata I et al. MSSE 1996 — interval training oxygen kinetics
/// - San Millán I, Brooks GA. Sports Med 2018 — lactate clearance / Zone 2
library;

class WorkoutProgram {
  final String id;
  final String nameTr;
  final String nameEn;
  final String goal; // strength | hypertrophy | endurance | general | conditioning
  final String level; // beginner | intermediate | advanced
  final int weeklyFrequency; // days per week
  final int sessionMinutes;
  final String splitType; // full_body | upper_lower | push_pull_legs | bro_split | hybrid
  final String descriptionTr;
  final String source;
  final String evidenceNote;
  final List<WorkoutDayTemplate> days;

  const WorkoutProgram({
    required this.id,
    required this.nameTr,
    required this.nameEn,
    required this.goal,
    required this.level,
    required this.weeklyFrequency,
    required this.sessionMinutes,
    required this.splitType,
    required this.descriptionTr,
    required this.source,
    required this.evidenceNote,
    required this.days,
  });
}

class WorkoutDayTemplate {
  final String label;
  final List<WorkoutMove> moves;
  const WorkoutDayTemplate({required this.label, required this.moves});
}

class WorkoutMove {
  final String exerciseId; // foreign key into exercise_library
  final int sets;
  final String reps; // string because "AMRAP", "5×5", "8-12" all valid
  final String? prescription; // %1RM, RPE, etc.
  final int restSeconds;
  const WorkoutMove({
    required this.exerciseId,
    required this.sets,
    required this.reps,
    this.prescription,
    required this.restSeconds,
  });
}

const List<WorkoutProgram> kWorkoutPrograms = [
  // ── 1. Starting Strength (Rippetoe) ─────────────────────────────────────
  WorkoutProgram(
    id: 'starting_strength',
    nameTr: 'Starting Strength',
    nameEn: 'Starting Strength',
    goal: 'strength',
    level: 'beginner',
    weeklyFrequency: 3,
    sessionMinutes: 60,
    splitType: 'full_body',
    descriptionTr:
        'Mark Rippetoe\'nun kuvvet temelli başlangıç programı. Lineer progresyon: '
        'her seansta küçük ağırlık artışı. Squat, Deadlift, Bench, OHP, Power Clean '
        'üzerine kurulu. 3-6 ay süre yeni başlayanlar için en yüksek kanıt düzeyli '
        'yaklaşımdır.',
    source: 'Rippetoe M. Starting Strength: Basic Barbell Training, 3rd ed. (2011)',
    evidenceNote:
        'Beginner periodization for novices — supported by ACSM Position Stand '
        '(2009) on resistance training progression.',
    days: [
      WorkoutDayTemplate(label: 'Workout A', moves: [
        WorkoutMove(exerciseId: 'back_squat', sets: 3, reps: '5', restSeconds: 180),
        WorkoutMove(exerciseId: 'bench_press', sets: 3, reps: '5', restSeconds: 180),
        WorkoutMove(exerciseId: 'deadlift', sets: 1, reps: '5', restSeconds: 240),
      ]),
      WorkoutDayTemplate(label: 'Workout B', moves: [
        WorkoutMove(exerciseId: 'back_squat', sets: 3, reps: '5', restSeconds: 180),
        WorkoutMove(exerciseId: 'overhead_press', sets: 3, reps: '5', restSeconds: 180),
        WorkoutMove(exerciseId: 'power_clean', sets: 5, reps: '3', restSeconds: 180),
      ]),
    ],
  ),

  // ── 2. StrongLifts 5×5 (Mehdi) ──────────────────────────────────────────
  WorkoutProgram(
    id: 'stronglifts_5x5',
    nameTr: 'StrongLifts 5×5',
    nameEn: 'StrongLifts 5×5',
    goal: 'strength',
    level: 'beginner',
    weeklyFrequency: 3,
    sessionMinutes: 50,
    splitType: 'full_body',
    descriptionTr:
        'Bileşik egzersizlerle 5 set 5 tekrar minimalist program. Squat ve Bench/Row '
        'her seansta. Online popülaritesi yüksek; bilimsel temelinin Reg Park ve Bill '
        'Starr 5×5\'lerine uzanır.',
    source: 'Hadim M. StrongLifts 5×5 (2007–) · Builds on Reg Park 5×5 (1960s)',
    evidenceNote:
        'Linear novice progression; volume-load profile aligns with Schoenfeld '
        'et al. (2017) hypertrophy meta — 10+ weekly sets per muscle group.',
    days: [
      WorkoutDayTemplate(label: 'Workout A', moves: [
        WorkoutMove(exerciseId: 'back_squat', sets: 5, reps: '5', restSeconds: 180),
        WorkoutMove(exerciseId: 'bench_press', sets: 5, reps: '5', restSeconds: 180),
        WorkoutMove(exerciseId: 'barbell_row', sets: 5, reps: '5', restSeconds: 180),
      ]),
      WorkoutDayTemplate(label: 'Workout B', moves: [
        WorkoutMove(exerciseId: 'back_squat', sets: 5, reps: '5', restSeconds: 180),
        WorkoutMove(exerciseId: 'overhead_press', sets: 5, reps: '5', restSeconds: 180),
        WorkoutMove(exerciseId: 'deadlift', sets: 1, reps: '5', restSeconds: 240),
      ]),
    ],
  ),

  // ── 3. Wendler 5/3/1 ────────────────────────────────────────────────────
  WorkoutProgram(
    id: 'wendler_531',
    nameTr: '5/3/1 (Wendler)',
    nameEn: 'Wendler 5/3/1',
    goal: 'strength',
    level: 'intermediate',
    weeklyFrequency: 4,
    sessionMinutes: 75,
    splitType: 'hybrid',
    descriptionTr:
        '4 haftalık dalgalı ağırlık döngüsü. Hafta 1: 5\'ler, Hafta 2: 3\'ler, '
        'Hafta 3: 5/3/1, Hafta 4: deload. %90 training-max ile çalış. Powerlifting '
        've genel kuvvet için sürdürülebilir orta-seviye program.',
    source: 'Wendler J. 5/3/1: The Simplest and Most Effective Training System (2009)',
    evidenceNote:
        'Block periodization with deload — consistent with ACSM Position Stand on '
        'progression for intermediate-advanced lifters.',
    days: [
      WorkoutDayTemplate(label: 'Press Day', moves: [
        WorkoutMove(exerciseId: 'overhead_press', sets: 3, reps: '5/3/1', prescription: '%65/75/85 TM', restSeconds: 240),
        WorkoutMove(exerciseId: 'pullup', sets: 5, reps: '10', restSeconds: 90),
      ]),
      WorkoutDayTemplate(label: 'Deadlift Day', moves: [
        WorkoutMove(exerciseId: 'deadlift', sets: 3, reps: '5/3/1', prescription: '%65/75/85 TM', restSeconds: 240),
        WorkoutMove(exerciseId: 'leg_curl', sets: 5, reps: '10', restSeconds: 90),
      ]),
      WorkoutDayTemplate(label: 'Bench Day', moves: [
        WorkoutMove(exerciseId: 'bench_press', sets: 3, reps: '5/3/1', prescription: '%65/75/85 TM', restSeconds: 240),
        WorkoutMove(exerciseId: 'barbell_row', sets: 5, reps: '10', restSeconds: 90),
      ]),
      WorkoutDayTemplate(label: 'Squat Day', moves: [
        WorkoutMove(exerciseId: 'back_squat', sets: 3, reps: '5/3/1', prescription: '%65/75/85 TM', restSeconds: 240),
        WorkoutMove(exerciseId: 'leg_curl', sets: 5, reps: '10', restSeconds: 90),
      ]),
    ],
  ),

  // ── 4. Push Pull Legs (Helms/Nippard variant) ───────────────────────────
  WorkoutProgram(
    id: 'push_pull_legs',
    nameTr: 'Push / Pull / Legs',
    nameEn: 'Push Pull Legs (PPL)',
    goal: 'hypertrophy',
    level: 'intermediate',
    weeklyFrequency: 6,
    sessionMinutes: 65,
    splitType: 'push_pull_legs',
    descriptionTr:
        'İtme (göğüs/omuz/triceps) — Çekme (sırt/biceps) — Bacak. Haftada 6 gün, '
        'her kas grubuna 2× frekans. Hypertrophy için Helms ve Nippard\'ın evidence-'
        'based PPL versiyonu — haftalık 12-20 set/kas grubu.',
    source: 'Helms E et al. The Muscle and Strength Pyramid (2019); Nippard J. (2020)',
    evidenceNote:
        'Schoenfeld et al. (2017) frequency meta: 2× weekly per muscle ≥ 1× for '
        'hypertrophy. Volume landmarks per Israetel RP MEV/MAV/MRV.',
    days: [
      WorkoutDayTemplate(label: 'Push A', moves: [
        WorkoutMove(exerciseId: 'bench_press', sets: 4, reps: '6-8', restSeconds: 150),
        WorkoutMove(exerciseId: 'overhead_press', sets: 3, reps: '8-10', restSeconds: 120),
        WorkoutMove(exerciseId: 'incline_db_press', sets: 3, reps: '8-12', restSeconds: 90),
        WorkoutMove(exerciseId: 'lateral_raise', sets: 3, reps: '12-15', restSeconds: 60),
        WorkoutMove(exerciseId: 'tricep_pushdown', sets: 3, reps: '10-12', restSeconds: 60),
      ]),
      WorkoutDayTemplate(label: 'Pull A', moves: [
        WorkoutMove(exerciseId: 'deadlift', sets: 3, reps: '5', restSeconds: 240),
        WorkoutMove(exerciseId: 'pullup', sets: 4, reps: '6-10', restSeconds: 120),
        WorkoutMove(exerciseId: 'barbell_row', sets: 3, reps: '8-10', restSeconds: 90),
        WorkoutMove(exerciseId: 'face_pull', sets: 3, reps: '12-15', restSeconds: 60),
        WorkoutMove(exerciseId: 'barbell_curl', sets: 3, reps: '8-10', restSeconds: 60),
      ]),
      WorkoutDayTemplate(label: 'Legs A', moves: [
        WorkoutMove(exerciseId: 'back_squat', sets: 4, reps: '6-8', restSeconds: 180),
        WorkoutMove(exerciseId: 'romanian_deadlift', sets: 3, reps: '8-10', restSeconds: 120),
        WorkoutMove(exerciseId: 'leg_press', sets: 3, reps: '10-12', restSeconds: 90),
        WorkoutMove(exerciseId: 'leg_curl', sets: 3, reps: '10-12', restSeconds: 60),
        WorkoutMove(exerciseId: 'standing_calf_raise', sets: 4, reps: '12-15', restSeconds: 60),
      ]),
      WorkoutDayTemplate(label: 'Push B', moves: [
        WorkoutMove(exerciseId: 'overhead_press', sets: 4, reps: '5-6', restSeconds: 150),
        WorkoutMove(exerciseId: 'incline_db_press', sets: 3, reps: '8-10', restSeconds: 120),
        WorkoutMove(exerciseId: 'cable_fly', sets: 3, reps: '12-15', restSeconds: 60),
        WorkoutMove(exerciseId: 'lateral_raise', sets: 3, reps: '12-15', restSeconds: 60),
        WorkoutMove(exerciseId: 'overhead_tricep_ext', sets: 3, reps: '10-12', restSeconds: 60),
      ]),
      WorkoutDayTemplate(label: 'Pull B', moves: [
        WorkoutMove(exerciseId: 'barbell_row', sets: 4, reps: '6-8', restSeconds: 120),
        WorkoutMove(exerciseId: 'lat_pulldown', sets: 3, reps: '8-10', restSeconds: 90),
        WorkoutMove(exerciseId: 'seated_cable_row', sets: 3, reps: '10-12', restSeconds: 90),
        WorkoutMove(exerciseId: 'face_pull', sets: 3, reps: '12-15', restSeconds: 60),
        WorkoutMove(exerciseId: 'hammer_curl', sets: 3, reps: '10-12', restSeconds: 60),
      ]),
      WorkoutDayTemplate(label: 'Legs B', moves: [
        WorkoutMove(exerciseId: 'romanian_deadlift', sets: 4, reps: '6-8', restSeconds: 150),
        WorkoutMove(exerciseId: 'front_squat', sets: 3, reps: '8-10', restSeconds: 120),
        WorkoutMove(exerciseId: 'walking_lunge', sets: 3, reps: '10-12', restSeconds: 90),
        WorkoutMove(exerciseId: 'leg_extension', sets: 3, reps: '12-15', restSeconds: 60),
        WorkoutMove(exerciseId: 'seated_calf_raise', sets: 4, reps: '12-15', restSeconds: 60),
      ]),
    ],
  ),

  // ── 5. Upper / Lower (Norton/Helms) ─────────────────────────────────────
  WorkoutProgram(
    id: 'upper_lower',
    nameTr: 'Upper / Lower',
    nameEn: 'Upper Lower Split',
    goal: 'hypertrophy',
    level: 'intermediate',
    weeklyFrequency: 4,
    sessionMinutes: 70,
    splitType: 'upper_lower',
    descriptionTr:
        'Üst gövde — Alt gövde, haftada 4 gün. Her kas grubuna 2× frekans, '
        'orta-yüksek hacim. Hipertrofi ve kuvvet dengesi için ortak orta-seviye seçim.',
    source: 'Norton L. Biolayne — Avatar Nutrition / Helms E, MASS Research (2020)',
    evidenceNote:
        '2× frequency optimal per Schoenfeld et al. (2016, 2017) — strong evidence '
        'for hypertrophy at 10-20 sets/muscle/week.',
    days: [
      WorkoutDayTemplate(label: 'Upper A', moves: [
        WorkoutMove(exerciseId: 'bench_press', sets: 4, reps: '6-8', restSeconds: 150),
        WorkoutMove(exerciseId: 'barbell_row', sets: 4, reps: '6-8', restSeconds: 150),
        WorkoutMove(exerciseId: 'overhead_press', sets: 3, reps: '8-10', restSeconds: 120),
        WorkoutMove(exerciseId: 'lat_pulldown', sets: 3, reps: '8-12', restSeconds: 90),
        WorkoutMove(exerciseId: 'barbell_curl', sets: 3, reps: '10-12', restSeconds: 60),
        WorkoutMove(exerciseId: 'tricep_pushdown', sets: 3, reps: '10-12', restSeconds: 60),
      ]),
      WorkoutDayTemplate(label: 'Lower A', moves: [
        WorkoutMove(exerciseId: 'back_squat', sets: 4, reps: '6-8', restSeconds: 180),
        WorkoutMove(exerciseId: 'romanian_deadlift', sets: 3, reps: '8-10', restSeconds: 120),
        WorkoutMove(exerciseId: 'leg_press', sets: 3, reps: '10-12', restSeconds: 90),
        WorkoutMove(exerciseId: 'leg_curl', sets: 3, reps: '10-12', restSeconds: 60),
        WorkoutMove(exerciseId: 'standing_calf_raise', sets: 4, reps: '12-15', restSeconds: 60),
      ]),
      WorkoutDayTemplate(label: 'Upper B', moves: [
        WorkoutMove(exerciseId: 'overhead_press', sets: 4, reps: '5-6', restSeconds: 150),
        WorkoutMove(exerciseId: 'pullup', sets: 4, reps: '6-10', restSeconds: 120),
        WorkoutMove(exerciseId: 'incline_db_press', sets: 3, reps: '8-10', restSeconds: 90),
        WorkoutMove(exerciseId: 'seated_cable_row', sets: 3, reps: '10-12', restSeconds: 90),
        WorkoutMove(exerciseId: 'lateral_raise', sets: 3, reps: '12-15', restSeconds: 60),
        WorkoutMove(exerciseId: 'face_pull', sets: 3, reps: '12-15', restSeconds: 60),
      ]),
      WorkoutDayTemplate(label: 'Lower B', moves: [
        WorkoutMove(exerciseId: 'deadlift', sets: 3, reps: '5', restSeconds: 240),
        WorkoutMove(exerciseId: 'front_squat', sets: 3, reps: '8-10', restSeconds: 120),
        WorkoutMove(exerciseId: 'walking_lunge', sets: 3, reps: '10-12', restSeconds: 90),
        WorkoutMove(exerciseId: 'leg_extension', sets: 3, reps: '12-15', restSeconds: 60),
        WorkoutMove(exerciseId: 'seated_calf_raise', sets: 4, reps: '12-15', restSeconds: 60),
      ]),
    ],
  ),

  // ── 6. Full Body 3× (Nuckols) ───────────────────────────────────────────
  WorkoutProgram(
    id: 'full_body_3x',
    nameTr: 'Tam Vücut 3× / hafta',
    nameEn: 'Full Body 3×/week',
    goal: 'general',
    level: 'beginner',
    weeklyFrequency: 3,
    sessionMinutes: 55,
    splitType: 'full_body',
    descriptionTr:
        'Greg Nuckols\'ın evidence-based Full Body önerisi. Yoğun çalışan, kısa zaman '
        'isteyenler için. Her seansta 1 squat-pattern, 1 hinge, 1 push, 1 pull + 1 '
        'aksesuar. Haftada 3 gün — minimum etkili doz.',
    source: 'Nuckols G. Stronger by Science — Frequency Project (2018)',
    evidenceNote:
        'Schoenfeld et al. (2017): 2× ≥ 1× frequency for hypertrophy. 3× full body '
        'achieves 3× per muscle per week.',
    days: [
      WorkoutDayTemplate(label: 'Day A', moves: [
        WorkoutMove(exerciseId: 'back_squat', sets: 3, reps: '6-8', restSeconds: 180),
        WorkoutMove(exerciseId: 'bench_press', sets: 3, reps: '6-8', restSeconds: 150),
        WorkoutMove(exerciseId: 'barbell_row', sets: 3, reps: '8-10', restSeconds: 120),
        WorkoutMove(exerciseId: 'romanian_deadlift', sets: 2, reps: '10-12', restSeconds: 90),
        WorkoutMove(exerciseId: 'plank', sets: 3, reps: '45 sn', restSeconds: 60),
      ]),
      WorkoutDayTemplate(label: 'Day B', moves: [
        WorkoutMove(exerciseId: 'deadlift', sets: 2, reps: '5', restSeconds: 240),
        WorkoutMove(exerciseId: 'overhead_press', sets: 3, reps: '6-8', restSeconds: 150),
        WorkoutMove(exerciseId: 'pullup', sets: 3, reps: '6-10', restSeconds: 120),
        WorkoutMove(exerciseId: 'walking_lunge', sets: 3, reps: '10-12', restSeconds: 90),
        WorkoutMove(exerciseId: 'pallof_press', sets: 3, reps: '10', restSeconds: 60),
      ]),
      WorkoutDayTemplate(label: 'Day C', moves: [
        WorkoutMove(exerciseId: 'front_squat', sets: 3, reps: '6-8', restSeconds: 180),
        WorkoutMove(exerciseId: 'incline_db_press', sets: 3, reps: '8-10', restSeconds: 120),
        WorkoutMove(exerciseId: 'lat_pulldown', sets: 3, reps: '8-12', restSeconds: 90),
        WorkoutMove(exerciseId: 'leg_curl', sets: 2, reps: '10-12', restSeconds: 60),
        WorkoutMove(exerciseId: 'standing_calf_raise', sets: 3, reps: '12-15', restSeconds: 60),
      ]),
    ],
  ),

  // ── 7. Norwegian 4×4 (Helgerud) ─────────────────────────────────────────
  WorkoutProgram(
    id: 'norwegian_4x4',
    nameTr: 'Norveç 4×4 İnterval',
    nameEn: 'Norwegian 4×4 Intervals',
    goal: 'endurance',
    level: 'intermediate',
    weeklyFrequency: 3,
    sessionMinutes: 40,
    splitType: 'hybrid',
    descriptionTr:
        '4 dk yüksek tempo (≥%85 HRmax) + 3 dk aktif toparlanma × 4 set. Helgerud '
        '(2007, MSSE) çalışması: VO2max\'i %10 artırır — geleneksel sabit kardiyodan '
        'daha verimli. Koşu, bisiklet, kürek, ergometreyle yapılabilir.',
    source: 'Helgerud J et al. MSSE 2007;39(4):665–671 — VO2max & 4×4',
    evidenceNote:
        'Norwegian 4×4 — RCT kanıtı: 8 hafta sonunda VO2max\'te %10 artış '
        '(p<0.001). Cochrane review (2017) HIIT ≥ moderate-cont. cardio.',
    days: [
      WorkoutDayTemplate(label: 'Interval Day', moves: [
        WorkoutMove(exerciseId: 'warmup_easy_cardio', sets: 1, reps: '10 dk', restSeconds: 0),
        WorkoutMove(exerciseId: 'interval_4min', sets: 4, reps: '4 dk @ %85-95 HRmax', restSeconds: 180),
        WorkoutMove(exerciseId: 'cooldown_easy_cardio', sets: 1, reps: '5 dk', restSeconds: 0),
      ]),
    ],
  ),

  // ── 8. Tabata (Original) ────────────────────────────────────────────────
  WorkoutProgram(
    id: 'tabata',
    nameTr: 'Tabata Protokolü',
    nameEn: 'Tabata Protocol',
    goal: 'conditioning',
    level: 'intermediate',
    weeklyFrequency: 3,
    sessionMinutes: 20,
    splitType: 'hybrid',
    descriptionTr:
        '20 sn maksimum şiddet + 10 sn dinlenme × 8 set = 4 dakika. Izumi Tabata\'nın '
        '1996\'daki çalışması: hem aerobik hem anaerobik kapasiteyi geliştirir. Tüm '
        'seans 20 dk (ısınma + 4 dk Tabata + soğuma).',
    source: 'Tabata I et al. MSSE 1996;28(10):1327–1330',
    evidenceNote:
        'Original protocol RCT: aerobic capacity +14%, anaerobic +28% in 6 weeks. '
        'Replicated by Foster et al. (2015).',
    days: [
      WorkoutDayTemplate(label: 'Tabata Block', moves: [
        WorkoutMove(exerciseId: 'warmup_dynamic', sets: 1, reps: '8 dk', restSeconds: 0),
        WorkoutMove(exerciseId: 'tabata_burpee', sets: 8, reps: '20 sn ON / 10 sn OFF', restSeconds: 10),
        WorkoutMove(exerciseId: 'cooldown_easy_cardio', sets: 1, reps: '5 dk', restSeconds: 0),
      ]),
    ],
  ),

  // ── 9. Zone 2 Cardio (San Millán) ───────────────────────────────────────
  WorkoutProgram(
    id: 'zone_2_cardio',
    nameTr: 'Zone 2 Kardiyo',
    nameEn: 'Zone 2 Cardio',
    goal: 'endurance',
    level: 'beginner',
    weeklyFrequency: 4,
    sessionMinutes: 45,
    splitType: 'hybrid',
    descriptionTr:
        'Aerobik tabanını geliştirmek için %60-70 HRmax\'da uzun sürekli kardiyo. '
        'Mitokondri yoğunluğu, lactate clearance ve insulin sensitivity için en '
        'etkili. Inigo San Millán\'ın elite dayanıklılık atletleri çalışmaları.',
    source: 'San Millán I, Brooks GA. Sports Med 2018 — lactate kinetics',
    evidenceNote:
        '%60-70 HRmax = lactate threshold altında. Foster et al. (2014) sub-elite '
        'cyclists 80/20 polarized model — 80% Zone 2.',
    days: [
      WorkoutDayTemplate(label: 'Z2 Session', moves: [
        WorkoutMove(exerciseId: 'easy_run_or_bike', sets: 1, reps: '45 dk @ %60-70 HRmax', restSeconds: 0),
      ]),
    ],
  ),

  // ── 10. Bodyweight Beginner (No Equipment) ──────────────────────────────
  WorkoutProgram(
    id: 'bodyweight_beginner',
    nameTr: 'Vücut Ağırlığı Başlangıç',
    nameEn: 'Bodyweight Beginner',
    goal: 'general',
    level: 'beginner',
    weeklyFrequency: 3,
    sessionMinutes: 30,
    splitType: 'full_body',
    descriptionTr:
        'Salonsuz, ekipmansız tam vücut. Squat, push-up, plank progresyonları. '
        'WHO\'nun haftada 150 dk orta-şiddet aktivite önerisini karşılar; ev '
        'antrenmanı yapacaklar için en güvenli ilk basamak.',
    source: 'WHO Physical Activity Guidelines (2020); ACSM (2018)',
    evidenceNote:
        'WHO: ≥150 min moderate-int. activity/week reduces all-cause mortality '
        'by 22-31% (meta-analysis Lear et al. Lancet 2017).',
    days: [
      WorkoutDayTemplate(label: 'Body A', moves: [
        WorkoutMove(exerciseId: 'bodyweight_squat', sets: 3, reps: '12-15', restSeconds: 60),
        WorkoutMove(exerciseId: 'pushup', sets: 3, reps: '8-12', restSeconds: 60),
        WorkoutMove(exerciseId: 'plank', sets: 3, reps: '30-45 sn', restSeconds: 45),
        WorkoutMove(exerciseId: 'glute_bridge', sets: 3, reps: '12-15', restSeconds: 45),
      ]),
      WorkoutDayTemplate(label: 'Body B', moves: [
        WorkoutMove(exerciseId: 'walking_lunge', sets: 3, reps: '10-12', restSeconds: 60),
        WorkoutMove(exerciseId: 'pushup', sets: 3, reps: '8-12', restSeconds: 60),
        WorkoutMove(exerciseId: 'reverse_plank', sets: 3, reps: '30 sn', restSeconds: 45),
        WorkoutMove(exerciseId: 'mountain_climber', sets: 3, reps: '30 sn', restSeconds: 45),
      ]),
    ],
  ),
];
