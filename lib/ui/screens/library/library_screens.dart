import 'package:flutter/material.dart';

import 'package:lifeos/core/libraries/diet_plans_library.dart';
import 'package:lifeos/core/libraries/exercise_library.dart';
import 'package:lifeos/core/libraries/finance_strategies_library.dart';
import 'package:lifeos/core/libraries/meditation_programs_library.dart';
import 'package:lifeos/core/libraries/workout_programs_library.dart';
import 'package:lifeos/ui/shell/app_shell.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';

// ─── Reusable library card ────────────────────────────────────────────────
class _LibraryCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<String> chips;
  final String? source;
  final VoidCallback onTap;

  const _LibraryCard({
    required this.title,
    required this.subtitle,
    required this.chips,
    this.source,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.brMd,
      child: Container(
        padding: const EdgeInsets.all(AppSpace.s4),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.line)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(subtitle,
                style: TextStyle(
                    fontSize: 13, color: t.inkSecondary, height: 1.4)),
            const SizedBox(height: AppSpace.s2),
            Wrap(
              spacing: AppSpace.s1,
              runSpacing: 4,
              children: chips.map((c) => AppChip(label: c)).toList(),
            ),
            if (source != null) ...[
              const SizedBox(height: AppSpace.s2),
              Text(source!,
                  style: AppTypography.mono(size: 11, color: t.inkTertiary)),
            ],
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String? body;
  final Widget child;
  const _Section({required this.title, this.body, required this.child});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title),
          if (body != null) ...[
            const SizedBox(height: 4),
            Text(body!,
                style: TextStyle(
                    fontSize: 13, color: t.inkSecondary, height: 1.5)),
            const SizedBox(height: AppSpace.s2),
          ],
          child,
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  /health/programs
// ═══════════════════════════════════════════════════════════════════════════
class WorkoutProgramsLibraryScreen extends StatelessWidget {
  const WorkoutProgramsLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(
              title: 'Antrenman Programları', breadcrumb: 'Sağlık'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
              children: [
                const SizedBox(height: AppSpace.s4),
                AiLineCard(
                  message:
                      '"${kWorkoutPrograms.length} kanıt-tabanlı program. ACSM/NSCA, Wendler, Helms, Nuckols ve klasik literatürden derlendi."',
                ),
                const SizedBox(height: AppSpace.s4),
                for (final p in kWorkoutPrograms)
                  _LibraryCard(
                    title: p.nameTr,
                    subtitle: p.descriptionTr,
                    chips: [
                      _goalLabel(p.goal),
                      _levelLabel(p.level),
                      '${p.weeklyFrequency}× / hafta',
                      '${p.sessionMinutes} dk',
                    ],
                    source: p.source,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => WorkoutProgramDetailScreen(p: p)),
                    ),
                  ),
                const SizedBox(height: AppSpace.s8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _goalLabel(String g) => switch (g) {
        'strength' => 'Kuvvet',
        'hypertrophy' => 'Hipertrofi',
        'endurance' => 'Dayanıklılık',
        'conditioning' => 'Kondisyon',
        'general' => 'Genel',
        _ => g,
      };

  static String _levelLabel(String l) => switch (l) {
        'beginner' => 'Başlangıç',
        'intermediate' => 'Orta',
        'advanced' => 'İleri',
        _ => l,
      };
}

class WorkoutProgramDetailScreen extends StatelessWidget {
  final WorkoutProgram p;
  const WorkoutProgramDetailScreen({super.key, required this.p});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          TopBar(title: p.nameTr, breadcrumb: 'Antrenman programları'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                Wrap(
                  spacing: AppSpace.s1,
                  children: [
                    AppChip(
                        label:
                            WorkoutProgramsLibraryScreen._goalLabel(p.goal)),
                    AppChip(
                        label:
                            WorkoutProgramsLibraryScreen._levelLabel(p.level)),
                    AppChip(label: '${p.weeklyFrequency}×/hafta'),
                    AppChip(label: '${p.sessionMinutes} dk'),
                  ],
                ),
                const SizedBox(height: AppSpace.s4),
                Text(p.descriptionTr,
                    style: TextStyle(
                        fontSize: 14, color: t.inkSecondary, height: 1.6)),
                const SizedBox(height: AppSpace.s5),
                _Section(
                  title: 'Haftalık Plan',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: p.days
                        .map((d) => _DayBlock(day: d))
                        .toList(),
                  ),
                ),
                _Section(
                  title: 'Kanıt',
                  body: p.evidenceNote,
                  child: Text(p.source,
                      style: AppTypography.mono(
                          size: 12, color: t.inkTertiary)),
                ),
                const SizedBox(height: AppSpace.s8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayBlock extends StatelessWidget {
  final WorkoutDayTemplate day;
  const _DayBlock({required this.day});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpace.s3),
      padding: const EdgeInsets.all(AppSpace.s3),
      decoration: BoxDecoration(
        color: t.bgElevated,
        borderRadius: AppRadius.brMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(day.label,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: t.inkPrimary)),
          const SizedBox(height: AppSpace.s2),
          for (final m in day.moves)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      findExercise(m.exerciseId)?.nameTr ?? m.exerciseId,
                      style: TextStyle(fontSize: 13, color: t.inkPrimary),
                    ),
                  ),
                  Text(
                    '${m.sets} × ${m.reps}',
                    style: AppTypography.mono(size: 12, color: t.inkSecondary),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  /health/exercises
// ═══════════════════════════════════════════════════════════════════════════
class ExerciseLibraryScreen extends StatefulWidget {
  const ExerciseLibraryScreen({super.key});

  @override
  State<ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends State<ExerciseLibraryScreen> {
  String _filter = 'all';
  static const _filters = [
    ('all', 'Tümü'),
    ('compound', 'Bileşik'),
    ('isolation', 'İzole'),
    ('core', 'Çekirdek'),
    ('cardio', 'Kardiyo'),
    ('mobility', 'Mobilite'),
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    final list = _filter == 'all'
        ? kExercises.where((e) =>
            e.category != 'mobility' || e.id == 'warmup_dynamic').toList()
        : kExercises.where((e) => e.category == _filter).toList();

    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Egzersiz Kütüphanesi', breadcrumb: 'Sağlık'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
              children: [
                const SizedBox(height: AppSpace.s4),
                AiLineCard(
                  message:
                      '"${kExercises.length} egzersiz, NSCA Essentials ve Schoenfeld hipertrofi referanslarıyla form ipuçları ve yaygın hatalar."',
                ),
                const SizedBox(height: AppSpace.s4),
                Wrap(
                  spacing: AppSpace.s1,
                  runSpacing: 4,
                  children: _filters
                      .map((f) => GestureDetector(
                            onTap: () => setState(() => _filter = f.$1),
                            child: AppChip(
                              label: f.$2,
                              active: _filter == f.$1,
                            ),
                          ))
                      .toList(),
                ),
                const SizedBox(height: AppSpace.s4),
                for (final e in list)
                  _LibraryCard(
                    title: e.nameTr,
                    subtitle:
                        '${e.primaryMuscle} · ${_categoryLabel(e.category)} · ${_equipmentLabel(e.equipment)}',
                    chips: e.secondaryMuscles.take(3).toList(),
                    source: e.sourceNote,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => ExerciseDetailScreen(e: e)),
                    ),
                  ),
                const SizedBox(height: AppSpace.s8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _categoryLabel(String c) => switch (c) {
        'compound' => 'Bileşik',
        'isolation' => 'İzole',
        'core' => 'Çekirdek',
        'cardio' => 'Kardiyo',
        'mobility' => 'Mobilite',
        _ => c,
      };

  static String _equipmentLabel(String e) => switch (e) {
        'barbell' => 'Halter',
        'dumbbell' => 'Dumbbell',
        'machine' => 'Makine',
        'cable' => 'Kablo',
        'bodyweight' => 'Vücut Ağırlığı',
        'bands' => 'Lastik',
        'none' => 'Ekipmansız',
        _ => e,
      };
}

class ExerciseDetailScreen extends StatelessWidget {
  final ExerciseEntry e;
  const ExerciseDetailScreen({super.key, required this.e});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          TopBar(title: e.nameTr, breadcrumb: 'Egzersiz kütüphanesi'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                Wrap(
                  spacing: AppSpace.s1,
                  children: [
                    AppChip(
                        label: _ExerciseLibraryScreenState._categoryLabel(
                            e.category)),
                    AppChip(
                        label: _ExerciseLibraryScreenState._equipmentLabel(
                            e.equipment)),
                  ],
                ),
                const SizedBox(height: AppSpace.s4),
                _Section(
                  title: 'Çalıştırılan Kaslar',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MetricRow(label: 'Birincil', value: e.primaryMuscle),
                      if (e.secondaryMuscles.isNotEmpty)
                        MetricRow(
                            label: 'İkincil',
                            value: e.secondaryMuscles.join(', ')),
                    ],
                  ),
                ),
                _Section(
                  title: 'Form İpuçları',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: e.formCuesTr
                        .map((c) => Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Container(
                                      width: 6,
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: t.accent,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpace.s2),
                                  Expanded(
                                    child: Text(c,
                                        style: TextStyle(
                                            fontSize: 14,
                                            color: t.inkPrimary,
                                            height: 1.5)),
                                  ),
                                ],
                              ),
                            ))
                        .toList(),
                  ),
                ),
                if (e.commonErrorsTr.isNotEmpty)
                  _Section(
                    title: 'Yaygın Hatalar',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: e.commonErrorsTr
                          .map((c) => Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Icon(Icons.warning_amber_rounded,
                                          size: 14, color: t.warning),
                                    ),
                                    const SizedBox(width: AppSpace.s2),
                                    Expanded(
                                      child: Text(c,
                                          style: TextStyle(
                                              fontSize: 14,
                                              color: t.inkPrimary,
                                              height: 1.5)),
                                    ),
                                  ],
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                if (e.sourceNote != null)
                  _Section(
                    title: 'Kaynak',
                    child: Text(e.sourceNote!,
                        style: AppTypography.mono(
                            size: 12, color: t.inkTertiary)),
                  ),
                const SizedBox(height: AppSpace.s8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  /health/diet-plans
// ═══════════════════════════════════════════════════════════════════════════
class DietPlansLibraryScreen extends StatelessWidget {
  const DietPlansLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Beslenme Planları', breadcrumb: 'Sağlık'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
              children: [
                const SizedBox(height: AppSpace.s4),
                AiLineCard(
                  message:
                      '"${kDietPlans.length} pattern: PREDIMED Akdeniz, NHLBI DASH, USDA MyPlate, Volumetrics, IF, Yüksek Protein, Vegan, Türk Geleneksel."',
                ),
                const SizedBox(height: AppSpace.s4),
                for (final d in kDietPlans)
                  _LibraryCard(
                    title: d.nameTr,
                    subtitle: d.descriptionTr,
                    chips: [
                      _goalLabel(d.goal),
                      d.origin,
                      'P${d.macros.proteinPct}/K${d.macros.carbsPct}/Y${d.macros.fatPct}',
                    ],
                    source: d.source,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => DietPlanDetailScreen(d: d)),
                    ),
                  ),
                const SizedBox(height: AppSpace.s8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _goalLabel(String g) => switch (g) {
        'weight_loss' => 'Kilo verme',
        'longevity' => 'Uzun ömür',
        'performance' => 'Performans',
        'maintenance' => 'Koruma',
        'metabolic_health' => 'Metabolik sağlık',
        _ => g,
      };
}

class DietPlanDetailScreen extends StatelessWidget {
  final DietPlan d;
  const DietPlanDetailScreen({super.key, required this.d});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          TopBar(title: d.nameTr, breadcrumb: 'Beslenme planları'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                Wrap(
                  spacing: AppSpace.s1,
                  children: [
                    AppChip(label: DietPlansLibraryScreen._goalLabel(d.goal)),
                    AppChip(label: d.origin),
                    AppChip(
                        label:
                            'P${d.macros.proteinPct}/K${d.macros.carbsPct}/Y${d.macros.fatPct}'),
                  ],
                ),
                const SizedBox(height: AppSpace.s4),
                Text(d.descriptionTr,
                    style: TextStyle(
                        fontSize: 14, color: t.inkSecondary, height: 1.6)),
                const SizedBox(height: AppSpace.s5),
                _Section(
                  title: 'Prensipler',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: d.principlesTr
                        .map((p) => _BulletItem(p))
                        .toList(),
                  ),
                ),
                _Section(
                  title: 'Vurgulananlar',
                  child: Wrap(
                    spacing: AppSpace.s1,
                    runSpacing: 4,
                    children: d.emphasizeTr
                        .map((e) => AppChip(label: e))
                        .toList(),
                  ),
                ),
                _Section(
                  title: 'Sınırlananlar',
                  child: Wrap(
                    spacing: AppSpace.s1,
                    runSpacing: 4,
                    children:
                        d.limitTr.map((e) => AppChip(label: e)).toList(),
                  ),
                ),
                _Section(
                  title: 'Örnek Öğünler',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: d.sampleMeals
                        .map((m) => MetricRow(
                              label: '${_mealLabel(m.mealType)} · ${m.nameTr}',
                              value: m.approxKcal,
                              sub: m.descriptionTr,
                            ))
                        .toList(),
                  ),
                ),
                if (d.cautionTr != null)
                  _Section(
                    title: 'Dikkat',
                    child: Container(
                      padding: const EdgeInsets.all(AppSpace.s3),
                      decoration: BoxDecoration(
                        color: t.warning.withValues(alpha: 0.08),
                        borderRadius: AppRadius.brMd,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.warning_amber_rounded,
                              color: t.warning, size: 18),
                          const SizedBox(width: AppSpace.s2),
                          Expanded(
                            child: Text(d.cautionTr!,
                                style: TextStyle(
                                    fontSize: 13,
                                    color: t.inkPrimary,
                                    height: 1.5)),
                          ),
                        ],
                      ),
                    ),
                  ),
                _Section(
                  title: 'Kanıt',
                  body: d.evidenceNote,
                  child: Text(d.source,
                      style: AppTypography.mono(
                          size: 12, color: t.inkTertiary)),
                ),
                const SizedBox(height: AppSpace.s8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _mealLabel(String m) => switch (m) {
        'breakfast' => 'Kahvaltı',
        'lunch' => 'Öğle',
        'dinner' => 'Akşam',
        'snack' => 'Atıştırmalık',
        _ => m,
      };
}

