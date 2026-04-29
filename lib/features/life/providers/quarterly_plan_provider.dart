import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:lifeos/features/life/domain/models/quarterly_plan_models.dart';
import 'package:lifeos/features/life/data/repositories/quarterly_plan_repository.dart';

const _uuid = Uuid();

final quarterlyPlanRepositoryProvider =
    Provider<QuarterlyPlanRepository>((ref) => QuarterlyPlanRepository());

/// State for the quarterly plan feature.
class QuarterlyPlanState {
  final bool isLoading;
  final QuarterlyPlan? activePlan;
  final List<QuarterlyPlan> allPlans;
  final String? error;

  const QuarterlyPlanState({
    this.isLoading = true,
    this.activePlan,
    this.allPlans = const [],
    this.error,
  });

  QuarterlyPlanState copyWith({
    bool? isLoading,
    QuarterlyPlan? activePlan,
    List<QuarterlyPlan>? allPlans,
    String? error,
  }) {
    return QuarterlyPlanState(
      isLoading: isLoading ?? this.isLoading,
      activePlan: activePlan ?? this.activePlan,
      allPlans: allPlans ?? this.allPlans,
      error: error,
    );
  }
}

class QuarterlyPlanNotifier extends Notifier<QuarterlyPlanState> {
  @override
  QuarterlyPlanState build() {
    _loadData();
    return const QuarterlyPlanState();
  }

  QuarterlyPlanRepository get _repo =>
      ref.read(quarterlyPlanRepositoryProvider);

  Future<void> _loadData() async {
    try {
      await _repo.ensureBoxOpen();
      final active = await _repo.getActivePlan();
      final all = await _repo.getAllPlans();
      state = state.copyWith(
        isLoading: false,
        activePlan: active,
        allPlans: all,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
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
    final plan = await _repo.getPlanById(planId);
    if (plan == null) return;
    await _repo.savePlan(plan.copyWith(vision: vision));
    await _loadData();
  }

  /// Add a goal to a plan.
  Future<void> addGoal(String planId, QuarterlyGoal goal) async {
    final plan = await _repo.getPlanById(planId);
    if (plan == null) return;
    final updatedGoals = [...plan.goals, goal];
    await _repo.savePlan(plan.copyWith(goals: updatedGoals));
    await _loadData();
  }

  /// Update an existing goal.
  Future<void> updateGoal(String planId, QuarterlyGoal updatedGoal) async {
    final plan = await _repo.getPlanById(planId);
    if (plan == null) return;
    final updatedGoals = plan.goals.map((g) {
      return g.id == updatedGoal.id ? updatedGoal : g;
    }).toList();
    await _repo.savePlan(plan.copyWith(goals: updatedGoals));
    await _loadData();
  }

  /// Remove a goal from a plan.
  Future<void> removeGoal(String planId, String goalId) async {
    final plan = await _repo.getPlanById(planId);
    if (plan == null) return;
    final updatedGoals = plan.goals.where((g) => g.id != goalId).toList();
    await _repo.savePlan(plan.copyWith(goals: updatedGoals));
    await _loadData();
  }

  /// Update progress value for a goal.
  Future<void> updateGoalProgress(
      String planId, String goalId, double value) async {
    await _repo.updateGoalProgress(planId, goalId, value);
    await _loadData();
  }

  /// Toggle milestone completion.
  Future<void> toggleMilestone(
      String planId, String goalId, int weekNumber) async {
    await _repo.toggleMilestone(planId, goalId, weekNumber);
    await _loadData();
  }

  /// Delete a plan.
  Future<void> deletePlan(String planId) async {
    await _repo.deletePlan(planId);
    await _loadData();
  }
}

final quarterlyPlanProvider =
    NotifierProvider<QuarterlyPlanNotifier, QuarterlyPlanState>(() {
  return QuarterlyPlanNotifier();
});
