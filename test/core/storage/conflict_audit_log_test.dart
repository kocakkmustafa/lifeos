import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/storage/conflict_audit_log.dart';
import 'package:lifeos/domain/write_gate/write_rules.dart';

var _n = 0;

Map<String, dynamic> audit(
  String mine,
  String theirs, {
  bool review = false,
  String scope = 'u1',
}) => {
  'id': 'a${_n++}',
  'scope': scope,
  'entityId': 'e1',
  'localSnapshot': {'updatedAtEpochMs': 1, 'note': mine},
  'remoteSnapshot': {'updatedAtEpochMs': 2, 'note': theirs},
  'needsReview': review,
};

void main() {
  late Directory directory;
  late Box<dynamic> box;
  late ConflictAuditLog log;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('conflict_audits_');
    Hive.init(directory.path);
    box = await Hive.openBox<dynamic>('conflict_audits');
    log = ConflictAuditLog(box, toReview: 3, others: 3);
  });
  tearDown(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });

  List<Object?> notes() => [
    for (final a in log.read()) (a['localSnapshot'] as Map)['note'],
  ];

  test(
    'the same two versions are kept once, whichever side they are on',
    () async {
      final first = audit('a', 'b', review: true);
      expect(await log.add(first, now: 1), isTrue);
      final swapped = {
        ...audit('a', 'b'),
        'localSnapshot': first['remoteSnapshot'],
        'remoteSnapshot': first['localSnapshot'],
      };
      expect(await log.add(audit('a', 'b'), now: 2), isFalse);
      expect(await log.add(swapped, now: 3), isFalse);
      expect(log.read(), hasLength(1));
    },
  );

  test('a value that JSON does not know does not lose the audit', () async {
    final odd = {
      ...audit('a', 'b'),
      'localSnapshot': {'meta': DateTime.utc(2026)},
    };
    expect(await log.add(odd, now: 1), isTrue);
    expect(await log.add({...odd, 'id': 'again'}, now: 1), isFalse);
  });

  test('another version, time, entry or account is a new one, first in the '
      'list', () async {
    await log.add(audit('a', 'b'), now: 1);
    var now = 2;
    for (final next in [
      audit('c', 'b'),
      {...audit('d', 'b'), 'entityId': 'e2'},
      audit('a', 'b', scope: 'u2'),
    ]) {
      expect(await log.add(next, now: now++), isTrue);
      expect(log.read().first['id'], next['id']);
    }
  });

  test('a full room of records to look at does not push out a new one, nor '
      'the other way round', () async {
    for (final (i, n) in ['a', 'b', 'c'].indexed) {
      await log.add(audit(n, 'x', review: true), now: i);
    }
    await log.add(audit('d', 'x'), now: 10);
    expect(notes(), ['d', 'c', 'b', 'a']);
    for (final (i, n) in ['e', 'f', 'g'].indexed) {
      await log.add(audit(n, 'x'), now: 11 + i);
    }
    expect(notes(), ['g', 'f', 'e', 'c', 'b', 'a']);
    expect(log.droppedOpen('u1'), 0);
  });

  test('when the room to look at is full, the oldest goes and is '
      'counted', () async {
    for (final (i, n) in ['a', 'b', 'c', 'd', 'e'].indexed) {
      await log.add(audit(n, 'x', review: true), now: i);
    }
    expect(notes(), ['e', 'd', 'c']);
    expect(log.droppedOpen('u1'), 2);
    expect(log.droppedOpen('u2'), 0);
  });

  test('a version that was seen is not pushed out by ordinary changes, only '
      'by ones to look at, before any of those', () async {
    final seen = audit('seen', 'x', review: true);
    await log.add(seen, now: 9);
    await log.markSeen({'${seen['id']}'}, scope: 'u1', now: 9);
    for (final (i, n) in ['a', 'b', 'c', 'd'].indexed) {
      await log.add(audit(n, 'x'), now: 10 + i);
    }
    expect(notes(), contains('seen'));
    await log.add(audit('e', 'x', review: true), now: 1);
    await log.add(audit('f', 'x', review: true), now: 2);
    expect(notes(), contains('seen'));
    await log.add(audit('g', 'x', review: true), now: 3);
    expect(notes(), isNot(contains('seen')));
    expect(notes(), containsAll(['e', 'f', 'g']));
    expect(log.droppedOpen('u1'), 0);
  });

  test('the room of one account is not used up by another', () async {
    for (final (i, n) in ['a', 'b', 'c'].indexed) {
      await log.add(audit(n, 'x', review: true, scope: 'u2'), now: i);
    }
    await log.add(audit('d', 'x', review: true), now: 9);
    expect(log.read(), hasLength(4));
  });

  test('30 days after it was seen a record goes; what nobody was shown '
      'stays', () async {
    await log.add(audit('other', 'x'), now: 0);
    final seen = audit('seen', 'x', review: true);
    await log.add(seen, now: 0);
    await log.add(audit('open', 'x', review: true), now: 0);
    await log.markSeen({'${seen['id']}'}, scope: '${seen['scope']}', now: 1000);
    await log.add(audit('n1', 'x'), now: kUndoLimitMs);
    expect(notes(), containsAll(['other', 'seen', 'open']));
    await log.add(audit('n2', 'x'), now: kUndoLimitMs + 1);
    expect(notes(), contains('seen'));
    expect(notes(), contains('other'));
    // From here on the room for the others is full.
    await log.removeExpired(now: kUndoLimitMs + 1001);
    expect(notes(), isNot(contains('seen')));
    expect(notes(), containsAll(['open', 'other']));
  });

  test('a clock that jumps ahead or is set back takes nothing that nobody was '
      'shown, and the oldest stays the oldest', () async {
    const year = 365 * 24 * 60 * 60 * 1000;
    await log.add(audit('a', 'x'), now: year);
    await log.add(audit('b', 'x', review: true), now: year);
    await log.removeExpired(now: 9 * year);
    expect(notes()..sort(), ['a', 'b']);
    for (final (i, n) in ['c', 'd', 'e'].indexed) {
      await log.add(audit(n, 'x'), now: i);
    }
    expect(notes(), containsAll(['c', 'd', 'e', 'b']));
    expect(notes(), isNot(contains('a')));
  });

  test('the list of older app versions is read, split once and loses '
      'nothing', () async {
    final noId = audit('old2', 'x')..remove('id');
    await box.put('audits', [
      {
        ...audit('old1', 'x', review: true),
        'detectedAt': DateTime.now().toIso8601String(),
      },
      noId,
    ]);
    expect(notes(), ['old1', 'old2']);
    await log.add(
      audit('new', 'x'),
      now: DateTime.now().millisecondsSinceEpoch,
    );
    expect(box.containsKey('audits'), isFalse);
    expect(notes().toSet(), {'new', 'old1', 'old2'});
  });

  test('a stop between the two writes of the split leaves no second '
      'copy', () async {
    final old = [
      audit('old1', 'x', review: true),
      audit('old2', 'x', review: true)..remove('id'),
    ];
    await box.put('audits', old);
    await log.markSeen({}, scope: 'x', now: 1);
    await box.put('audits', old);
    await log.markSeen({}, scope: 'x', now: 1);
    expect(notes()..sort(), ['old1', 'old2']);
  });

  test('records can be removed, also from the old list', () async {
    await box.put('audits', [audit('old', 'x', review: true)]);
    await log.removeWhere((a) => a['entityId'] == 'e2');
    expect(box.containsKey('audits'), isTrue, reason: 'nothing to write');
    await log.removeWhere((a) => a['entityId'] == 'e1');
    expect(log.read(), isEmpty);
  });

  test('kept once as harmless, later as one to look at: it is shown', () async {
    await log.add(audit('a', 'b'), now: 1);
    expect(await log.add(audit('a', 'b', review: true), now: 2), isFalse);
    expect(ConflictAuditLog.isOpen(log.read().single), isTrue);
  });

  test('records without an account do not stay for ever', () async {
    await log.add(audit('old', 'b', review: true)..remove('scope'), now: 1);
    await log.add(audit('new', 'b', review: true), now: kUndoLimitMs + 2);
    expect(notes(), ['new']);
  });

  test('what has been seen goes after 30 days without a new record, and what '
      'nobody has seen stays', () async {
    await log.add(audit('a', 'b', review: true), now: 1);
    await log.add(audit('c', 'd', review: true), now: 2);
    final seen = log.read().first;
    await log.markSeen({'${seen['id']}'}, scope: '${seen['scope']}', now: 10);
    await log.removeExpired(now: 10 + kUndoLimitMs);
    expect(log.read(), hasLength(2));
    await log.removeExpired(now: 11 + kUndoLimitMs);
    expect(notes(), ['a']);
  });

  test('a removed version leaves no bytes in the file', () async {
    await log.add(audit('gone for good', 'b', review: true), now: 1);
    final file = File('${directory.path}/conflict_audits.hive');
    bool holds() =>
        String.fromCharCodes(file.readAsBytesSync()).contains('gone for good');
    expect(holds(), isTrue);
    await log.removeWhere((_) => true);
    expect(holds(), isFalse);
  });

  test('nobody marks a version of another account as seen', () async {
    await log.add(audit('a', 'b', review: true), now: 1);
    final id = '${log.read().single['id']}';
    await log.markSeen({id}, scope: 'someone else', now: 2);
    expect(ConflictAuditLog.isOpen(log.read().single), isTrue);
  });
}
