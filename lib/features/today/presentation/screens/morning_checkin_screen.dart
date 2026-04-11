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

class MorningCheckinScreen extends ConsumerStatefulWidget {
  const MorningCheckinScreen({super.key});

  @override
  ConsumerState<MorningCheckinScreen> createState() => _MorningCheckinScreenState();
}

class _MorningCheckinScreenState extends ConsumerState<MorningCheckinScreen> {
  double _mood = 5;
  double _energy = 5;
  final _intentionController = TextEditingController();

  @override
  void dispose() {
    _intentionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Sabah Check-in'),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          Text('Nasil hissediyorsun?', style: AppTypography.titleMedium),
          const SizedBox(height: AppSpacing.lg),

          AppCard(
            child: AppSlider(
              label: 'Ruh Hali',
              value: _mood,
              onChanged: (v) => setState(() => _mood = v),
              activeColor: _moodColor(_mood),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),

          AppCard(
            child: AppSlider(
              label: 'Enerji',
              value: _energy,
              onChanged: (v) => setState(() => _energy = v),
              activeColor: AppColors.warning,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          Text('Bugunun Niyeti', style: AppTypography.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          AppTextField(
            controller: _intentionController,
            hint: 'Bugun neye odaklanmak istiyorsun?',
            maxLines: 3,
          ),
          const SizedBox(height: AppSpacing.xxl),

          AppButton(
            label: 'Kaydet',
            onPressed: () {
              // TODO: save to DB via provider
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Color _moodColor(double v) {
    if (v <= 3) return AppColors.error;
    if (v <= 6) return AppColors.warning;
    return AppColors.success;
  }
}
