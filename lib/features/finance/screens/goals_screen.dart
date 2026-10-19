import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/finance/finance_input.dart';
import 'package:lifeos/features/finance/domain/services/currency_service.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/finance/goals` — real user-defined savings goals (Drift `FinanceGoals`).
///
/// Progress is `currentAmount / targetAmount`; the ETA is computed from the
/// monthly contribution. No mock data.
class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key});

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  int _pill = 3;

  static List<String> _financePills(AppLocalizations l10n) => [
    l10n.financePillToday,
    l10n.financePillPortfolio,
    l10n.financePillBudget,
    l10n.financePillGoals,
    l10n.financePillSubscriptions,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final goalsAsync = ref.watch(goalsProvider);

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.financeTopBarGoals,
        sync: SyncStatus.synced,
        trailing: [
          InkWell(
            onTap: () => _showGoalForm(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Icon(
                Icons.add,
                size: 20,
                color: LifePalette.of(context).inkSecondary,
              ),
            ),
          ),
        ],
      ),
      bottomBar: const LifeMainTabs(activeId: 'home'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          PillNav(
            items: _financePills(l10n),
            selectedIndex: _pill,
            onChanged: (i) {
              setState(() => _pill = i);
              switch (i) {
                case 0:
                  context.go('/finance');
                case 1:
                  context.go('/finance/portfolio');
                case 2:
                  context.go('/finance/budget');
                case 4:
                  context.go('/finance/subscriptions');
                default:
                  break;
              }
            },
          ),
          const SizedBox(height: LifeTokens.space5),
          goalsAsync.when(
            loading: () => Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: CircularProgressIndicator(
                  color: LifePalette.of(context).accent,
                ),
              ),
            ),
            error: (e, _) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  '—',
                  style: LifeType.body(
                    context,
                  ).copyWith(color: LifePalette.of(context).inkTertiary),
                ),
              ),
            ),
            data: (goals) =>
                goals.isEmpty ? _emptyState(context) : _content(context, goals),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgInset,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: LifePalette.of(context).line),
      ),
      child: Column(
        children: [
          Icon(
            Icons.flag_outlined,
            size: 32,
            color: LifePalette.of(context).inkTertiary,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.financeGoalsEmptyTitle,
            style: LifeType.body(
              context,
            ).copyWith(color: LifePalette.of(context).inkSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.financeGoalsEmptyBody,
            textAlign: TextAlign.center,
            style: LifeType.caption(
              context,
            ).copyWith(color: LifePalette.of(context).inkTertiary),
          ),
          const SizedBox(height: 16),
          LifeButton(
            label: l10n.financeGoalsAddButton,
            icon: Icons.add,
            onPressed: () => _showGoalForm(context),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, List<GoalView> goals) {
    final l10n = AppLocalizations.of(context)!;
    final avg =
        goals.fold<double>(
          0,
          (s, g) =>
              s + (g.targetAmount <= 0 ? 0 : g.currentAmount / g.targetAmount),
        ) /
        goals.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.financeGoalsHeaderLabel,
          style: LifeType.sectionLabel(context),
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text('%${(avg * 100).round()}', style: LifeType.numLarge(context)),
            const SizedBox(width: 10),
            Text(
              l10n.financeGoalsActiveAverage(goals.length),
              style: LifeType.numCaption(context).copyWith(fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: LifeTokens.space5),
        Text(
          l10n.financeGoalsSectionActive,
          style: LifeType.sectionLabel(context),
        ),
        const SizedBox(height: LifeTokens.space2),
        for (final g in goals) ...[
          _goalBlock(context, g),
          const SizedBox(height: LifeTokens.space5),
        ],
      ],
    );
  }

  Widget _goalBlock(BuildContext context, GoalView g) {
    final l10n = AppLocalizations.of(context)!;
    final symbol = CurrencyService.symbol(g.currency);
    final ratio = g.targetAmount <= 0 ? 0.0 : g.currentAmount / g.targetAmount;
    final remaining = g.targetAmount - g.currentAmount;
    String eta;
    if (remaining <= 0) {
      eta = l10n.financeGoalsEtaCompleted;
    } else if (g.monthlyContribution > 0) {
      final months = (remaining / g.monthlyContribution).ceil();
      eta = l10n.financeGoalsEtaMonths(
        months,
        '$symbol${_fmt(g.monthlyContribution)}',
      );
    } else {
      eta = l10n.financeGoalsEtaNoContribution;
    }

    return InkWell(
      onTap: () => _showGoalForm(context, goal: g),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  g.name,
                  style: LifeType.h2(context).copyWith(fontSize: 15),
                ),
              ),
              Text(
                '%${(ratio * 100).round()}',
                style: LifeType.numInline(context).copyWith(fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: SizedBox(
              height: 4,
              child: Stack(
                children: [
                  Container(color: LifePalette.of(context).bgInset),
                  FractionallySizedBox(
                    widthFactor: ratio.clamp(0.0, 1.0).toDouble(),
                    child: Container(color: LifePalette.of(context).accent),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '$symbol${_fmt(g.currentAmount)}',
                style: LifeType.numInline(context).copyWith(fontSize: 13),
              ),
              const SizedBox(width: 6),
              Text(
                '/ $symbol${_fmt(g.targetAmount)}',
                style: LifeType.numCaption(context).copyWith(fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            eta,
            style: LifeType.caption(context).copyWith(
              fontSize: 12,
              color: LifePalette.of(context).inkTertiary,
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.financeDeleteConfirmTitle),
        content: Text(l10n.financeDeleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.financeDeleteCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.financeDeleteConfirm),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _showGoalForm(BuildContext context, {GoalView? goal}) async {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: goal?.name ?? '');
    final targetCtrl = TextEditingController(
      text: goal == null
          ? ''
          : formatFinanceAmountInput(goal.targetAmount, locale: locale),
    );
    final currentCtrl = TextEditingController(
      text: formatFinanceAmountInput(goal?.currentAmount ?? 0, locale: locale),
    );
    final monthlyCtrl = TextEditingController(
      text: formatFinanceAmountInput(
        goal?.monthlyContribution ?? 0,
        locale: locale,
      ),
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: LifePalette.of(context).bgPrimary,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
        ),
        child: Form(
          key: formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  goal == null
                      ? l10n.financeGoalsFormAddTitle
                      : l10n.financeGoalsFormEditTitle,
                  style: LifeType.h2(context),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const ValueKey('finance-goal-name'),
                  controller: nameCtrl,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? l10n.categoriesNameRequired
                      : null,
                  decoration: InputDecoration(
                    labelText: l10n.financeGoalsFieldName,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const ValueKey('finance-goal-target'),
                  controller: targetCtrl,
                  validator: (value) => financeAmountValidationError(
                    value,
                    locale: locale,
                    invalidMessage: l10n.financeEntryInvalidAmountSnack,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.financeGoalsFieldTarget,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const ValueKey('finance-goal-current'),
                  controller: currentCtrl,
                  validator: (value) => financeAmountValidationError(
                    value,
                    locale: locale,
                    invalidMessage: l10n.financeEntryInvalidAmountSnack,
                    allowZero: true,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.financeGoalsFieldCurrent,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const ValueKey('finance-goal-monthly'),
                  controller: monthlyCtrl,
                  validator: (value) => financeAmountValidationError(
                    value,
                    locale: locale,
                    invalidMessage: l10n.financeEntryInvalidAmountSnack,
                    allowZero: true,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.financeGoalsFieldMonthly,
                  ),
                ),
                const SizedBox(height: 20),
                LifeButton(
                  label: l10n.financeFormSaveButton,
                  onPressed: () async {
                    if (formKey.currentState?.validate() != true) return;
                    final name = nameCtrl.text.trim();
                    final target = parseFinanceAmount(
                      targetCtrl.text,
                      locale: locale,
                    )!;
                    await ref
                        .read(financePlanningRepoProvider)
                        .upsertGoal(
                          id: goal?.id,
                          name: name,
                          targetAmount: target,
                          currentAmount: parseFinanceAmount(
                            currentCtrl.text,
                            locale: locale,
                          )!,
                          monthlyContribution: parseFinanceAmount(
                            monthlyCtrl.text,
                            locale: locale,
                          )!,
                          targetDate: goal?.targetDate,
                          currency: goal?.currency ?? 'USD',
                        );
                    if (context.mounted) context.pop();
                    ref.invalidate(goalsProvider);
                  },
                ),
                if (goal != null) ...[
                  const SizedBox(height: 8),
                  LifeButton.ghost(
                    label: l10n.financeFormDeleteButton,
                    onPressed: () async {
                      final confirmed = await _confirmDelete(context);
                      if (!confirmed) return;
                      await ref
                          .read(financePlanningRepoProvider)
                          .deleteGoal(goal.id);
                      if (context.mounted) context.pop();
                      ref.invalidate(goalsProvider);
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _fmt(double n) {
    final s = n.round().toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}
