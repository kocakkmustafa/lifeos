import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/domain/write_gate/conflict_rules.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/write_rules.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

typedef Json = Map<String, Object?>;

/// Same file and same expectations as `conflict_rules/tests.rs` and
/// `rust/test/conflict_rules_bridge_test.dart`.
void main() {
  final doc =
      jsonDecode(
            File(
              'test/fixtures/conflict_rules/vectors.json',
            ).readAsStringSync(),
          )
          as Json;
  final decisions = (doc['decisions']! as List).cast<Json>();
  final orders = (doc['orders']! as List).cast<Json>();

  test('number of examples is fixed and every answer occurs', () {
    expect(decisions, hasLength(60));
    expect(orders, hasLength(9));
    Set<Object?> seen(String key) => {
      for (final v in decisions) (v['expected']! as Json)[key],
    };
    expect(seen('action'), ConflictAction.values.map((v) => v.name).toSet());
    expect(seen('reason'), ConflictReason.values.map((v) => v.name).toSet());
  });

  for (final v in decisions) {
    test('decision: ${v['name']}', () {
      final got = decideConflict(
        owner: v['owner']! as String,
        stored: _lookup(v['stored']),
        incoming: _lookup(v['incoming']),
      );
      expect({
        'action': got.action.name,
        'reason': got.reason.name,
        'keepOther': got.keepOther,
        'review': got.review,
      }, v['expected']);
    });
  }

  for (final v in orders) {
    test('every order: ${v['name']}', () {
      final versions = [
        for (final j in (v['versions']! as List)) _version(j as Json),
      ];
      final end = v['end'] as int?;
      for (final order in _orders(versions.length)) {
        final once = [for (final i in order) versions[i]];
        final twice = [
          for (final a in once) ...[a, a],
        ];
        for (final arrivals in [
          once,
          twice,
          [...once, ...once],
        ]) {
          final got = arrivals.fold<VersionFact?>(null, _arrive)!;
          if (end == null) {
            expect(got.state, VersionState.erased, reason: '$order');
          } else {
            expect(compareVersions(got, versions[end]), 0, reason: '$order');
          }
        }
      }
    });
  }

  test('300 generated histories: every order ends in the same version', () {
    final random = Random(126);
    for (var round = 0; round < 300; round++) {
      final versions = [
        for (var i = 2 + random.nextInt(5); i > 0; i--)
          VersionFact(
            owner: 'u-1',
            recordId: 'r-1',
            state: random.nextInt(12) == 0
                ? VersionState.erased
                : VersionState.values[random.nextInt(2)],
            updatedAtMs: random.nextInt(4),
            deviceId: ['', 'dev-a', 'dev-b'][random.nextInt(3)],
            contentKey: 'c-${random.nextInt(4)}',
            changed: random.nextBool(),
          ),
      ];
      final erased = versions.any((v) => v.state == VersionState.erased);
      final first = versions.fold<VersionFact?>(null, _arrive)!;
      expect(first.state == VersionState.erased, erased);
      for (var i = 0; i < 20; i++) {
        final again = [...versions, ...versions.take(2)]..shuffle(random);
        final got = again.fold<VersionFact?>(null, _arrive)!;
        if (erased) {
          expect(got.state, VersionState.erased, reason: 'round $round');
        } else {
          expect(compareVersions(got, first), 0, reason: 'round $round');
        }
        for (final v in versions) {
          expect(_arrive(got, v), same(got), reason: 'round $round: repeat');
        }
      }
    }
  });

  test('same order as the encrypted server copy', () {
    final random = Random(126);
    for (var i = 0; i < 500; i++) {
      final payload = [
        for (var j = 0; j < 2; j++) {'note': '${random.nextInt(3)}'},
      ];
      final at = [random.nextInt(2), random.nextInt(2)];
      final device = [
        for (var j = 0; j < 2; j++) ['', 'a', 'b'][random.nextInt(3)],
      ];
      VersionFact fact(int j) => VersionFact(
        owner: 'u-1',
        recordId: 'r-1',
        state: VersionState.live,
        updatedAtMs: at[j],
        deviceId: device[j],
        contentKey: jsonEncode(payload[j]),
        changed: false,
      );
      EncryptedSyncVersion row(int j) => EncryptedSyncVersion(
        updatedAt: DateTime.fromMillisecondsSinceEpoch(at[j], isUtc: true),
        deviceId: device[j],
        payload: payload[j],
      );
      expect(
        compareVersions(fact(0), fact(1)),
        compareEncryptedSyncVersions(row(0), row(1)),
      );
    }
  });

  group('undo on this device, then on another', () {
    const day = 24 * 60 * 60 * 1000;
    WriteDecision undo(int nowMs, Lookup<RowFact> row) => decideUndo(
      const UndoAsk(
        operationId: 'op-2',
        targetOperationId: 'op-1',
        owner: 'u-1',
        session: 1,
      ),
      active: const ActiveSession(owner: 'u-1', session: 1),
      operation: const Lookup.absent(),
      target: const Lookup.found(
        OperationFact(
          owner: 'u-1',
          recordId: 'r-1',
          op: WriteOp.delete,
          contentKey: 'c-1d',
          status: JournalStatus.applied,
          revision: 2,
          finishedAtMs: 0,
          hasPrevious: true,
          undone: false,
        ),
      ),
      row: row,
      nowMs: nowMs,
    );
    const marked = Lookup.found(
      RowFact(owner: 'u-1', revision: 2, deleted: true),
    );
    VersionFact at(int ms, VersionState state) => VersionFact(
      owner: 'u-1',
      recordId: 'r-1',
      state: state,
      updatedAtMs: ms,
      deviceId: 'dev-a',
      contentKey: state.name,
      changed: true,
    );

    test('inside its period the record is back on both', () {
      expect(undo(29 * day, marked).action, WriteAction.restore);
      final got = _arrive(
        at(0, VersionState.deleted),
        at(29 * day, VersionState.live),
      );
      expect(got.state, VersionState.live);
    });

    test('after its period no later version is written', () {
      expect(undo(31 * day, marked).reason, WriteReason.undoExpired);
    });

    test('after a permanent erasure neither brings it back', () {
      expect(undo(day, const Lookup.absent()).verdict, WriteVerdict.conflict);
      final got = _arrive(
        at(0, VersionState.erased),
        at(day, VersionState.live),
      );
      expect(got.state, VersionState.erased);
    });
  });
}

