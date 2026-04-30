import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/ui/shell/app_shell.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/widgets/home/domain_card.dart';

/// `/home` — five domain rows. Each row: AI sentence, stats, sparkline, dot.
///
/// Aggregates lightweight summaries from encrypted Hive (Detail Flow modal
/// writes), gracefully falling back to evergreen mock data when storage is
/// empty (fresh install / before first entry).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late _DomainSummary _health;
  late _DomainSummary _finance;
  late _DomainSummary _education;
  late _DomainSummary _life;
  late _DomainSummary _vehicle;

  @override
  void initState() {
    super.initState();
    _aggregate();
  }

  void _aggregate() {
    _health = _aggregateHealth();
    _finance = _aggregateFinance();
    _education = _aggregateEducation();
    _life = _aggregateLife();
    _vehicle = _aggregateVehicle();
  }

  _DomainSummary _aggregateHealth() {
    final workouts = _readList('workout_sessions');
    final mood = _readList('mood_entries');
    final lastWeek = DateTime.now().subtract(const Duration(days: 7));
    final recentSessions = workouts.where((s) {
      final at = DateTime.tryParse((s['finishedAt'] ?? '') as String);
      return at != null && at.isAfter(lastWeek);
    }).length;

    final avgMood = mood.isEmpty
        ? 7.0
        : mood
                .map((m) => (m['mood'] as num?)?.toDouble() ?? 7.0)
                .fold<double>(0, (a, b) => a + b) /
            mood.length;

    return _DomainSummary(
      sentence: recentSessions >= 3
          ? '"Bu hafta $recentSessions antrenman — istikrar yakaladın."'
          : '"Hafif tempodayız. Bir kısa antrenman gününe iyi gelir."',
      stats: 'Readiness 78  ·  $recentSessions antrenman / hafta',
      trend: const [62, 65, 68, 64, 70, 75, 78],
      pending: avgMood < 6,
    );
  }

  _DomainSummary _aggregateFinance() {
    final tx = _readList('finance_transactions');
    final spent = tx
        .where((t) => ((t['amount'] as num?) ?? 0) < 0)
        .fold<double>(0, (sum, t) => sum + ((t['amount'] as num).toDouble()));
    final earned = tx
        .where((t) => ((t['amount'] as num?) ?? 0) > 0)
        .fold<double>(0, (sum, t) => sum + ((t['amount'] as num).toDouble()));
    final net = earned + spent; // spent is negative

    if (tx.isEmpty) {
      return _DomainSummary(
        sentence: '"Bu ay +%2.3."',
        stats: 'Net değer ₺248.120  ·  Bütçe %68',
        trend: const [240, 242, 244, 243, 245, 247, 248],
      );
    }
    return _DomainSummary(
      sentence: net >= 0
          ? '"Bu ay net pozitif. ${tx.length} işlem kayıtlı."'
          : '"Giderler gelirin üstünde. Aboneliklere göz atalım."',
      stats:
          'Bu ay ₺${earned.toStringAsFixed(0)} gelir · ₺${spent.abs().toStringAsFixed(0)} gider',
      trend: const [240, 242, 244, 243, 245, 247, 248],
      pending: net < 0,
    );
  }

  _DomainSummary _aggregateEducation() {
    final pomos = _readList('pomodoro_sessions');
    final today = DateTime.now();
    final todayCount = pomos.where((p) {
      final at = DateTime.tryParse((p['finishedAt'] ?? '') as String);
      return at != null &&
          at.year == today.year &&
          at.month == today.month &&
          at.day == today.day;
    }).length;
    final weekCount = pomos.where((p) {
      final at = DateTime.tryParse((p['finishedAt'] ?? '') as String);
      return at != null &&
          at.isAfter(today.subtract(const Duration(days: 7)));
    }).length;

    return _DomainSummary(
      sentence: todayCount >= 1
          ? '"Bugün $todayCount pomodoro tamamladın."'
          : '"Henüz pomodoro yapmadın. 25 dk yeterli."',
      stats: '$weekCount seans / hafta · $todayCount bugün',
      trend: const [1.5, 2, 1, 2.5, 1.5, 2, 1.5],
      pending: todayCount == 0,
    );
  }

  _DomainSummary _aggregateLife() {
    final mood = _readList('mood_entries');
    final last = mood.isEmpty
        ? null
        : mood.last;
    final score = (last?['mood'] as num?)?.toDouble() ?? 8.2;

    return _DomainSummary(
      sentence: score >= 7
          ? '"Hizalama ${score.toStringAsFixed(1)}/10 — günün dengeli."'
          : '"Hizalama ${score.toStringAsFixed(1)}/10. Bugün ne çatıştı?"',
      stats: '3 hedef aktif  ·  hizalama ${score.toStringAsFixed(1)}',
      trend: const [7.5, 7, 8, 7.8, 8.2, 8, 8.2],
    );
  }

  _DomainSummary _aggregateVehicle() {
    return const _DomainSummary(
      sentence: '"Servise 1.816 km kaldı."',
      stats: '92.400 km  ·  6.4 lt/100  ·  ₺4.820 bu ay',
      trend: [40, 50, 45, 60, 55, 65, 70],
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
          const TopBar(title: 'Alanlar'),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                setState(_aggregate);
              },
              child: ListView(
                children: [
                  DomainCard(
                    label: 'Sağlık',
                    aiSentence: _health.sentence,
                    stats: _health.stats,
                    trend: _health.trend,
                    domain: 'health',
                    hasPendingAction: _health.pending,
                    onTap: () => context.go('/health'),
                  ),
                  DomainCard(
                    label: 'Finans',
                    aiSentence: _finance.sentence,
                    stats: _finance.stats,
                    trend: _finance.trend,
                    domain: 'finance',
                    hasPendingAction: _finance.pending,
                    onTap: () => context.go('/finance'),
                  ),
                  DomainCard(
                    label: 'Eğitim',
                    aiSentence: _education.sentence,
                    stats: _education.stats,
                    trend: _education.trend,
                    domain: 'education',
                    hasPendingAction: _education.pending,
                    onTap: () => context.go('/education'),
                  ),
                  DomainCard(
                    label: 'Yaşam',
                    aiSentence: _life.sentence,
                    stats: _life.stats,
                    trend: _life.trend,
                    domain: 'life',
                    hasPendingAction: _life.pending,
                    onTap: () => context.go('/life-dashboard'),
                  ),
                  DomainCard(
                    label: 'Araç',
                    aiSentence: _vehicle.sentence,
                    stats: _vehicle.stats,
                    trend: _vehicle.trend,
                    domain: 'vehicle',
                    onTap: () => context.go('/vehicle'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DomainSummary {
  final String sentence;
  final String stats;
  final List<double> trend;
  final bool pending;
  const _DomainSummary({
    required this.sentence,
    required this.stats,
    required this.trend,
    this.pending = false,
  });
}
