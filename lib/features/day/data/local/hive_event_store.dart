import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/event.dart';

class HiveEventStore {
  static const String _boxName = 'lifeos_events'; // Updated per requirement

  Box<String> get _box => Hive.box<String>(_boxName);

  Future<void> init() async {
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox<String>(_boxName);
    }
  }

  Future<void> saveEvent(DayEvent event) async {
    await _box.put(event.id, jsonEncode(event.toJson()));
  }

  List<DayEvent> getEventsForDay(String dayId) {
    return _box.values
        .map((jsonStr) => DayEvent.fromJson(jsonDecode(jsonStr)))
        .where((e) => e.dayId == dayId)
        .toList();
  }
  
  Stream<List<DayEvent>> watchDayEvents(String dayId) {
    return _box.watch().map((event) {
      // Re-query all events for the day when any event changes
      // This is inefficient but simple for Hive. 
      // Optimized way: check if event.value affects this dayId.
      return getEventsForDay(dayId);
    });
  }

  List<DayEvent> getUnsyncedEvents() {
    return _box.values
        .map((jsonStr) => DayEvent.fromJson(jsonDecode(jsonStr)))
        .where((e) => e.serverTs == null)
        .toList();
  }

  Future<void> markSynced(String eventId, {DateTime? serverTs}) async {
    final jsonStr = _box.get(eventId);
    if (jsonStr != null) {
      final event = DayEvent.fromJson(jsonDecode(jsonStr));
      // Re-create event with serverTs
      final newEvent = DayEvent(
        id: event.id,
        dayId: event.dayId,
        module: event.module,
        entity: event.entity,
        action: event.action,
        payload: event.payload,
        source: event.source,
        clientTs: event.clientTs,
        serverTs: serverTs ?? DateTime.now(),
        isDeleted: event.isDeleted,
        version: event.version,
      );
      await _box.put(eventId, jsonEncode(newEvent.toJson()));
    }
  }
  
  Future<void> deleteEvent(String eventId) async {
      await _box.delete(eventId);
  }
}
