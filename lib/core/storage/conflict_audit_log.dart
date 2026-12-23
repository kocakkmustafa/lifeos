import 'dart:convert';

/// [kept], newest first, with [audit] added.
///
/// The same two versions of an entry are kept once: a copy that is pulled
/// again would otherwise push out versions that exist nowhere else. When the
/// list is full, audits that nobody has to look at go first.
List<Map<String, dynamic>> addConflictAudit(
  List<Map<String, dynamic>> kept,
  Map<String, dynamic> audit, {
  required int max,
}) {
  Set<String> versions(Map<String, dynamic> a) => {
    jsonEncode(a['localSnapshot'], toEncodable: (value) => '$value'),
    jsonEncode(a['remoteSnapshot'], toEncodable: (value) => '$value'),
  };
  final added = versions(audit);
  for (final a in kept) {
    if (a['entityId'] == audit['entityId'] && versions(a).containsAll(added)) {
      return kept;
    }
  }
  final all = [audit, ...kept];
  while (all.length > max) {
    final spare = all.lastIndexWhere((a) => a['needsReview'] != true);
    all.removeAt(spare >= 0 ? spare : all.length - 1);
  }
  return all;
}
