// LIFE-UI-05 Finans A: veri formu yok, dürüst sohbet satırı, para biçimi,
// güven metinleri, 12 pt alt sınır, 2x yazıda taşma yok.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/finance/finance_screen.dart';
import 'package:lifeos/features/finance/finance_transactions_screen.dart';
import 'package:lifeos/features/finance/providers/finance_a_providers.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/finance/screens/budget_screen.dart';
import 'package:lifeos/features/finance/screens/goals_screen.dart';
import 'package:lifeos/features/finance/screens/portfolio_screen.dart';
import 'package:lifeos/features/finance/screens/subscriptions_screen.dart';

import 'finans_a_harness.dart';

final _screens = <String, Widget Function()>{
  'Finans ana': () => const FinanceScreen(),
  'Hareketler': () => const FinanceTransactionsScreen(),
  'Hareket ayrıntısı': () =>
      FinanceTransactionDetailScreen(tx: sampleTxs.first),
  'Bütçe': () => const BudgetScreen(),
  'Kategori ayrıntısı': () =>
      BudgetCategoryDetailScreen(row: sampleBudgets.first),
  'Hedefler': () => const GoalsScreen(),
  'Hedef ayrıntısı': () => GoalDetailScreen(goal: sampleGoals.first),
  'Portföy': () => const PortfolioScreen(),
  'Varlık ayrıntısı': () => PortfolioAssetDetailScreen(
    asset: sampleAssets.first,
    portfolioTotal: 114400,
  ),
  'Abonelikler': () => const SubscriptionsScreen(),
  'Yaklaşan ödemeler': () => const UpcomingPaymentsScreen(),
};

/// Gider/gelir listesi olan ekranlar: yalnız burada "Sohbette ekle" dürüst.
const _listScreens = {'Finans ana', 'Hareketler'};

