import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/finance/finance_screen.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';

import '../ui05/finans_a_harness.dart' show finansAOverrides, pumpFinansA;

String _today() {
  final n = DateTime.now();
  return '${n.year.toString().padLeft(4, '0')}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
}

FinanceTransactionData _transaction(
  String type,
  double amount, {
  String note = '',
}) => FinanceTransactionData(
  id: '$type-$note',
  ownerRef: 'guest',
  date: _today(),
  type: type,
  amount: amount,
  category: 'User category $type',
  note: note,
  createdAt: DateTime(2026, 9, 8, 10, 30),
  updatedAt: DateTime(2026, 9, 8, 10, 30),
);

void main() {
  const cases = [
    (locale: 'en', symbol: r'$'),
    (locale: 'en', symbol: '₺'),
    (locale: 'tr', symbol: r'$'),
    (locale: 'tr', symbol: '€'),
  ];

  for (final config in cases) {
    testWidgets('hub ${config.locale}/${config.symbol} keeps cents and signs', (
      tester,
    ) async {
      final sym = config.symbol;
      final tr = config.locale == 'tr';
      await pumpFinansA(
        tester,
        const FinanceScreen(),
        language: config.locale,
        overrides: finansAOverrides(
          symbol: sym,
          due: const [
            SubscriptionView(
              id: 'due',
              title: 'User subscription',
              amount: 8.99,
              period: 'monthly',
              category: 'User category',
              currency: 'USD',
            ),
          ],
          txs: [
            _transaction('expense', 45.67),
            _transaction('income', 12.05),
            _transaction('savings', 0.50),
            _transaction('saving', 1.02),
            _transaction('investment_allocation', 3.10),
            _transaction('expense', 4.20, note: 'My original note'),
            _transaction('unknown_legacy_type', 5.60),
          ],
        ),
      );
      // Kuruş yuvarlanmaz; işaret yazıyla verilir (renk tek başına değil).
      expect(find.text('8,99 $sym'), findsOneWidget);
      for (final t in [
        '−45,67 $sym',
        '+12,05 $sym',
        '+0,50 $sym',
        '+1,02 $sym',
        '+3,10 $sym',
        '−4,20 $sym',
        '−5,60 $sym',
      ]) {
        expect(find.text(t), findsOneWidget, reason: t);
      }
      expect(find.textContaining('My original note'), findsOneWidget);
      expect(find.textContaining(tr ? 'Gelir ·' : 'Income ·'), findsOneWidget);
      expect(
        find.textContaining(tr ? 'Tasarruf ·' : 'Savings ·'),
        findsNWidgets(2),
      );
      expect(
        find.textContaining(tr ? 'Aktarım ·' : 'Transfer ·'),
        findsOneWidget,
      );
      expect(find.textContaining(tr ? 'Kayıt ·' : 'Record ·'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
