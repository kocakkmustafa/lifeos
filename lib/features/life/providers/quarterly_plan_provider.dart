import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:lifeos/app/di/owned_records_provider.dart';
import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/core/error/app_failure_from.dart';
import 'package:lifeos/features/life/domain/models/quarterly_plan_models.dart';
import 'package:lifeos/features/life/data/repositories/quarterly_plan_repository.dart';

const _uuid = Uuid();

final quarterlyPlanRepositoryProvider = Provider<QuarterlyPlanRepository>((
  ref,
) {
  ref.watch(ownedRecordsProvider);
  return QuarterlyPlanRepository();
});

/// State for the quarterly plan feature.
class QuarterlyPlanState {
  static const _unchangedPlan = Object();

  final bool isLoading;
  final QuarterlyPlan? activePlan;
  final List<QuarterlyPlan> allPlans;
  final AppFailure? error;

  const QuarterlyPlanState({
    this.isLoading = true,
    this.activePlan,
    this.allPlans = const [],
    this.error,
  });

  QuarterlyPlanState copyWith({
    bool? isLoading,
    Object? activePlan = _unchangedPlan,
    List<QuarterlyPlan>? allPlans,
    AppFailure? error,
  }) {
    return QuarterlyPlanState(
      isLoading: isLoading ?? this.isLoading,
      activePlan: identical(activePlan, _unchangedPlan)
          ? this.activePlan
          : activePlan as QuarterlyPlan?,
      allPlans: allPlans ?? this.allPlans,
      error: error,
    );
  }
}

class QuarterlyPlanNotifier extends Notifier<QuarterlyPlanState> {
  int _loadRevision = 0;
  int _lifetime = 0;

  @override
  QuarterlyPlanState build() {
    ref.watch(quarterlyPlanRepositoryProvider);
    _lifetime++;
    ref.onDispose(() {
      _lifetime++;
      _loadRevision++;
    });
    _loadData();
    return const QuarterlyPlanState();
  }

  QuarterlyPlanRepository get _repo =>
      ref.read(quarterlyPlanRepositoryProvider);

  Future<void> _loadData() async {
    final revision = ++_loadRevision;
    try {
      final repo = _repo;
      await repo.ensureBoxOpen();
      final active = await repo.getActivePlan();
      final all = await repo.getAllPlans();
      // A stale read must not restore a plan removed by a newer operation.
      if (revision != _loadRevision) return;
      state = state.copyWith(
        isLoading: false,
        activePlan: active,
        allPlans: all,
      );
    } catch (e, st) {
      if (revision != _loadRevision) return;
      state = state.copyWith(isLoading: false, error: appFailureFrom(e, st));
    }
  }

  Future<void> refresh() async {
    state = state.copyWith(isLoading: true);
    await _loadData();
  }

  /// Create a new quarterly plan with sensible defaults.
  Future<void> createPlan({
    required String title,
    required DateTime startDate,
    required DateTime endDate,
    String? vision,
  }) async {
    final plan = QuarterlyPlan(
      id: _uuid.v4(),
      title: title,
      startDate: startDate,
      endDate: endDate,
      vision: vision,
    );
    await _repo.savePlan(plan);
    await _loadData();
  }

  /// Update vision statement for the active plan.
  Future<void> updateVision(String planId, String vision) async {
    final repo = _repo;
    final plan = await repo.getPlanById(planId);
    if (plan == null) return;
    await repo.savePlan(plan.copyWith(vision: vision));
    await _loadData();
  }

  /// Add a goal to a plan.
  Future<void> addGoal(String planId, QuarterlyGoal goal) async {
    final repo = _repo;
    final plan = await repo.getPlanById(planId);
    if (plan == null) return;
    final updatedGoals = [...plan.goals, goal];
    await repo.savePlan(plan.copyWith(goals: updatedGoals));
    await _loadData();
  }

  /// Update an existing goal.
  Future<void> updateGoal(String planId, QuarterlyGoal updatedGoal) async {
    final repo = _repo;
    final plan = await repo.getPlanById(planId);
    if (plan == null) return;
    final updatedGoals = plan.goals.map((g) {
      return g.id == updatedGoal.id ? updatedGoal : g;
    }).toList();
    await repo.savePlan(plan.copyWith(goals: updatedGoals));
    await _loadData();
  }

  /// Remove a goal from a plan.
  Future<void> removeGoal(String planId, String goalId) async {
    final repo = _repo;
    final plan = await repo.getPlanById(planId);
    if (plan == null) return;
    final updatedGoals = plan.goals.where((g) => g.id != goalId).toList();
    await repo.savePlan(plan.copyWith(goals: updatedGoals));
    await _loadData();
  }

  /// Update progress value for a goal.
  Future<void> updateGoalProgress(
    String planId,
    String goalId,
    double value,
  ) async {
    await _repo.updateGoalProgress(planId, goalId, value);
    await _loadData();
  }

  /// Toggle milestone completion.
  Future<void> toggleMilestone(
    String planId,
    String goalId,
    int weekNumber,
  ) async {
    await _repo.toggleMilestone(planId, goalId, weekNumber);
    await _loadData();
  }

  /// Delete a plan.
  Future<void> deletePlan(String planId) async {
    final lifetime = _lifetime;
    await _repo.deletePlan(planId);
    if (lifetime != _lifetime) return;
    // Erasure is already durable. Do not retain private content if reload fails.
    state = state.copyWith(
      activePlan: state.activePlan?.id == planId ? null : state.activePlan,
      allPlans: state.allPlans.where((plan) => plan.id != planId).toList(),
    );
    await _loadData();
  }
}

final quarterlyPlanProvider =
    NotifierProvider<QuarterlyPlanNotifier, QuarterlyPlanState>(() {
      return QuarterlyPlanNotifier();
    });
