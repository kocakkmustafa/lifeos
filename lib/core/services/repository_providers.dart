import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/tracker_entries_repository.dart';
import 'package:lifeos/core/services/trackers_repository.dart';

final trackersRepositoryProvider = Provider<TrackersRepository>((ref) {
  return kE2E ? FakeTrackersRepository() : TrackersRepository();
});

final trackerEntriesRepositoryProvider =
    Provider<TrackerEntriesRepository>((ref) {
  return kE2E ? FakeTrackerEntriesRepository() : TrackerEntriesRepository();
});

class FakeTrackersRepository extends TrackersRepository {
  final List<Tracker> _items = [];

  @override
  Future<List<Tracker>> fetchTrackers() async => _items;

  @override
  Future<Tracker> createTracker({
    required String title,
    required String icon,
    required String colorHex,
    required int sortOrder,
    required TrackerValueType valueType,
    required String unit,
    double? scaleMin,
    double? scaleMax,
  }) async {
    final tracker = Tracker(
      id: 'fake_${_items.length}',
      title: title,
      icon: icon,
      colorHex: colorHex,
      sortOrder: sortOrder,
      isArchived: false,
      pinnedRank: null,
      valueType: valueType,
      unit: unit,
      scaleMin: scaleMin,
      scaleMax: scaleMax,
      deviceId: null,
      createdAtEpochMs: DateTime.now().millisecondsSinceEpoch,
      updatedAtEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    _items.add(tracker);
    return tracker;
  }
}

class FakeTrackerEntriesRepository extends TrackerEntriesRepository {
  final List<TrackerEntry> _entries = [];

  @override
  Future<List<TrackerEntry>> fetchEntries(
    String trackerId, {
    DateTime? from,
    DateTime? to,
    int? limit,
  }) async {
    return _entries.where((e) => e.trackerId == trackerId).toList();
  }

  @override
  Future<TrackerEntry> addEntry({
    required String trackerId,
    required DateTime occurredAt,
    double? valueNum,
    bool? valueBool,
    String? valueText,
    String? note,
    Map<String, dynamic>? meta,
  }) async {
    final entry = TrackerEntry(
      id: 'fake_${_entries.length}',
      trackerId: trackerId,
      occurredAt: occurredAt,
      entryDate: DateTime(occurredAt.year, occurredAt.month, occurredAt.day),
      valueNum: valueNum,
      valueBool: valueBool,
      valueText: valueText,
      note: note,
      meta: meta,
      createdAtEpochMs: DateTime.now().millisecondsSinceEpoch,
      updatedAtEpochMs: DateTime.now().millisecondsSinceEpoch,
      deviceId: null,
      isDeleted: false,
    );
    _entries.add(entry);
    return entry;
  }
}
