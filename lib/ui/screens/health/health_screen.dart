import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/health/providers/lab_results_provider.dart';
import 'package:lifeos/ui/screens/health/lab_results/lab_results_screen.dart'
    show panelLabelTr;
import 'package:lifeos/ui/shell/app_shell.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';
import 'package:lifeos/ui/widgets/health/readiness_ring.dart';

/// `/health` — Tabs + günlük plan hibrit şablonu.
///
/// Hero metrics aggregate from encrypted Hive (workout_sessions,
/// mood_entries) when present; fall back to evergreen placeholders before
/// the first entry so the screen is never empty on a fresh install.
class HealthScreen extends StatefulWidget {
  const HealthScreen({super.key});

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  int _activeTab = 0;
  static const _tabs = [
    'Bugün',
    'Antrenman',
    'Beslenme',
    'Uyku',
    'Stres',
    'İlaç',
    'Ölçüm',
    'Kan Tahlili',
  ];

  late _HealthHero _hero;

  @override
  void initState() {
    super.initState();
    _hero = _aggregate();
  }

  _HealthHero _aggregate() {
    final workouts = _readList('workout_sessions');
    final mood = _readList('mood_entries');
    final lastWeek = DateTime.now().subtract(const Duration(days: 7));

    final weeklySessions = workouts.where((s) {
      final at = DateTime.tryParse((s['finishedAt'] ?? '') as String);
      return at != null && at.isAfter(lastWeek);
    }).toList();

    final avgRpe = weeklySessions.isEmpty
        ? null
        : weeklySessions
                .map((s) => (s['rpe'] as num?)?.toDouble() ?? 0)
                .fold<double>(0, (a, b) => a + b) /
            weeklySessions.length;

    final recentMood = mood
        .where((m) {
          final at = DateTime.tryParse((m['createdAt'] ?? '') as String);
          return at != null && at.isAfter(lastWeek);
        })
        .map((m) => (m['mood'] as num?)?.toDouble())
        .whereType<double>()
        .toList();
    final avgMood = recentMood.isEmpty
        ? null
        : recentMood.fold<double>(0, (a, b) => a + b) / recentMood.length;

    String aiLine;
    if (weeklySessions.length >= 3 && (avgMood ?? 0) >= 7) {
      aiLine =
          '"Bu hafta ${weeklySessions.length} antrenman ve mood ${avgMood!.toStringAsFixed(1)}. İstikrarın iyi."';
    } else if (weeklySessions.isEmpty) {
      aiLine = '"Henüz antrenman kaydın yok. Hızlı ekle ile bir seans başlat."';
    } else {
      aiLine =
          '"Bu hafta ${weeklySessions.length} antrenman. Bir gün daha eklemek toparlanmaya iyi gelir."';
    }

    return _HealthHero(
      readiness: avgMood == null ? 78 : (avgMood * 10).clamp(40, 100).toInt(),
      workoutLine: weeklySessions.isEmpty
          ? '— bu hafta'
          : '${weeklySessions.length} seans',
      workoutHint: avgRpe == null
          ? 'antrenman bekliyor'
          : 'ort RPE ${avgRpe.toStringAsFixed(1)}',
      moodLine: avgMood == null ? '— veri yok' : '${avgMood.toStringAsFixed(1)}/10',
      moodHint: recentMood.isEmpty
          ? 'mood ekle'
          : 'son 7 gün ortalaması',
      stressLine: avgMood == null
          ? '14 / orta'
          : (avgMood >= 7 ? 'düşük' : 'orta'),
      stressHint: 'PSS-10 doldur',
      aiLine: aiLine,
    );
  }

