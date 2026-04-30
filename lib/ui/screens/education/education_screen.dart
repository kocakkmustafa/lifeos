import 'package:flutter/material.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/ui/shell/app_shell.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';

/// `/education` — bu hafta saat hero + tabs + günlük plan.
///
/// Hero (this-week study time) aggregates `pomodoro_sessions` from
/// encrypted Hive. Empty boxes show "—" rather than fake hours.
class EducationScreen extends StatefulWidget {
  const EducationScreen({super.key});

  @override
  State<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen> {
  int _activeTab = 0;
  static const _tabs = [
    'Bugün',
    'Kurslar',
    'Kitaplar',
    'Pomodoro',
    'Plan',
    'Değerlendirme'
  ];

  late _EduHero _hero;

  @override
  void initState() {
    super.initState();
    _hero = _aggregate();
  }

  _EduHero _aggregate() {
    final pomos = _readList('pomodoro_sessions');
    final lastWeek = DateTime.now().subtract(const Duration(days: 7));
    final today = DateTime.now();

    int weekSeconds = 0;
    int weekCount = 0;
    int todayCount = 0;
    for (final p in pomos) {
      final at = DateTime.tryParse((p['finishedAt'] ?? '') as String);
      if (at == null) continue;
      if (at.isAfter(lastWeek)) {
        weekSeconds += (p['actualSeconds'] as num?)?.toInt() ?? 0;
        weekCount++;
      }
      if (at.year == today.year &&
          at.month == today.month &&
          at.day == today.day) {
        todayCount++;
      }
    }

    final hours = weekSeconds ~/ 3600;
    final minutes = (weekSeconds % 3600) ~/ 60;
    final hero = pomos.isEmpty
        ? '—'
        : '${hours.toString().padLeft(1, '0')}s ${minutes.toString().padLeft(2, '0')}d';

    String aiLine;
    if (pomos.isEmpty) {
      aiLine = '"Henüz pomodoro kaydın yok. 25 dk yeterli, başla."';
    } else if (todayCount >= 1) {
      aiLine = '"Bugün $todayCount pomodoro tamamladın. Tempo iyi."';
    } else {
      aiLine = '"Bu hafta $weekCount seans. Bugün için 25 dk başlatabilirsin."';
    }

    return _EduHero(
      hero: hero,
      sub: pomos.isEmpty ? 'bu hafta · pomodoro yok' : 'bu hafta · $weekCount seans',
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
          const TopBar(title: 'Eğitim', breadcrumb: 'Alanlar'),
          Expanded(
            child: ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpace.s5, AppSpace.s5, AppSpace.s5, AppSpace.s4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_hero.hero,
                          style: Theme.of(context).textTheme.displayMedium),
                      Text(_hero.sub,
                          style: AppTypography.mono(
                              size: 13, color: t.inkTertiary)),
                    ],
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpace.s5),
                  child: AiLineCard(message: _hero.aiLine),
                ),
                const SizedBox(height: AppSpace.s4),
                PillNav(
                  tabs: _tabs,
                  activeIndex: _activeTab,
                  onTap: (i) => setState(() => _activeTab = i),
                ),
                const SizedBox(height: AppSpace.s4),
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
        return const _EduTodayTimeline();
      case 1:
        return const _CoursesTab();
      case 2:
        return const _BooksTab();
      case 3:
        return const _PomodoroTab();
      case 4:
        return const _PlanTab();
      case 5:
        return const _ReviewTab();
      default:
        return const SizedBox.shrink();
    }
  }
}

class _EduHero {
  final String hero;
  final String sub;
  final String aiLine;
  const _EduHero({required this.hero, required this.sub, required this.aiLine});
}

class _EduTodayTimeline extends StatelessWidget {
  const _EduTodayTimeline();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        children: const [
          TimelineRow(
            time: '09:00',
            title: 'Lineer Cebir',
            meta: '45 dk hedef',
            domain: 'education',
            planned: true,
          ),
          TimelineRow(
            time: '10:30',
            title: 'İngilizce dinleme',
            meta: 'BBC podcast',
            domain: 'education',
            planned: true,
          ),
          TimelineRow(
            time: '14:00',
            title: 'Algoritmalar pomodoro',
            meta: '25 dk',
            domain: 'education',
          ),
          TimelineRow(
            time: '16:00',
            title: 'Atomic Habits',
            meta: '30 sayfa',
            domain: 'education',
            planned: true,
          ),
          SizedBox(height: AppSpace.s3),
          AppChip(label: '+ Çalışma ekle', icon: Icons.add),
        ],
      ),
    );
  }
}

