// L2-044: rows without a named owner (written before owners existed) belong
// to the account that took them on this device. A day write that takes such a row
// over journals it as the prior state, so an undo puts it back exactly; for
// anyone else the row is neither read nor touched. Synthetic values only.
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/write/cross_module_write_repository_impl.dart';
import 'package:lifeos/data/repositories/write/day_writes.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/models/cross_module/daily_entry.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';

const _a = 'synthetic-a';
const _day = '2026-12-24';
final _at = DateTime.utc(2026, 12, 24, 8);
final _key = List<int>.generate(32, (i) => (i * 5 + 3) % 256);

late AppDatabase db;

Future<List<Map<String, Object?>>> _rows(String table) async => [
  for (final r
      in await db.customSelect('SELECT * FROM $table ORDER BY id').get())
    r.data,
];

Future<String> _last() async =>
    (await db
                .customSelect(
                  'SELECT journal_id FROM write_journals '
                  'ORDER BY ts DESC, rowid DESC LIMIT 1',
                )
                .getSingle())
            .data['journal_id']!
        as String;

Future<void> _bareRows() async {
  final t = _at.millisecondsSinceEpoch ~/ 1000;
  await db.customStatement(
    'INSERT INTO daily_alignment_logs (owner_ref, id, date, alignment_score, '
    "created_at, updated_at) VALUES ('', 'bare-al', '$_day', 40, $t, $t)",
  );
  await db.customStatement(
    'INSERT INTO daily_entries (owner_ref, id, date, has_health_entry, '
    'has_finance_entry, has_education_entry, has_life_entry, created_at, '
    "updated_at) VALUES ('', 'bare-de', '$_day', 1, 0, 0, 0, $t, $t)",
  );
}

