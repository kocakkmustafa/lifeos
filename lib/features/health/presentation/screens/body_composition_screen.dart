import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';

/// Body composition screen with Navy body-fat formula.
class BodyCompositionScreen extends StatefulWidget {
  const BodyCompositionScreen({super.key});

  @override
  State<BodyCompositionScreen> createState() => _BodyCompositionScreenState();
}

class _BodyCompositionScreenState extends State<BodyCompositionScreen> {
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _waistController = TextEditingController();
  final _neckController = TextEditingController();
  final _hipController = TextEditingController();
  final _chestController = TextEditingController();

  double? _bodyFatPercent;

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    _waistController.dispose();
    _neckController.dispose();
    _hipController.dispose();
    _chestController.dispose();
    super.dispose();
  }

  void _calculate() {
    final waist = double.tryParse(_waistController.text);
    final neck = double.tryParse(_neckController.text);
    final height = double.tryParse(_heightController.text);

    if (waist == null || neck == null || height == null) {
      setState(() => _bodyFatPercent = null);
      return;
    }

    if (waist <= neck || height <= 0) {
      setState(() => _bodyFatPercent = null);
      return;
    }

    // US Navy formula (male):
    // BF% = 86.010 * log10(waist - neck) - 70.041 * log10(height) + 36.76
    final bf = 86.010 * log(waist - neck) / ln10 -
        70.041 * log(height) / ln10 +
        36.76;

    setState(() => _bodyFatPercent = bf.clamp(2.0, 60.0));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Vücut Kompozisyonu')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ölçümler', style: AppTextStyles.titleMedium),
                    const SizedBox(height: AppSpacing.md),
                    _buildField(_weightController, 'Kilo (kg)'),
                    const SizedBox(height: AppSpacing.sm),
                    _buildField(_heightController, 'Boy (cm)'),
                    const SizedBox(height: AppSpacing.sm),
                    _buildField(_waistController, 'Bel çevresi (cm)'),
                    const SizedBox(height: AppSpacing.sm),
                    _buildField(_neckController, 'Boyun çevresi (cm)'),
                    const SizedBox(height: AppSpacing.sm),
                    _buildField(_hipController, 'Kalça çevresi (cm)'),
                    const SizedBox(height: AppSpacing.sm),
                    _buildField(_chestController, 'Göğüs çevresi (cm)'),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _calculate,
                  child: const Text('Hesapla'),
                ),
              ),
              if (_bodyFatPercent != null) ...[
                const SizedBox(height: AppSpacing.md),
                GlassCard(
                  active: true,
                  child: Column(
                    children: [
                      Text('Tahmini Vücut Yağ Oranı',
                          style: AppTextStyles.titleMedium),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '% ${_bodyFatPercent!.toStringAsFixed(1)}',
                        style: AppTextStyles.displayLarge.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'US Navy Formülü (Erkek)',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Kaydet'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(hintText: hint),
    );
  }
}