  static List<Map<String, dynamic>> _readList(String key) {
    final raw = HiveService.readBox(key);
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(
            title: 'Sağlık',
            breadcrumb: 'Alanlar',
          ),
          Expanded(
            child: ListView(
              children: [
                // Hero — readiness ring + 3 mini metric
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpace.s5, AppSpace.s5, AppSpace.s5, AppSpace.s4),
                  child: Row(
                    children: [
                      ReadinessRing(value: _hero.readiness),
                      const SizedBox(width: AppSpace.s5),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _MiniMetric(
                                label: 'Antrenman',
                                value: _hero.workoutLine,
                                hint: _hero.workoutHint),
                            const SizedBox(height: AppSpace.s2),
                            _MiniMetric(
                                label: 'Mood',
                                value: _hero.moodLine,
                                hint: _hero.moodHint),
                            const SizedBox(height: AppSpace.s2),
                            _MiniMetric(
                                label: 'Stres',
                                value: _hero.stressLine,
                                hint: _hero.stressHint),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                // AI sentence
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpace.s5),
                  child: AiLineCard(message: _hero.aiLine),
                ),
                const SizedBox(height: AppSpace.s4),
                // Pill nav
                PillNav(
                  tabs: _tabs,
                  activeIndex: _activeTab,
                  onTap: (i) => setState(() => _activeTab = i),
                ),
                const SizedBox(height: AppSpace.s4),
                // Tab content
                _buildTabContent(),
                const SizedBox(height: AppSpace.s8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_activeTab) {
      case 0:
        return const _HealthTodayTimeline();
      case 1:
        return const _WorkoutTab();
      case 2:
        return const _NutritionTab();
      case 3:
        return const _SleepTab();
      case 4:
        return const _StressTab();
      case 5:
        return const _MedicationTab();
      case 6:
        return const _MeasurementTab();
      case 7:
        return const _BloodworkTab();
      default:
        return const SizedBox.shrink();
    }
  }
}

class _HealthHero {
  final int readiness;
  final String workoutLine;
  final String workoutHint;
  final String moodLine;
  final String moodHint;
  final String stressLine;
  final String stressHint;
  final String aiLine;
  const _HealthHero({
    required this.readiness,
    required this.workoutLine,
    required this.workoutHint,
    required this.moodLine,
    required this.moodHint,
    required this.stressLine,
    required this.stressHint,
    required this.aiLine,
  });
}

class _MiniMetric extends StatelessWidget {
  final String label;
  final String value;
  final String hint;
  const _MiniMetric({
    required this.label,
    required this.value,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(),
            style: AppTypography.label(color: t.inkTertiary)),
        Text(value,
            style: AppTypography.mono(
                size: 17, weight: FontWeight.w500, color: t.inkPrimary)),
        Text(hint,
            style: AppTypography.mono(
                size: 11, weight: FontWeight.w400, color: t.inkTertiary)),
      ],
    );
  }
}

// ─── Tab bodies ─────────────────────────────────────────────────────────────

class _HealthTodayTimeline extends StatelessWidget {
  const _HealthTodayTimeline();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        children: const [
          TimelineRow(
            time: '06:30',
            title: 'Uyku bitti',
            meta: '7s 12d · verim %88',
            domain: 'health',
          ),
          TimelineRow(
            time: '07:15',
            title: 'Sabah supplement',
            meta: 'D3 · Magnezyum · Omega-3',
            domain: 'health',
            done: true,
          ),
          TimelineRow(
            time: '08:00',
            title: 'Kahvaltı',
            meta: 'Yulaf + yumurta',
            trailing: '+680 kcal',
            domain: 'health',
          ),
          TimelineRow(
            time: '12:30',
            title: 'Öğle',
            meta: 'Tavuk salata',
            trailing: '+540 kcal',
            domain: 'health',
          ),
          TimelineRow(
            time: '14:00',
            title: '30 dk yürüyüş',
            meta: '2.1 km · 1.840 adım',
            domain: 'health',
          ),
          TimelineRow(
            time: '17:00',
            title: 'Antrenman',
            meta: 'Upper body · 45 dk',
            domain: 'health',
            planned: true,
          ),
          TimelineRow(
            time: '22:00',
            title: 'Akşam ilaç',
            meta: 'Magnezyum',
            domain: 'health',
            planned: true,
          ),
          SizedBox(height: AppSpace.s3),
          Align(
            alignment: Alignment.centerLeft,
            child: AppChip(label: '+ Etkinlik / log ekle', icon: Icons.add),
          ),
        ],
      ),
    );
  }
}

