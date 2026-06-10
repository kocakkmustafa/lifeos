import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifeos/domain/models/global/tracker_definition.dart';
import 'package:lifeos/data/db/app_database.dart';

part 'today_builder_models.freezed.dart';

@freezed
abstract class TodayRoutineItem with _$TodayRoutineItem {
  const factory TodayRoutineItem({
    required RoutineTemplateRow template,
    required List<TodayTrackerItem> trackers,
  }) = _TodayRoutineItem;
}

@freezed
abstract class TodayTrackerItem with _$TodayTrackerItem {
  const factory TodayTrackerItem({
    required TrackerDefinitionRow definition,
    double? targetValue,
  }) = _TodayTrackerItem;
}

@freezed
abstract class TodayModuleSection with _$TodayModuleSection {
  const factory TodayModuleSection({
    required AppModule module,
    required List<TodayRoutineItem> routines,
  }) = _TodayModuleSection;
}
