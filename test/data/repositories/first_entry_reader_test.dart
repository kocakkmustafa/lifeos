// L2-220a: the first record of the person is read from the write journal; what
// a person did not confirm, an undo and a write that failed are none.
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/first_entry_reader.dart';
import 'package:lifeos/domain/write_gate/confirmed_entry_hook.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

void main() {
  late AppDatabase db;
  final day = DateTime(2027, 1, 13, 21, 30);
  var n = 0;

  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> row(
    DateTime at, {
    WriteSource source = WriteSource.ui,
    WriteOrigin origin = WriteOrigin.confirmed,
    WriteOp op = WriteOp.create,
    JournalStatus status = JournalStatus.applied,
    String owner = 'acct:one',
    String? undoOf,
  }) => db
      .into(db.writeJournals)
      .insert(
        WriteJournalsCompanion.insert(
          journalId: 'j${n++}',
          ts: at.millisecondsSinceEpoch,
          source: source.name,
          origin: origin.name,
          kind: 'expense',
          op: op.name,
          recordId: 'r$n',
          occurredAt: at.millisecondsSinceEpoch,
          status: status.name,
          stepCount: 1,
          schemaVersion: 1,
          inverseEnc: Uint8List(0),
          ownerRef: Value(owner),
          undoOf: Value(undoOf),
        ),
      );

  Future<void> routine(DateTime created) => db
      .into(db.routines)
      .insert(
        RoutinesCompanion.insert(
          id: 'r1',
          name: 'Walk',
          moduleType: 'health',
          frequency: 'daily',
          createdAt: created,
          updatedAt: created,
        ),
      );

  final read = DriftFirstEntryReader.new;

  test('no journal row: none', () async {
    expect(await read(db)(), isNull);
  });

  test('the earliest one, with its account', () async {
    await row(day.add(const Duration(days: 3)));
    await row(day, owner: 'acct:two');
    final e = (await read(db)())!;
    expect(e.at, day);
    expect(e.account, 'two');
    expect(e.usedBefore, isFalse);
  });

  test('made signed out: no account', () async {
    await row(day, owner: 'guest');
    expect((await read(db)())!.account, isNull);
  });

  test('only what a person confirmed, and what was written', () async {
    for (final s in WriteSource.values) {
      if (!ConfirmedEntryHook.byPerson.contains(s)) await row(day, source: s);
    }
    for (final o in WriteOrigin.values) {
      if (o != WriteOrigin.confirmed) await row(day, origin: o);
    }
    for (final o in WriteOp.values) {
      if (o != WriteOp.create) await row(day, op: o);
    }
    for (final s in JournalStatus.values) {
      if (s != JournalStatus.applied) await row(day, status: s);
    }
    await row(day, undoOf: 'j0');
    expect(await read(db)(), isNull);
    final later = day.add(const Duration(hours: 2));
    await row(later);
    expect((await read(db)())!.at, later);
  });

  test('a record older than the journal: the phone was in use', () async {
    await row(day);
    await routine(day.subtract(const Duration(days: 40)));
    expect((await read(db)())!.usedBefore, isTrue);
  });

  test('a record of the same day is not older', () async {
    await row(day);
    await routine(day.subtract(const Duration(minutes: 5)));
    expect((await read(db)())!.usedBefore, isFalse);
  });
}
