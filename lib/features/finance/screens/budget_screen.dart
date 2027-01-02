import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/domain/finance/finance_category.dart';
import 'package:lifeos/features/finance/data/finance_prefs_store.dart';
import 'package:lifeos/features/finance/domain/services/budget_engine.dart';
import 'package:lifeos/features/finance/domain/services/currency_service.dart';
import 'package:lifeos/features/finance/finance_a_parts.dart';
import 'package:lifeos/features/finance/finance_display.dart';
import 'package:lifeos/features/finance/finance_transactions_screen.dart'
    show finNoteLine;
import 'package:lifeos/features/finance/providers/finance_a_providers.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_finans_a.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/open_choice_of.dart';

/// `/finance/budget` — Gümüş Erik Bütçe (tuval Finans2). Limitler Drift
/// `FinanceBudgets`'ten, gerçekleşenler `financeTransactions` gider
/// toplamlarından gelir. Bütçe kurma/değiştirme formu yok; sohbet bütçe
/// limiti yazmaz, bu yüzden bağlantı "Sohbette sor"dur.
class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final async = ref.watch(budgetsProvider);
    return LifeScreenScaffold(
      title: s.finBudgetTitle,
      showBack: true,
      child: ListView(
        padding: kFinPadding,
        children: [
          finAsync(
            context,
            async,
            s.finLoadError,
            (rows) => rows.isEmpty
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FinNote(s.finNoBudgets),
                      _Methodology(rows: rows),
                    ],
                  )
                : _Content(rows: rows),
          ),
          const SizedBox(height: LifeTokens.space4),
          LifeChatLink(label: s.chatAsk),
        ],
      ),
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content({required this.rows});
  final List<BudgetRow> rows;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final p = LifePalette.of(context);
    final symbol = CurrencyService.symbol(rows.first.currency);
    final now = DateTime.now();
    final counted = [
      for (final r in rows)
        if (r.counted) r,
    ];
    final spent = rows.fold<double>(0, (a, r) => a + r.actual);
    final limit = counted.fold<double>(0, (a, r) => a + r.limit);
    final ratio = limit <= 0 ? 0.0 : spent / limit;
    final days = financeDaysIn(financeMonthStart(now));
    final dayPct = (now.day / days * 100).round();
    final over = [
      for (final r in counted)
        if (r.actual > r.limit) r,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LifeHeroCard(
          label: s.finBudgetMonth(finMonthName(context, now)),
          value: formatFinanceMoney(spent, symbol: symbol),
          caption:
              '${s.finBudgetOfLimit(formatFinanceMoney(limit, symbol: symbol))} · '
              '${s.finBudgetSpentPct((ratio * 100).round(), now.day, dayPct)}',
          progress: ratio,
        ),
        const OpenChoiceTotalNote(form: 'finance_budget'),
        _Methodology(rows: rows),
        FinSection(s.finBudgetCategories),
        FinRows(
          rows: [
            for (var i = 0; i < rows.length; i++)
              FinRow(
                title: finCategory(context, rows[i].category),
                value: rows[i].counted
                    ? '${formatFinanceMoney(rows[i].actual, symbol: symbol)} / ${formatFinanceMoney(rows[i].limit, symbol: symbol)}'
                    : formatFinanceMoney(rows[i].actual, symbol: symbol),
                bar: rows[i].counted ? rows[i].ratio.clamp(0.0, 1.0) : null,
                extra: OpenChoiceOf(form: 'finance_budget', rowId: rows[i].id),
                caption: !rows[i].counted
                    ? null
                    : rows[i].actual > rows[i].limit
                    ? s.finOverPctLine(
                        (rows[i].ratio * 100).round(),
                        formatFinanceMoney(
                          rows[i].actual - rows[i].limit,
                          symbol: symbol,
                        ),
                      )
                    : s.finPctLine((rows[i].ratio * 100).round()),
                captionColor: rows[i].counted && rows[i].actual > rows[i].limit
                    ? p.danger
                    : null,
                divider: i != rows.length - 1,
                onTap: !rows[i].counted
                    ? null
                    : () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              BudgetCategoryDetailScreen(row: rows[i]),
                        ),
                      ),
              ),
          ],
        ),
        for (final r in over.take(2)) ...[
          const SizedBox(height: LifeTokens.space3),
          LifeInsightCard(
            tag: s.finBudgetTag,
            text: s.finBudgetOverText(
              finCategory(context, r.category),
              formatFinanceMoney(r.actual - r.limit, symbol: symbol),
            ),
          ),
        ],
      ],
    );
  }
}

/// Yöntem seçimi bir ayar seçimidir (cihaz içi tercih); bütçe satırı yazmaz.
class _Methodology extends ConsumerWidget {
  const _Methodology({required this.rows});
  final List<BudgetRow> rows;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final p = LifePalette.of(context);
    final method =
        ref.watch(budgetMethodologyProvider).value ?? budgetMethodFlat;
    final income = ref.watch(monthlyIncomeProvider).value ?? 0;
    final symbol = rows.isEmpty
        ? (ref.watch(currencySymbolProvider).value ?? r'$')
        : CurrencyService.symbol(rows.first.currency);
    final chips = <(String, String)>[
      (budgetMethodFlat, s.finMethodFlat),
      (budgetMethodFiftyThirtyTwenty, s.finMethod503020),
      (budgetMethodZeroBased, s.finMethodZero),
    ];