/// A device that carries out the decision.
VersionFact _arrive(VersionFact? stored, VersionFact incoming) {
  final got = decideConflict(
    owner: 'u-1',
    stored: stored == null ? const Lookup.absent() : Lookup.found(stored),
    incoming: Lookup.found(incoming),
  );
  return switch (got.action) {
    ConflictAction.take || ConflictAction.erase => incoming,
    ConflictAction.keep => stored!,
    ConflictAction.hold ||
    ConflictAction.refuse => throw StateError(got.reason.name),
  };
}

List<List<int>> _orders(int n) => n == 0
    ? const [[]]
    : [
        for (final rest in _orders(n - 1))
          for (var i = 0; i < n; i++) [...rest.take(i), n - 1, ...rest.skip(i)],
      ];

Lookup<VersionFact> _lookup(Object? v) => switch (v) {
  null => const Lookup.absent(),
  'unreadable' => const Lookup.unreadable(),
  _ => Lookup.found(_version(v as Json)),
};

VersionFact _version(Json v) => VersionFact(
  owner: v['owner']! as String,
  recordId: v['recordId']! as String,
  state: VersionState.values.byName(v['state']! as String),
  updatedAtMs: v['updatedAtMs']! as int,
  deviceId: v['deviceId']! as String,
  contentKey: v['contentKey']! as String,
  changed: v['changed']! as bool,
);
