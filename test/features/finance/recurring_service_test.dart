// v2 L4.1 — tekrarlayan onay servisi sözleşmesi.
//
// Dürüstlük kilitleri: Onayla = vade tarihiyle TEK kayıt + ileri sarma;
// Atla = kayıt YOK, yalnız ileri sarma; gecikmiş vade bir sonraki GELECEK
// tarihe sarılır (sessiz çoklu kayıt asla üretilmez); ay-sonu clamp
// RecurrenceEngine'den gelir.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/finance/domain/recurring_service.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';

SubscriptionView _sub({
  String period = 'monthly',
  String? due,
  String txType = 'expense',
  double amount = 100,
}) => SubscriptionView(
  id: 's1',
  title: 'Kira',
  amount: amount,
  period: period,
  category: 'konut',
  currency: 'TRY',
  nextChargeDate: due,
  kind: 'rent',
  txType: txType,
);

void main() {
  late List<Map<String, Object?>> records;
  late List<(String, String)> advances;
  late RecurringService svc;

  setUp(() {
    records = [];
    advances = [];
    svc = RecurringService(
      ({required type, required amount, category, note, date}) async =>
          records.add({
            'type': type,
            'amount': amount,
            'category': category,
            'note': note,
            'date': date,
          }),
      (id, next) async => advances.add((id, next)),
    );
  });

  test('onayla: vade tarihiyle tek kayıt + aylık vade ileri sarılır', () async {
    await svc.confirm(_sub(due: '2026-07-15'), now: DateTime(2026, 7, 19));

    expect(records.single['type'], 'expense');
    expect(records.single['amount'], 100);
    expect(records.single['note'], 'Kira');
    expect(records.single['date'], DateTime(2026, 7, 15));
    expect(advances.single, ('s1', '2026-08-15'));
  });

  test('atla: kayıt YAZILMAZ, yalnız vade ileri sarılır', () async {
    await svc.skip(_sub(due: '2026-07-19'), now: DateTime(2026, 7, 19));

    expect(records, isEmpty);
    expect(advances.single, ('s1', '2026-08-19'));
  });

  test(
    'çok gecikmiş vade: bir sonraki GELECEK tarihe sarılır (tek karar)',
    () async {
      // 3 ay önce vadesi geçmiş aylık kira — onay tek kayıt üretir, vade
      // geçmişte kalan tekrarlara takılmadan geleceğe sarılır.
      await svc.confirm(_sub(due: '2026-04-10'), now: DateTime(2026, 7, 19));

      expect(records.length, 1);
      expect(advances.single.$2, '2026-08-10');
    },
  );

  test('maaş (income) akışı gelir olarak kaydedilir', () async {
    await svc.confirm(
      _sub(txType: 'income', due: '2026-07-01', amount: 5000),
      now: DateTime(2026, 7, 19),
    );

    expect(records.single['type'], 'income');
    expect(advances.single.$2, '2026-08-01');
  });

  test(
    'ay-sonu clamp motordan gelir (31 → Şubat sonu değil taşma yok)',
    () async {
      await svc.skip(_sub(due: '2026-01-31'), now: DateTime(2026, 2, 1));
      expect(advances.single.$2, '2026-02-28');
    },
  );
}
