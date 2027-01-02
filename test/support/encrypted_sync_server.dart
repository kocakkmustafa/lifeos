import 'dart:convert';

import 'package:http/http.dart' as http;

/// The rows of [request] when it is one write of many new rows, else null.
/// Rows the server has are left alone only when the request says so.
List<Map<String, dynamic>>? newRowsOf(http.Request request) {
  if (request.method != 'POST') return null;
  final body = jsonDecode(request.body);
  if (body is! List) return null;
  final prefer = '${request.headers['Prefer'] ?? request.headers['prefer']}';
  if (request.url.queryParameters['on_conflict'] != 'user_id,id' ||
      !prefer.contains('resolution=ignore-duplicates') ||
      !prefer.contains('return=representation')) {
    throw StateError('a write of many rows that is not one of new rows');
  }
  return [for (final row in body) Map<String, dynamic>.from(row as Map)];
}

/// Stores [rows] as the server does: whole or not at all, a row it has stays.
/// [put] stores one row, [refuse] says why it may not.
({List<Map<String, dynamic>> stored, http.Response? refusal}) storeNewRows(
  List<Map<String, dynamic>> rows, {
  required Map<String, Map<String, dynamic>> into,
  required void Function(Map<String, dynamic> row) put,
  http.Response? Function(Map<String, dynamic> row)? refuse,
}) {
  final before = Map.of(into);
  final stored = <Map<String, dynamic>>[];
  for (final row in rows) {
    final has = into.containsKey(row['id']);
    if (refuse?.call(row) case final no? when !has) {
      into
        ..clear()
        ..addAll(before);
      return (stored: const [], refusal: no);
    }
    if (has) continue;
    put(row);
    final change = into[row['id']]?['change_seq'];
    stored.add({'id': row['id'], 'change_seq': ?change});
  }
  return (stored: stored, refusal: null);
}

/// The two numbers the server gives an `encrypted_sync_records` row (migration
/// 20261223160000), for tests that play the server.
class SyncServerNumbers {
  int _change = 0;

  /// [row] as the server stores it over [before].
  Map<String, dynamic> stored(
    Map<String, dynamic> row, {
    Map<String, dynamic>? before,
  }) => {
    ...row,
    'revision': before == null ? 1 : (before['revision'] as int) + 1,
    'change_seq': ++_change,
  };

  /// A replacement must name the version after the stored one.
  bool accepts(Map<String, dynamic> before, Map<String, dynamic> replacement) =>
      replacement['revision'] == (before['revision'] as int) + 1;
}

/// Rows of a fixed server answer, numbered in their order.
List<Map<String, dynamic>> numbered(List<Map<String, dynamic>> rows) => [
  for (final (index, row) in rows.indexed)
    {'revision': 1, 'change_seq': index + 1, ...row},
];

/// What a reader that stands at `change_seq=gt.N` gets of [rows].
List<Map<String, dynamic>> afterChange(
  List<Map<String, dynamic>> rows,
  Map<String, String> query,
) {
  final filter = query['change_seq'];
  if (filter == null) return rows;
  final after = int.parse(filter.substring('gt.'.length));
  return [
    for (final row in rows)
      if ((row['change_seq'] as int) > after) row,
  ];
}