void main() {
  for (final e in _screens.entries) {
    group(e.key, () {
      testWidgets('form yok; sohbet satırı dürüst', (t) async {
        final pushed = await pumpFinansA(t, e.value());
        expect(find.byType(TextField), findsNothing);
        expect(find.byType(TextFormField), findsNothing);
        expect(find.byType(Form), findsNothing);
        expect(find.byKey(const ValueKey('life-chat-link')), findsOneWidget);
        if (_listScreens.contains(e.key)) {
          expect(find.text('Sohbette ekle'), findsOneWidget);
        } else {
          expect(find.text('Sohbette sor'), findsOneWidget);
          expect(find.text('Sohbette ekle'), findsNothing);
        }
        for (final bad in [
          'Sohbette kur',
          'Sohbette değiştir',
          'Sohbette düzelt',
        ]) {
          expect(find.text(bad), findsNothing);
        }
        await t.ensureVisible(find.byKey(const ValueKey('life-chat-link')));
        await t.tap(find.byKey(const ValueKey('life-chat-link')));
        await t.pumpAndSettle();
        expect(pushed, ['/chat']);
      });

      testWidgets('12 pt alt sınır, açık ve koyu', (t) async {
        await pumpFinansA(t, e.value());
        expectMinFont(t);
        await pumpFinansA(t, e.value(), brightness: Brightness.dark);
        expectMinFont(t);
        expect(t.takeException(), isNull);
      });

      testWidgets('2x yazıda taşma yok', (t) async {
        await pumpFinansA(t, e.value(), scale: 2);
        expect(t.takeException(), isNull);
        await pumpFinansA(t, e.value(), scale: 2, language: 'en');
        expect(t.takeException(), isNull);
      });
    });
  }

  testWidgets('Finans ana: para biçimi ve bölümler', (t) async {
    await pumpFinansA(t, const FinanceScreen());
    expect(find.text('+38.500 ₺'), findsWidgets);
    expect(find.text('−640 ₺'), findsOneWidget);
    expect(find.text('Hareketler'), findsOneWidget);
    expect(find.text('Kategori kuralları'), findsOneWidget);
    // Anahtar kapalıyken nakit akışı satırı yok.
    expect(find.text('Nakit akışı'), findsNothing);
  });

  testWidgets('Finans ana: bayrak açıkken nakit akışı satırı', (t) async {
    await pumpFinansA(
      t,
      const FinanceScreen(),
      overrides: finansAOverrides(forecast: true),
    );
    expect(find.text('Nakit akışı'), findsOneWidget);
  });

  testWidgets('Finans ana: boş durumlar nötr, vaat yok', (t) async {
    await pumpFinansA(
      t,
      const FinanceScreen(),
      overrides: finansAOverrides(txs: [], subs: [], goals: []),
    );
    expect(find.text('Bugün henüz hareket yok.'), findsOneWidget);
    expect(find.text('Henüz hedef yok.'), findsOneWidget);
    expect(find.text('Bu ay yaklaşan ödeme yok.'), findsOneWidget);
    expect(find.textContaining('yakında'), findsNothing);
  });

  testWidgets('Kuruşlu tutar yuvarlanmaz', (t) async {
    await pumpFinansA(
      t,
      const FinanceScreen(),
      overrides: finansAOverrides(
        txs: [finTx('k', 'expense', 45.67), finTx('l', 'income', 12.05)],
        symbol: r'$',
      ),
    );
    expect(find.text(r'−45,67 $'), findsOneWidget);
    expect(find.text(r'+12,05 $'), findsOneWidget);
  });

  testWidgets('Portföy: güven metinleri', (t) async {
    await pumpFinansA(t, const PortfolioScreen());
    expect(find.text('Yatırım tavsiyesi değildir.'), findsOneWidget);
    expect(find.text('Fiyatlar gecikmeli olabilir.'), findsOneWidget);
  });

  testWidgets('Varlık ayrıntısı: maliyete göre ↑ ve güven metni', (t) async {
    await pumpFinansA(
      t,
      PortfolioAssetDetailScreen(
        asset: sampleAssets.first,
        portfolioTotal: 114400,
      ),
    );
    expect(find.textContaining('↑'), findsWidgets);
    expect(find.text('Fiyatlar gecikmeli olabilir.'), findsOneWidget);
  });

  testWidgets('Bütçe: aşım ↑ ile de işaretli', (t) async {
    await pumpFinansA(t, const BudgetScreen());
    expect(find.textContaining('↑ %120'), findsOneWidget);
  });

  testWidgets('Bütçe: boş durum nötr', (t) async {
    await pumpFinansA(
      t,
      const BudgetScreen(),
      overrides: finansAOverrides(budgets: []),
    );
    expect(find.text('Henüz bütçe yok.'), findsOneWidget);
  });

  group('a category the app wrote itself reads in the language of the app', () {
    for (final (language, other) in [('en', 'Other'), ('tr', 'Diğer')]) {
      for (final stored in ['diğer', 'general', 'other']) {
        testWidgets('$stored in $language', (t) async {
          final tx = finTx('a', 'expense', 10, category: stored, note: 'N');
          await pumpFinansA(
            t,
            const FinanceTransactionsScreen(),
            overrides: finansAOverrides(txs: [tx]),
            language: language,
          );
          expect(find.text(other), findsOneWidget);
          expect(find.text(stored), findsNothing);
          await pumpFinansA(
            t,
            FinanceTransactionDetailScreen(tx: tx),
            language: language,
          );
          expect(find.text(other), findsWidgets);
          expect(find.text(stored), findsNothing);
        });
      }
    }

    testWidgets('a category the person named stays as named', (t) async {
      await pumpFinansA(
        t,
        const FinanceTransactionsScreen(),
        overrides: finansAOverrides(
          txs: [finTx('a', 'expense', 10, category: 'Yakıt')],
        ),
        language: 'en',
      );
      expect(find.text('Yakıt'), findsOneWidget);
    });

    testWidgets('last month: the words of all versions are one line', (
      t,
    ) async {
      await pumpFinansA(
        t,
        const FinanceScreen(),
        overrides: finansAOverrides(
          txs: [],
          month: const FinanceMonthSummary(
            income: 0,
            expenseByCategory: {},
            lastDay: 18,
            prevSameDayExpense: 0,
            prevMonthByCategory: {'diğer': 300, 'general': 400, 'Rent': 500},
            prevSameDayByCategory: {},
          ),
        ),
        language: 'en',
      );
      expect(find.text('Other'), findsOneWidget);
      expect(find.text('diğer'), findsNothing);
      expect(find.text('general'), findsNothing);
      expect(find.textContaining('700'), findsOneWidget);
    });
  });

  testWidgets('a goal shows the currency it was told in', (t) async {
    await pumpFinansA(
      t,
      const FinanceScreen(),
      overrides: finansAOverrides(
        goals: const [
          GoalView(
            id: 'g',
            name: 'trip',
            targetAmount: 2000,
            currentAmount: 0,
            monthlyContribution: 0,
            currency: 'EUR',
          ),
        ],
        symbol: r'$',
      ),
      language: 'en',
    );
    expect(find.textContaining('€'), findsOneWidget);
  });
}
