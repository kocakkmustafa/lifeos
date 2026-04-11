import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/molecules/empty_state.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';

class EnvelopeBudgetScreen extends ConsumerWidget {
  const EnvelopeBudgetScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Zarf Butcesi'),
      body: ListView(padding: AppSpacing.screenPadding, children: [
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Aylik Gelir', style: AppTypography.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          Text('0 TL', style: AppTypography.monoLarge.copyWith(color: AppColors.success)),
        ])),
        const SizedBox(height: AppSpacing.lg),
        const EmptyState(icon: Icons.mail, title: 'Zarf olustur', description: 'Gelirini kategorilere bol.', actionLabel: 'Zarf Ekle'),
      ]),
    );
  }
}