void main() {
  late Directory dir;
  late DriftJournaledWriter gate;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lifeos_l2_044_bare_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(_key);
    ScopeService.setCurrentUserId(_a);
    await HiveService.initForTesting(dir.path, cipher: HiveAesCipher(_key));
    // The device's first account took the rows without an owner.
    await HiveService.writeAppMeta({
      'schemaVersion': 1,
      GuestDataClaim.metaKey: {GuestDataClaim.ownerField: _a},
    });
    db = AppDatabase.forTesting(NativeDatabase.memory());
    gate = DriftJournaledWriter(db, families: writeFamilies(db));
    JournaledWriters.current = gate;
    await _bareRows();
  });

  tearDown(() async {
    JournaledWriters.current = null;
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await db.close();
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test('the owner of the bare rows changes the bare alignment of the day; '
      'undo puts the bare row back exactly', () async {
    final before = await _rows('daily_alignment_logs');
    final o = OwnerAtWrite.now();
    await DayWrites(
      db,
    ).upsertAlignment(o, _day, 90, _at.add(const Duration(hours: 1)));
    final changed = await _rows('daily_alignment_logs');
    expect(changed.single['alignment_score'], 90);
    expect(
      (await gate.undo(await _last(), ownerRef: o.ownerRef)).status,
      UndoStatus.undone,
    );
    expect(await _rows('daily_alignment_logs'), before);
  });

  test('a day summary written over the bare row of the day: undo puts the '
      'bare row back exactly', () async {
    final before = await _rows('daily_entries');
    final o = OwnerAtWrite.now();
    await CrossModuleWriteRepositoryImpl(db).insertDailyEntry(
      DailyEntry(
        id: 'own-de',
        date: _day,
        hasHealthEntry: true,
        hasEducationEntry: true,
        hasFinanceEntry: false,
        hasLifeEntry: false,
        createdAt: _at,
        updatedAt: _at,
      ),
    );
    expect(await _rows('daily_entries'), isNot(before));
    expect(
      (await gate.undo(await _last(), ownerRef: o.ownerRef)).status,
      UndoStatus.undone,
    );
    expect(await _rows('daily_entries'), before);
  });

  test('an account that does not own the bare rows never reads or changes '
      'them', () async {
    // The bare rows are A's; C is a second account on the device.
    ScopeService.setCurrentUserId('synthetic-c');
    final before = {
      for (final t in ['daily_alignment_logs', 'daily_entries'])
        t: await _rows(t),
    };
    final o = OwnerAtWrite.now();
    await DayWrites(db).upsertAlignment(o, _day, 70, _at);
    final al = await _rows('daily_alignment_logs');
    expect(
      al.where((r) => r['id'] == 'bare-al').single,
      before['daily_alignment_logs']!.single,
    );
    expect(al, hasLength(2));
    expect(
      (await gate.undo(await _last(), ownerRef: o.ownerRef)).status,
      UndoStatus.undone,
    );
    expect(await _rows('daily_alignment_logs'), before['daily_alignment_logs']);
  });

  test('own row and bare row on the same day: writes take the own row, '
      'nothing throws, undo restores both exactly', () async {
    final o = OwnerAtWrite.now();
    final t = _at.millisecondsSinceEpoch ~/ 1000;
    await db.customStatement(
      'INSERT INTO daily_alignment_logs (owner_ref, id, date, '
      "alignment_score, created_at, updated_at) VALUES ('${o.rowOwner}', "
      "'own-al', '$_day', 10, $t, $t)",
    );
    await db.customStatement(
      'INSERT INTO daily_entries (owner_ref, id, date, has_health_entry, '
      'has_finance_entry, has_education_entry, has_life_entry, created_at, '
      "updated_at) VALUES ('${o.rowOwner}', 'own-de', '$_day', 0, 0, 0, 1, "
      '$t, $t)',
    );
    final before = await _rows('daily_alignment_logs');
    final w = DayWrites(db);
    await w.upsertAlignment(o, _day, 55, _at);
    final al = await _rows('daily_alignment_logs');
    expect(al.firstWhere((r) => r['id'] == 'own-al')['alignment_score'], 55);
    expect(al.firstWhere((r) => r['id'] == 'bare-al')['alignment_score'], 40);
    expect(
      (await gate.undo(await _last(), ownerRef: o.ownerRef)).status,
      UndoStatus.undone,
    );
    expect(await _rows('daily_alignment_logs'), before);

    final journal = await db.customSelect('SELECT * FROM write_journals').get();
    expect(await w.ensureDailyEntry(o, _day, _at, health: true), isFalse);
    // A write that writes nothing leaves no journal row.
    expect(
      await db.customSelect('SELECT * FROM write_journals').get(),
      hasLength(journal.length),
    );
    final entries = await _rows('daily_entries');
    await CrossModuleWriteRepositoryImpl(db).insertDailyEntry(
      DailyEntry(
        id: 'own-de',
        date: _day,
        hasHealthEntry: true,
        hasEducationEntry: false,
        hasFinanceEntry: false,
        hasLifeEntry: true,
        createdAt: _at,
        updatedAt: _at,
      ),
    );
    expect(
      (await _rows('daily_entries')).firstWhere((r) => r['id'] == 'bare-de'),
      entries.firstWhere((r) => r['id'] == 'bare-de'),
    );
  });

  test('an id of another account\'s row is refused; that row stays', () async {
    final t = _at.millisecondsSinceEpoch ~/ 1000;
    await db.customStatement(
      'INSERT INTO daily_entries (owner_ref, id, date, has_health_entry, '
      'has_finance_entry, has_education_entry, has_life_entry, created_at, '
      "updated_at) VALUES ('acct:synthetic-b', 'b-de', '2026-12-20', 1, 0, "
      '0, 0, $t, $t)',
    );
    final before = await _rows('daily_entries');
    final journal = await db.customSelect('SELECT * FROM write_journals').get();
    await expectLater(
      CrossModuleWriteRepositoryImpl(db).insertDailyEntry(
        DailyEntry(
          id: 'b-de',
          date: '2026-12-20',
          hasHealthEntry: false,
          hasEducationEntry: false,
          hasFinanceEntry: false,
          hasLifeEntry: true,
          createdAt: _at,
          updatedAt: _at,
        ),
      ),
      throwsA(isA<NotOwnedRecord>()),
    );
    expect(await _rows('daily_entries'), before);
    expect(
      await db.customSelect('SELECT * FROM write_journals').get(),
      hasLength(journal.length),
    );
  });

  test('the health row of a day without an owner: a write leaves it as it '
      'is and adds the owner\'s own row; undo removes only that', () async {
    final t = _at.millisecondsSinceEpoch ~/ 1000;
    await db.customStatement(
      'INSERT INTO health_daily_logs (owner_ref, id, date, calories_consumed, '
      'protein, carbs, fats, water_ml, sleep_hours, workout_completed, '
      'cardio_minutes, stretch_completed, created_at, updated_at) VALUES '
      "('', 'bare-h', '$_day', 0, 0, 0, 0, 300, 0, 0, 0, 0, $t, $t)",
    );
    final before = await _rows('health_daily_logs');
    final o = OwnerAtWrite.now();
    await DayWrites(db).upsertHealthDay(
      o,
      _day,
      (s) => s!.toCompanion(true).copyWith(waterMl: const Value(900)),
    );
    final after = await _rows('health_daily_logs');
    expect(after.firstWhere((r) => r['id'] == 'bare-h'), before.single);
    expect(after.where((r) => r['id'] != 'bare-h').single['water_ml'], 900);
    expect(
      (await gate.undo(await _last(), ownerRef: o.ownerRef)).status,
      UndoStatus.undone,
    );
    expect(await _rows('health_daily_logs'), before);
  });
}
