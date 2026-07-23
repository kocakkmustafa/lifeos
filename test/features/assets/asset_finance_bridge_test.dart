// v2 L5.4 — Varlık→finans köprüsü sözleşmesi: tek yazım, çift-kayıt
// imkânsız (existingFinanceTxId guard'ı), tutar yoksa yazım yok, T15
// silme-senkronu (txId doluysa doğru gün-normalize ile sil, null'sa no-op).
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/assets/domain/asset_finance_bridge.dart';

void main() {
  late List<Map<String, dynamic>> recorded;
  late List<Map<String, dynamic>> deleted;
  late List<Map<String, String?>> links;
  late AssetFinanceBridge bridge;

  setUp(() {
    recorded = [];
    deleted = [];
    links = [];
    bridge = AssetFinanceBridge(
      ({required amount, required category, required note, required date}) async {
        final id = 'tx-${recorded.length + 1}';
        recorded.add({
          'id': id,
          'amount': amount,
          'category': category,
          'note': note,
          'date': date,
        });
        return id;
      },
      ({required txId, required day}) async {
        deleted.add({'txId': txId, 'day': day});
      },
      (recordId, txId) async {
        links.add({'recordId': recordId, 'txId': txId});
      },
    );
  });

  test('köprü tek yazım yapar + setLink doğru id\'lerle çağrılır', () async {
    final txId = await bridge.bridgeRecord(
      recordId: 'rec-1',
      existingFinanceTxId: null,
      amount: 500,
      date: DateTime(2026, 7, 20),
      assetName: 'Honda Civic',
      recordTypeKey: 'fuel',
      categoryLabel: 'Araç',
    );

    expect(txId, 'tx-1');
    expect(recorded, hasLength(1));
    // Mühür denetimi P1-A regresyon kilidi: finansa yazılan kategori,
    // UI'dan geçirilen LOKALİZE etikettir — ham makine anahtarı değil.
    expect(recorded.single['category'], 'Araç');
    expect(links.single, {'recordId': 'rec-1', 'txId': 'tx-1'});
  });

  test('existingFinanceTxId doluysa İKİNCİ yazım yapılmaz — çift kayıt '
      'imkânsız', () async {
    final txId = await bridge.bridgeRecord(
      recordId: 'rec-1',
      existingFinanceTxId: 'tx-existing',
      amount: 500,
      date: DateTime(2026, 7, 20),
      assetName: 'Honda Civic',
      recordTypeKey: 'fuel',
      categoryLabel: 'Araç',
    );

    expect(txId, 'tx-existing');
    expect(recorded, isEmpty);
    expect(links, isEmpty);
  });

  test('amount null → yazım yok', () async {
    final txId = await bridge.bridgeRecord(
      recordId: 'rec-1',
      existingFinanceTxId: null,
      amount: null,
      date: DateTime(2026, 7, 20),
      assetName: 'Honda Civic',
      recordTypeKey: 'fuel',
      categoryLabel: 'Araç',
    );

    expect(txId, isNull);
    expect(recorded, isEmpty);
    expect(links, isEmpty);
  });

  test('amount <= 0 → yazım yok', () async {
    final txId = await bridge.bridgeRecord(
      recordId: 'rec-1',
      existingFinanceTxId: null,
      amount: 0,
      date: DateTime(2026, 7, 20),
      assetName: 'Honda Civic',
      recordTypeKey: 'fuel',
      categoryLabel: 'Araç',
    );

    expect(txId, isNull);
    expect(recorded, isEmpty);
  });

  test('silmede txId doluysa doğru txId + gün-normalize day ile silinir',
      () async {
    await bridge.onRecordDeleted(
      financeTxId: 'tx-1',
      date: DateTime(2026, 7, 20, 14, 33),
    );

    expect(deleted.single['txId'], 'tx-1');
    expect(deleted.single['day'], DateTime(2026, 7, 20));
  });

  test('silmede txId null → no-op', () async {
    await bridge.onRecordDeleted(financeTxId: null, date: DateTime(2026, 7, 20));

    expect(deleted, isEmpty);
  });

  test('not alanı assetName + recordTypeKey içerir', () async {
    await bridge.bridgeRecord(
      recordId: 'rec-1',
      existingFinanceTxId: null,
      amount: 250,
      date: DateTime(2026, 7, 20),
      assetName: 'Honda Civic',
      recordTypeKey: 'oil_change',
      categoryLabel: 'Araç',
    );

    expect(recorded.single['note'], contains('Honda Civic'));
    expect(recorded.single['note'], contains('oil_change'));
  });
}
