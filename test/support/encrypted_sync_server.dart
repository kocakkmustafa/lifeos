/// The two numbers the server gives an `encrypted_sync_records` row (migration
/// 20261223120000), for tests that play the server.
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
