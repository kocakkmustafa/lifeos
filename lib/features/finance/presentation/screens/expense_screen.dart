import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../providers/finance_providers.dart';

class ExpenseScreen extends ConsumerStatefulWidget {
  const ExpenseScreen({super.key});

  @override
  ConsumerState<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends ConsumerState<ExpenseScreen> {
  static const _categories = [
    'Yemek',
    'Ulaşım',
    'Alışveriş',
    'Faturalar',
    'Eğlence',
    'Sağlık',
    'Eğitim',
    'Diğer',
  ];

  final _amountController = TextEditingController();
  final _descController = TextEditingController();
  String _category = _categories.first;
  bool _isIncome = false;
  bool _saving = false;

  @override
  void dispose() {
    _amountController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) return;

    setState(() => _saving = true);
    try {
      final userId = await ref.read(currentUserIdProvider.future);
      final now = DateTime.now().toUtc();

      await ref.read(financeDaoProvider).insertEntry(
            FinanceEntriesCompanion.insert(
              userId: userId,
              amount: amount,
              category: _category,
              description: Value(
                  _descController.text.isEmpty ? null : _descController.text),
              isIncome: Value(_isIncome),
              occurredAt: now,
              createdAt: now,
            ),
          );
      ref.invalidate(monthlyEntriesProvider);
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Harcama Ekle')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              // Income/Expense toggle
              GlassCard(
                child: SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Gider')),
                    ButtonSegment(value: true, label: Text('Gelir')),
                  ],
                  selected: {_isIncome},
                  onSelectionChanged: (s) =>
                      setState(() => _isIncome = s.first),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Amount
              GlassCard(
                child: TextField(
                  controller: _amountController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: AppTextStyles.displayMedium,
                  textAlign: TextAlign.center,
                  decoration: const InputDecoration(
                    hintText: '0.00',
                    prefixText: '₺ ',
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Category
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Kategori', style: AppTextStyles.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: _categories.map((c) {
                        return ChoiceChip(
                          label: Text(c),
                          selected: c == _category,
                          selectedColor: AppColors.primary,
                          onSelected: (_) => setState(() => _category = c),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              GlassCard(
                child: TextField(
                  controller: _descController,
                  decoration: const InputDecoration(hintText: 'Açıklama'),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Kaydediliyor...' : 'Kaydet'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
