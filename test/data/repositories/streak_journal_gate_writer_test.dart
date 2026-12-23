// L2-041 — seri gün durumu ve günlük listesi tek yazma kapısından (sözleşme
// requests/L2-038.md bölüm 6): her yazım bir applied satırı (sahip, tür, işlem,
// kaynak; düz sütunda değer yok); kesilen yazım Recovery ile önceki hâline
// döner; sahibiyle geri alma, başka sahip foreignOwner, ikinci geri alma
// duplicate; yazım sırasında hesap değişse de kayıt ve sahip özgün hesabındır;
// kapı yokken eski yol; günlük girişinin kalıcı silinmesi metni geri alma
// verisinde bırakmaz.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/lifestyle_repository.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/streak_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/core/utils/date_keys.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/journal_gate_writer.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/streak_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/recovery.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/journal/domain/models/journal_entry.dart'
    as model;
import 'package:lifeos/features/journal/domain/providers/journal_provider.dart';
import 'package:lifeos/features/today/data/repositories/lifestyle_repository.dart'
    as factors;
import 'package:lifeos/features/today/domain/models/lifestyle_factor_model.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late AppDatabase db;
  late DriftJournalExecutor exec;

  Future<List<JournalEntry>> applied(String kind) async => [
    for (final r in await exec.journalByStatus(JournalStatus.applied))
      if (r.kind == kind) r,
  ];

  Future<List<WriteJournalRow>> rawRows() => db.select(db.writeJournals).get();

  String owner() => ownerRefForScope(HiveService.currentScope());

  String sc() => HiveService.currentScope();

  List<Map<String, dynamic>> journalOf(String scope) =>
      readJournalListInScope(scope) ?? const [];

  Map<String, dynamic> entry(String id, String text) => {
    'id': id,
    'content': text,
    'date': '2026-12-20T10:00:00.000',
  };

  JournalListEdit put(Map<String, dynamic> e) =>
      (current) => [
        for (final m in current)
          if (m['id'] != e['id']) m,
        e,
      ];

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_l2041_gate_');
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
    RecordErasureHook.handler = (id) async {
      await DriftWriteJournalStore(db).eraseRecordTrace(id);
    };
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
    RecordErasureHook.handler = null;
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  });

  group('seri gün durumu', () {
    test('create, update, delete: her biri bir applied satırı; sahip etkin '
        'hesap; düz sütunda değer yok', () async {
      TrackerEntryGateWriter.executor = exec;
      await StreakGateWriter.setDay(sc(), '2026-12-20', 'sick');
      expect(HiveService.readStreakDayStatuses(), {'2026-12-20': 'sick'});
      await StreakGateWriter.setDay(sc(), '2026-12-20', 'injured');
      await StreakGateWriter.clearDay(sc(), '2026-12-20');
      await StreakGateWriter.clearDay(sc(), '2026-12-21'); // yok: no-op
      expect(HiveService.readStreakDayStatuses(), isEmpty);
      final rows = await applied(StreakGateWriter.kind);
      expect(rows.map((r) => (r.recordId, r.op)), [
        ('2026-12-20', WriteOp.create),
        ('2026-12-20', WriteOp.update),
        ('2026-12-20', WriteOp.delete),
      ]);
      for (final r in rows) {
        expect(r.ownerRef, owner());
        expect(r.source, WriteSource.ui);
      }
      for (final r in await rawRows()) {
        expect(r.toString(), isNot(contains('injured')));
        expect(r.toString(), isNot(contains('sick')));
      }
    });

    test('StreakService.markTodayStatus / clearTodayStatus kapıdan', () async {
      TrackerEntryGateWriter.executor = exec;
      final today = dateKeyFromDate(DateTime.now());
      await StreakService.markTodayStatus(UserStatus.resting);
      expect(HiveService.readStreakDayStatuses(), {today: 'resting'});
      await StreakService.clearTodayStatus();
      expect(HiveService.readStreakDayStatuses(), isEmpty);
      expect((await applied(StreakGateWriter.kind)).map((r) => r.op), [
        WriteOp.create,
        WriteOp.delete,
      ]);
    });

    test('kesim: adım yazıldı, applied yok → Recovery önceki durumu geri '
        'getirir', () async {
      TrackerEntryGateWriter.executor = exec;
      await StreakGateWriter.setDay(sc(), '2026-12-20', 'sick');
      TrackerEntryGateWriter.executor = _CrashAfterStep(exec);
      await expectLater(
        StreakGateWriter.setDay(sc(), '2026-12-20', 'injured'),
        throwsStateError, // commitRecord: journal written, crash visible
      );
      expect(await exec.journalByStatus(JournalStatus.intent), hasLength(1));
      expect(HiveService.readStreakDayStatuses(), {'2026-12-20': 'injured'});
      expect(await Recovery.run(exec, (_) async => null), 1);
      expect(HiveService.readStreakDayStatuses(), {'2026-12-20': 'sick'});
      expect(await applied(StreakGateWriter.kind), hasLength(1));
    });

    test('geri alma: sahibiyle önceki hâl; başka sahip foreignOwner; ikinci '
        'geri alma duplicate', () async {
      TrackerEntryGateWriter.executor = exec;
      await StreakGateWriter.setDay(sc(), '2026-12-20', 'sick');
      await StreakGateWriter.clearDay(sc(), '2026-12-20');
      final del = (await applied(StreakGateWriter.kind)).last;
      final gate = DriftJournaledWriter(db, families: const {}, planned: exec);
      expect(
        (await gate.undo(del.journalId, ownerRef: 'acct:someone-else')).status,
        UndoStatus.foreignOwner,
      );
      expect(HiveService.readStreakDayStatuses(), isEmpty);
      expect(
        (await gate.undo(del.journalId, ownerRef: owner())).status,
        UndoStatus.undone,
      );
      expect(HiveService.readStreakDayStatuses(), {'2026-12-20': 'sick'});
      expect(
        (await gate.undo(del.journalId, ownerRef: owner())).status,
        UndoStatus.duplicate,
      );
      expect(HiveService.readStreakDayStatuses(), {'2026-12-20': 'sick'});
    });

    test(
      'iki hesap: yazım sırasında oturum B olur; kayıt ve sahip A',
      () async {
        final ownerA = owner();
        final scopeA = HiveService.currentScope();
        TrackerEntryGateWriter.executor = _SwitchOnRead(
          exec,
          () => ScopeService.setCurrentUserId('user-b'),
        );
        await StreakGateWriter.setDay(sc(), '2026-12-20', 'sick');
        expect(HiveService.readStreakDayStatuses(), isEmpty); // B boş
        final row = (await applied(StreakGateWriter.kind)).single;
        expect(row.ownerRef, ownerA);
        expect(owner(), isNot(ownerA));
        ScopeService.setCurrentUserId('user-a');
        expect(HiveService.currentScope(), scopeA);
        expect(HiveService.readStreakDayStatuses(), {'2026-12-20': 'sick'});
      },
    );

    test('kapı yok: eski yol, günlük satırı yok', () async {
      await StreakGateWriter.setDay(sc(), '2026-12-20', 'sick');
      await StreakGateWriter.setDay(sc(), '2026-12-21', 'resting');
      await StreakGateWriter.clearDay(sc(), '2026-12-21');
      expect(HiveService.readStreakDayStatuses(), {'2026-12-20': 'sick'});
      expect(await rawRows(), isEmpty);
    });
  });

  group('günlük listesi', () {
    test('ekle, değiştir: her biri bir applied satırı (journal_entries); '
        'sahip etkin hesap; metin düz sütunda yok', () async {
      TrackerEntryGateWriter.executor = exec;
      final scope = HiveService.currentScope();
      await JournalGateWriter.save(scope, put(entry('e1', 'Gizli metin')));
      await JournalGateWriter.save(scope, put(entry('e1', 'Gizli metin 2')));
      expect(journalOf(scope).single['content'], 'Gizli metin 2');
      final rows = await applied(JournalGateWriter.kind);
      expect(rows.map((r) => (r.recordId, r.op)), [
        (JournalGateWriter.recordIdFor(scope), WriteOp.create),
        (JournalGateWriter.recordIdFor(scope), WriteOp.update),
      ]);
      expect(rows.every((r) => r.ownerRef == owner()), isTrue);
      for (final r in await rawRows()) {
        expect(r.toString(), isNot(contains('Gizli')));
        expect(r.inverseEnc, isNotEmpty);
      }
    });

    test(
      'JournalProvider ekle/değiştir/sil kapıdan; silme kalıcı: metin hiçbir '
      'günlük satırının geri alma verisinde kalmaz',
      () async {
        TrackerEntryGateWriter.executor = exec;
        final p = JournalProvider();
        addTearDown(p.dispose);
        final a = model.JournalEntry.create(
          date: DateTime(2026, 12, 20),
          title: 'A',
          content: 'birinci',
        );
        final b = model.JournalEntry.create(
          date: DateTime(2026, 12, 21),
          title: 'B',
          content: 'ikinci',
        );
        expect(await p.addEntry(a), isTrue);
        expect(await p.addEntry(b), isTrue);
        await p.updateEntry(a.copyWith(content: 'birinci 2'));
        expect(p.state.error, isNull);
        expect(await applied(JournalGateWriter.kind), hasLength(3));
        expect((await rawRows()).every((r) => r.inverseEnc.isNotEmpty), isTrue);
        await p.deleteEntry(a.id);
        expect(p.state.error, isNull);
        final left = journalOf(HiveService.currentScope());
        expect(left.map((m) => m['id']), [b.id]);
        // Önceki yazımların geri alma verisi silinen metni taşıyordu: hepsi
        // boşalır, kimlik de gider (satırın kendisi kalır).
        final after = await rawRows();
        expect(after, hasLength(3));
        expect(after.every((r) => r.inverseEnc.isEmpty), isTrue);
        expect(after.every((r) => r.recordId.isEmpty), isTrue);
      },
    );

    test('kalıcı silme: olmayan kimlik ya da liste yok → yazım yok', () async {
      TrackerEntryGateWriter.executor = exec;
      final scope = HiveService.currentScope();
      expect(await JournalGateWriter.erase(scope, (_) => true), 0);
      expect(readJournalListInScope(scope), isNull);
      await JournalGateWriter.save(scope, put(entry('e1', 'x')));
      expect(await JournalGateWriter.erase(scope, (m) => m['id'] == 'e9'), 0);
      expect(journalOf(scope), hasLength(1));
      expect((await rawRows()).single.inverseEnc, isNotEmpty);
    });

    test('yeni liste yazım anında kurulur: plan ile yazım arasında eklenen '
        'giriş kaybolmaz', () async {
      final scope = HiveService.currentScope();
      TrackerEntryGateWriter.executor = exec;
      await JournalGateWriter.save(scope, put(entry('e0', 'önce')));
      TrackerEntryGateWriter.executor = _SwitchOnRead(exec, () {
        // Plan kurulduktan sonra, kapı ön koşulu okurken başka bir yol
        // listeye giriş yazar.
        Hive.box<dynamic>('lifeos').put('$scope::journal_entries', [
          entry('e0', 'önce'),
          entry('other', 'araya giren'),
        ]);
      });
      await JournalGateWriter.save(scope, put(entry('e1', 'benim')));
      expect(journalOf(scope).map((m) => m['id']), ['e0', 'other', 'e1']);
      expect(await applied(JournalGateWriter.kind), hasLength(2));
    });

    test('kesim: adım yazıldı, applied yok → Recovery önceki listeyi geri '
        'getirir; ilk yazımda liste yok olur', () async {
      TrackerEntryGateWriter.executor = exec;
      final scope = HiveService.currentScope();
      await JournalGateWriter.save(scope, put(entry('e1', 'ilk')));
      TrackerEntryGateWriter.executor = _CrashAfterStep(exec);
      await expectLater(
        JournalGateWriter.save(scope, put(entry('e2', 'yarım'))),
        throwsStateError,
      );
      expect(journalOf(scope), hasLength(2));
      expect(await Recovery.run(exec, (_) async => null), 1);
      expect(journalOf(scope).map((m) => m['id']), ['e1']);

      // Hesap B'de ilk yazım kesilir: liste hiç yoktu, Recovery kaldırır.
      ScopeService.setCurrentUserId('user-b');
      final scopeB = HiveService.currentScope();
      await expectLater(
        JournalGateWriter.save(scopeB, put(entry('b1', 'yarım'))),
        throwsStateError,
      );
      expect(await Recovery.run(exec, (_) async => null), 1);
      expect(readJournalListInScope(scopeB), isNull);
      expect(journalOf(scope).map((m) => m['id']), ['e1']); // A dokunulmadı
    });

    test('geri alma: sahibiyle önceki liste; başka sahip foreignOwner; '
        'ikinci duplicate; araya yazım girdiyse interfered', () async {
      TrackerEntryGateWriter.executor = exec;
      final scope = HiveService.currentScope();
      final gate = DriftJournaledWriter(db, families: const {}, planned: exec);
      await JournalGateWriter.save(scope, put(entry('e1', 'bir')));
      await JournalGateWriter.save(scope, put(entry('e2', 'iki')));
      final second = (await applied(JournalGateWriter.kind)).last;
      expect(
        (await gate.undo(second.journalId, ownerRef: 'guest')).status,
        UndoStatus.foreignOwner,
      );
      expect(journalOf(scope), hasLength(2));
      expect(
        (await gate.undo(second.journalId, ownerRef: owner())).status,
        UndoStatus.undone,
      );
      expect(journalOf(scope).map((m) => m['id']), ['e1']);
      expect(
        (await gate.undo(second.journalId, ownerRef: owner())).status,
        UndoStatus.duplicate,
      );

      await JournalGateWriter.save(scope, put(entry('e3', 'üç')));
      final third = (await applied(JournalGateWriter.kind)).last;
      await JournalGateWriter.save(scope, put(entry('e4', 'dört')));
      expect(
        (await gate.undo(third.journalId, ownerRef: owner())).status,
        UndoStatus.interfered,
      );
      expect(journalOf(scope).map((m) => m['id']), ['e1', 'e3', 'e4']);
    });

    test(
      'iki hesap: yazım sırasında oturum B olur; liste ve sahip A',
      () async {
        final ownerA = owner();
        final scopeA = HiveService.currentScope();
        TrackerEntryGateWriter.executor = _SwitchOnRead(
          exec,
          () => ScopeService.setCurrentUserId('user-b'),
        );
        await JournalGateWriter.save(scopeA, put(entry('e1', 'A metni')));
        final scopeB = HiveService.currentScope();
        expect(scopeB, isNot(scopeA));
        expect(readJournalListInScope(scopeB), isNull);
        expect(journalOf(scopeA).single['id'], 'e1');
        expect((await applied(JournalGateWriter.kind)).single.ownerRef, ownerA);
      },
    );

    test(
      'kapı yok: eski yol, günlük satırı yok; provider aynı sonucu verir',
      () async {
        final p = JournalProvider();
        addTearDown(p.dispose);
        final a = model.JournalEntry.create(
          date: DateTime(2026, 12, 20),
          title: 'A',
          content: 'eski yol',
        );
        expect(await p.addEntry(a), isTrue);
        expect(p.state.entries.single.content, 'eski yol');
        await p.deleteEntry(a.id);
        expect(p.state.entries, isEmpty);
        expect(await rawRows(), isEmpty);
      },
    );
  });

  group('hesap geçişi ve kalıcı silme', () {
    test('markTodayStatus: kapsam bir kez alınır; yazım sırasında oturum B '
        'olsa da gün durumu ve şimdiki durum A\'da', () async {
      final today = dateKeyFromDate(DateTime.now());
      TrackerEntryGateWriter.executor = _SwitchOnRead(
        exec,
        () => ScopeService.setCurrentUserId('user-b'),
      );
      await StreakService.markTodayStatus(UserStatus.sick);
      expect(HiveService.readStreakDayStatuses(), isEmpty);
      expect(HiveService.readCurrentUserStatus(), isNull);
      ScopeService.setCurrentUserId('user-a');
      expect(HiveService.readStreakDayStatuses(), {today: 'sick'});
      expect(HiveService.readCurrentUserStatus(), 'sick');
    });

    test('yaşam tarzı kalıcı silme bekleyen hesap geçişinden sonra koşsa da '
        'yalnız çağrıldığı hesabın kaydını siler', () async {
      TrackerEntryGateWriter.executor = exec;
      final repo = factors.LifestyleRepository();
      final d = DateTime(2026, 12, 15);
      await repo.save(LifestyleFactor(date: d, caffeineCups: 1));
      ScopeService.setCurrentUserId('user-b');
      await repo.save(LifestyleFactor(date: d, caffeineCups: 9));
      ScopeService.setCurrentUserId('user-a');

      final busy = Completer<void>();
      final holding = AccountSwitchBarrier.hold(() => busy.future);
      final switched = AccountSwitchBarrier.switchTo('user-b');
      final erase = LifestyleWriter.deleteActivity('lf_2026-12-15');
      busy.complete();
      await holding;
      await switched;
      await erase;
      expect(HiveService.currentScope(), isNot('user-a'));
      expect(repo.getByDate(d)?.caffeineCups, 9); // B duruyor
      ScopeService.setCurrentUserId('user-a');
      expect(repo.getByDate(d), isNull); // A silindi
    });

    test('A\'da günlük girişinin kalıcı silinmesi B\'nin günlük satırlarına '
        'dokunmaz', () async {
      TrackerEntryGateWriter.executor = exec;
      final scopeA = HiveService.currentScope();
      await JournalGateWriter.save(scopeA, put(entry('a1', 'A')));
      ScopeService.setCurrentUserId('user-b');
      final scopeB = HiveService.currentScope();
      await JournalGateWriter.save(scopeB, put(entry('b1', 'B')));
      final bRows = await applied(JournalGateWriter.kind);
      final bRow = bRows.singleWhere((r) => r.ownerRef == owner());
      expect(await JournalGateWriter.erase(scopeA, (m) => m['id'] == 'a1'), 1);
      final after = {for (final r in await rawRows()) r.journalId: r};
      expect(after[bRow.journalId]!.inverseEnc, isNotEmpty);
      expect(
        after[bRow.journalId]!.recordId,
        JournalGateWriter.recordIdFor(scopeB),
      );
      expect(
        after.values
            .where((r) => r.journalId != bRow.journalId)
            .every((r) => r.inverseEnc.isEmpty),
        isTrue,
      );
      expect(journalOf(scopeB).single['id'], 'b1');
    });

    test(
      'silmeden önce planlanıp sonra işlenen kayıt: silinen metin o '
      'kaydın günlük satırında da kalmaz, silinen giriş geri gelmez',
      () async {
        TrackerEntryGateWriter.executor = exec;
        final scope = HiveService.currentScope();
        await JournalGateWriter.save(scope, put(entry('z', 'silinecek')));
        final paused = _PauseOnGetJournal(exec);
        TrackerEntryGateWriter.executor = paused;
        final saving = JournalGateWriter.save(scope, put(entry('n', 'yeni')));
        await paused.reached.future;
        expect(await JournalGateWriter.erase(scope, (m) => m['id'] == 'z'), 1);
        paused.release.complete();
        await saving;
        expect(journalOf(scope).map((m) => m['id']), ['n']);
        final rows = await rawRows();
        expect(rows, hasLength(2));
        expect(rows.every((r) => r.inverseEnc.isEmpty), isTrue);
      },
    );
  });
}

