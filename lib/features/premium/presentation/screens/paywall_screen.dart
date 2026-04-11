import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_button.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';

class PaywallScreen extends ConsumerWidget {
  const PaywallScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Premium'),
      body: ListView(padding: AppSpacing.screenPadding, children: [
        AppCard(elevation: CardElevation.high, gradient: AppColors.primaryGradient, child: Column(children: [
          const Icon(Icons.workspace_premium, size: 64, color: Colors.white),
          const SizedBox(height: AppSpacing.md),
          Text('LifeOS Premium', style: AppTypography.headlineMedium.copyWith(color: Colors.white)),
          const SizedBox(height: AppSpacing.xs),
          Text('Tum ozelliklerin kilidini ac', style: AppTypography.bodyMedium.copyWith(color: Colors.white70)),
        ])),
        const SizedBox(height: AppSpacing.xl),
        _PlanCard(title: 'Aylik', price: '49.99 TL', period: '/ay', isPopular: false),
        const SizedBox(height: AppSpacing.sm),
        _PlanCard(title: 'Yillik', price: '399.99 TL', period: '/yil', isPopular: true),
        const SizedBox(height: AppSpacing.xl),
        TextButton(onPressed: () {}, child: const Text('Satin Alimi Geri Yukle')),
      ]),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.title, required this.price, required this.period, required this.isPopular});
  final String title; final String price; final String period; final bool isPopular;
  @override
  Widget build(BuildContext context) {
    return AppCard(
      borderColor: isPopular ? AppColors.primary : null,
      child: Column(children: [
        if (isPopular) Padding(padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: Container(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
            decoration: BoxDecoration(color: AppColors.primary, borderRadius: AppSpacing.borderRadiusFull),
            child: Text('En Populer', style: AppTypography.labelSmall.copyWith(color: Colors.white)))),
        Text(title, style: AppTypography.titleMedium),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(price, style: AppTypography.monoLarge.copyWith(fontSize: 24)),
          Text(period, style: AppTypography.bodySmall),
        ]),
        const SizedBox(height: AppSpacing.sm),
        AppButton(label: 'Sec', onPressed: () {}),
      ]),
    );
  }
}
