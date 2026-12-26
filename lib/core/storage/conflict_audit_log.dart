/// L2-126, L2-132: the versions that lost against another device, kept
/// readable on this device. Encrypted box, never sent; it is only copied to a
/// new phone together with everything else.
///
/// One key per record, so that keeping one more writes only that one: after a
/// long time without a network a single pull can bring hundreds. Older app
/// versions kept one list under [_oldListKey]; it is split on the first write.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:hive_ce/hive.dart';

import 'package:lifeos/domain/write_gate/write_rules.dart' show kUndoLimitMs;

final class ConflictAuditLog {
  const ConflictAuditLog(this._box, {this.toReview = 1000, this.others = 500});

  final Box<dynamic> _box;

  /// The room per account: records with a version somebody should look at (or
  /// has looked at), and all others. A full room of the one kind never pushes
  /// out the other; of the first kind those already seen go first.
  final int toReview;
  final int others;

  static const String _oldListKey = 'audits';
  static const String _prefix = 'a:';
  static const String _droppedPrefix = 'dropped:';

  /// Set by [add]: when the record was kept (ms).
  static const String keptAt = 'keptAtEpochMs';

  /// Set by [markSeen]: when the person looked at it (ms).
  static const String seenAt = 'seenAtEpochMs';

  /// Whether somebody still has to look at [audit].
  static bool isOpen(Map<String, dynamic> audit) =>
      audit['needsReview'] == true && audit[seenAt] is! int;

  /// Keeps [audit] and gives true; false when the same two versions of the
  /// record are already kept: a copy that is pulled again would otherwise push
  /// out versions that exist nowhere else.
  ///
  /// The record is on the disk when this returns; it throws when it could not
  /// be kept. A record goes [kUndoLimitMs] after it was seen; one that nobody
  /// was shown goes only when its room is full, the oldest first, and an open
  /// one is counted in [droppedOpen]. "Oldest" is the order of keeping: a clock
  /// that was set back does not make the newest record the oldest.
  Future<bool> add(Map<String, dynamic> audit, {required int now}) async {
    await _splitOldList();
    final scope = audit['scope'];
    final added = _versions(audit);
    final kept = _entries();
    for (final (key, a) in kept) {
      if (a['entityId'] == audit['entityId'] &&
          a['scope'] == scope &&
          _versions(a).containsAll(added)) {
        // Now somebody should look at them after all.
        if (audit['needsReview'] == true && a['needsReview'] != true) {
          await _box.put(key, {...a, 'needsReview': true, keptAt: now});
          await _box.flush();
        }
        return false;
      }
    }
    var at = now;
    for (final (_, a) in kept) {
      if (a[keptAt] case final int before when before >= at) at = before + 1;
    }
    final row = {...audit, keptAt: at};
    // First the new one, then the room: a stop in between loses nothing.
    await _box.put('$_prefix${audit['id']}', row);
    final drop = <Object>[
      for (final (key, a) in kept)
        if (_isOver(a, now)) key,
    ];
    final review = row['needsReview'] == true;
    final same = [
      for (final e in kept)
        if (e.$2['scope'] == scope &&
            (e.$2['needsReview'] == true) == review &&
            !drop.contains(e.$1))
          e,
    ];
    final room = review ? toReview : others;
    if (same.length >= room) {
      final over = [
        ...same.where((e) => isOpen(e.$2)),
        ...same.where((e) => !isOpen(e.$2)),
      ].sublist(room - 1);
      drop.addAll(over.map((e) => e.$1));
      final unseen = over.where((e) => isOpen(e.$2)).length;
      if (unseen > 0) {
        final counter = '$_droppedPrefix$scope';
        await _box.put(counter, droppedOpen(scope) + unseen);
      }
    }
    if (drop.isNotEmpty) await _box.deleteAll(drop);
    await _box.flush();
    return true;
  }

  /// What was seen long enough ago also goes without a new record coming.
  Future<void> removeExpired({required int now}) =>
      removeWhere((a) => _isOver(a, now));

  /// Without an account (older app versions) it can be shown to nobody: nobody
  /// knows whose it is.
  static bool _isOver(Map<String, dynamic> a, int now) =>
      (a[seenAt] is int || a['scope'] == null) &&
      now - _since(a) > kUndoLimitMs;

