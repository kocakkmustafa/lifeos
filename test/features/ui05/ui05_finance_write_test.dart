// LIFE-UI-05 inceleme düzeltmeleri: yazım sonrası finans sağlayıcıları yeni
// değeri okur; başka ayın hareketinde "Bütçeye etkisi" yok; sonlu olmayan
// tutar çökertmez.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/finance/finance_display.dart';
import 'package:lifeos/features/finance/finance_invalidate.dart';
import 'package:lifeos/features/finance/finance_transactions_screen.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';

import 'finans_a_harness.dart';

String _d(DateTime t) =>
    '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

void main() {
  test('invalidateFinanceProviders: yazımdan sonra yeniden okur', () async {
    var income = 100.0;
    var txs = [finTx('a', 'expense', 10)];
    final c = ProviderContainer(
      overrides: [
        monthlyIncomeProvider.overrideWith((_) async => income),
        todayTransactionsProvider.overrideWith((_) async => txs),
      ],
    );
    addTearDown(c.dispose);
    final s1 = c.listen(monthlyIncomeProvider, (_, _) {});
    final s2 = c.listen(todayTransactionsProvider, (_, _) {});
    addTearDown(s1.close);
    addTearDown(s2.close);
    expect(await c.read(monthlyIncomeProvider.future), 100);
    expect((await c.read(todayTransactionsProvider.future)).length, 1);
    // Sohbet / Nehir / fiş yeni gelir ve gider yazdı.
    income = 250;
    txs = [finTx('a', 'expense', 10), finTx('b', 'income', 150)];
    invalidateFinanceProviders(c.invalidate);
    expect(await c.read(monthlyIncomeProvider.future), 250);
    expect((await c.read(todayTransactionsProvider.future)).length, 2);
  });

  test('formatFinanceMoney sonlu olmayan değerde çökmez', () {
    expect(formatFinanceMoney(double.infinity, symbol: '₺'), '—');
    expect(formatFinanceMoney(double.nan, symbol: '₺'), '—');
    expect(
      formatFinanceMoney(-double.infinity, symbol: '₺', signed: true),
      '—',
    );
    expect(formatFinanceMoney(8.99, symbol: '₺'), '8,99 ₺');
  });

  testWidgets('Bütçeye etkisi: başka ayın hareketinde gizli', (t) async {
    final old = finTx('o', 'expense', 640, date: '2025-01-05');
    await pumpFinansA(t, FinanceTransactionDetailScreen(tx: old));
    expect(find.textContaining('BÜTÇEYE ETKİSİ'), findsNothing);
  });

  testWidgets('Bütçeye etkisi: bu ayın hareketinde görünür', (t) async {
    final now = finTx('n', 'expense', 640, date: _d(DateTime.now()));
    await pumpFinansA(t, FinanceTransactionDetailScreen(tx: now));
    expect(find.textContaining('BÜTÇEYE ETKİSİ'), findsOneWidget);
  });
}
