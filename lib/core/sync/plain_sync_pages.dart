import 'package:supabase_flutter/supabase_flutter.dart';

/// Every row of [userId] in one of the old plain tables, page by page.
Stream<Map<String, dynamic>> plainSyncPages(
  SupabaseClient client,
  String table,
  String userId,
  void Function() checkCurrent, {
  String columns = '*',
}) async* {
  String? afterId;
  for (var page = 0; page < 1000; page++) {
    checkCurrent();
    var query = client.from(table).select(columns).eq('user_id', userId);
    if (afterId != null) query = query.gt('id', afterId);
    final rows = await query
        .order('id', ascending: true)
        .limit(200)
        .timeout(const Duration(seconds: 15));
    checkCurrent();
    if (rows.isEmpty) return;
    for (final raw in rows) {
      checkCurrent();
      final row = Map<String, dynamic>.from(raw);
      final id = row['id'];
      if (id is! String ||
          id.isEmpty ||
          (afterId != null && id.compareTo(afterId) <= 0) ||
          row['user_id'] != userId) {
        throw StateError('Invalid sync page ordering or owner');
      }
      afterId = id;
      yield row;
    }
    // A server may enforce a cap below 200. A short page is not completion;
    // only an empty page after the last observed key proves this pass ended.
    // Inserts behind the key are found by the next full reconciliation.
  }
  throw StateError('Sync page budget exhausted before completion');
}

/// The ids of all rows of [userId] in the plain tables of records.
Future<Set<String>> plainSyncIds(
  SupabaseClient client,
  String userId,
  void Function() checkCurrent,
) async => {
  for (final table in const ['trackers', 'tracker_entries'])
    await for (final row in plainSyncPages(
      client,
      table,
      userId,
      checkCurrent,
      columns: 'id, user_id',
    ))
      row['id'] as String,
};
