import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/snapshot_models.dart';

class HiveSnapshotStore {
  static const String _boxName = 'lifeos_snapshots'; // Updated per requirement

  Box<String> get _box => Hive.box<String>(_boxName);

  Future<void> init() async {
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox<String>(_boxName);
    }
  }

  Future<void> saveSnapshot(String dayId, DailySnapshot snapshot) async {
    await _box.put(dayId, jsonEncode(snapshot.toJson()));
  }

  DailySnapshot? getSnapshot(String dayId) {
    final jsonStr = _box.get(dayId);
    if (jsonStr == null) return null;
    return DailySnapshot.fromJson(jsonDecode(jsonStr));
  }
  
  Stream<DailySnapshot?> watchSnapshot(String dayId) {
    return _box.watch(key: dayId).map((event) {
        final jsonStr = event.value as String?;
        if (jsonStr == null) return null;
        return DailySnapshot.fromJson(jsonDecode(jsonStr));
    });
  }
}
