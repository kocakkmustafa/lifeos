import 'package:flutter/foundation.dart';
import 'package:lifeos/features/life/domain/models/quarterly_plan_models.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';
import 'package:lifeos/core/storage/owned_view.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';

/// Offline-first repository for Quarterly Plans using Hive.
class QuarterlyPlanRepository {
  final _lifetime = PrivateDataLifetime();
  static const String boxName = OwnedRecordStores.quarterlyPlansBox;

  /// The records of the account this repository was made for.
  final _view = OwnedRecordStores.quarterlyPlans.view(
    ScopeService.currentScope(),
  );

  Future<void> ensureBoxOpen() => _lifetime.run(_ensureBoxOpen);

  Future<void> _ensureBoxOpen() async {
    _lifetime.checkCurrent();
    await _view.open();
  }

  bool get isReady => _lifetime.isCurrent && _view.isOpen;

  OwnedView<Map> get _plans {
    _lifetime.checkCurrent();
    return _view;
  }

  /// Returns the currently active plan (date range covers today), or null.
  Future<QuarterlyPlan?> getActivePlan() async {
    await ensureBoxOpen();
    final now = DateTime.now();
    for (final raw in _plans.values) {
      try {
        final plan = QuarterlyPlan.fromJson(Map<String, dynamic>.from(raw));
        if (!now.isBefore(plan.startDate) && !now.isAfter(plan.endDate)) {
          return plan;
        }
      } catch (e) {
        debugPrint('QuarterlyPlanRepository: failed to parse plan: $e');
      }
    }
    return null;
  }

  /// Returns all stored plans, newest first.
  Future<List<QuarterlyPlan>> getAllPlans() async {
    await ensureBoxOpen();
    final plans = <QuarterlyPlan>[];
    for (final raw in _plans.values) {
      try {
        plans.add(QuarterlyPlan.fromJson(Map<String, dynamic>.from(raw)));
      } catch (e) {
        debugPrint('QuarterlyPlanRepository: skipping invalid plan: $e');
      }
    }
    plans.sort((a, b) => b.startDate.compareTo(a.startDate));
    return plans;
  }

  /// Returns a plan by id, or null.
  Future<QuarterlyPlan?> getPlanById(String id) async {
    await ensureBoxOpen();
    final raw = _plans.get(id);
    if (raw == null) return null;
    try {
      return QuarterlyPlan.fromJson(Map<String, dynamic>.from(raw));
    } catch (e) {
      debugPrint('QuarterlyPlanRepository: failed to parse plan $id: $e');
      return null;
    }
  }

  /// Save or update a plan.
  Future<void> savePlan(QuarterlyPlan plan) => _lifetime.run(() async {
    await _ensureBoxOpen();
    await _plans.put(plan.id, plan.toJson());
  });

  /// Delete a plan by id.
  Future<void> deletePlan(String id) => _lifetime.run(() async {
    await _ensureBoxOpen();
    await _plans.delete(id);
  });

  /// Update progress on a specific goal within a plan.
  Future<void> updateGoalProgress(
    String planId,
    String goalId,
    double newValue,
  ) async {
    final plan = await getPlanById(planId);
    if (plan == null) return;

    final updatedGoals = plan.goals.map((g) {
      if (g.id == goalId) {
        return g.copyWith(currentValue: newValue);
      }
      return g;
    }).toList();

    await savePlan(plan.copyWith(goals: updatedGoals));
  }

  /// Toggle a weekly milestone's completed state.
  Future<void> toggleMilestone(
    String planId,
    String goalId,
    int weekNumber,
  ) async {
    final plan = await getPlanById(planId);
    if (plan == null) return;

    final updatedGoals = plan.goals.map((g) {
      if (g.id == goalId) {
        final updatedMilestones = g.weeklyMilestones.map((m) {
          if (m.weekNumber == weekNumber) {
            return m.copyWith(isCompleted: !m.isCompleted);
          }
          return m;
        }).toList();
        return g.copyWith(weeklyMilestones: updatedMilestones);
      }
      return g;
    }).toList();

    await savePlan(plan.copyWith(goals: updatedGoals));
  }
}
