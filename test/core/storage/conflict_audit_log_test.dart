import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/storage/conflict_audit_log.dart';

Map<String, dynamic> audit(String mine, String theirs, {bool review = false}) =>
    {
      'entityId': 'e1',
      'localSnapshot': {'updatedAtEpochMs': 1, 'note': mine},
      'remoteSnapshot': {'updatedAtEpochMs': 2, 'note': theirs},
      'needsReview': review,
    };

void main() {
  test('the same two versions are kept once, whichever side they are on', () {
    final first = addConflictAudit([], audit('a', 'b', review: true), max: 5);
    final swapped = {
      ...audit('a', 'b'),
      'localSnapshot': audit('a', 'b')['remoteSnapshot'],
      'remoteSnapshot': audit('a', 'b')['localSnapshot'],
    };
    expect(addConflictAudit(first, audit('a', 'b'), max: 5), first);
    expect(addConflictAudit(first, swapped, max: 5), first);
  });

  test('a value that JSON does not know does not lose the audit', () {
    final odd = {
      ...audit('a', 'b'),
      'localSnapshot': {'meta': DateTime.utc(2026)},
    };
    expect(addConflictAudit([], odd, max: 5), [odd]);
    expect(addConflictAudit([odd], odd, max: 5), [odd]);
  });

  test('another version, time or entry is a new one, first in the list', () {
    final first = [audit('a', 'b')];
    for (final next in [
      audit('a', 'c'),
      {...audit('a', 'b'), 'entityId': 'e2'},
      {
        ...audit('a', 'b'),
        'localSnapshot': {'updatedAtEpochMs': 9, 'note': 'a'},
      },
    ]) {
      expect(addConflictAudit(first, next, max: 5), [next, ...first]);
    }
  });

  test('when full, the oldest one nobody has to look at goes first', () {
    final flagged = audit('typed', 'x', review: true);
    var kept = [audit('new', 'x'), audit('old', 'x'), flagged];
    kept = addConflictAudit(kept, audit('newer', 'x'), max: 3);
    expect(kept, [audit('newer', 'x'), audit('new', 'x'), flagged]);
    final all = [for (final n in 'abc'.split('')) audit(n, 'x', review: true)];
    expect(addConflictAudit(all, audit('d', 'x', review: true), max: 3), [
      audit('d', 'x', review: true),
      ...all.take(2),
    ]);
    expect(addConflictAudit(all, audit('d', 'x'), max: 3), all);
  });
}
