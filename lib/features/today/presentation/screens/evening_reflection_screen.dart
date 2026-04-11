import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_button.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/atoms/app_slider.dart';
import '../../../../core/widgets/atoms/app_text_field.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';

class EveningReflectionScreen extends ConsumerStatefulWidget {
  const EveningReflectionScreen({super.key});

  @override
  ConsumerState<EveningReflectionScreen> createState() => _EveningReflectionScreenState();
}

class _EveningReflectionScreenState extends ConsumerState<EveningReflectionScreen> {
  double _dayRating = 5;
  final _notesController = TextEditingController();
  final List<String> _wins = ['', '', ''];

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Aksam Yansitma'),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          AppCard(
            child: AppSlider(
              label: 'Gunu Degerlendir',
              value: _dayRating,
              onChanged: (v) => setState(() => _dayRating = v),
              activeColor: AppColors.tertiary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          Text('Notlar', style: AppTypography.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            controller: _notesController,
            hint: 'Bugun nasil gecti?',
            maxLines: 3,
          ),
          const SizedBox(height: AppSpacing.lg),

          Text('3 Basari', style: AppTypography.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          for (var i = 0; i < 3; i++) ...[
            AppTextField(
              hint: '${i + 1}. basari',
              onChanged: (v) => _wins[i] = v,
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          const SizedBox(height: AppSpacing.xxl),

          AppButton(
            label: 'Kaydet',
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
