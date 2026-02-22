import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:drift/drift.dart' as drift;
import '../../../core/database/database_provider.dart';
import '../../../data/db/app_database.dart';
import '../../../domain/models/global/tracker_definition.dart';
import '../../../data/dao/global_dao.dart';

class TodayEntryService {
  final GlobalDao dao;
  final uuid = const Uuid();

  TodayEntryService(this.dao);

  Future<void> addEntry({
    required AppModule module,
    required String trackerKey,
    double? valueNum,
    int? valueInt,
    bool? valueBool,
    String? valueText,
    String? note,
  }) async {
    await dao.insertTrackerEntry(TrackerEntriesCompanion.insert(
      id: drift.Value(uuid.v4()),
      entryAt: DateTime.now(),
      module: module.name,
      trackerKey: trackerKey,
      valueNum: drift.Value(valueNum),
      valueInt: drift.Value(valueInt),
      valueBool: drift.Value(valueBool),
      valueText: drift.Value(valueText),
      note: drift.Value(note),
    ));
  }

  Future<double?> getTodayProgressNum(String trackerKey, Aggregation agg) async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final entries = await (dao.select(dao.db.trackerEntries)
      ..where((e) => e.trackerKey.equals(trackerKey) & 
                     e.entryAt.isBiggerOrEqualValue(startOfDay) &
                     e.entryAt.isSmallerThanValue(endOfDay)))
      .get();
      
    if (entries.isEmpty) return null;

    final nums = entries.map((e) => e.valueNum).whereType<double>().toList();
    if (nums.isEmpty) return null;

    switch (agg) {
      case Aggregation.sum:
        return nums.fold<double>(0.0, (p, c) => p + c);
      case Aggregation.last:
        return nums.last; // Relies on db sort order, might need explicitly sorting by entryAt
      case Aggregation.avg:
        return nums.fold<double>(0.0, (p, c) => p + c) / nums.length;
      case Aggregation.max:
        return nums.reduce((a, b) => a > b ? a : b);
      case Aggregation.min:
        return nums.reduce((a, b) => a < b ? a : b);
    }
  }
}

final todayEntryServiceProvider = Provider<TodayEntryService>((ref) {
  final db = ref.watch(dataAppDatabaseProvider);
  return TodayEntryService(db.globalDao);
});
