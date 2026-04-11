import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_button.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/atoms/app_chip.dart';
import '../../../../core/widgets/atoms/app_text_field.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';

class ExpenseScreen extends ConsumerStatefulWidget {
  const ExpenseScreen({super.key});
  @override
  ConsumerState<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends ConsumerState<ExpenseScreen> {
  final _amountC = TextEditingController();
  final _noteC = TextEditingController();
  String _category = 'Yemek';
  bool _isIncome = false;

  static const _categories = ['Yemek', 'Ulasim', 'Eglence', 'Saglik', 'Giyim', 'Fatura', 'Egitim', 'Diger'];

  @override
  void dispose() { _amountC.dispose(); _noteC.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Islem Ekle'),
      body: ListView(padding: AppSpacing.screenPadding, children: [
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: AppChip(label: 'Gider', isSelected: !_isIncome, onTap: () => setState(() => _isIncome = false), color: AppColors.error)),
            const SizedBox(width: AppSpacing.xs),
            Expanded(child: AppChip(label: 'Gelir', isSelected: _isIncome, onTap: () => setState(() => _isIncome = true), color: AppColors.success)),
          ]),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(controller: _amountC, label: 'Tutar (TL)', keyboardType: TextInputType.number, prefixIcon: Icons.attach_money),
          const SizedBox(height: AppSpacing.md),
          Text('Kategori', style: AppTypography.labelMedium),
          const SizedBox(height: AppSpacing.xs),
          Wrap(spacing: AppSpacing.xs, runSpacing: AppSpacing.xs, children: _categories.map((c) => AppChip(
            label: c, isSelected: _category == c, onTap: () => setState(() => _category = c),
          )).toList()),
          const SizedBox(height: AppSpacing.md),
          AppTextField(controller: _noteC, label: 'Not', hint: 'Aciklama...'),
          const SizedBox(height: AppSpacing.xl),
          AppButton(label: 'Kaydet', onPressed: () => Navigator.pop(context)),
        ])),
      ]),
    );
  }
}
