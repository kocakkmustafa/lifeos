import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/database_provider.dart';
import '../../../domain/models/global/tracker_definition.dart';
import '../../../data/dao/global_dao.dart';
import 'models/today_builder_models.dart';

class TodayBuilderService {
  final GlobalDao dao;

  TodayBuilderService(this.dao);

  Future<List<TodayModuleSection>> buildTodaySections(DateTime date) async {
    final isoWeekday = date.weekday; // 1 = Mon, 7 = Sun
    final dayMask = 1 << (isoWeekday - 1);

    // Get active schedules
    final activeSchedules = await dao.getActiveSchedulesForDay(dayMask);
    final activeTemplateIds = activeSchedules.map((s) => s.routineId).toSet();

    if (activeTemplateIds.isEmpty) return [];

    final allTemplates = await dao.getAllRoutineTemplates();
    final allLinks = await dao.getAllRoutineTrackerLinks();
    final allDefs = await dao.getAllTrackerDefinitions();

    final activeTemplates = allTemplates.where((t) => activeTemplateIds.contains(t.id)).toList();
    
    final sections = <AppModule, List<TodayRoutineItem>>{};

    for (var template in activeTemplates) {
      final module = AppModule.values.firstWhere(
        (m) => m.name == template.module, 
        orElse: () => AppModule.life,
      );
      
      final links = allLinks.where((l) => l.routineId == template.id).toList();
      final trackers = <TodayTrackerItem>[];
      
      for (var link in links) {
        final defIterable = allDefs.where((d) => d.id == link.trackerDefinitionId);
        if (defIterable.isNotEmpty) {
          trackers.add(TodayTrackerItem(definition: defIterable.first, targetValue: link.targetValue));
        }
      }
      
      final item = TodayRoutineItem(template: template, trackers: trackers);
      sections.putIfAbsent(module, () => []).add(item);
    }

    return sections.entries
      .map((e) => TodayModuleSection(module: e.key, routines: e.value))
      .toList();
  }
}

final todayBuilderServiceProvider = Provider<TodayBuilderService>((ref) {
  final db = ref.watch(dataAppDatabaseProvider);
  return TodayBuilderService(db.globalDao);
});
