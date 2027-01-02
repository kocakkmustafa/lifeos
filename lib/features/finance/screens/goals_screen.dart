import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/finance/domain/services/currency_service.dart';
import 'package:lifeos/features/finance/finance_a_parts.dart';
import 'package:lifeos/features/finance/finance_display.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_finans_a.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/open_choice_of.dart';

String _etaText(BuildContext context, LifeStrings s, GoalView g) {
  if (g.targetAmount - g.currentAmount <= 0) return s.finEtaDone;
  final eta = finGoalEta(g, DateTime.now());
  return eta == null ? s.finEtaNone : s.finEtaAt(finMonthYear(context, eta));
}

/// `/finance/goals` — Gümüş Erik Hedefler (tuval Finans3). Hedef kurma ve
/// katkı ekleme sohbetin yazabildiği bir tür değil: bağlantı "Sohbette sor".
class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final async = ref.watch(goalsProvider);
    return LifeScreenScaffold(
      title: s.finGoalsTitle,
      showBack: true,
      child: ListView(
        padding: kFinPadding,
        children: [
          finAsync(
            context,
            async,
            s.finLoadError,
            (goals) =>
                goals.isEmpty ? FinNote(s.finNoGoals) : _Content(goals: goals),
          ),
          const SizedBox(height: LifeTokens.space4),
          LifeChatLink(label: s.chatAsk),
        ],
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.goals});
  final List<GoalView> goals;

  static String _value(GoalView g) {
    final symbol = CurrencyService.symbol(g.currency);
    return '${formatFinanceMoney(g.currentAmount, symbol: symbol)} / ${formatFinanceMoney(g.targetAmount, symbol: symbol)}';
  }

  @override
  Widget build(BuildContext context) {
    final s = LifeStrings.of(context);
    final counted = [
      for (final g in goals)
        if (g.counted) g,
    ];
    final first = (counted.isEmpty ? goals : counted).first;
    final same = counted.every((g) => g.currency == first.currency);
    final symbol = CurrencyService.symbol(first.currency);
    final cur = counted.fold<double>(0, (a, g) => a + g.currentAmount);
    final tgt = counted.fold<double>(0, (a, g) => a + g.targetAmount);
    final monthly = counted.fold<double>(
      0,
      (a, g) => a + g.monthlyContribution,
    );
    final avg = counted.isEmpty
        ? 0.0
        : counted.fold<double>(
                0,
                (a, g) =>
                    a +
                    (g.targetAmount <= 0
                        ? 0
                        : g.currentAmount / g.targetAmount),
              ) /
              counted.length;
    final ratio = same ? (tgt <= 0 ? 0.0 : cur / tgt) : avg;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LifeHeroCard(
          label: s.finTotalGoalProgress,
          value: same
              ? formatFinanceMoney(cur, symbol: symbol)
              : lifePercent(avg * 100),
          caption: same
              ? '${s.finBudgetOfLimit(formatFinanceMoney(tgt, symbol: symbol))} · '
                    '${s.finGoalsSummary(goals.length, monthly > 0 ? formatFinanceMoney(monthly, symbol: symbol) : '')}'
              : s.finGoalsAvg(goals.length),
          progress: ratio,
        ),
        const OpenChoiceTotalNote(form: 'finance_goal'),
        FinSection(s.finYourGoals),
        FinRows(
          rows: [
            for (var i = 0; i < goals.length; i++)
              FinRow(
                title: goals[i].name,
                value: goals[i].counted ? _value(goals[i]) : null,
                extra: OpenChoiceOf(form: 'finance_goal', rowId: goals[i].id),
                bar: !goals[i].counted
                    ? null
                    : goals[i].targetAmount <= 0
                    ? 0
                    : goals[i].currentAmount / goals[i].targetAmount,
                caption: goals[i].counted
                    ? _etaText(context, s, goals[i])
                    : null,
                divider: i != goals.length - 1,
                onTap: !goals[i].counted
                    ? null
                    : () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => GoalDetailScreen(goal: goals[i]),
                        ),
                      ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Hedef ayrıntısı: yalnız kayıtlı değerlerden türeyen sayılar. Katkı geçmişi
/// tutulmadığı için geçmiş grafiği yoktur.
class GoalDetailScreen extends StatelessWidget {
  const GoalDetailScreen({super.key, required this.goal});
  final GoalView goal;

  @override
  Widget build(BuildContext context) {
    final s = LifeStrings.of(context);
    final g = goal;
    final symbol = CurrencyService.symbol(g.currency);
    final ratio = g.targetAmount <= 0 ? 0.0 : g.currentAmount / g.targetAmount;
    final remaining = g.targetAmount - g.currentAmount;
    final eta = finGoalEta(g, DateTime.now());
    final target = finParseDate(g.targetDate);
    double? needed;
    if (target != null && remaining > 0) {
      final now = DateTime.now();
      final months = (target.year - now.year) * 12 + target.month - now.month;
      if (months > 0) needed = remaining / months;
    }
    return LifeScreenScaffold(
      title: g.name,
      showBack: true,
      child: ListView(
        padding: kFinPadding,
        children: [
          LifeHeroCard(
            label: s.finGoalDetailTitle,
            value: formatFinanceMoney(g.currentAmount, symbol: symbol),
            caption:
                '${s.finBudgetOfLimit(formatFinanceMoney(g.targetAmount, symbol: symbol))} · ${lifePercent(ratio * 100)}',
            progress: ratio,
          ),
          const SizedBox(height: LifeTokens.space4),
          FinRows(
            rows: [
              FinKv(
                s.finRemaining,
                formatFinanceMoney(
                  remaining < 0 ? 0 : remaining,
                  symbol: symbol,
                ),
              ),
              if (g.monthlyContribution > 0)
                FinKv(
                  s.finMonthlyContribution,
                  formatFinanceMoney(g.monthlyContribution, symbol: symbol),
                ),
              FinKv(
                s.finEstimatedEnd,
                remaining <= 0
                    ? s.finEtaDone
                    : eta == null
                    ? '—'
                    : finMonthYear(context, eta),
              ),
              if (target != null)
                FinKv(s.finTargetDate, finMonthYear(context, target)),
              if (needed != null)
                FinKv(
                  s.finNeededPerMonth,
                  formatFinanceMoney(needed, symbol: symbol),
                ),
            ],
          ),
          const SizedBox(height: LifeTokens.space4),
          LifeChatLink(label: s.chatAsk),
        ],
      ),
    );
  }
}