// ═══════════════════════════════════════════════════════════════════════════
//  /health/meditation
// ═══════════════════════════════════════════════════════════════════════════
class MeditationLibraryScreen extends StatelessWidget {
  const MeditationLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Meditasyon', breadcrumb: 'Sağlık'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
              children: [
                const SizedBox(height: AppSpace.s4),
                AiLineCard(
                  message:
                      '"${kMeditationPrograms.length} pratik: MBSR (Kabat-Zinn), Box Breathing (Navy SEALs), 4-7-8 (Weil), NSDR (Huberman), SKY, Loving-Kindness."',
                ),
                const SizedBox(height: AppSpace.s4),
                for (final m in kMeditationPrograms)
                  _LibraryCard(
                    title: m.nameTr,
                    subtitle: m.descriptionTr,
                    chips: [
                      '${m.durationMinutes} dk',
                      _typeLabel(m.type),
                      _goalLabel(m.goal),
                    ],
                    source: m.source,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => MeditationDetailScreen(m: m)),
                    ),
                  ),
                const SizedBox(height: AppSpace.s8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _typeLabel(String t) => switch (t) {
        'breathing' => 'Nefes',
        'body_scan' => 'Vücut tarama',
        'open_awareness' => 'Açık farkındalık',
        'loving_kindness' => 'Sevgi-şefkat',
        'walking' => 'Yürüyüş',
        'mantra' => 'Mantra',
        _ => t,
      };

  static String _goalLabel(String g) => switch (g) {
        'stress_reduction' => 'Stres azaltma',
        'sleep' => 'Uyku',
        'focus' => 'Odak',
        'compassion' => 'Şefkat',
        'anxiety' => 'Anksiyete',
        _ => g,
      };
}

