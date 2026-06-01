import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifeos/domain/models/global/tracker_definition.dart';

part 'tracker_entry.freezed.dart';
part 'tracker_entry.g.dart';

@freezed
abstract class TrackerEntry with _$TrackerEntry {
  const factory TrackerEntry({
    required String id,
    required DateTime entryAt,
    required AppModule module,
    required String trackerKey,
    double? valueNum,
    int? valueInt,
    bool? valueBool,
    String? valueText,
    @Default('manual') String source,
    String? note,
  }) = _TrackerEntry;

  factory TrackerEntry.fromJson(Map<String, dynamic> json) =>
      _$TrackerEntryFromJson(json);
}
