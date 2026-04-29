// ignore_for_file: unreachable_switch_default
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/supabase_dtos.dart';

/// Exception thrown when attempting to create a tracker with a duplicate title
class DuplicateTrackerException implements Exception {
  final String title;

  DuplicateTrackerException(this.title);

  @override
  String toString() => 'A tracker with the title "$title" already exists';
}

class TrackersRepository {
  TrackersRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  String? get _userId => _client.auth.currentUser?.id;

  Future<List<Tracker>> listTrackers() async {
    final userId = _userId;
    if (userId == null) return [];
    final rows = await _client
        .from('trackers')
        .select()
        .eq('user_id', userId)
        .order('sort_order');
    return rows.map<Tracker>((r) => TrackerDto.fromRow(r).toLocal()).toList();
  }

  Future<List<Tracker>> fetchTrackers() async => listTrackers();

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
    final userId = _userId;
    if (userId == null) {
      throw StateError('No authenticated user');
    }

    // Check for duplicate title (case-insensitive, trimmed)
    final existing = await listTrackers();
    final normalizedTitle = title.trim().toLowerCase();
    final duplicate = existing.any(
      (t) => t.title.trim().toLowerCase() == normalizedTitle && !t.isArchived,
    );
    if (duplicate) {
      throw DuplicateTrackerException(title);
    }

    final now = DateTime.now().millisecondsSinceEpoch;
    final local = Tracker(
      id: const Uuid().v4(),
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
      createdAtEpochMs: now,
      updatedAtEpochMs: now,
    );
    final row = TrackerDto.toRow(userId: userId, deviceId: '', local: local);
    final inserted =
        await _client.from('trackers').insert(row).select().single();
    return TrackerDto.fromRow(inserted).toLocal();
  }

  Future<void> updateTracker({
    required String trackerId,
    String? title,
    String? icon,
    String? colorHex,
    int? sortOrder,
    TrackerValueType? valueType,
    String? unit,
    double? scaleMin,
    double? scaleMax,
  }) async {
    final update = <String, dynamic>{
      if (title != null) 'title': title,
      if (icon != null) 'icon': icon,
      if (colorHex != null) 'color': colorHex,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (valueType != null) 'value_type': _valueTypeToDb(valueType),
      if (unit != null) 'unit': unit,
      if (scaleMin != null) 'scale_min': scaleMin,
      if (scaleMax != null) 'scale_max': scaleMax,
    };
    if (update.isEmpty) return;
    await _client.from('trackers').update(update).eq('id', trackerId);
  }

  Future<void> archiveTracker(String trackerId, bool isArchived) async {
    await setArchived(trackerId, isArchived);
  }

  Future<void> reorderTrackers(
    List<({String trackerId, int sortOrder})> orders,
  ) async {
    for (final item in orders) {
      await updateSortOrder(item.trackerId, item.sortOrder);
    }
  }

  Future<void> upsertTracker(Tracker tracker) async {
    final userId = _userId;
    if (userId == null) return;
    final row = TrackerDto.toRow(
      userId: userId,
      deviceId: tracker.deviceId ?? '',
      local: tracker,
    );
    await _client.from('trackers').upsert(row, onConflict: 'id');
  }

  Future<void> updateSortOrder(String id, int sortOrder) async {
    await _client
        .from('trackers')
        .update({'sort_order': sortOrder}).eq('id', id);
  }

  Future<void> setArchived(String id, bool archived) async {
    await _client
        .from('trackers')
        .update({'is_archived': archived}).eq('id', id);
  }
}

String _valueTypeToDb(TrackerValueType type) {
  switch (type) {
    case TrackerValueType.boolean:
      return 'boolean';
    case TrackerValueType.text:
      return 'text';
    case TrackerValueType.scale:
      return 'scale';
    case TrackerValueType.numeric:
    default:
      return 'number';
  }
}
