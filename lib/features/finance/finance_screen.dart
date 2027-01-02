import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';

import 'package:lifeos/domain/finance/finance_category.dart';
import 'package:lifeos/features/finance/domain/recurring_service.dart';
import 'package:lifeos/features/finance/domain/services/currency_service.dart';
import 'package:lifeos/features/finance/finance_a_parts.dart';
import 'package:lifeos/features/finance/finance_display.dart';
import 'package:lifeos/features/finance/finance_transactions_screen.dart';
import 'package:lifeos/features/finance/providers/cashflow_scenario_providers.dart';
import 'package:lifeos/features/finance/providers/finance_a_providers.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/finance/screens/subscriptions_screen.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_finans_a.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/open_choice_of.dart';

/// `/finance` — Gümüş Erik Finans ana (tuval Finans). Ekran gösterir, sohbet
/// yazar: işlem ekleme formu yok; "Bugün" listesi Drift `financeTransactions`
/// tablosunu okur ve sohbet gider/gelir türünü aynı tabloya yazar.
class FinanceScreen extends ConsumerWidget {
  const FinanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    return LifeScreenScaffold(
      title: s.finTitle,
      trailing: LifeChip(
        label: s.finTransactions,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const FinanceTransactionsScreen(),
          ),
        ),
      ),
      child: ListView(
        padding: kFinPadding,
        children: [
          _Hero(),
          _DueCard(),
          _UpcomingCard(),
          _GoalsCard(),
          _LastMonthCard(),
          _ReflectionCard(),
          _TodayCard(),
          const SizedBox(height: LifeTokens.space4),
          LifeChatLink(label: s.chatAdd),
          FinSection(s.finSectionsLabel),
          _SectionLinks(),
        ],
      ),
    );
  }
}

DateTime _thisMonth(WidgetRef ref) =>
    financeMonthStart(ref.watch(appDayProvider));

class _Hero extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final symbol = ref.watch(currencySymbolProvider).value ?? r'$';
    final async = ref.watch(financeMonthSummaryProvider(_thisMonth(ref)));
    final month = finMonthName(context, _thisMonth(ref));
    return finAsync(context, async, s.finLoadError, (sum) {
      String? caption;
      if (sum.isEmpty) {
        caption = s.finNoMonthActivity;
      } else if (sum.prevSameDayExpense > 0) {
        final diff = sum.expense - sum.prevSameDayExpense;
        if (diff.abs() >= 0.5) {
          final amount = formatFinanceMoney(diff.abs(), symbol: symbol);
          caption = diff < 0
              ? s.finLessThanLast(amount)
              : s.finMoreThanLast(amount);
        }
      }
      return LifeHeroCard(
        label: s.finMonthRemaining(month),
        value: formatFinanceMoney(sum.remaining, symbol: symbol),
        caption: caption,
        stats: [
          LifeHeroStat(
            s.finIncome,
            formatFinanceMoney(sum.income, symbol: symbol, signed: true),
          ),
          LifeHeroStat(
            s.finExpense,
            formatFinanceMoney(-sum.expense, symbol: symbol),
          ),
          LifeHeroStat(
            s.finLastMonthSameDay,
            formatFinanceMoney(sum.prevSameDayExpense, symbol: symbol),
          ),
        ],
      );
    });
  }
}

