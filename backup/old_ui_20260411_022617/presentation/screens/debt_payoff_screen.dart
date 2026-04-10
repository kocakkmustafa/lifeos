import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';

class _DebtItem {
  _DebtItem({
    required this.name,
    required this.balance,
    required this.interestRate,
    required this.minPayment,
  });

  String name;
  double balance;
  double interestRate; // annual %
  double minPayment;
}

class DebtPayoffScreen extends StatefulWidget {
  const DebtPayoffScreen({super.key});

  @override
  State<DebtPayoffScreen> createState() => _DebtPayoffScreenState();
}

class _DebtPayoffScreenState extends State<DebtPayoffScreen> {
  final List<_DebtItem> _debts = [];

  List<_DebtItem> get _avalancheOrder =>
      List<_DebtItem>.from(_debts)
        ..sort((a, b) => b.interestRate.compareTo(a.interestRate));

  List<_DebtItem> get _snowballOrder =>
      List<_DebtItem>.from(_debts)
        ..sort((a, b) => a.balance.compareTo(b.balance));

  Future<void> _addDebt() async {
    final nameCtrl = TextEditingController();
    final balanceCtrl = TextEditingController();
    final rateCtrl = TextEditingController();
    final paymentCtrl = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.background,
        title: Text('Borc Ekle', style: AppTextStyles.titleSmall),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                style: AppTextStyles.bodyMedium,
                decoration: InputDecoration(
                  labelText: 'Borc Adi',
                  labelStyle: TextStyle(color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: balanceCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                ],
                style: AppTextStyles.bodyMedium,
                decoration: InputDecoration(
                  labelText: 'Bakiye',
                  prefixText: '\$ ',
                  labelStyle: TextStyle(color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: rateCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                ],
                style: AppTextStyles.bodyMedium,
                decoration: InputDecoration(
                  labelText: 'Faiz Orani (%)',
                  suffixText: '%',
                  labelStyle: TextStyle(color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: paymentCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                ],
                style: AppTextStyles.bodyMedium,
                decoration: InputDecoration(
                  labelText: 'Min. Odeme',
                  prefixText: '\$ ',
                  labelStyle: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ],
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

    if (result == true && nameCtrl.text.trim().isNotEmpty) {
      setState(() {
        _debts.add(_DebtItem(
          name: nameCtrl.text.trim(),
          balance: double.tryParse(balanceCtrl.text) ?? 0,
          interestRate: double.tryParse(rateCtrl.text) ?? 0,
          minPayment: double.tryParse(paymentCtrl.text) ?? 0,
        ));
      });
    }
  }

  Widget _buildDebtTile(_DebtItem debt, int order) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: AppColors.surfaceLow,
            child: Text(
              '$order',
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(debt.name, style: AppTextStyles.bodyMedium),
                Text(
                  'Bakiye: \$${debt.balance.toStringAsFixed(2)}  |  Faiz: ${debt.interestRate.toStringAsFixed(1)}%  |  Min: \$${debt.minPayment.toStringAsFixed(2)}',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStrategyCard({
    required String title,
    required String subtitle,
    required List<_DebtItem> items,
    required Color accentColor,
  }) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.titleSmall.copyWith(color: accentColor)),
          const SizedBox(height: 2),
          Text(subtitle, style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.textTertiary,
          )),
          const SizedBox(height: AppSpacing.sm),
          if (items.isEmpty)
            Text('Henuz borc eklenmedi.',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textTertiary,
                ))
          else
            ...List.generate(
              items.length,
              (i) => _buildDebtTile(items[i], i + 1),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalDebt = _debts.fold<double>(0, (s, d) => s + d.balance);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Borc Odeme Plani')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: _addDebt,
        child: const Icon(Icons.add, color: AppColors.background),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            // Total debt summary
            GlassCard(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Toplam Borc', style: AppTextStyles.bodySmall),
                  Text(
                    '\$${totalDebt.toStringAsFixed(2)}',
                    style: AppTextStyles.titleMedium.copyWith(
                      color: AppColors.warning,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Avalanche
            _buildStrategyCard(
              title: 'Cigir (Avalanche)',
              subtitle: 'En yuksek faiz oncelikli — toplam faizi minimize eder',
              items: _avalancheOrder,
              accentColor: AppColors.tertiary,
            ),
            const SizedBox(height: AppSpacing.md),

            // Snowball
            _buildStrategyCard(
              title: 'Kartop (Snowball)',
              subtitle: 'En dusuk bakiye oncelikli — motivasyonu arttirir',
              items: _snowballOrder,
              accentColor: AppColors.secondary,
            ),
          ],
        ),
      ),
    );
  }
}
