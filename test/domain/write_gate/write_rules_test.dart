import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/write_rules.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

typedef Json = Map<String, Object?>;

/// Same file and same expectations as `write_rules/tests.rs` and
/// `rust/test/write_rules_bridge_test.dart`.
void main() {
  final doc =
      jsonDecode(
            File('test/fixtures/write_rules/vectors.json').readAsStringSync(),
          )
          as Json;
  final writes = (doc['writes']! as List).cast<Json>();
  final undos = (doc['undos']! as List).cast<Json>();

  test('number of examples is fixed and every answer occurs', () {
    expect(writes, hasLength(41));
    expect(undos, hasLength(41));
    Set<Object?> seen(String key) => {
      for (final v in [...writes, ...undos]) (v['expected']! as Json)[key],
    };
    expect(seen('verdict'), WriteVerdict.values.map((v) => v.name).toSet());
    expect(seen('action'), WriteAction.values.map((v) => v.name).toSet());
    expect(seen('reason'), WriteReason.values.map((v) => v.name).toSet());
  });

  for (final v in writes) {
    test('write: ${v['name']}', () {
      final ask = v['ask']! as Json;
      final got = decideWrite(
        WriteAsk(
          operationId: ask['operationId']! as String,
          contentKey: ask['contentKey']! as String,
          op: WriteOp.values.byName(ask['op']! as String),
          recordId: ask['recordId']! as String,
          owner: ask['owner']! as String,
          session: ask['session']! as int,
          expectedRevision: ask['expectedRevision'] as int?,
        ),
        active: _active(v),
        operation: _lookup(v['operation'], _fact),
        row: _lookup(v['row'], _row),
      );
      expect(_json(got), v['expected']);
    });
  }

  for (final v in undos) {
    test('undo: ${v['name']}', () {
      final ask = v['ask']! as Json;
      final got = decideUndo(
        UndoAsk(
          operationId: ask['operationId']! as String,
          targetOperationId: ask['targetOperationId']! as String,
          owner: ask['owner']! as String,
          session: ask['session']! as int,
        ),
        active: _active(v),
        operation: _lookup(v['operation'], _fact),
        target: _lookup(v['target'], _fact),
        row: _lookup(v['row'], _row),
        nowMs: v['nowMs']! as int,
      );
      expect(_json(got), v['expected']);
    });
  }
}

ActiveSession _active(Json v) {
  final a = v['active']! as Json;
  return ActiveSession(
    owner: a['owner']! as String,
    session: a['session']! as int,
  );
}

Lookup<T> _lookup<T extends Object>(Object? v, T Function(Json) parse) =>
    switch (v) {
      'unreadable' => const Lookup.unreadable(),
      null => const Lookup.absent(),
      _ => Lookup.found(parse(v as Json)),
    };

OperationFact _fact(Json j) => OperationFact(
  owner: j['owner']! as String,
  recordId: j['recordId']! as String,
  op: WriteOp.values.byName(j['op']! as String),
  contentKey: j['contentKey']! as String,
  status: JournalStatus.values.byName(j['status']! as String),
  revision: j['revision']! as int,
  finishedAtMs: j['finishedAtMs']! as int,
  hasPrevious: j['hasPrevious']! as bool,
  undone: j['undone']! as bool,
  superseded: j['superseded']! as bool,
);

RowFact _row(Json j) => RowFact(
  owner: j['owner']! as String,
  revision: j['revision']! as int,
  deleted: j['deleted']! as bool,
);

Json _json(WriteDecision d) => {
  'verdict': d.verdict.name,
  'action': d.action.name,
  'revision': d.revision,
  'reason': d.reason.name,
};