/// Vadesi gelenler: tek dokunuş Onayla/Atla. Sessiz otomatik kayıt YOK; boşken
/// görünmez. Form değil, onay düğmesidir.
class _DueCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final due = ref.watch(dueSubscriptionsProvider).value ?? const [];
    final symbol = ref.watch(currencySymbolProvider).value ?? r'$';
    if (due.isEmpty) return const SizedBox.shrink();
    final p = LifePalette.of(context);

    Future<void> confirm(SubscriptionView sub) async {
      await ref.read(recurringServiceProvider).confirm(sub);
      ref.invalidate(dueSubscriptionsProvider);
      ref.invalidate(todayTransactionsProvider);
      ref.invalidate(subscriptionsProvider);
      ref.invalidate(financeMonthSummaryProvider);
      ref.invalidate(financeMonthTransactionsProvider);
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(s.finDueLogged(sub.title))));
    }

    Future<void> skip(SubscriptionView sub) async {
      await ref.read(recurringServiceProvider).skip(sub);
      ref.invalidate(dueSubscriptionsProvider);
      ref.invalidate(subscriptionsProvider);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FinSection(s.finDueTitle),
        LifeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final sub in due) ...[
                Text(sub.title, style: LifeType.body(context)),
                Text(
                  formatFinanceMoney(sub.amount, symbol: symbol),
                  style: LifeType.numCaption(context),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(
                          kLifeTouchTarget,
                          kLifeTouchTarget,
                        ),
                        foregroundColor: p.inkSecondary,
                      ),
                      onPressed: () => skip(sub),
                      child: Text(s.finDueSkip),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(
                          kLifeTouchTarget,
                          kLifeTouchTarget,
                        ),
                        foregroundColor: p.accentText,
                      ),
                      onPressed: () => confirm(sub),
                      child: Text(
                        s.finDueConfirm,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _UpcomingCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final symbol = ref.watch(currencySymbolProvider).value ?? r'$';
    final subs = ref.watch(subscriptionsProvider).value ?? const [];
    final now = ref.watch(appDayProvider);
    final today = DateTime(now.year, now.month, now.day);
    final upcoming = [
      for (final sub in finPayments(subs))
        if (!finParseDate(sub.nextChargeDate)!.isBefore(today) &&
            finParseDate(sub.nextChargeDate)!.month == now.month &&
            finParseDate(sub.nextChargeDate)!.year == now.year)
          sub,
    ];
    final total = upcoming.fold<double>(
      0,
      (a, b) => b.counted ? a + b.amount : a,
    );
    void openAll() => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const UpcomingPaymentsScreen()),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FinSection(
          upcoming.isEmpty
              ? s.finUpcomingTitle
              : s.finUpcomingHeader(formatFinanceMoney(total, symbol: symbol)),
        ),
        if (upcoming.isEmpty)
          FinNote(s.finNoUpcoming)
        else
          FinRows(
            rows: [
              for (final sub in upcoming.take(3))
                FinRow(
                  title: sub.title,
                  subtitle: finDayMonth(
                    context,
                    finParseDate(sub.nextChargeDate)!,
                  ),
                  value: sub.counted
                      ? formatFinanceMoney(sub.amount, symbol: symbol)
                      : null,
                  onTap: openAll,
                ),
              FinRow(title: s.finSeeAll, onTap: openAll, divider: false),
            ],
          ),
        OpenChoiceTotalNote(
          form: 'recurring_payment',
          only: {for (final x in upcoming) x.id},
        ),
      ],
    );
  }
}

class _GoalsCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final goals = ref.watch(goalsProvider).value ?? const <GoalView>[];
    final now = ref.watch(appDayProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FinSection(s.finGoalsSection),
        if (goals.isEmpty)
          FinNote(s.finNoGoals)
        else
          FinRows(
            rows: [
              for (var i = 0; i < goals.length && i < 2; i++)
                _goalRow(
                  context,
                  s,
                  goals[i],
                  now,
                  last: i == 1 || i == goals.length - 1,
                ),
            ],
          ),
      ],
    );
  }

  Widget _goalRow(
    BuildContext context,
    LifeStrings s,
    GoalView g,
    DateTime now, {
    required bool last,
  }) {
    final ratio = g.targetAmount <= 0 ? 0.0 : g.currentAmount / g.targetAmount;
    return Consumer(
      builder: (context, ref, _) {
        final profile = ref.watch(currencySymbolProvider).value ?? r'$';
        // A goal keeps the currency it was told in.
        final symbol = g.currencyTold
            ? CurrencyService.symbol(g.currency)
            : profile;
        final eta = finGoalEta(g, now);
        final text = g.targetAmount - g.currentAmount <= 0
            ? s.finEtaDone
            : eta == null
            ? s.finEtaNone
            : s.finEtaAt(finMonthYear(context, eta));
        return FinRow(
          title: g.name,
          value: g.counted
              ? '${formatFinanceMoney(g.currentAmount, symbol: symbol)} / ${formatFinanceMoney(g.targetAmount, symbol: symbol)}'
              : null,
          bar: g.counted ? ratio : null,
          caption: g.counted ? text : null,
          extra: OpenChoiceOf(form: 'finance_goal', rowId: g.id),
          divider: !last,
          onTap: () => context.push('/finance/goals'),
        );
      },
    );
  }
}

