// LIFE-099c2b5 (K6 / B-1): ÜRETİM silme depoları (`_RiverpodEraseStores`),
// gerçek sağlayıcı yoluyla (captureRecordEraserProvider) sınanır: gerçek
// Hive kutuları, bellek içi Drift, BrainStore.memory oturum deposu ve GERÇEK
// recordEraseLocker / KeyedFifoLock. Taklit dünya yok.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/finance_write_repository_impl.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';

const _limit = Duration(seconds: 5);
final _day = DateTime(2026, 11, 8);
const _dayKey = '2026-11-08';
const _boxes = [
  'health_daily_entries',
  FinanceRepository.entriesBoxName,
  FinanceRepository.assetsBoxName,
  FinanceRepository.snapshotsBoxName,
  'finance_bridge_journal',
];

/// Üretim finans deposu + silme çağrılarını sayan gözlemci.
class _SpyFinanceRepository extends FinanceRepository {
  int deleteCalls = 0;
  @override
  Future<void> deleteEntry(String id) {
    deleteCalls++;
    return super.deleteEntry(id);
  }
}

/// Drift alt yazması bittikten HEMEN SONRA hesabı değiştirir (ilk alt yazma
/// sonrası hesap değişimi).
class _SwitchAfterDriftWrite extends FinanceWriteRepositoryImpl {
  _SwitchAfterDriftWrite(super.db);
  @override
  Future<void> softDeleteTransaction(String id) async {
    await super.softDeleteTransaction(id);
    ScopeService.setCurrentUserId('other-owner');
  }
}

Cell _cell(String kind, String id, num value, {Map<String, Object?>? extra}) =>
    Cell(
      id: id,
      family: CellFamily.measurement,
      domain: LifeDomain.health,
      kind: kind,
      label: kind,
      occurredAt: _day,
      recordedAt: DateTime(2026, 11, 8, 9),
      provenance: Provenance.userStated,
      data: {'value': value, 'source': 'quick_capture', ...?extra},
    );

void main() {
  late Directory temp;
  late AppDatabase db;
  late ProviderContainer c;
  late _SpyFinanceRepository spy;
  final erased = <String>[];

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('lifeos_erase_prod_');
    Hive.init(temp.path);
    EncryptedBoxOpener.debugCipherProvider = () async =>
        HiveAesCipher(List<int>.generate(32, (i) => i + 1));
    await EncryptedBoxOpener.registerExternallyEncrypted(_boxes);
    ScopeService.setCurrentUserId(null);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    spy = _SpyFinanceRepository();
    await spy.ensureBoxOpen();
    erased.clear();
    RecordErasureHook.locker = recordEraseLocker;
    RecordErasureHook.handler = (id) async => erased.add(id);
    c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        financeRepoProvider.overrideWithValue(spy),
      ],
    );
  });

  tearDown(() async {
    final pending = writeGateLock.pendingKeyCount;
    RecordErasureHook.handler = null;
    RecordErasureHook.locker = null;
    ScopeService.setCurrentUserId(null);
    c.dispose();
    await db.close();
    await Hive.close();
    EncryptedBoxOpener.debugCipherProvider = null;
    if (await temp.exists()) await temp.delete(recursive: true);
    expect(pending, 0, reason: 'kilitte bekleyen anahtar kalmadı');
  });

  CaptureRecordEraser eraser() => c.read(captureRecordEraserProvider);

  test('mood: üretim deposu + gerçek kilit kilitlenmez, hücre gider, erased '
      'bir kez', () async {
    final repo = c.read(brainServiceProvider).repo;
    await repo.upsertCell(_cell('mood', 'mood:$_dayKey', 4));
    expect(await repo.cellById('mood:$_dayKey'), isNotNull);

    final out = await eraser()
        .erase(CaptureRecordSpec(kind: EraseKind.mood, day: _day, amount: 4))
        .timeout(_limit);

    expect(out, CaptureEraseOutcome.erased);
    expect(await repo.cellById('mood:$_dayKey'), isNull);
    expect(erased.where((e) => e == 'mood:$_dayKey'), hasLength(1));
    expect(writeGateLock.pendingKeyCount, 0);
  });

  test('su: son giriş silinince Hive girişi ve gün hücresi gider, '
      'kilitlenmez', () async {
    final repo = c.read(brainServiceProvider).repo;
    await c
        .read(dailyEntryRepositoryProvider)
        .addEntry(
          DailyEntry(
            id: 'h1',
            date: _day,
            trackerType: TrackerTypes.hydrationMl,
            value: 250,
            unit: 'ml',
            source: 'quick_capture',
          ),
        );
    await repo.upsertCell(_cell('water', 'water:$_dayKey', 250));

    final out = await eraser()
        .erase(CaptureRecordSpec(kind: EraseKind.water, day: _day, amount: 250))
        .timeout(_limit);

    expect(out, CaptureEraseOutcome.erased);
    expect(
      c.read(dailyEntryRepositoryProvider).listEntriesByDate(_day),
      isEmpty,
    );
    expect(await repo.cellById('water:$_dayKey'), isNull);
    expect(writeGateLock.pendingKeyCount, 0);
  });

  test('gelir: ilk alt yazmadan (Drift) sonra hesap değişirse sonraki alt '
      'yazmalar yapılmaz ve sonuç interrupted', () async {
    c.dispose();
    c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        financeRepoProvider.overrideWithValue(spy),
        financeWriteRepositoryProvider.overrideWithValue(
          _SwitchAfterDriftWrite(db),
        ),
      ],
    );
    const note = 'maaş 30000 ₺ yattı';
    await spy.addEntry(
      DailyFinanceEntry(
        id: 'fin-1',
        date: _day,
        type: 'income',
        amount: 30000,
        note: note,
      ),
    );
    expect(spy.listEntriesByDate(_day), hasLength(1));

    final out = await eraser()
        .erase(
          CaptureRecordSpec(
            kind: EraseKind.income,
            day: _day,
            amount: 30000,
            raw: note,
          ),
        )
        .timeout(_limit);

    expect(out, CaptureEraseOutcome.interrupted);
    expect(spy.deleteCalls, 0, reason: '2. alt yazma (Hive) yapılmadı');
    ScopeService.setCurrentUserId(null);
    expect(spy.listEntriesByDate(_day), hasLength(1));
    expect(erased, isEmpty, reason: 'erased çağrılmadı');
  });

  test('kilitsiz removeCell düşüşü yok: depo BrainLockedRemoval değilse '
      'removeBrainCellLocked StateError fırlatır', () async {
    final raw = InMemoryBrainRepository();
    final index = InMemorySemanticIndex();
    await raw.upsertCell(_cell('mood', 'mood:$_dayKey', 4));
    c.dispose();
    c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        financeRepoProvider.overrideWithValue(spy),
        brainServiceProvider.overrideWithValue(
          BrainService(repo: raw, index: index),
        ),
      ],
    );

    await expectLater(
      eraser()
          .erase(CaptureRecordSpec(kind: EraseKind.mood, day: _day, amount: 4))
          .timeout(_limit),
      throwsStateError,
    );
    expect(
      await raw.cellById('mood:$_dayKey'),
      isNotNull,
      reason: 'sessiz removeCell düşüşü yok',
    );
    expect(writeGateLock.pendingKeyCount, 0);
  });
}