class _WorkoutTab extends StatelessWidget {
  const _WorkoutTab();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          SectionHeader('Bu hafta'),
          _WeekGrid(),
          SectionHeader('Son 5 session'),
          MetricRow(label: '12 Nis · Push A', value: '45 dk', sub: 'RPE 7.5'),
          MetricRow(label: '14 Nis · Pull A', value: '52 dk', sub: 'RPE 8'),
          MetricRow(label: '16 Nis · Legs', value: '60 dk', sub: 'RPE 9'),
          MetricRow(label: '19 Nis · Push B', value: '48 dk', sub: 'RPE 7'),
          MetricRow(label: '21 Nis · Pull B', value: '55 dk', sub: 'RPE 8.5'),
        ],
      ),
    );
  }
}

class _WeekGrid extends StatelessWidget {
  const _WeekGrid();
  static const _days = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
  static const _plan = ['Upper', 'Cardio', 'Rest', 'Lower', 'Upper', 'Cardio', 'Rest'];

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
      child: Row(
        children: List.generate(7, (i) {
          return Expanded(
            child: Column(
              children: [
                Text(_days[i],
                    style:
                        AppTypography.label(color: t.inkTertiary)),
                const SizedBox(height: 4),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: _plan[i] == 'Rest' ? t.bgInset : t.accentSoft,
                    borderRadius: AppRadius.brSm,
                  ),
                  child: Center(
                    child: Text(
                      _plan[i],
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: _plan[i] == 'Rest' ? t.inkTertiary : t.accent),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

class _NutritionTab extends StatelessWidget {
  const _NutritionTab();

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader('Makrolar (bugün)'),
          const ProgressLine(label: 'Protein', value: 0.78, current: 92, max: 120),
          const SizedBox(height: AppSpace.s3),
          const ProgressLine(label: 'Karbonhidrat', value: 0.62, current: 186, max: 300),
          const SizedBox(height: AppSpace.s3),
          const ProgressLine(label: 'Yağ', value: 0.45, current: 32, max: 70),
          const SizedBox(height: AppSpace.s4),
          const SectionHeader('Su'),
          Row(
            children: List.generate(8, (i) {
              final filled = i < 5;
              return Expanded(
                child: Container(
                  height: 28,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: filled ? t.accent : t.bgInset,
                    borderRadius: AppRadius.brSm,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpace.s4),
          const SectionHeader('Öğünler'),
          const MetricRow(
              label: 'Kahvaltı', value: '680 kcal', sub: '07:50 · 32g protein'),
          const MetricRow(
              label: 'Öğle', value: '540 kcal', sub: '12:30 · 38g protein'),
          const MetricRow(
              label: 'Atıştırmalık', value: '180 kcal', sub: '15:30 · meyve'),
          const MetricRow(
              label: 'Akşam', value: '— planlandı', sub: '20:00'),
          const SizedBox(height: AppSpace.s3),
          const AppChip(label: '+ Öğün ekle', icon: Icons.add),
        ],
      ),
    );
  }
}

class _SleepTab extends StatelessWidget {
  const _SleepTab();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          SectionHeader('Dün gece'),
          MetricRow(label: 'Toplam süre', value: '7s 12d'),
          MetricRow(label: 'Derin uyku', value: '1s 48d', sub: '%26'),
          MetricRow(label: 'REM', value: '1s 32d', sub: '%21'),
          MetricRow(label: 'Verim', value: '%88'),
          SizedBox(height: AppSpace.s4),
          SectionHeader('Son 7 gün'),
          Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpace.s2),
            child: Sparkline(values: [6.5, 7.0, 6.8, 7.5, 7.2, 7.0, 7.2]),
          ),
          SizedBox(height: AppSpace.s4),
          SectionHeader('Toparlanma'),
          MetricRow(label: 'HRV (RMSSD)', value: '58 ms', sub: 'normal aralık'),
          MetricRow(label: 'İstirahat nabız', value: '58 bpm', sub: 'dünden -2'),
        ],
      ),
    );
  }
}

class _StressTab extends StatelessWidget {
  const _StressTab();

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('14',
              style: Theme.of(context).textTheme.displayLarge!.copyWith(
                  fontSize: 64, color: t.warning)),
          Text('orta seviye stres',
              style: AppTypography.label(color: t.inkTertiary)),
          const SizedBox(height: AppSpace.s4),
          const SectionHeader('Son 30 gün'),
          const _StressHeatmap(),
          const SizedBox(height: AppSpace.s4),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.assignment_outlined),
              label: const Text('PSS-10 anketini doldur'),
            ),
          ),
        ],
      ),
    );
  }
}

