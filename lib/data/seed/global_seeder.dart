import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:lifeos/data/db/app_database.dart';
import 'package:lifeos/domain/models/global/tracker_definition.dart';

class GlobalSeeder {
  final AppDatabase db;
  final uuid = const Uuid();

  GlobalSeeder(this.db);

  Future<void> seedIfEmpty() async {
    final definitions = await db.globalDao.getAllTrackerDefinitions();
    if (definitions.isNotEmpty) return;

    // 1. Seed Tracker Definitions
    final defs = [
      // Health
      _def('workout_done', AppModule.health, TrackerType.boolean,
          Aggregation.last),
      _def('cardio_min', AppModule.health, TrackerType.number, Aggregation.sum,
          unit: 'min'),
      _def('stretch_min', AppModule.health, TrackerType.number, Aggregation.sum,
          unit: 'min'),
      _def('diet_kcal', AppModule.health, TrackerType.number, Aggregation.sum,
          unit: 'kcal'),
      _def('water_ml', AppModule.health, TrackerType.number, Aggregation.sum,
          unit: 'ml'),
      _def('sleep_h', AppModule.health, TrackerType.number, Aggregation.last,
          unit: 'h'),
      _def('stress_1_5', AppModule.health, TrackerType.scale, Aggregation.avg,
          min: 1, max: 5, step: 1),
      _def('supplements_taken', AppModule.health, TrackerType.checklist,
          Aggregation.sum),

      // Finance
      _def('income_try', AppModule.finance, TrackerType.number, Aggregation.sum,
          unit: 'try'),
      _def(
          'expense_try', AppModule.finance, TrackerType.number, Aggregation.sum,
          unit: 'try'),
      _def(
          'savings_try', AppModule.finance, TrackerType.number, Aggregation.sum,
          unit: 'try'),
      _def('portfolio_value_try', AppModule.finance, TrackerType.number,
          Aggregation.last,
          unit: 'try'),
    ];

    for (var d in defs) {
      await db.globalDao.insertTrackerDefinition(d);
    }

    // 2. Seed Routine Templates
    final routines = [
      // Health
      _routine('Workout', AppModule.health),
      _routine('Cardio', AppModule.health),
      _routine('Stretch', AppModule.health),
      _routine('Diet', AppModule.health),
      _routine('Hydration', AppModule.health),
      _routine('Sleep', AppModule.health),
      _routine('Stress', AppModule.health),
      _routine('Meds&Supps', AppModule.health),

      // Finance
      _routine('Income', AppModule.finance),
      _routine('Expense', AppModule.finance),
      _routine('Savings', AppModule.finance),
      _routine('Portfolio', AppModule.finance),
    ];

    for (var r in routines) {
      await db.globalDao.insertRoutineTemplate(r);
    }

    // 3. Create Default Links
    Future<void> link(String routineTitle, String trackerKey) async {
      final rId =
          routines.firstWhere((r) => r.title.value == routineTitle).id.value;
      final tId = defs.firstWhere((d) => d.key.value == trackerKey).id.value;

      await db.globalDao
          .insertRoutineTrackerLink(RoutineTrackerLinksCompanion.insert(
        id: Value(uuid.v4()),
        routineId: rId,
        trackerDefinitionId: tId,
      ));
    }

    await link('Workout', 'workout_done');
    await link('Cardio', 'cardio_min');
    await link('Stretch', 'stretch_min');
    await link('Diet', 'diet_kcal');
    await link('Hydration', 'water_ml');
    await link('Sleep', 'sleep_h');
    await link('Stress', 'stress_1_5');
    await link('Meds&Supps', 'supplements_taken');

    await link('Income', 'income_try');
    await link('Expense', 'expense_try');
    await link('Savings', 'savings_try');
    await link('Portfolio', 'portfolio_value_try');
  }

  TrackerDefinitionsCompanion _def(
      String key, AppModule module, TrackerType type, Aggregation aggregation,
      {String? unit, double? min, double? max, double? step}) {
    return TrackerDefinitionsCompanion.insert(
      id: Value(uuid.v4()),
      key: key,
      module: module.name,
      type: type.name,
      aggregation: aggregation.name,
      unit: Value(unit),
      min: Value(min),
      max: Value(max),
      step: Value(step),
    );
  }

  RoutineTemplatesCompanion _routine(String title, AppModule module) {
    return RoutineTemplatesCompanion.insert(
      id: Value(uuid.v4()),
      module: module.name,
      title: title,
    );
  }
}
