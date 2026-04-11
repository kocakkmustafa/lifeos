import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/atoms/app_chip.dart';
import '../../../../core/widgets/molecules/empty_state.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';

class DebtPayoffScreen extends ConsumerStatefulWidget {
  const DebtPayoffScreen({super.key});
  @override
  ConsumerState<DebtPayoffScreen> createState() => _DebtPayoffScreenState();
}

class _DebtPayoffScreenState extends ConsumerState<DebtPayoffScreen> {
  String _strategy = 'avalanche';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Borc Planlama'),
      body: ListView(padding: AppSpacing.screenPadding, children: [
        Row(children: [
          Expanded(child: AppChip(label: 'Avalanche', isSelected: _strategy == 'avalanche', onTap: () => setState(() => _strategy = 'avalanche'))),
          const SizedBox(width: AppSpacing.xs),
          Expanded(child: AppChip(label: 'Snowball', isSelected: _strategy == 'snowball', onTap: () => setState(() => _strategy = 'snowball'))),
        ]),
        const SizedBox(height: AppSpacing.lg),
        const EmptyState(icon: Icons.credit_card_off, title: 'Borc ekle', description: 'Borclarini girerek odeme planini olustur.', actionLabel: 'Borc Ekle'),
      ]),
    );
  }
}
