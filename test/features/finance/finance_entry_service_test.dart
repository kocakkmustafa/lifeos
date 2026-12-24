// v2 L4.0 — tek-yazar köprü sözleşmesi.
//
// Dürüstlük kilitleri: her kayıt İKİ yüzeye (Hive Today + Drift hub) AYNI id
// ile yazılır; Drift tarafında kategori boşsa 'general' (kolon non-null);
// tarih gün-bucket'lı ve 'yyyy-MM-dd' formatlı; targetAssetId Hive'a taşınır.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';

void main() {
  late List<DailyFinanceEntry> hive;
  late List<FinanceTransaction> drift;
  late FinanceEntryService svc;

  setUp(() {
    hive = [];
    drift = [];
    svc = FinanceEntryService(
      (e) async => hive.add(e),
      (tx) async => drift.add(tx),
    );
  });

  test(
    'kayıt iki yüzeye AYNI id ile düşer; tarih bucket + yyyy-MM-dd',
    () async {
      final returnedId = await svc.record(
        type: FinanceEntryType.expense,
        amount: 45,
        note: 'kahve',
        date: DateTime(2026, 7, 19, 14, 33),
      );

      expect(hive.single.id, drift.single.id);
      expect(returnedId, hive.single.id);
      expect(returnedId, drift.single.id);
      expect(hive.single.date, DateTime(2026, 7, 19)); // gün bucket
      expect(drift.single.date, '2026-07-19');
      expect(drift.single.type, FinanceEntryType.expense);
      expect(drift.single.amount, 45);
      expect(drift.single.note, 'kahve');
    },
  );

  test(
    'kategori boşsa Drift tarafı general fallback (kolon non-null)',
    () async {
      await svc.record(type: FinanceEntryType.income, amount: 1000);

      expect(hive.single.category, isNull); // Hive nullable — dürüst boş
      expect(drift.single.category, 'general');
    },
  );

  test('kategori ve targetAssetId geçirilir', () async {
    await svc.record(
      type: FinanceEntryType.savings,
      amount: 500,
      category: 'Birikim',
      targetAssetId: 'asset-1',
    );

    expect(hive.single.category, 'Birikim');
    expect(hive.single.targetAssetId, 'asset-1');
    expect(drift.single.category, 'Birikim');
  });
}
