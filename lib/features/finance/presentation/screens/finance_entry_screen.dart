import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';
import 'package:lifeos/app/di/exports/finance_models.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';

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
    switch (widget.entryType) {
      case FinanceEntryType.income:
        return 'Log Income';
      case FinanceEntryType.expense:
        return 'Log Expense';
      case FinanceEntryType.savings:
        return 'Log Savings';
      default:
        return 'Finance';
    }
  }

  Color get _accentColor {
    switch (widget.entryType) {
      case FinanceEntryType.income:
        return Color(0xFF6B8E5A);
      case FinanceEntryType.expense:
        return Color(0xFFA84A3A);
      case FinanceEntryType.savings:
        return Color(0xFF5A6B8E);
      default:
        return Colors.white;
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
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Today's total
            GlassSection(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Today's Total",
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 13)),
                  Text(
                    '₺${todayTotal.toStringAsFixed(0)}',
                    style: TextStyle(
                        color: _accentColor,
                        fontSize: 22,
                        fontWeight: FontWeight.bold),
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
                  const Text('Amount',
                      style: TextStyle(
                          color: Color(0xFF5C5A53),
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _amountController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    style: const TextStyle(color: Colors.white, fontSize: 20),
                    decoration: InputDecoration(
                      hintText: '0',
                      hintStyle:
                          TextStyle(color: Colors.white.withValues(alpha: 0.2)),
                      prefixText: '₺ ',
                      prefixStyle: TextStyle(color: _accentColor, fontSize: 20),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.05),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Category
                  const Text('Category',
                      style: TextStyle(
                          color: Color(0xFF5C5A53),
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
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
                                : Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: selected
                                  ? _accentColor.withValues(alpha: 0.4)
                                  : Colors.white.withValues(alpha: 0.1),
                            ),
                          ),
                          child: Text(
                            cat,
                            style: TextStyle(
                              color: selected ? _accentColor : Color(0xFF8A887F),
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
                    const Text('Target Investment',
                        style: TextStyle(
                            color: Color(0xFF5C5A53),
                            fontSize: 14,
                            fontWeight: FontWeight.w600)),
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
                                ? Color(0xFF5A6B8E).withValues(alpha: 0.12)
                                : Colors.white.withValues(alpha: 0.03),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: selected
                                  ? Color(0xFF5A6B8E).withValues(alpha: 0.3)
                                  : Colors.white.withValues(alpha: 0.08),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(asset.name,
                                  style: TextStyle(
                                      color: selected
                                          ? Color(0xFF5A6B8E)
                                          : Color(0xFF5C5A53),
                                      fontSize: 13)),
                              Text('₺${asset.currentValue.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                      color: Color(0xFF8A887F), fontSize: 11)),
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
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: 'Note (optional)',
                      hintStyle:
                          TextStyle(color: Colors.white.withValues(alpha: 0.2)),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.05),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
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
                label: Text('Save ${_title.replaceFirst('Log ', '')}'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _accentColor.withValues(alpha: 0.2),
                  foregroundColor: _accentColor,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(color: _accentColor.withValues(alpha: 0.3)),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Today's entries
            if (entries.isNotEmpty) ...[
              Text(
                "TODAY'S ${widget.entryType.toUpperCase()} ENTRIES",
                style: const TextStyle(
                    color: Color(0xFF8A887F),
                    fontSize: 11,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              ...entries.map(_buildEntryRow),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEntryRow(DailyFinanceEntry entry) {
    final time =
        '${entry.createdAt.hour.toString().padLeft(2, '0')}:${entry.createdAt.minute.toString().padLeft(2, '0')}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: GlassSection(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Icon(Icons.receipt_long,
                color: _accentColor.withValues(alpha: 0.7), size: 16),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '₺${entry.amount.toStringAsFixed(0)}${entry.category != null ? '  ·  ${entry.category}' : ''}',
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                  ),
                  if (entry.note != null && entry.note!.isNotEmpty)
                    Text(entry.note!,
                        style: const TextStyle(
                            color: Color(0xFF8A887F), fontSize: 11)),
                ],
              ),
            ),
            Text(time,
                style: const TextStyle(color: Colors.white30, fontSize: 10)),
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
          content: const Text('Enter a valid amount'),
          backgroundColor: Color(0xFFA84A3A).withValues(alpha: 0.8),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    final date = ref.read(financeTodayDateProvider);
    final entry = DailyFinanceEntry(
      date: date,
      type: widget.entryType,
      amount: amount,
      category: _selectedCategory,
      targetAssetId: _selectedAssetId,
      note: _noteController.text.isEmpty ? null : _noteController.text,
    );

    ref.read(financeEntriesProvider(date).notifier).addEntry(entry);

    // If savings with target asset, also create allocation + increase asset
    if (widget.entryType == FinanceEntryType.savings &&
        _selectedAssetId != null) {
      final allocation = DailyFinanceEntry(
        date: date,
        type: FinanceEntryType.investmentAllocation,
        amount: amount,
        targetAssetId: _selectedAssetId,
        note: 'Auto: savings allocation',
      );
      ref.read(financeEntriesProvider(date).notifier).addEntry(allocation);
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

    Navigator.of(context).pop();
  }
}
