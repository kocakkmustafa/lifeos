// v2 L6 WP2 — DriftImportDedupSource sözleşmesi: gün+tutar eşleşmesi
// (±0.005 tolerans), soft-delete satırlarının hariç tutulması, farklı
// gün/varlık/rutin için eşleşmesizlik.
import 'package:drift/native.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/import/domain/import_providers.dart';
import 'package:lifeos/core/services/routine_repository.dart';

void main() {
  late AppDatabase db;
  late DriftImportDedupSource dedup;
  final uuid = const Uuid();

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dedup = DriftImportDedupSource(db);
  });
  tearDown(() async => db.close());

  Future<void> insertFinance({
    required String date,
    required double amount,
    bool deleted = false,
    String type = 'expense',
  }) async {
    final now = DateTime.now().toUtc();
    await db
        .into(db.financeTransactions)
        .insert(
          FinanceTransactionsCompanion.insert(
            id: uuid.v4(),
            ownerRef: const Value('guest'),
            date: date,
            type: type,
            amount: amount,
            category: 'general',
            createdAt: now,
            updatedAt: now,
            deletedAt: deleted ? Value(now) : const Value.absent(),
          ),
        );
  }

  group('financeExists', () {
    test('aynı gün + aynı tutar → true', () async {
      await insertFinance(date: '2026-07-20', amount: 150.0);

      expect(
        await dedup.financeExists(
          DateTime(2026, 7, 20),
          150.0,
          isExpense: true,
        ),
        isTrue,
      );
    });

    test('±0.005 tolerans içinde eşleşir', () async {
      await insertFinance(date: '2026-07-20', amount: 150.0);

      expect(
        await dedup.financeExists(
          DateTime(2026, 7, 20),
          150.004,
          isExpense: true,
        ),
        isTrue,
      );
    });

    test('tolerans dışı tutar → false', () async {
      await insertFinance(date: '2026-07-20', amount: 150.0);

      expect(
        await dedup.financeExists(
          DateTime(2026, 7, 20),
          150.1,
          isExpense: true,
        ),
        isFalse,
      );
    });

    test('farklı gün → false', () async {
      await insertFinance(date: '2026-07-20', amount: 150.0);

      expect(
        await dedup.financeExists(
          DateTime(2026, 7, 21),
          150.0,
          isExpense: true,
        ),
        isFalse,
      );
    });

    test('soft-deleted satır SAYILMAZ → false', () async {
      await insertFinance(date: '2026-07-20', amount: 150.0, deleted: true);

      expect(
        await dedup.financeExists(
          DateTime(2026, 7, 20),
          150.0,
          isExpense: true,
        ),
        isFalse,
      );
    });
    test(
      'D17 negatif: aynı gün+tutar farklı tür (gider↔gelir) eşleşmez',
      () async {
        await insertFinance(date: '2026-07-20', amount: 150.0);
        final day = DateTime(2026, 7, 20);
        expect(
          await dedup.financeExists(day, 150.0, isExpense: false),
          isFalse,
        );
        expect(await dedup.financeCount(day, 150.0, isExpense: false), 0);
      },
    );

    test(
      'D17 pozitif: gelir kaydı gelirle eşleşir, giderle eşleşmez',
      () async {
        await insertFinance(date: '2026-07-20', amount: 150.0, type: 'income');
        final day = DateTime(2026, 7, 20);
        expect(await dedup.financeExists(day, 150.0, isExpense: false), isTrue);
        expect(await dedup.financeExists(day, 150.0, isExpense: true), isFalse);
      },
    );

    test('D12 financeCount: özdeş kayıtları sayar, silinmişi saymaz', () async {
      await insertFinance(date: '2026-07-20', amount: 150.0);
      await insertFinance(date: '2026-07-20', amount: 150.0);
      await insertFinance(date: '2026-07-20', amount: 150.0, deleted: true);
      expect(
        await dedup.financeCount(DateTime(2026, 7, 20), 150.0, isExpense: true),
        2,
      );
    });
  });

  group('assetRecordExists', () {
    test('aynı varlık + gün + tutar → true', () async {
      final assetsRepo = AssetsRepository(db);
      final assetId = await assetsRepo.upsertAsset(
        name: 'Araba',
        kind: 'vehicle',
      );
      await assetsRepo.insertRecord(
        assetId: assetId,
        type: 'fuel',
        amount: 800.0,
        date: DateTime(2026, 7, 20),
      );

      expect(
        await dedup.assetRecordExists(assetId, DateTime(2026, 7, 20), 800.0),
        isTrue,
      );
    });

    test('amount null iken yalnız gün+varlık eşleşmesi aranır', () async {
      final assetsRepo = AssetsRepository(db);
      final assetId = await assetsRepo.upsertAsset(
        name: 'Araba',
        kind: 'vehicle',
      );
      await assetsRepo.insertRecord(
        assetId: assetId,
        type: 'service',
        date: DateTime(2026, 7, 20),
      );

      expect(
        await dedup.assetRecordExists(assetId, DateTime(2026, 7, 20), null),
        isTrue,
      );
    });

    test('farklı varlık → false', () async {
      final assetsRepo = AssetsRepository(db);
      final assetId = await assetsRepo.upsertAsset(
        name: 'Araba',
        kind: 'vehicle',
      );
      final otherId = await assetsRepo.upsertAsset(
        name: 'Motosiklet',
        kind: 'vehicle',
      );
      await assetsRepo.insertRecord(
        assetId: assetId,
        type: 'fuel',
        amount: 800.0,
        date: DateTime(2026, 7, 20),
      );

      expect(
        await dedup.assetRecordExists(otherId, DateTime(2026, 7, 20), 800.0),
        isFalse,
      );
    });

    test('soft-deleted kayıt SAYILMAZ → false', () async {
      final assetsRepo = AssetsRepository(db);
      final assetId = await assetsRepo.upsertAsset(
        name: 'Araba',
        kind: 'vehicle',
      );
      final recordId = await assetsRepo.insertRecord(
        assetId: assetId,
        type: 'fuel',
        amount: 800.0,
        date: DateTime(2026, 7, 20),
      );
      await assetsRepo.softDeleteRecord(recordId);

      expect(
        await dedup.assetRecordExists(assetId, DateTime(2026, 7, 20), 800.0),
        isFalse,
      );
    });
  });

  group('routineLogExists', () {
    test('aynı rutin + gün → true', () async {
      final routineRepo = RoutineRepository(db);
      final routineId = await routineRepo.createCustom(
        name: 'Meditasyon',
        moduleType: 'life',
        frequency: 'Her gün',
      );
      await routineRepo.markCompleted(routineId, DateTime(2026, 7, 20));

      expect(
        await dedup.routineLogExists(routineId, DateTime(2026, 7, 20)),
        isTrue,
      );
    });

    test('farklı gün → false', () async {
      final routineRepo = RoutineRepository(db);
      final routineId = await routineRepo.createCustom(
        name: 'Meditasyon',
        moduleType: 'life',
        frequency: 'Her gün',
      );
      await routineRepo.markCompleted(routineId, DateTime(2026, 7, 20));

      expect(
        await dedup.routineLogExists(routineId, DateTime(2026, 7, 21)),
        isFalse,
      );
    });

    test('farklı rutin → false', () async {
      final routineRepo = RoutineRepository(db);
      final routineId = await routineRepo.createCustom(
        name: 'Meditasyon',
        moduleType: 'life',
        frequency: 'Her gün',
      );
      final otherId = await routineRepo.createCustom(
        name: 'Egzersiz',
        moduleType: 'health',
        frequency: 'Her gün',
      );
      await routineRepo.markCompleted(routineId, DateTime(2026, 7, 20));

      expect(
        await dedup.routineLogExists(otherId, DateTime(2026, 7, 20)),
        isFalse,
      );
    });
  });
}
