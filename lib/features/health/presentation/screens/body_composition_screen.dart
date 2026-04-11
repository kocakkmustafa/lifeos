import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_button.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/molecules/medical_disclaimer.dart';
import '../../../../core/widgets/atoms/app_text_field.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';

class BodyCompositionScreen extends ConsumerStatefulWidget {
  const BodyCompositionScreen({super.key});
  @override
  ConsumerState<BodyCompositionScreen> createState() => _BodyCompositionScreenState();
}

class _BodyCompositionScreenState extends ConsumerState<BodyCompositionScreen> {
  final _weightC = TextEditingController();
  final _waistC = TextEditingController();
  final _hipC = TextEditingController();
  final _neckC = TextEditingController();
  double? _bodyFat;

  @override
  void dispose() {
    _weightC.dispose(); _waistC.dispose(); _hipC.dispose(); _neckC.dispose();
    super.dispose();
  }

  void _calculate() {
    final waist = double.tryParse(_waistC.text) ?? 0;
    final neck = double.tryParse(_neckC.text) ?? 0;
    // hip value reserved for female Navy formula
    double.tryParse(_hipC.text);
    if (waist > 0 && neck > 0) {
      // Navy formula (male approx)
      final bf = 495 / (1.0324 - 0.19077 * _log10(waist - neck) + 0.15456 * _log10(170)) - 450;
      setState(() => _bodyFat = bf.clamp(3, 50));
    }
  }

  double _log10(double x) => x > 0 ? log(x) / log(10) : 0;
  double log(double x) => x > 0 ? _ln(x) : 0;
  // Simple natural log approximation for display purposes
  double _ln(double x) {
    if (x <= 0) return 0;
    double result = 0;
    while (x > 2) { x /= 2.718281828; result += 1; }
    final y = x - 1;
    result += y - y * y / 2 + y * y * y / 3;
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Vucut Kompozisyonu'),
      body: ListView(padding: AppSpacing.screenPadding, children: [
        const MedicalDisclaimer(),
        if (_bodyFat != null) ...[
          AppCard(elevation: CardElevation.medium, child: Column(children: [
            Text('Vucut Yag %', style: AppTypography.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Text('${_bodyFat!.toStringAsFixed(1)}%', style: AppTypography.monoLarge.copyWith(color: AppColors.primary, fontSize: 40)),
          ])),
          const SizedBox(height: AppSpacing.lg),
        ],
        AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Olcumler', style: AppTypography.titleSmall),
          const SizedBox(height: AppSpacing.md),
          AppTextField(controller: _weightC, label: 'Kilo (kg)', keyboardType: TextInputType.number),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(controller: _waistC, label: 'Bel (cm)', keyboardType: TextInputType.number),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(controller: _hipC, label: 'Kalca (cm)', keyboardType: TextInputType.number),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(controller: _neckC, label: 'Boyun (cm)', keyboardType: TextInputType.number),
          const SizedBox(height: AppSpacing.lg),
          AppButton(label: 'Hesapla', onPressed: _calculate),
        ])),
      ]),
    );
  }
}
