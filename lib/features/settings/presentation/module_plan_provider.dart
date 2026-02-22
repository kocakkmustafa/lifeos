import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/models/models.dart';
import '../../../domain/models/global/tracker_definition.dart';
import '../../../application/services/settings_service.dart';
import '../../../core/database/database_provider.dart';

part 'module_plan_provider.freezed.dart';

@freezed
class ModulePlanState with _$ModulePlanState {
  const factory ModulePlanState({
    @Default([]) List<RoutineTemplateRow> templates,
    @Default([]) List<RoutineScheduleRow> schedules,
    @Default([]) List<RoutineTrackerLinkRow> links,
    @Default([]) List<TrackerDefinitionRow> definitions,
    @Default([]) List<GoalRow> goals,
    @Default(true) bool isLoading,
  }) = _ModulePlanState;
}

class ModulePlanNotifier extends StateNotifier<ModulePlanState> {
  final SettingsService service;
  final AppModule module;

  ModulePlanNotifier(this.service, this.module) : super(const ModulePlanState()) {
    _load();
  }

  Future<void> _load() async {
    state = state.copyWith(isLoading: true);
    final allTemplates = await service.getAllRoutineTemplates();
    final allSchedules = await service.getAllRoutineSchedules();
    final allLinks = await service.getAllRoutineTrackerLinks();
    final allDefs = await service.getAllTrackerDefinitions();
    final allGoals = await service.getAllGoals();

    final moduleStr = module.name;

    final templates = allTemplates.where((t) => t.module == moduleStr).toList();
    final templateIds = templates.map((t) => t.id).toSet();
    
    final schedules = allSchedules.where((s) => templateIds.contains(s.routineId)).toList();
    final links = allLinks.where((l) => templateIds.contains(l.routineId)).toList();
    final defs = allDefs.where((d) => d.module == moduleStr).toList();
    final goals = allGoals.where((g) => g.module == moduleStr).toList();

    state = state.copyWith(
      templates: templates,
      schedules: schedules,
      links: links,
      definitions: defs,
      goals: goals,
      isLoading: false,
    );
  }

  Future<void> toggleRoutine(String routineId, bool isEnabled) async {
    await service.toggleRoutine(routineId, isEnabled, state.schedules);
    await _load();
  }

  Future<void> updateWeekMask(String scheduleId, int newMask) async {
    await service.updateWeekMask(scheduleId, newMask, state.schedules);
    await _load();
  }

  Future<void> updateTarget(String linkId, double newTarget) async {
    await service.updateTarget(linkId, newTarget, state.links);
    await _load();
  }

  Future<void> addGoal(String title, String goalType, double? targetValue) async {
    await service.addGoal(title, goalType, targetValue, module.name);
    await _load();
  }

  Future<void> updateGoal(GoalRow goal, String title, double? targetValue) async {
    await service.updateGoal(goal, title, targetValue);
    await _load();
  }

  Future<void> deleteGoal(GoalRow goal) async {
    await service.deleteGoal(goal);
    await _load();
  }
}

final settingsServiceProvider = Provider<SettingsService>((ref) {
  final db = ref.watch(appDatabaseV2Provider);
  return SettingsService(db.globalDao);
});

final modulePlanProvider = StateNotifierProvider.family<ModulePlanNotifier, ModulePlanState, AppModule>((ref, module) {
  final service = ref.watch(settingsServiceProvider);
  return ModulePlanNotifier(service, module);
});
