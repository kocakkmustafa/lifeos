import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/finance/finance_input.dart';
import 'package:lifeos/features/finance/data/finance_prefs_store.dart';
import 'package:lifeos/features/finance/domain/services/budget_engine.dart';
import 'package:lifeos/features/finance/domain/services/currency_service.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/finance/budget` — real per-category monthly budgets.
///
/// Limits are user-entered (Drift `FinanceBudgets`); actual spend is computed
/// from real `FinanceTransactions` for the current month. No mock data.
class BudgetScreen extends ConsumerStatefulWidget {
  const BudgetScreen({super.key});

  @override
  ConsumerState<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends ConsumerState<BudgetScreen> {
  int _pill = 2;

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
    final budgetsAsync = ref.watch(budgetsProvider);

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.financeTopBarBudget,
        sync: SyncStatus.synced,
        trailing: [
          InkWell(
            onTap: () => _showBudgetForm(context),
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
                case 3:
                  context.go('/finance/goals');
                case 4:
                  context.go('/finance/subscriptions');
                default:
                  break;
              }
            },
          ),
          const SizedBox(height: LifeTokens.space5),
          _methodologySection(context),
          budgetsAsync.when(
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
            data: (rows) =>
                rows.isEmpty ? _emptyState(context) : _content(context, rows),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════════
  // v2 L4.4 — bütçe metodolojisi: flat / 50-30-20 / zero-based.
  // Kural: her sayı GERÇEK veriden türetilir (bu ayın income işlemleri);
  // gelir kaydı yoksa hedef UYDURULMAZ — dürüst not gösterilir.
  // ════════════════════════════════════════════════════════════════════

  Widget _methodologySection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final method =
        ref.watch(budgetMethodologyProvider).value ?? budgetMethodFlat;
    final income = ref.watch(monthlyIncomeProvider).value ?? 0;
    final rows = ref.watch(budgetsProvider).value ?? const <BudgetRow>[];
    final symbol = rows.isEmpty
        ? CurrencyService.symbol('USD')
        : CurrencyService.symbol(rows.first.currency);

    final chips = <(String, String)>[
      (budgetMethodFlat, l10n.financeBudgetMethodFlat),
      (budgetMethodFiftyThirtyTwenty, l10n.financeBudgetMethod503020),
      (budgetMethodZeroBased, l10n.financeBudgetMethodZeroBased),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final (key, label) in chips)
              ChoiceChip(
                label: Text(label),
                selected: method == key,
                onSelected: (_) async {
                  await persistBudgetMethodology(key);
                  ref.invalidate(budgetMethodologyProvider);
                },
              ),
          ],
        ),
        if (method == budgetMethodZeroBased) ...[
          const SizedBox(height: LifeTokens.space3),
          _zeroBasedBanner(context, l10n, income, rows, symbol),
        ],
        if (method == budgetMethodFiftyThirtyTwenty) ...[
          const SizedBox(height: LifeTokens.space3),
          _fiftyThirtyTwentyCard(context, l10n, income, symbol),
        ],
        const SizedBox(height: LifeTokens.space4),
      ],
    );
  }

  Widget _zeroBasedBanner(
    BuildContext context,
    AppLocalizations l10n,
    double income,
    List<BudgetRow> rows,
    String symbol,
  ) {
    if (income <= 0) {
      return Text(
        l10n.financeBudgetNoIncomeNote,
        style: LifeType.caption(context),
      );
    }
    const engine = BudgetEngine();
    final unassigned = engine.calculateUnassigned(
      totalIncome: income,
      envelopes: [
        for (final r in rows)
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
    final String text;
    final Color color;
    if (unassigned.abs() < 0.01) {
      text = l10n.financeBudgetAllAssigned;
      color = LifePalette.of(context).success;
    } else if (unassigned > 0) {
      text = l10n.financeBudgetUnassigned(
        '$symbol${unassigned.toStringAsFixed(0)}',
      );
      color = LifePalette.of(context).accent;
    } else {
      text = l10n.financeBudgetOverAssigned(
        '$symbol${unassigned.abs().toStringAsFixed(0)}',
      );
      color = LifePalette.of(context).warning;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        text,
        style: LifeType.body(
          context,
        ).copyWith(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _fiftyThirtyTwentyCard(
    BuildContext context,
    AppLocalizations l10n,
    double income,
    String symbol,
  ) {
    if (income <= 0) {
      return Text(
        l10n.financeBudgetNoIncomeNote,
        style: LifeType.caption(context),
      );
    }
    final targets = <(String, double)>[
      (l10n.financeBudgetCatNeeds, income * 0.5),
      (l10n.financeBudgetCatWants, income * 0.3),
      (l10n.financeBudgetCatSavings, income * 0.2),
    ];
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
        border: Border.all(color: LifePalette.of(context).line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (label, amount) in targets)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '$label · $symbol${amount.toStringAsFixed(0)}',
                style: LifeType.body(context).copyWith(fontSize: 13),
              ),
            ),
          const SizedBox(height: 6),
          LifeButton(
            label: l10n.financeBudgetApply503020,
            icon: Icons.playlist_add_check,
            onPressed: () => _applyFiftyThirtyTwenty(targets),
          ),
        ],
      ),
    );
  }

  /// 50/30/20 zarflarını GERÇEK aylık gelirden üretir (eşleme repo'da —
  /// mimari kural: ekran data katmanına inmez).
  Future<void> _applyFiftyThirtyTwenty(List<(String, double)> targets) async {
    final l10n = AppLocalizations.of(context)!;
    await ref.read(financePlanningRepoProvider).applyBudgetTargets(targets);
    ref.invalidate(budgetsProvider);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.financeBudget503020Applied)));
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
            Icons.savings_outlined,
            size: 32,
            color: LifePalette.of(context).inkTertiary,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.financeBudgetEmptyTitle,
            style: LifeType.body(
              context,
            ).copyWith(color: LifePalette.of(context).inkSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.financeBudgetEmptyBody,
            textAlign: TextAlign.center,
            style: LifeType.caption(
              context,
            ).copyWith(color: LifePalette.of(context).inkTertiary),
          ),
          const SizedBox(height: 16),
          LifeButton(
            label: l10n.financeBudgetAddButton,
            icon: Icons.add,
            onPressed: () => _showBudgetForm(context),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, List<BudgetRow> rows) {
    final l10n = AppLocalizations.of(context)!;
    final symbol = CurrencyService.symbol(rows.first.currency);
    final totalSpent = rows.fold<double>(0, (s, r) => s + r.actual);
    final totalLimit = rows.fold<double>(0, (s, r) => s + r.limit);
    final pct = totalLimit <= 0 ? 0.0 : (totalSpent / totalLimit);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.financeBudgetMonthHeader,
          style: LifeType.sectionLabel(context),
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              '$symbol${_fmt(totalSpent)}',
              style: LifeType.numLarge(context),
            ),
            const SizedBox(width: 8),
            Text(
              l10n.financeBudgetOfTotal('$symbol${_fmt(totalLimit)}'),
              style: LifeType.numCaption(context).copyWith(fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: SizedBox(
            height: 5,
            child: Stack(
              children: [
                Container(color: LifePalette.of(context).bgInset),
                FractionallySizedBox(
                  widthFactor: pct.clamp(0.0, 1.0),
                  child: Container(
                    color: pct > 1.0
                        ? LifePalette.of(context).danger
                        : LifePalette.of(context).inkPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.financeBudgetConsumedPct((pct * 100).round()),
          style: LifeType.numCaption(context).copyWith(fontSize: 11),
        ),
        const SizedBox(height: LifeTokens.space5),
        Text(
          l10n.financeBudgetSectionCategories,
          style: LifeType.sectionLabel(context),
        ),
        const SizedBox(height: LifeTokens.space2),
        for (final row in rows) ...[
          _categoryBlock(context, row, symbol),
          const SizedBox(height: LifeTokens.space4),
        ],
      ],
    );
  }

  Widget _categoryBlock(BuildContext context, BudgetRow row, String symbol) {
    final ratio = row.ratio.clamp(0.0, 1.2);
    final over = row.actual > row.limit;
    final warn = ratio > 0.85 && !over;
    final fillColor = over
        ? LifePalette.of(context).danger
        : (warn
              ? LifePalette.of(context).warning
              : LifePalette.of(context).inkPrimary);
    return InkWell(
      onTap: () => _showBudgetForm(context, row: row),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  row.category,
                  style: LifeType.body(context).copyWith(fontSize: 14),
                ),
              ),
              Text(
                '$symbol${_fmt(row.actual)}',
                style: LifeType.numInline(context).copyWith(fontSize: 13),
              ),
              Text(
                ' / $symbol${_fmt(row.limit)}',
                style: LifeType.numCaption(context).copyWith(fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: SizedBox(
              height: 4,
              child: Stack(
                children: [
                  Container(color: LifePalette.of(context).bgInset),
                  FractionallySizedBox(
                    widthFactor: ratio.clamp(0.0, 1.0).toDouble(),
                    child: Container(color: fillColor),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            over
                ? AppLocalizations.of(
                    context,
                  )!.financeBudgetOverLimit((ratio * 100).round())
                : '%${(ratio * 100).round()}',
            style: LifeType.numCaption(context).copyWith(
              fontSize: 11,
              color: over
                  ? LifePalette.of(context).danger
                  : LifePalette.of(context).inkTertiary,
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

  Future<void> _showBudgetForm(BuildContext context, {BudgetRow? row}) async {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final formKey = GlobalKey<FormState>();
    final categoryCtrl = TextEditingController(text: row?.category ?? '');
    final limitCtrl = TextEditingController(
      text: row == null
          ? ''
          : formatFinanceAmountInput(row.limit, locale: locale),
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
                  row == null
                      ? l10n.financeBudgetFormAddTitle
                      : l10n.financeBudgetFormEditTitle,
                  style: LifeType.h2(context),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const ValueKey('finance-budget-category'),
                  controller: categoryCtrl,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? l10n.categoriesNameRequired
                      : null,
                  decoration: InputDecoration(
                    labelText: l10n.financeBudgetFieldCategory,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const ValueKey('finance-budget-limit'),
                  controller: limitCtrl,
                  validator: (value) => financeAmountValidationError(
                    value,
                    locale: locale,
                    invalidMessage: l10n.financeEntryInvalidAmountSnack,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.financeBudgetFieldLimit,
                  ),
                ),
                const SizedBox(height: 20),
                LifeButton(
                  label: l10n.financeFormSaveButton,
                  onPressed: () async {
                    if (formKey.currentState?.validate() != true) return;
                    final category = categoryCtrl.text.trim();
                    final limit = parseFinanceAmount(
                      limitCtrl.text,
                      locale: locale,
                    )!;
                    await ref
                        .read(financePlanningRepoProvider)
                        .upsertBudget(
                          id: row?.id,
                          category: category,
                          monthlyLimit: limit,
                          currency: row?.currency ?? 'USD',
                        );
                    if (context.mounted) context.pop();
                    ref.invalidate(budgetsProvider);
                  },
                ),
                if (row != null) ...[
                  const SizedBox(height: 8),
                  LifeButton.ghost(
                    label: l10n.financeFormDeleteButton,
                    onPressed: () async {
                      final confirmed = await _confirmDelete(context);
                      if (!confirmed) return;
                      await ref
                          .read(financePlanningRepoProvider)
                          .deleteBudget(row.id);
                      if (context.mounted) context.pop();
                      ref.invalidate(budgetsProvider);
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
