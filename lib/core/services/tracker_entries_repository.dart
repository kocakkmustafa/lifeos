import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/supabase_dtos.dart';

class TrackerEntriesRepository {
  TrackerEntriesRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  String? get _userId => _client.auth.currentUser?.id;

  Future<List<TrackerEntry>> fetchEntries(
    String trackerId, {
    DateTime? from,
    DateTime? to,
    int? limit,
  }) async {
    final userId = _userId;
    if (userId == null) return [];
    dynamic query = _client
        .from('tracker_entries')
        .select()
        .eq('user_id', userId)
        .eq('tracker_id', trackerId);
    if (from != null) {
      query = query.gte('occurred_at', from.toIso8601String());
    }
    if (to != null) {
      query = query.lte('occurred_at', to.toIso8601String());
    }
    if (limit != null) {
      query = query.limit(limit);
    }
    final rows = await query.order('occurred_at', ascending: false);
    return rows
        .map<TrackerEntry>((r) => TrackerEntryDto.fromRow(r).toLocal())
        .toList();
  }

  Future<TrackerEntry> addEntry({
    required String trackerId,
    required DateTime occurredAt,
    double? valueNum,
    bool? valueBool,
    String? valueText,
    String? note,
    Map<String, dynamic>? meta,
  }) async {
    final userId = _userId;
    if (userId == null) {
      throw StateError('No authenticated user');
    }
    final entry = TrackerEntry(
      id: const Uuid().v4(),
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
    final row =
        TrackerEntryDto.toRow(userId: userId, deviceId: '', local: entry);
    final inserted =
        await _client.from('tracker_entries').insert(row).select().single();
    return TrackerEntryDto.fromRow(inserted).toLocal();
  }

  Future<List<TrackerEntry>> listEntries({
    required String trackerId,
    required DateTime start,
    required DateTime end,
  }) async {
    final userId = _userId;
    if (userId == null) return [];
    final rows = await _client
        .from('tracker_entries')
        .select()
        .eq('user_id', userId)
        .eq('tracker_id', trackerId)
        .gte('occurred_at', start.toIso8601String())
        .lte('occurred_at', end.toIso8601String())
        .order('occurred_at', ascending: false);
    return rows
        .map<TrackerEntry>((r) => TrackerEntryDto.fromRow(r).toLocal())
        .toList();
  }

  Future<void> updateEntry({
    required String entryId,
    DateTime? occurredAt,
    double? valueNum,
    bool? valueBool,
    String? valueText,
    String? note,
    Map<String, dynamic>? meta,
  }) async {
    final update = <String, dynamic>{
      if (occurredAt != null) 'occurred_at': occurredAt.toIso8601String(),
      if (valueNum != null) 'value_num': valueNum,
      if (valueBool != null) 'value_bool': valueBool,
      if (valueText != null) 'value_text': valueText,
      if (note != null) 'note': note,
      if (meta != null) 'meta': meta,
    };
    if (update.isEmpty) return;
    await _client.from('tracker_entries').update(update).eq('id', entryId);
  }

  Future<void> updateEntryFields({
    required String entryId,
    DateTime? occurredAt,
    double? valueNum,
    bool? valueBool,
    String? valueText,
    String? note,
    Map<String, dynamic>? meta,
  }) async {
    await updateEntry(
      entryId: entryId,
      occurredAt: occurredAt,
      valueNum: valueNum,
      valueBool: valueBool,
      valueText: valueText,
      note: note,
      meta: meta,
    );
  }

  Future<void> deleteEntry(String entryId) async {
    await _client.from('tracker_entries').delete().eq('id', entryId);
  }
}
