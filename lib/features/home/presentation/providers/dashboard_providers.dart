import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../../life_score/data/datasources/life_score_dao.dart';
import '../../../life_score/domain/usecases/calculate_life_score.dart';
import '../../../routines/data/datasources/routines_dao.dart';
import '../../../today/data/datasources/today_dao.dart';
import '../../data/datasources/dashboard_dao.dart';

// ── DAO providers ──

final dashboardDaoProvider = Provider<DashboardDao>((ref) {
  return DashboardDao(ref.watch(databaseProvider));
});

final routinesDaoProvider = Provider<RoutinesDao>((ref) {
  return RoutinesDao(ref.watch(databaseProvider));
});

final todayDaoProvider = Provider<TodayDao>((ref) {
  return TodayDao(ref.watch(databaseProvider));
});

final lifeScoreDaoProvider = Provider<LifeScoreDao>((ref) {
  return LifeScoreDao(ref.watch(databaseProvider));
});

// ── Life Score ──

final lifeScoreProvider =
    FutureProvider.autoDispose<LifeScore?>((ref) async {
  final dao = ref.watch(lifeScoreDaoProvider);
  final now = DateTime.now().toUtc();
  return dao.getByDate(1, now);
});

// ── Today Entry ──

final todayEntryProvider =
    FutureProvider.autoDispose<TodayEntry?>((ref) async {
  final dao = ref.watch(todayDaoProvider);
  final now = DateTime.now().toUtc();
  return dao.getByDate(1, now);
});

// ── Today Streak ──

final todayStreakProvider = FutureProvider.autoDispose<int>((ref) async {
  final dao = ref.watch(todayDaoProvider);
  return dao.getStreak(1);
});

// ── Active Routines ──

final activeRoutinesProvider =
    FutureProvider.autoDispose<List<Routine>>((ref) async {
  final dao = ref.watch(routinesDaoProvider);
  return dao.getActiveRoutines(1);
});

// ── Today Checklist ──

final todayChecklistProvider =
    FutureProvider.autoDispose<List<TodayChecklistData>>((ref) async {
  final dao = ref.watch(routinesDaoProvider);
  return dao.getTodayChecklist(DateTime.now().toUtc());
});

// ── Dashboard Cards Data ──

class DashboardScores {
  const DashboardScores({
    this.healthScore = 0,
    this.financeScore = 0,
    this.habitsScore = 0,
    this.lifeScore = 0,
  });

  final double healthScore;
  final double financeScore;
  final double habitsScore;
  final double lifeScore;
}

final dashboardScoresProvider =
    FutureProvider.autoDispose<DashboardScores>((ref) async {
  final lifeScoreEntry = await ref.watch(lifeScoreProvider.future);

  if (lifeScoreEntry == null) {
    return const DashboardScores();
  }

  return DashboardScores(
    healthScore: lifeScoreEntry.healthScore ?? 0,
    financeScore: lifeScoreEntry.financeScore ?? 0,
    habitsScore: lifeScoreEntry.habitsScore ?? 0,
    lifeScore: lifeScoreEntry.score,
  );
});

// ── Calculate Life Score Use Case ──

final calculateLifeScoreProvider = Provider<CalculateLifeScore>((ref) {
  return CalculateLifeScore();
});

// ── Greeting ──

final greetingProvider = Provider<String>((ref) {
  final hour = DateTime.now().hour;
  if (hour < 6) return 'Iyi geceler';
  if (hour < 12) return 'Gunaydin';
  if (hour < 18) return 'Iyi gunler';
  return 'Iyi aksamlar';
});
