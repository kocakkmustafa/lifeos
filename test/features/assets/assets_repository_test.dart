// v2 L5 — Varlıklar repository sözleşmesi: CRUD, kaskad soft-delete,
// finans köprü-id döngüsü ve en-yakın-vade agregasyonu.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';

void main() {
  late AppDatabase db;
  late AssetsRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = AssetsRepository(db);
  });
  tearDown(() async => db.close());

  test('upsertAsset + getAssets temel CRUD', () async {
    final id = await repo.upsertAsset(
      name: 'Honda Civic',
      kind: 'vehicle',
      fuelType: 'gasoline',
    );

    final all = await repo.getAssets();
    expect(all, hasLength(1));
    expect(all.single.id, id);
    expect(all.single.name, 'Honda Civic');

    final single = await repo.getAsset(id);
    expect(single, isNotNull);
    expect(single!.fuelType, 'gasoline');
  });

  test('upsertAsset güncellemede createdAt EZİLMEZ', () async {
    final id = await repo.upsertAsset(name: 'Buzdolabı', kind: 'appliance');
    final first = await repo.getAsset(id);
    expect(first, isNotNull);

    await repo.upsertAsset(id: id, name: 'Buzdolabı v2', kind: 'appliance');
    final second = await repo.getAsset(id);

    expect(second, isNotNull);
    expect(second!.name, 'Buzdolabı v2');
    expect(second.createdAt, first!.createdAt);
  });

  test(
    'softDeleteAsset kaydı ve bağlı records/reminders kaskad siler',
    () async {
      final id = await repo.upsertAsset(name: 'Araba', kind: 'vehicle');
      await repo.insertRecord(
        assetId: id,
        type: 'service',
        date: DateTime(2026, 1, 1),
      );
      await repo.upsertReminder(
        assetId: id,
        kind: 'oil_change',
        dueDate: '2026-06-01',
      );

      await repo.softDeleteAsset(id);

      expect(await repo.getAsset(id), isNull);
      expect(await repo.getRecords(id), isEmpty);
      expect(await repo.getReminders(id), isEmpty);
      expect(await repo.getAssets(), isEmpty);
    },
  );

  test('softDeleteRecord silinen satırın financeTxId'
      "'sini döndürür", () async {
    final assetId = await repo.upsertAsset(name: 'Araba', kind: 'vehicle');
    final recordId = await repo.insertRecord(
      assetId: assetId,
      type: 'fuel',
      amount: 500,
      date: DateTime(2026, 1, 5),
      financeTxId: 'tx-123',
    );

    final returnedTxId = await repo.softDeleteRecord(recordId);

    expect(returnedTxId, 'tx-123');
    expect(await repo.getRecords(assetId), isEmpty);
  });

  test('setRecordFinanceTx köprü id\'sini günceller', () async {
    final assetId = await repo.upsertAsset(name: 'Araba', kind: 'vehicle');
    final recordId = await repo.insertRecord(
      assetId: assetId,
      type: 'fuel',
      date: DateTime(2026, 1, 5),
    );

    await repo.setRecordFinanceTx(recordId, 'tx-456');

    final records = await repo.getRecords(assetId);
    expect(records.single.financeTxId, 'tx-456');
  });

  test('updateMileage mileageKm\'i günceller', () async {
    final id = await repo.upsertAsset(
      name: 'Araba',
      kind: 'vehicle',
      mileageKm: 0,
    );

    await repo.updateMileage(id, 12345);

    final updated = await repo.getAsset(id);
    expect(updated!.mileageKm, 12345);
  });

  test('nearestDueDate reminder/sigorta/garanti karışık senaryoda en '
      'yakın gelecek tarihi bulur', () async {
    final now = DateTime(2026, 1, 10);
    final assetId = await repo.upsertAsset(
      name: 'Araba',
      kind: 'vehicle',
      warrantyUntil: '2026-01-15', // +5 gün — en yakın
      insuranceRenewal: '2026-01-20', // +10 gün
    );
    await repo.upsertReminder(
      assetId: assetId,
      kind: 'inspection',
      dueDate: '2026-01-25', // +15 gün
    );
    // Geçmiş bir hatırlatma — sonuca dahil edilmemeli.
    await repo.upsertReminder(
      assetId: assetId,
      kind: 'oil_change',
      dueDate: '2026-01-05', // -5 gün
    );

    final nearest = await repo.nearestDueDate(now: now);

    expect(nearest, DateTime(2026, 1, 15));
  });

  test('nearestDueDate hiç gelecek tarih yoksa null döner', () async {
    final now = DateTime(2026, 1, 10);
    await repo.upsertAsset(
      name: 'Araba',
      kind: 'vehicle',
      warrantyUntil: '2026-01-01',
    );

    final nearest = await repo.nearestDueDate(now: now);

    expect(nearest, isNull);
  });
}