class _StressHeatmap extends StatelessWidget {
  const _StressHeatmap();

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
      child: Column(
        children: List.generate(6, (row) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              children: List.generate(5, (col) {
                final i = row * 5 + col;
                final intensity = (i % 4) / 3; // 0..1
                return Expanded(
                  child: Container(
                    height: 18,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: Color.lerp(t.bgInset, t.warning, intensity * 0.7),
                      borderRadius: AppRadius.brSm,
                    ),
                  ),
                );
              }),
            ),
          );
        }),
      ),
    );
  }
}

class _MedicationTab extends StatelessWidget {
  const _MedicationTab();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader('Sabah · 07:00'),
          RitualCheckbox(
              title: 'D3 5000 IU', subtitle: '1 hap', done: true, onTap: () {}),
          RitualCheckbox(
              title: 'Magnezyum', subtitle: '400mg', done: true, onTap: () {}),
          RitualCheckbox(
              title: 'Omega-3', subtitle: '2 hap', done: false, onTap: () {}),
          const SizedBox(height: AppSpace.s4),
          const SectionHeader('Akşam · 22:00'),
          RitualCheckbox(
              title: 'Magnezyum (B6)', subtitle: '200mg', done: false, onTap: () {}),
        ],
      ),
    );
  }
}

class _MeasurementTab extends StatelessWidget {
  const _MeasurementTab();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        children: const [
          _MeasurementRow(label: 'Kilo', value: '78.4 kg', trend: [80, 79.5, 79, 78.8, 78.5, 78.4, 78.4]),
          _MeasurementRow(label: 'Yağ %', value: '%18.2', trend: [20, 19.5, 19, 18.8, 18.5, 18.3, 18.2]),
          _MeasurementRow(label: 'Kas %', value: '%42.8', trend: [41, 41.5, 42, 42.2, 42.5, 42.7, 42.8]),
          _MeasurementRow(label: 'Bel', value: '82 cm', trend: [85, 84, 83.5, 83, 82.5, 82, 82]),
        ],
      ),
    );
  }
}

class _MeasurementRow extends StatelessWidget {
  final String label;
  final String value;
  final List<double> trend;
  const _MeasurementRow({
    required this.label,
    required this.value,
    required this.trend,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: t.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(),
              style: AppTypography.label(color: t.inkTertiary)),
          Text(value,
              style: AppTypography.mono(
                  size: 22, weight: FontWeight.w500, color: t.inkPrimary)),
          const SizedBox(height: AppSpace.s2),
          Sparkline(values: trend, color: t.inkSecondary),
        ],
      ),
    );
  }
}

class _BloodworkTab extends ConsumerWidget {
  const _BloodworkTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.lifeos;
    final panels = ref.watch(labPanelsProvider);
    final recent = panels.take(3).toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader('Geçmiş paneller'),
          if (recent.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
              child: Text(
                'Henüz lab sonucu eklenmedi.',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: t.inkTertiary),
              ),
            )
          else
            ...recent.map((p) {
              final d = p.sampleDate;
              final dateStr = '${_two(d.day)}.${_two(d.month)}.${d.year}';
              return MetricRow(
                label: '$dateStr · ${panelLabelTr(p.panelType)}',
                value: '${p.resultIds.length} marker',
                sub: p.labName ?? '—',
              );
            }),
          const SizedBox(height: AppSpace.s3),
          Row(
            children: [
              InkWell(
                onTap: () => context.push('/health/labs'),
                borderRadius: BorderRadius.circular(AppRadius.full),
                child: const AppChip(
                    label: 'Tümünü gör', icon: Icons.arrow_forward),
              ),
              const SizedBox(width: AppSpace.s2),
              InkWell(
                onTap: () => context.push('/health/labs'),
                borderRadius: BorderRadius.circular(AppRadius.full),
                child: const AppChip(
                    label: '+ Yeni sonuç ekle', icon: Icons.add),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _two(int v) => v.toString().padLeft(2, '0');
}
