import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';
import 'package:lifeos/app/di/exports/finance_models.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Shared front screen for Income, Expense, and Savings logging.
class FinanceEntryScreen extends ConsumerStatefulWidget {
  final String entryType; // income | expense | savings

  const FinanceEntryScreen({super.key, required this.entryType});

  @override
  ConsumerState<FinanceEntryScreen> createState() => _FinanceEntryScreenState();
}

class _FinanceEntryScreenState extends ConsumerState<FinanceEntryScreen> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  String? _selectedCategory;
  String? _selectedAssetId;

  String get _title {
    final l10n = AppLocalizations.of(context)!;
    switch (widget.entryType) {
      case FinanceEntryType.income:
        return l10n.financeEntryAddIncomeTitle;
      case FinanceEntryType.expense:
        return l10n.financeEntryAddExpenseTitle;
      case FinanceEntryType.savings:
        return l10n.financeEntryAddSavingsTitle;
      default:
        return l10n.financeEntryDefaultTitle;
    }
  }

  String get _entryNoun {
    final l10n = AppLocalizations.of(context)!;
    switch (widget.entryType) {
      case FinanceEntryType.income:
        return l10n.financeEntryNounIncome;
      case FinanceEntryType.expense:
        return l10n.financeEntryNounExpense;
      case FinanceEntryType.savings:
        return l10n.financeEntryNounSavings;
      default:
        return l10n.financeEntryNounRecord;
    }
  }

  Color get _accentColor {
    switch (widget.entryType) {
      case FinanceEntryType.income:
        return LifeTokens.success;
      case FinanceEntryType.expense:
        return LifeTokens.danger;
      case FinanceEntryType.savings:
        return LifeTokens.accent;
      default:
        return LifeTokens.inkPrimary;
    }
  }

  List<String> get _categories {
    switch (widget.entryType) {
      case FinanceEntryType.income:
        return FinanceCategories.incomeCategories;
      case FinanceEntryType.expense:
        return FinanceCategories.expenseCategories;
      default:
        return ['Allocation'];
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currencySymbol = ref.watch(currencySymbolProvider).value ?? r'$';
    final isSavings = widget.entryType == FinanceEntryType.savings;
    final assets =
        isSavings ? ref.watch(portfolioProvider) : <PortfolioAsset>[];
    final date = ref.watch(financeTodayDateProvider);
    final entries = ref
        .watch(financeEntriesProvider(date))
        .where((e) => e.type == widget.entryType)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    double todayTotal = 0;
    for (final e in entries) {
      todayTotal += e.amount;
    }

    return GlassScreenScaffold(
      title: _title,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Today's total
            GlassSection(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(l10n.financeEntryTodaysTotal,
                      style: LifeType.caption(context).copyWith(
                          color: LifeTokens.inkSecondary, fontSize: 13)),
                  Text(
                    '$currencySymbol${todayTotal.toStringAsFixed(0)}',
                    style: LifeType.numLarge(context).copyWith(
                        color: _accentColor,
                        fontSize: 22,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Amount input
            GlassSection(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.financeEntryAmountLabel,
                      style: LifeType.sectionLabel(context)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _amountController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    style: LifeType.numInline(context).copyWith(fontSize: 20),
                    decoration: InputDecoration(
                      hintText: '0',
                      hintStyle: LifeType.numInline(context).copyWith(
                          color: LifeTokens.inkTertiary, fontSize: 20),
                      prefixText: '$currencySymbol ',
                      prefixStyle: LifeType.numInline(context).copyWith(
                          color: _accentColor, fontSize: 20),
                      filled: true,
                      fillColor: LifeTokens.bgInset,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: LifeTokens.line),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: LifeTokens.line),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Category
                  Text(l10n.financeEntryCategoryLabel,
                      style: LifeType.sectionLabel(context)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _categories.map((cat) {
                      final selected = _selectedCategory == cat;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = cat),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: selected
                                ? _accentColor.withValues(alpha: 0.15)
                                : LifeTokens.bgInset,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: selected
                                  ? _accentColor.withValues(alpha: 0.40)
                                  : LifeTokens.line,
                            ),
                          ),
                          child: Text(
                            cat,
                            style: LifeType.caption(context).copyWith(
                              color: selected
                                  ? _accentColor
                                  : LifeTokens.inkSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  // Target asset (savings only)
                  if (isSavings && assets.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(l10n.financeEntryTargetInvestmentLabel,
                        style: LifeType.sectionLabel(context)),
                    const SizedBox(height: 8),
                    ...assets.map((asset) {
                      final selected = _selectedAssetId == asset.id;
                      return GestureDetector(
                        onTap: () =>
                            setState(() => _selectedAssetId = asset.id),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: selected
                                ? LifeTokens.accent.withValues(alpha: 0.12)
                                : LifeTokens.bgInset,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: selected
                                  ? LifeTokens.accent.withValues(alpha: 0.30)
                                  : LifeTokens.line,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(asset.name,
                                  style: LifeType.body(context).copyWith(
                                      color: selected
                                          ? LifeTokens.accent
                                          : LifeTokens.inkSecondary,
                                      fontSize: 13)),
                              Text(
                                  '$currencySymbol${asset.currentValue.toStringAsFixed(0)}',
                                  style: LifeType.numCaption(context)
                                      .copyWith(fontSize: 11)),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],

                  const SizedBox(height: 16),
                  // Note
                  TextField(
                    controller: _noteController,
                    style: LifeType.body(context),
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: l10n.financeEntryNoteHint,
                      hintStyle: LifeType.body(context)
                          .copyWith(color: LifeTokens.inkTertiary),
                      filled: true,
                      fillColor: LifeTokens.bgInset,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: LifeTokens.line),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: LifeTokens.line),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Save button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save, size: 18),
                label: Text(l10n.financeEntrySaveButton(_entryNoun),
                    style: LifeType.body(context)
                        .copyWith(fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: LifeTokens.accent,
                  foregroundColor: LifeTokens.bgPrimary,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Today's entries
            if (entries.isNotEmpty) ...[
              Text(
                l10n.financeEntryTodaysRecords(_entryNoun.toUpperCase()),
                style: LifeType.sectionLabel(context),
              ),
              const SizedBox(height: 10),
              ...entries.map((e) => _buildEntryRow(e, currencySymbol)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEntryRow(DailyFinanceEntry entry, String currencySymbol) {
    final time =
        '${entry.createdAt.hour.toString().padLeft(2, '0')}:${entry.createdAt.minute.toString().padLeft(2, '0')}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: GlassSection(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Icon(Icons.receipt_long,
                color: _accentColor, size: 16),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$currencySymbol${entry.amount.toStringAsFixed(0)}${entry.category != null ? '  ·  ${entry.category}' : ''}',
                    style: LifeType.body(context).copyWith(fontSize: 13),
                  ),
                  if (entry.note != null && entry.note!.isNotEmpty)
                    Text(entry.note!,
                        style: LifeType.caption(context).copyWith(
                            color: LifeTokens.inkTertiary, fontSize: 11)),
                ],
              ),
            ),
            Text(time,
                style: LifeType.numCaption(context).copyWith(fontSize: 10)),
          ],
        ),
      ),
    );
  }

  void _save() {
    final amount = double.tryParse(_amountController.text) ?? 0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.financeEntryInvalidAmountSnack,
              style: LifeType.body(context)
                  .copyWith(color: LifeTokens.bgPrimary)),
          backgroundColor: LifeTokens.danger,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    final date = ref.read(financeTodayDateProvider);
    // Tek-yazar köprü (L4.0): Hive (Today) + Drift (hub/bütçe) birlikte.
    final entrySvc = ref.read(financeEntryServiceProvider);
    entrySvc.record(
      type: widget.entryType,
      amount: amount,
      category: _selectedCategory,
      targetAssetId: _selectedAssetId,
      note: _noteController.text.isEmpty ? null : _noteController.text,
      date: date,
    );

    // If savings with target asset, also create allocation + increase asset
    if (widget.entryType == FinanceEntryType.savings &&
        _selectedAssetId != null) {
      entrySvc.record(
        type: FinanceEntryType.investmentAllocation,
        amount: amount,
        targetAssetId: _selectedAssetId,
        note: 'Auto: savings allocation',
        date: date,
      );
      ref.read(portfolioProvider.notifier).increaseAssetValue(
            _selectedAssetId!,
            amount,
          );
    }

    _amountController.clear();
    _noteController.clear();
    setState(() {
      _selectedCategory = null;
      _selectedAssetId = null;
    });

    if (context.mounted && context.canPop()) context.pop();
  }
}