/// İleri adımdan sonra süreç çöker; satır intent'te kalır.
class _CrashAfterStep extends DriftJournalExecutor {
  _CrashAfterStep(DriftJournalExecutor e)
    : super(journal: e.journal, data: e.data, inverseCipher: e.inverseCipher!);

  @override
  Future<void> markStepDone(String idempotencyKey, int stepNo) =>
      throw SimulatedCrash();
}

/// Kapının ilk ön koşul okumasında [onFirstRead] bir kez çalışır.
class _SwitchOnRead extends DriftJournalExecutor {
  _SwitchOnRead(DriftJournalExecutor e, this.onFirstRead)
    : super(journal: e.journal, data: e.data, inverseCipher: e.inverseCipher!);
  void Function()? onFirstRead;

  @override
  Future<Map<String, Object?>?> read(StoreKind store, String target) {
    final f = onFirstRead;
    onFirstRead = null;
    f?.call();
    return super.read(store, target);
  }
}

/// İlk `getJournal`da durur (plan kuruldu, yazım başlamadı); test
/// [release]'i tamamlayınca devam eder.
class _PauseOnGetJournal extends DriftJournalExecutor {
  _PauseOnGetJournal(DriftJournalExecutor e)
    : super(journal: e.journal, data: e.data, inverseCipher: e.inverseCipher!);
  final Completer<void> reached = Completer<void>();
  final Completer<void> release = Completer<void>();

  @override
  Future<JournalEntry?> getJournal(String journalId) async {
    if (!reached.isCompleted) {
      reached.complete();
      await release.future;
    }
    return super.getJournal(journalId);
  }
}