class MeditationDetailScreen extends StatelessWidget {
  final MeditationProgram m;
  const MeditationDetailScreen({super.key, required this.m});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          TopBar(title: m.nameTr, breadcrumb: 'Meditasyon'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                Wrap(
                  spacing: AppSpace.s1,
                  children: [
                    AppChip(label: '${m.durationMinutes} dk'),
                    AppChip(label: MeditationLibraryScreen._typeLabel(m.type)),
                    AppChip(label: MeditationLibraryScreen._goalLabel(m.goal)),
                  ],
                ),
                const SizedBox(height: AppSpace.s4),
                Text(m.descriptionTr,
                    style: TextStyle(
                        fontSize: 14, color: t.inkSecondary, height: 1.6)),
                const SizedBox(height: AppSpace.s5),
                _Section(
                  title: 'Adımlar',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: List.generate(m.stepsTr.length, (i) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: t.accentSoft,
                                borderRadius: AppRadius.brSm,
                              ),
                              child: Text(
                                '${i + 1}',
                                style: AppTypography.mono(
                                    size: 12,
                                    weight: FontWeight.w600,
                                    color: t.accent),
                              ),
                            ),
                            const SizedBox(width: AppSpace.s2),
                            Expanded(
                              child: Text(m.stepsTr[i],
                                  style: TextStyle(
                                      fontSize: 14,
                                      color: t.inkPrimary,
                                      height: 1.5)),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
                if (m.cautionTr != null)
                  _Section(
                    title: 'Dikkat',
                    child: Container(
                      padding: const EdgeInsets.all(AppSpace.s3),
                      decoration: BoxDecoration(
                        color: t.warning.withValues(alpha: 0.08),
                        borderRadius: AppRadius.brMd,
                      ),
                      child: Text(m.cautionTr!,
                          style: TextStyle(
                              fontSize: 13,
                              color: t.inkPrimary,
                              height: 1.5)),
                    ),
                  ),
                _Section(
                  title: 'Kanıt',
                  body: m.evidenceNote,
                  child: Text(m.source,
                      style: AppTypography.mono(
                          size: 12, color: t.inkTertiary)),
                ),
                const SizedBox(height: AppSpace.s8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
//  /finance/strategies
// ═══════════════════════════════════════════════════════════════════════════
class FinanceStrategiesLibraryScreen extends StatelessWidget {
  const FinanceStrategiesLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Finans Stratejileri', breadcrumb: 'Finans'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
              children: [
                const SizedBox(height: AppSpace.s4),
                AiLineCard(
                  message:
                      '"${kFinanceStrategies.length} çerçeve: 50/30/20 (Warren), Snowball/Avalanche (Ramsey), 4% SWR (Bengen), Three-Fund (Bogle), Sharpe (Nobel), FIRE."',
                ),
                const SizedBox(height: AppSpace.s4),
                for (final s in kFinanceStrategies)
                  _LibraryCard(
                    title: s.nameTr,
                    subtitle: s.descriptionTr,
                    chips: [
                      _categoryLabel(s.category),
                      _levelLabel(s.level),
                    ],
                    source: s.source,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => FinanceStrategyDetailScreen(s: s)),
                    ),
                  ),
                const SizedBox(height: AppSpace.s8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _categoryLabel(String c) => switch (c) {
        'budgeting' => 'Bütçe',
        'debt' => 'Borç',
        'investing' => 'Yatırım',
        'retirement' => 'Emeklilik',
        'risk' => 'Risk',
        _ => c,
      };

  static String _levelLabel(String l) => switch (l) {
        'beginner' => 'Başlangıç',
        'intermediate' => 'Orta',
        'advanced' => 'İleri',
        _ => l,
      };
}

class FinanceStrategyDetailScreen extends StatelessWidget {
  final FinanceStrategy s;
  const FinanceStrategyDetailScreen({super.key, required this.s});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          TopBar(title: s.nameTr, breadcrumb: 'Finans stratejileri'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                Wrap(
                  spacing: AppSpace.s1,
                  children: [
                    AppChip(
                        label: FinanceStrategiesLibraryScreen._categoryLabel(
                            s.category)),
                    AppChip(
                        label: FinanceStrategiesLibraryScreen._levelLabel(
                            s.level)),
                  ],
                ),
                const SizedBox(height: AppSpace.s4),
                Text(s.descriptionTr,
                    style: TextStyle(
                        fontSize: 14, color: t.inkSecondary, height: 1.6)),
                const SizedBox(height: AppSpace.s5),
                _Section(
                  title: 'Kurallar',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children:
                        s.rulesTr.map((r) => _BulletItem(r)).toList(),
                  ),
                ),
                _Section(
                  title: 'Kimler için ideal',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children:
                        s.bestForTr.map((b) => _BulletItem(b)).toList(),
                  ),
                ),
                _Section(
                  title: 'Dikkat',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: s.watchOutTr
                        .map((w) => Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Icon(
                                        Icons.info_outline_rounded,
                                        size: 14,
                                        color: t.warning),
                                  ),
                                  const SizedBox(width: AppSpace.s2),
                                  Expanded(
                                    child: Text(w,
                                        style: TextStyle(
                                            fontSize: 13,
                                            color: t.inkPrimary,
                                            height: 1.5)),
                                  ),
                                ],
                              ),
                            ))
                        .toList(),
                  ),
                ),
                _Section(
                  title: 'Kanıt',
                  body: s.evidenceNote,
                  child: Text(s.source,
                      style: AppTypography.mono(
                          size: 12, color: t.inkTertiary)),
                ),
                const SizedBox(height: AppSpace.s8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Shared bullet item ──────────────────────────────────────────────────
class _BulletItem extends StatelessWidget {
  final String text;
  const _BulletItem(this.text);

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: t.accent,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: AppSpace.s2),
          Expanded(
            child: Text(text,
                style: TextStyle(
                    fontSize: 14, color: t.inkPrimary, height: 1.5)),
          ),
        ],
      ),
    );
  }
}
