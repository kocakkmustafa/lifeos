import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_button.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/atoms/app_text_field.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';

class GratitudeScreen extends ConsumerStatefulWidget {
  const GratitudeScreen({super.key});
  @override
  ConsumerState<GratitudeScreen> createState() => _GratitudeScreenState();
}

class _GratitudeScreenState extends ConsumerState<GratitudeScreen> {
  final _controllers = List.generate(3, (_) => TextEditingController());
  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Sukran Gunlugu'),
      body: ListView(padding: AppSpacing.screenPadding, children: [
        Text('Bugun icin minnettar oldugum 3 sey:', style: AppTypography.titleSmall),
        const SizedBox(height: AppSpacing.lg),
        for (var i = 0; i < 3; i++) ...[
          AppCard(child: Row(children: [
            Text('${i + 1}.', style: AppTypography.monoLarge.copyWith(fontSize: 20, color: AppColors.warning)),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: AppTextField(controller: _controllers[i], hint: 'Minnettar oldugum sey...')),
          ])),
          const SizedBox(height: AppSpacing.sm),
        ],
        const SizedBox(height: AppSpacing.xl),
        AppButton(label: 'Kaydet', onPressed: () => Navigator.pop(context)),
      ]),
    );
  }
}
