import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/molecules/empty_state.dart';
import '../../../../core/widgets/molecules/section_header.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';

class NetWorthScreen extends ConsumerWidget {
  const NetWorthScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Net Worth'),
      body: ListView(padding: AppSpacing.screenPadding, children: [
        AppCard(elevation: CardElevation.high, child: Column(children: [
          Text('Net Deger', style: AppTypography.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          Text('0 TL', style: AppTypography.monoLarge.copyWith(color: AppColors.primary, fontSize: 36)),
        ])),
        const SizedBox(height: AppSpacing.lg),
        const SectionHeader(title: 'Varliklar'),
        const EmptyState(icon: Icons.account_balance, title: 'Varlik ekle', actionLabel: 'Ekle'),
        const SectionHeader(title: 'Borclar'),
        const EmptyState(icon: Icons.credit_card, title: 'Borc ekle', actionLabel: 'Ekle'),
      ]),
    );
  }
}