  /// The same when the box opens; a fault here does not hold up the start.
  Future<void> removeExpiredAtStart() async {
    try {
      await removeExpired(now: DateTime.now().millisecondsSinceEpoch);
    } catch (error) {
      debugPrint('Conflict records not cleared: ${error.runtimeType}');
    }
  }

  /// For the end of an account while the box is closed: throws when a file of
  /// it is on the disk (`.hivec`: left by a compaction that broke off), because
  /// its versions could not be removed then.
  static void _checkNoFile(String? directory) {
    for (final end in ['hive', 'hivec']) {
      if (File('$directory/conflict_audits.$end').existsSync()) {
        throw StateError('Conflict records could not be reached');
      }
    }
  }

  /// Removes the records of [scope]; [log] is null while the box is closed.
  static Future<int> forget(
    ConflictAuditLog? log,
    String scope,
    String? directory,
  ) async {
    if (log == null) _checkNoFile(directory);
    return await log?.forgetAccount(scope) ?? 0;
  }

  /// All records, newest first.
  List<Map<String, dynamic>> read() => [for (final (_, a) in _entries()) a];

  /// How many open records of [scope] went because the room was full.
  int droppedOpen(Object? scope) {
    final count = _box.get('$_droppedPrefix$scope');
    return count is int ? count : 0;
  }

  /// The person of [scope] looked at the records [ids].
  Future<void> markSeen(
    Set<String> ids, {
    required String scope,
    required int now,
  }) async {
    await _splitOldList();
    await _box.putAll({
      for (final (key, a) in _entries())
        if (a['scope'] == scope && ids.contains(a['id']) && isOpen(a))
          key: {...a, seenAt: now},
    });
  }

  /// Everything of the account [scope], and what older app versions kept
  /// without an account: it may be of this one. Gives how many records went.
  Future<int> forgetAccount(String scope) async {
    bool own(Map<String, dynamic> a) =>
        a['scope'] == scope || a['scope'] == null;
    final count = _entries().where((e) => own(e.$2)).length;
    await removeWhere(own);
    await _box.delete('$_droppedPrefix$scope');
    await _box.flush();
    return count;
  }

  /// Removes every record that [test] names, also from the old list, and its
  /// bytes from the file: deleted rows stay in it until it is written anew.
  Future<void> removeWhere(bool Function(Map<String, dynamic>) test) async {
    if (!_entries().any((e) => test(e.$2))) return;
    await _splitOldList();
    await _box.deleteAll([
      for (final (key, a) in _entries())
        if (test(a)) key,
    ]);
    await _box.compact();
  }

  /// Newest first; the records of the old list are the oldest.
  List<(Object, Map<String, dynamic>)> _entries() {
    final own = [
      for (final key in _box.keys)
        if (key is String && key.startsWith(_prefix))
          if (_box.get(key) case final Map<dynamic, dynamic> a)
            (key as Object, Map<String, dynamic>.from(a)),
    ];
    own.sort((a, b) {
      final byTime = _since(b.$2).compareTo(_since(a.$2));
      return byTime != 0 ? byTime : '${a.$1}'.compareTo('${b.$1}');
    });
    return [
      ...own,
      for (final (i, a) in _oldList().indexed) ('$_oldListKey$i', a),
    ];
  }

  List<Map<String, dynamic>> _oldList() => [
    if (_box.get(_oldListKey) case final List<dynamic> list)
      for (final a in list)
        if (a is Map) Map<String, dynamic>.from(a),
  ];

  Future<void> _splitOldList() async {
    if (!_box.containsKey(_oldListKey)) return;
    final old = _oldList();
    // The place in the list names a record without an id, so that a stop
    // between the two writes leaves no second copy.
    await _box.putAll({
      for (final (i, a) in old.indexed)
        '$_prefix${a['id'] ?? 'old$i'}': {...a, keptAt: _since(a)},
    });
    await _box.delete(_oldListKey);
  }

  static int _since(Map<String, dynamic> a) {
    final at = a[seenAt] ?? a[keptAt];
    if (at is int) return at;
    final text = a['detectedAt'];
    final parsed = text is String ? DateTime.tryParse(text) : null;
    return parsed?.millisecondsSinceEpoch ?? 0;
  }

  static Set<String> _versions(Map<String, dynamic> a) => {
    jsonEncode(a['localSnapshot'], toEncodable: (value) => '$value'),
    jsonEncode(a['remoteSnapshot'], toEncodable: (value) => '$value'),
  };
}