class _LastMonthCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final symbol = ref.watch(currencySymbolProvider).value ?? r'$';
    final sum = ref.watch(financeMonthSummaryProvider(_thisMonth(ref))).value;
    if (sum == null || sum.prevMonthByCategory.isEmpty) {
      return const SizedBox.shrink();
    }
    final now = ref.watch(appDayProvider);
    final prev = DateTime(now.year, now.month - 1);
    final entries = foldUntoldCategories(
      sum.prevMonthByCategory,
    ).entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final top = entries.take(3).toList();
    final max = top.first.value <= 0 ? 1.0 : top.first.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FinSection(
          s.finLastMonthHeader(
            finMonthName(context, prev),
            formatFinanceMoney(sum.prevMonthExpense, symbol: symbol),
          ),
        ),
        FinRows(
          rows: [
            for (var i = 0; i < top.length; i++)
              FinRow(
                title: finCategory(context, top[i].key),
                value: formatFinanceMoney(top[i].value, symbol: symbol),
                bar: top[i].value / max,
                divider: i != top.length - 1,
              ),
          ],
        ),
      ],
    );
  }
}

/// Hafta sonu yansıması: veri-kanıtlı, yargısız gözlem. Not yazma formu
/// kalktı (sohbet günlük yazmaz); kart yalnız gösterir.
class _ReflectionCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    if (ref.watch(appDayProvider).weekday < DateTime.saturday) {
      return const SizedBox.shrink();
    }
    final data = ref.watch(weeklyReflectionProvider).value;
    if (data == null || data.done || data.total <= 0) {
      return const SizedBox.shrink();
    }
    final symbol = ref.watch(currencySymbolProvider).value ?? r'$';
    return Padding(
      padding: const EdgeInsets.only(top: LifeTokens.space5),
      child: LifeInsightCard(
        tag: s.finReflectTag,
        text: s.finReflectText(
          formatFinanceMoney(data.total, symbol: symbol),
          switch (data.topCategory) {
            final top? => finCategory(context, top),
            null => '—',
          },
        ),
      ),
    );
  }
}

class _TodayCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final symbol = ref.watch(currencySymbolProvider).value ?? r'$';
    final async = ref.watch(todayTransactionsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FinSection(s.finToday),
        finAsync(context, async, s.finLoadError, (txs) {
          if (txs.isEmpty) return FinNote(s.finNoTxToday);
          return FinRows(
            rows: [
              for (var i = 0; i < txs.length; i++)
                buildFinTxRow(
                  context,
                  txs[i],
                  symbol,
                  divider: i != txs.length - 1,
                ),
            ],
          );
        }),
      ],
    );
  }
}

class _SectionLinks extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final forecast = ref.watch(cashflowForecastEnabledProvider);
    final items = <(String, String)>[
      (s.finBudgetTitle, '/finance/budget'),
      (s.finGoalsTitle, '/finance/goals'),
      (s.finPortfolioTitle, '/finance/portfolio'),
      (s.finSubsTitle, '/finance/subscriptions'),
      (s.finRulesRow, '/settings/finance-rules'),
      if (forecast) (s.finCashflowRow, '/finance/forecast'),
      (s.finTplBudget, '/templates/library/budget'),
      (s.finTplInvest, '/templates/library/investment'),
      (s.finTplDebt, '/templates/library/debt'),
    ];
    return FinRows(
      rows: [
        for (var i = 0; i < items.length; i++)
          FinRow(
            title: items[i].$1,
            divider: i != items.length - 1,
            onTap: () => context.push(items[i].$2),
          ),
      ],
    );
  }
}
