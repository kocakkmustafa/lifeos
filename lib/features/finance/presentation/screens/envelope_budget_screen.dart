import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';

class _Envelope {
  _Envelope({required this.name, required this.allocated});
  String name;
  double allocated;
  double spent = 0;

  double get remaining => (allocated - spent).clamp(0, double.infinity);
  double get progress => allocated > 0 ? (spent / allocated).clamp(0, 1) : 0;
}

class EnvelopeBudgetScreen extends StatefulWidget {
  const EnvelopeBudgetScreen({super.key});

  @override
  State<EnvelopeBudgetScreen> createState() => _EnvelopeBudgetScreenState();
}

class _EnvelopeBudgetScreenState extends State<EnvelopeBudgetScreen> {
  double _monthlyIncome = 0;
  final List<_Envelope> _envelopes = [
    _Envelope(name: 'Kira', allocated: 0),
    _Envelope(name: 'Market', allocated: 0),
    _Envelope(name: 'Ulasim', allocated: 0),
    _Envelope(name: 'Eglence', allocated: 0),
    _Envelope(name: 'Tasarruf', allocated: 0),
  ];

  double get _totalAllocated =>
      _envelopes.fold<double>(0, (sum, e) => sum + e.allocated);

  double get _unallocated => _monthlyIncome - _totalAllocated;

  Future<void> _editIncome() async {
    final controller = TextEditingController(
      text: _monthlyIncome > 0 ? _monthlyIncome.toStringAsFixed(2) : '',
    );

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.background,
        title: Text('Aylik Gelir', style: AppTextStyles.titleSmall),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
          ],
          style: AppTextStyles.bodyMedium,
          decoration: InputDecoration(
            prefixText: '\$ ',
            labelText: 'Gelir',
            labelStyle: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Iptal', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Kaydet', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );

    if (result == true) {
      setState(() {
        _monthlyIncome = double.tryParse(controller.text) ?? _monthlyIncome;
      });
    }
  }

  Future<void> _addEnvelope() async {
    final nameController = TextEditingController();
    final amountController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.background,
        title: Text('Zarf Ekle', style: AppTextStyles.titleSmall),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: AppTextStyles.bodyMedium,
              decoration: InputDecoration(
                labelText: 'Kategori Adi',
                labelStyle: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
              ],
              style: AppTextStyles.bodyMedium,
              decoration: InputDecoration(
                labelText: 'Ayrilacak Tutar',
                prefixText: '\$ ',
                labelStyle: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Iptal', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Ekle', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );

    if (result == true && nameController.text.trim().isNotEmpty) {
      setState(() {
        _envelopes.add(_Envelope(
          name: nameController.text.trim(),
          allocated: double.tryParse(amountController.text) ?? 0,
        ));
      });
    }
  }

  Future<void> _addSpending(_Envelope envelope) async {
    final controller = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.background,
        title: Text('Harcama Ekle — ${envelope.name}',
            style: AppTextStyles.titleSmall),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
          ],
          style: AppTextStyles.bodyMedium,
          decoration: InputDecoration(
            labelText: 'Harcama Tutari',
            prefixText: '\$ ',
            labelStyle: TextStyle(color: AppColors.textSecondary),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Iptal', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Ekle', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );

    if (result == true) {
      setState(() {
        envelope.spent += double.tryParse(controller.text) ?? 0;
      });
    }
  }

  Color _progressColor(double progress) {
    if (progress < 0.5) return AppColors.primary;
    if (progress < 0.8) return AppColors.secondary;
    return AppColors.warning;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Zarf Butce')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: _addEnvelope,
        child: const Icon(Icons.add, color: AppColors.background),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            // Monthly income card
            GlassCard(
              child: InkWell(
                onTap: _editIncome,
                borderRadius: BorderRadius.circular(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Aylik Gelir', style: AppTextStyles.bodySmall),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '\$${_monthlyIncome.toStringAsFixed(2)}',
                          style: AppTextStyles.titleMedium.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    Icon(Icons.edit, color: AppColors.textTertiary, size: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            // Unallocated summary
            GlassCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Ayrilmamis', style: AppTextStyles.bodySmall),
                  Text(
                    '\$${_unallocated.toStringAsFixed(2)}',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: _unallocated >= 0
                          ? AppColors.primary
                          : AppColors.warning,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Envelope list
            ...List.generate(_envelopes.length, (index) {
              final envelope = _envelopes[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: GlassCard(
                  child: InkWell(
                    onTap: () => _addSpending(envelope),
                    borderRadius: BorderRadius.circular(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(envelope.name, style: AppTextStyles.bodyMedium),
                            Text(
                              '\$${envelope.spent.toStringAsFixed(2)} / \$${envelope.allocated.toStringAsFixed(2)}',
                              style: AppTextStyles.bodySmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: envelope.progress,
                            backgroundColor: AppColors.surfaceLow,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _progressColor(envelope.progress),
                            ),
                            minHeight: 8,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Kalan: \$${envelope.remaining.toStringAsFixed(2)}',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