    Widget? detail;
    if (method == budgetMethodZeroBased ||
        method == budgetMethodFiftyThirtyTwenty) {
      if (income <= 0) {
        detail = FinNote(s.finNoIncomeNote);
      } else if (method == budgetMethodFiftyThirtyTwenty) {
        final targets = [
          (s.finNeeds, income * .5),
          (s.finWants, income * .3),
          (s.finSavingsBucket, income * .2),
        ];
        detail = FinRows(
          rows: [
            for (var i = 0; i < targets.length; i++)
              FinKv(
                targets[i].$1,
                formatFinanceMoney(targets[i].$2, symbol: symbol),
                divider: i != targets.length - 1,
              ),
          ],
        );
      } else {
        final unassigned = const BudgetEngine().calculateUnassigned(
          totalIncome: income,
          envelopes: [
            for (final r in rows)
              if (r.counted)
                EnvelopeState(
                  id: r.id,
                  name: r.category,
                  allocatedAmount: r.limit,
                  spentAmount: r.actual,
                  rolloverAmount: 0,
                  allowRollover: false,
                ),
          ],
        );
        final text = unassigned.abs() < .01
            ? s.finAllAssigned
            : unassigned > 0
            ? s.finUnassigned(formatFinanceMoney(unassigned, symbol: symbol))
            : '↑ ${s.finOverAssigned(formatFinanceMoney(-unassigned, symbol: symbol))}';
        detail = LifeCard(
          child: Text(
            text,
            style: LifeType.body(
              context,
            ).copyWith(color: unassigned < -.01 ? p.danger : null),
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FinSection(s.finMethodLabel),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final (key, label) in chips)
              LifeChip(
                label: label,
                selected: method == key,
                onTap: () async {
                  await persistBudgetMethodology(key);
                  ref.invalidate(budgetMethodologyProvider);
                },
              ),
          ],
        ),
        ?(detail == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(top: LifeTokens.space3),
                child: detail,
              )),
      ],
    );
  }
}

/// Kategori ayrıntısı (tuval Finans2, ikinci pano): ay toplamı, geçen ayın
/// aynı günü, haftalık dağılım ve en çok harcanan yerler.
class BudgetCategoryDetailScreen extends ConsumerWidget {
  const BudgetCategoryDetailScreen({super.key, required this.row});
  final BudgetRow row;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final symbol = CurrencyService.symbol(row.currency);
    final now = DateTime.now();
    final month = financeMonthStart(now);
    final sum = ref.watch(financeMonthSummaryProvider(month)).value;
    final txs = ref.watch(financeMonthTransactionsProvider(month)).value;
    final category = financeCategoryKey(row.category);
    final mine = [
      for (final t in txs ?? const [])
        if (t.type == 'expense' && financeCategoryKey(t.category) == category)
          t,
    ];
    final weeks = ((now.day - 1) ~/ 7) + 1;
    final byWeek = List<double>.filled(weeks, 0);
    final merchants = <String, (int, double)>{};
    for (final t in mine) {
      final d = DateTime.tryParse(t.date);
      if (d != null) {
        final w = ((d.day - 1) ~/ 7);
        if (w < weeks) byWeek[w] += t.amount;
      }
      final key = finNoteLine(t.note);
      if (key.isNotEmpty) {
        final cur = merchants[key] ?? (0, 0.0);
        merchants[key] = (cur.$1 + 1, cur.$2 + t.amount);
      }
    }
    final top = merchants.entries.toList()
      ..sort((a, b) => b.value.$2.compareTo(a.value.$2));
    final prevSame = sum == null
        ? null
        : foldUntoldCategories(sum.prevSameDayByCategory)[category];
    final over = row.actual > row.limit;
    return LifeScreenScaffold(
      title: finCategory(context, row.category),
      showBack: true,
      child: ListView(
        padding: kFinPadding,
        children: [
          LifeHeroCard(
            label: s.finCategoryHeader(
              finCategory(context, row.category),
              finMonthName(context, now),
            ),
            value: formatFinanceMoney(row.actual, symbol: symbol),
            caption:
                '${s.finBudgetOfLimit(formatFinanceMoney(row.limit, symbol: symbol))} · '
                '${s.finPctLine((row.ratio * 100).round())}',
            progress: row.ratio,
            stats: [
              LifeHeroStat(
                over ? s.finOver : s.finRemaining,
                formatFinanceMoney(
                  over ? row.actual - row.limit : row.remaining,
                  symbol: symbol,
                ),
              ),
              if (prevSame != null)
                LifeHeroStat(
                  s.finLastMonthSameDay,
                  formatFinanceMoney(prevSame, symbol: symbol),
                ),
            ],
          ),
          if (over) ...[
            const SizedBox(height: LifeTokens.space3),
            LifeInsightCard(
              tag: s.finBudgetTag,
              text: s.finBudgetOverText(
                finCategory(context, row.category),
                formatFinanceMoney(row.actual - row.limit, symbol: symbol),
              ),
            ),
          ],
          FinSection(s.finWeekly),
          if (mine.isEmpty)
            FinNote(s.finNoCategoryTx)
          else
            LifeCard(
              child: LifeColumnChart(
                values: byWeek,
                labels: [for (var i = 0; i < weeks; i++) s.finWeekShort(i + 1)],
                semanticLabel: s.finWeeklyChart(
                  finCategory(context, row.category),
                ),
              ),
            ),
          if (top.isNotEmpty) ...[
            FinSection(s.finTopMerchants),
            FinRows(
              rows: [
                for (var i = 0; i < top.length && i < 3; i++)
                  FinRow(
                    title: top[i].key,
                    subtitle: s.finPurchases(top[i].value.$1),
                    value: formatFinanceMoney(top[i].value.$2, symbol: symbol),
                    divider: i != (top.length < 3 ? top.length : 3) - 1,
                  ),
              ],
            ),
          ],
          const SizedBox(height: LifeTokens.space4),
          LifeChatLink(label: s.chatAsk),
        ],
      ),
    );
  }
}