class _CoursesTab extends StatelessWidget {
  const _CoursesTab();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          SectionHeader('Aktif kurslar'),
          _CourseRow(
              title: 'MIT 6.824 — Distributed Systems',
              progress: 0.65,
              next: 'Lecture 12: Raft'),
          _CourseRow(
              title: 'Andrew Ng · DLNN',
              progress: 0.42,
              next: 'Hafta 3 — Convolution'),
          _CourseRow(
              title: 'Designing Data-Intensive Apps',
              progress: 0.78,
              next: 'Bölüm 9 — Consistency'),
        ],
      ),
    );
  }
}

class _CourseRow extends StatelessWidget {
  final String title;
  final double progress;
  final String next;
  const _CourseRow({
    required this.title,
    required this.progress,
    required this.next,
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
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: AppSpace.s2),
          ProgressLine(
              value: progress,
              label: 'Sıradaki: $next',
              color: t.education),
        ],
      ),
    );
  }
}

class _BooksTab extends StatelessWidget {
  const _BooksTab();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          SectionHeader('Şu an okuyor'),
          MetricRow(label: 'DDIA', value: '410 / 590 sf', sub: 'Bölüm 9'),
          MetricRow(label: 'Atomic Habits', value: '180 / 320 sf', sub: 'Bölüm 11'),
          MetricRow(label: 'Deep Work', value: '85 / 296 sf', sub: 'Bölüm 4'),
          SizedBox(height: AppSpace.s4),
          SectionHeader('Bu ay bitti'),
          MetricRow(label: 'Designing Data-Intensive Apps', value: '✓', sub: '12 Nis'),
          MetricRow(label: 'Pragmatic Programmer', value: '✓', sub: '4 Nis'),
        ],
      ),
    );
  }
}

class _PomodoroTab extends StatelessWidget {
  const _PomodoroTab();

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        children: [
          const SizedBox(height: AppSpace.s4),
          Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              color: t.bgElevated,
              shape: BoxShape.circle,
              border: Border.all(color: t.accent, width: 3),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('25:00',
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 56)),
                  Text('Çalışma',
                      style: AppTypography.label(color: t.inkTertiary)),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpace.s4),
          // Tour dots
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(4, (i) {
              final filled = i < 2;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: filled ? t.accent : t.bgInset,
                    shape: BoxShape.circle,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpace.s4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton(onPressed: () {}, child: const Text('Duraklat')),
              const SizedBox(width: AppSpace.s3),
              FilledButton(onPressed: () {}, child: const Text('Bitir')),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlanTab extends StatelessWidget {
  const _PlanTab();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          SectionHeader('Bu hafta'),
          MetricRow(label: 'Pzt', value: '2s 15d', sub: 'mat + algoritma'),
          MetricRow(label: 'Sal', value: '1s 45d', sub: 'lineer cebir'),
          MetricRow(label: 'Çar', value: '3s 00d', sub: 'derin öğrenme'),
          MetricRow(label: 'Per', value: '— planlandı', sub: '2s hedef'),
          MetricRow(label: 'Cum', value: '— planlandı', sub: '1s 30d hedef'),
          MetricRow(label: 'Cmt', value: '— planlandı', sub: '3s hedef'),
        ],
      ),
    );
  }
}

class _ReviewTab extends StatelessWidget {
  const _ReviewTab();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader('Bu hafta · 12s 30d'),
          AiLineCard(
            message:
                '"Geçen haftadan +1.5 saat. Pomodoro verimliliği %85 — odak istikrarlı."',
          ),
          SizedBox(height: AppSpace.s4),
          SectionHeader('Tamamlananlar'),
          MetricRow(label: 'Pomodoro', value: '24', sub: '+8 önceki haftaya'),
          MetricRow(label: 'Sayfa', value: '142'),
          MetricRow(label: 'Kart tekrarı', value: '186', sub: 'doğruluk %88'),
        ],
      ),
    );
  }
}
