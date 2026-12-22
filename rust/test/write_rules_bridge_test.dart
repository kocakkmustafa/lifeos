// LIFE-206: the shared write and undo examples through the bridge. Runs with
// `dart test` inside `rust/`; `cargo test` and `flutter test` read the same file.
import 'dart:convert';
import 'dart:io';

import 'package:lifeos_rust/lifeos_rust.dart';
import 'package:test/test.dart';

typedef Json = Map<String, Object?>;

void main() {
  final doc =
      jsonDecode(
            File(
              '../test/fixtures/write_rules/vectors.json',
            ).readAsStringSync(),
          )
          as Json;

  setUpAll(
    () async => RustLib.init(
      externalLibrary: ExternalLibrary.open(
        '.dart_tool/lib/liblifeos_rust.dylib',
      ),
    ),
  );

  for (final v in (doc['writes']! as List).cast<Json>()) {
    test('write: ${v['name']}', () {
      final ask = v['ask']! as Json;
      final got = writeDecide(
        ask: WriteAsk(
          operationId: ask['operationId']! as String,
          contentKey: ask['contentKey']! as String,
          op: RecordOp.values.byName(ask['op']! as String),
          recordId: ask['recordId']! as String,
          owner: ask['owner']! as String,
          session: ask['session']! as int,
          expectedRevision: ask['expectedRevision'] as int?,
        ),
        active: _active(v),
        operation: _operation(v['operation']),
        row: _row(v['row']),
      );
      expect(_json(got), v['expected']);
    });
  }

  for (final v in (doc['undos']! as List).cast<Json>()) {
    test('undo: ${v['name']}', () {
      final ask = v['ask']! as Json;
      final got = undoDecide(
        ask: UndoAsk(
          operationId: ask['operationId']! as String,
          targetOperationId: ask['targetOperationId']! as String,
          owner: ask['owner']! as String,
          session: ask['session']! as int,
        ),
        active: _active(v),
        operation: _operation(v['operation']),
        target: _operation(v['target']),
        row: _row(v['row']),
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

OperationLookup _operation(Object? v) => OperationLookup(
  readable: v != 'unreadable',
  found: v is Json
      ? OperationFact(
          owner: v['owner']! as String,
          recordId: v['recordId']! as String,
          op: RecordOp.values.byName(v['op']! as String),
          contentKey: v['contentKey']! as String,
          status: OperationStatus.values.byName(v['status']! as String),
          revision: v['revision']! as int,
          finishedAtMs: v['finishedAtMs']! as int,
          hasPrevious: v['hasPrevious']! as bool,
          undone: v['undone']! as bool,
          superseded: v['superseded']! as bool,
        )
      : null,
);

RowLookup _row(Object? v) => RowLookup(
  readable: v != 'unreadable',
  found: v is Json
      ? RowFact(
          owner: v['owner']! as String,
          revision: v['revision']! as int,
          deleted: v['deleted']! as bool,
        )
      : null,
);

Json _json(WriteDecision d) => {
  'verdict': d.verdict.name,
  'action': d.action.name,
  'revision': d.revision,
  'reason': d.reason.name,
};
