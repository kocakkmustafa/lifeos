// LIFE-099c2b8 — TrackerWriter'ın izci kaydı yazımları tek yazma kapısından:
// kapı bağlıyken günlükte 'tracker' applied satırı ve plandaki kapsam; toplu
// arşivden çıkarma kayıt başına ayrı satır; archiveTracker girdi + izci
// satırları; kapı yokken eski yol; kalıcı silinmiş kimlik StateError; ham
// istisnada doğrudan yol plandaki kapsama yazar.
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late AppDatabase db;
  late DriftJournalExecutor exec;

  Future<List<JournalEntry>> applied() =>
      exec.journalByStatus(JournalStatus.applied);

  Future<List<JournalEntry>> trackerRows() async => [
    for (final r in await applied())
      if (r.kind == TrackerGateWriter.kind) r,
  ];

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_tracker_writer_');
    ScopeService.setCurrentUserId('user-a');
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'fixture-device',
    });
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 7 + 5) % 256)),
    );
    db = AppDatabase.forTesting(NativeDatabase.memory());
    exec = DriftJournalExecutor(
      journal: DriftWriteJournalStore(db),
      data: TrackerHiveExecutor(others: FakeExecutor()),
      inverseCipher: AesGcmInverseCipher(
        () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 9)),
      ),
    );
  });
  tearDown(() async {
    TrackerEntryGateWriter.executor = null;
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  });

  test('kapı bağlı: create/update/setTrackerArchived günlükte tracker '
      'applied satırı, kayıt plandaki kapsamda', () async {
    TrackerEntryGateWriter.executor = exec;
    final id = await TrackerWriter.createTracker(title: 'Su');
    var rows = await trackerRows();
    expect(rows.map((r) => (r.recordId, r.op)), [(id, WriteOp.create)]);
    final scope = HiveService.currentScope();
    expect(
      HiveService.readTrackerRecordInScope('trackers', scope, id)!['title'],
      'Su',
    );
    expect(
      HiveService.readTrackerRecordInScope('trackers', 'user-b', id),
      isNull,
    );

    await TrackerWriter.updateTracker(id: id, title: 'Yeni');
    await TrackerWriter.setTrackerArchived(id, true);
    rows = await trackerRows();
    expect(rows.map((r) => r.op), [
      WriteOp.create,
      WriteOp.update,
      WriteOp.update,
    ]);
    expect(rows.every((r) => r.recordId == id), isTrue);
    final raw = HiveService.readTracker(id)!;
    expect(raw['title'], 'Yeni');
    expect(raw['isArchived'], true);
  });

  test('unarchiveTrackers 2 izci: 2 ayrı update/applied satırı, ikisi açık; '
      'var olan kayıt → update', () async {
    TrackerEntryGateWriter.executor = exec;
    final a = await TrackerWriter.createTracker(title: 'A');
    final b = await TrackerWriter.createTracker(title: 'B');
    await TrackerWriter.setTrackerArchived(a, true);
    await TrackerWriter.setTrackerArchived(b, true);
    final before = (await trackerRows()).length;
    await TrackerWriter.unarchiveTrackers([a, b]);
    final rows = (await trackerRows()).skip(before).toList();
    expect(rows.length, 2);
    expect({for (final r in rows) r.recordId}, {a, b});
    expect(rows.every((r) => r.op == WriteOp.update), isTrue);
    expect(HiveService.readTracker(a)!['isArchived'], false);
    expect(HiveService.readTracker(b)!['isArchived'], false);
  });

  test(
    'archiveTracker: her canlı girdi için tracker_entry update, izci için '
    'tracker update; girdiler silinmiş + localSyncPending; izci arşivli',
    () async {
      TrackerEntryGateWriter.executor = exec;
      final id = await TrackerWriter.createTracker(title: 'Su');
      await TrackerEntryWriter.addEntry(
        trackerId: id,
        occurredAt: DateTime(2026, 1, 1),
        valueNum: 1,
      );
      await TrackerEntryWriter.addEntry(
        trackerId: id,
        occurredAt: DateTime(2026, 1, 2),
        valueNum: 2,
      );
      final entryIds = [
        for (final e in HiveService.readTrackerEntries()) e['id'] as String,
      ];
      expect(entryIds.length, 2);
      final before = (await applied()).length;
      await TrackerWriter.archiveTracker(id);
      final rows = (await applied()).skip(before).toList();
      final entryRows = rows.where((r) => r.kind == 'tracker_entry').toList();
      expect(entryRows.length, 2);
      expect({for (final r in entryRows) r.recordId}, entryIds.toSet());
      expect(entryRows.every((r) => r.op == WriteOp.update), isTrue);
      final trackerOnly = rows.where((r) => r.kind == 'tracker').toList();
      expect(trackerOnly.map((r) => (r.recordId, r.op)), [
        (id, WriteOp.update),
      ]);
      for (final eid in entryIds) {
        final raw = HiveService.readEntry(eid)!;
        expect(raw['isDeleted'], true);
        expect(raw['localSyncPending'], true);
      }
      expect(HiveService.readTracker(id)!['isArchived'], true);
    },
  );

  test(
    'kapı yok (executor null): eski doğrudan yol, günlük satırı yok',
    () async {
      final id = await TrackerWriter.createTracker(title: 'Su');
      final b = await TrackerWriter.createTracker(title: 'B');
      await TrackerWriter.setTrackerArchived(id, true);
      await TrackerWriter.setTrackerArchived(b, true);
      await TrackerWriter.unarchiveTrackers([id, b]);
      expect(HiveService.readTracker(id)!['isArchived'], false);
      expect(HiveService.readTracker(b)!['isArchived'], false);
      await TrackerWriter.archiveTracker(id);
      expect(HiveService.readTracker(id)!['isArchived'], true);
      expect(await applied(), isEmpty);
    },
  );

  test('kapı bağlı: kalıcı silinmiş izci kimliğine write StateError, günlük '
      'yok', () async {
    TrackerEntryGateWriter.executor = exec;
    await HiveService.writePermanentErasures({'tr-1': 'tracker'});
    await expectLater(
      TrackerGateWriter.write('tr-1', {
        'id': 'tr-1',
        'title': 'X',
      }, op: WriteOp.create),
      throwsStateError,
    );
    expect(HiveService.readTracker('tr-1'), isNull);
    for (final s in JournalStatus.values) {
      expect(await exec.journalByStatus(s), isEmpty, reason: s.name);
    }
  });

  test(
    'kapı ham istisna (günlüksüz): doğrudan yol plandaki kapsama yazar',
    () async {
      final scopeA = HiveService.currentScope();
      TrackerEntryGateWriter.executor = _ReadBoom(
        exec,
        before: () => ScopeService.setCurrentUserId('user-b'),
      );
      await TrackerGateWriter.write('tr-9', {
        'id': 'tr-9',
        'title': 'Doğrudan',
      }, op: WriteOp.create);
      expect(await applied(), isEmpty);
      expect(HiveService.readTrackers(), isEmpty); // user-b kapsamı boş
      ScopeService.setCurrentUserId('user-a');
      expect(HiveService.currentScope(), scopeA);
      expect(HiveService.readTracker('tr-9')!['title'], 'Doğrudan');
    },
  );

  Map<String, Map<String, dynamic>> two() => {
    'w-1': {'id': 'w-1', 'title': 'Bir', 'updatedAtEpochMs': 1},
    'w-2': {'id': 'w-2', 'title': 'İki', 'updatedAtEpochMs': 2},
  };

  test('writeAll: beforeEach her kayıttan önce; ikincide istisna → birinci '
      'yazılmış, ikincisi yazılmamış, istisna çağırana ulaşır', () async {
    TrackerEntryGateWriter.executor = exec;
    var calls = 0;
    await expectLater(
      TrackerGateWriter.writeAll(
        two(),
        existingIds: {},
        beforeEach: () {
          if (++calls == 2) throw const FormatException('iptal');
        },
      ),
      throwsFormatException,
    );
    expect(calls, 2);
    expect((await trackerRows()).map((r) => r.recordId), ['w-1']);
    expect(HiveService.readTracker('w-1'), isNotNull);
    expect(HiveService.readTracker('w-2'), isNull);
  });

  test('writeAll known limit: ortada kalıcı silinmiş kimlik → StateError, '
      'birincisi yazılmış kalır', () async {
    TrackerEntryGateWriter.executor = exec;
    await HiveService.writePermanentErasures({'w-2': 'tracker'});
    await expectLater(
      TrackerGateWriter.writeAll(two(), existingIds: {}),
      throwsStateError,
    );
    expect((await trackerRows()).map((r) => r.recordId), ['w-1']);
    expect(HiveService.readTracker('w-1'), isNotNull);
    expect(HiveService.readTracker('w-2'), isNull);
  });

  test('writeAll: existingIds dışı → create, içindeki → update', () async {
    TrackerEntryGateWriter.executor = exec;
    await TrackerGateWriter.writeAll(two(), existingIds: {'w-2'});
    final ops = {for (final r in await trackerRows()) r.recordId: r.op};
    expect(ops, {'w-1': WriteOp.create, 'w-2': WriteOp.update});
  });
}

/// Ön koşul okuması fırlatır (günlüğe yazılmadan `failed`); [before] önce.
class _ReadBoom extends DriftJournalExecutor {
  _ReadBoom(DriftJournalExecutor e, {this.before})
    : super(journal: e.journal, data: e.data, inverseCipher: e.inverseCipher!);
  final void Function()? before;

  @override
  Future<Map<String, Object?>?> read(StoreKind store, String target) {
    before?.call();
    throw Exception('okuma');
  }
}
