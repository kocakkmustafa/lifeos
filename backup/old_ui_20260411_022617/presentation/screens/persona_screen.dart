import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/ai/gemma_service.dart';
import '../../domain/usecases/chronobiology_analyzer.dart';

class PersonaScreen extends ConsumerStatefulWidget {
  const PersonaScreen({super.key});

  @override
  ConsumerState<PersonaScreen> createState() => _PersonaScreenState();
}

class _PersonaScreenState extends ConsumerState<PersonaScreen> {
  final _analyzer = ChronobiologyAnalyzer();
  bool _isGenerating = false;
  String? _recipe;

  // Demo data — in production these come from real metrics.
  final _performanceData = <(int, double)>[
    (6, 0.3),
    (7, 0.5),
    (8, 0.7),
    (9, 0.9),
    (10, 0.95),
    (11, 0.85),
    (12, 0.6),
    (13, 0.5),
    (14, 0.65),
    (15, 0.7),
    (16, 0.75),
    (17, 0.6),
    (18, 0.4),
    (19, 0.3),
    (20, 0.2),
  ];

  final _stressData = <(String, int)>[
    ('Is toplantilari', 12),
    ('Finansal endise', 8),
    ('Uyku eksikligi', 7),
    ('Sosyal medya', 5),
    ('Trafik', 3),
  ];

  @override
  Widget build(BuildContext context) {
    final peakHours = _analyzer.findPeakHours(_performanceData);
    final stressTriggers = _analyzer.findStressPatterns(_stressData);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Kronobiyoloji')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Kisisel Biyoritm', style: AppTextStyles.headlineMedium),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Performans zirvelerini ve stres tetikleyicilerini kesfet.',
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),

              // Peak hours
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.wb_sunny,
                            color: AppColors.warning, size: 20),
                        const SizedBox(width: AppSpacing.sm),
                        Text('En Verimli Saatler',
                            style: AppTextStyles.titleSmall),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (peakHours.isEmpty)
                      Text('Veri yetersiz',
                          style: AppTextStyles.bodySmall)
                    else
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: peakHours.map((h) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: AppColors.primary
                                      .withValues(alpha: 0.3)),
                            ),
                            child: Text(
                              '${h.toString().padLeft(2, '0')}:00',
                              style: AppTextStyles.titleMedium
                                  .copyWith(color: AppColors.primary),
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Stress triggers
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.warning_amber,
                            color: AppColors.danger, size: 20),
                        const SizedBox(width: AppSpacing.sm),
                        Text('Stres Tetikleyicileri',
                            style: AppTextStyles.titleSmall),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (stressTriggers.isEmpty)
                      Text('Veri yetersiz',
                          style: AppTextStyles.bodySmall)
                    else
                      ...stressTriggers.asMap().entries.map((entry) {
                        final index = entry.key;
                        final trigger = entry.value;
                        final count = _stressData[index].$2;
                        return Padding(
                          padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 24,
                                child: Text(
                                  '${index + 1}.',
                                  style: AppTextStyles.bodySmall
                                      .copyWith(
                                          color: AppColors.danger),
                                ),
                              ),
                              Expanded(
                                child: Text(trigger,
                                    style: AppTextStyles.bodyMedium),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm,
                                  vertical: AppSpacing.xxs,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.danger
                                      .withValues(alpha: 0.12),
                                  borderRadius:
                                      BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '$count',
                                  style: AppTextStyles.labelSmall
                                      .copyWith(
                                          color: AppColors.danger),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Generate recipe button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.tertiary,
                    foregroundColor: AppColors.background,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _isGenerating ? null : _generateRecipe,
                  icon: _isGenerating
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.background,
                          ),
                        )
                      : const Icon(Icons.auto_fix_high),
                  label: Text(
                    'Recete Olustur',
                    style: AppTextStyles.titleMedium
                        .copyWith(color: AppColors.background),
                  ),
                ),
              ),

              // Recipe result
              if (_recipe != null) ...[
                const SizedBox(height: AppSpacing.md),
                GlassCard(
                  active: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.auto_awesome,
                              color: AppColors.tertiary, size: 20),
                          const SizedBox(width: AppSpacing.sm),
                          Text('AI Regetesi',
                              style: AppTextStyles.titleSmall
                                  .copyWith(color: AppColors.tertiary)),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(_recipe!, style: AppTextStyles.bodyMedium),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _generateRecipe() async {
    setState(() => _isGenerating = true);

    try {
      final peakHours = _analyzer.findPeakHours(_performanceData);
      final triggers = _analyzer.findStressPatterns(_stressData);

      final prompt =
          'Kullanicinin en verimli saatleri: ${peakHours.map((h) => "$h:00").join(", ")}. '
          'Stres tetikleyicileri: ${triggers.take(3).join(", ")}. '
          'Bu verilere dayanarak kisisellestirilmis bir gunluk optimizasyon recetesi olustur. '
          'Kisa ve uygulanabilir maddeler halinde yaz.';

      final result = await GemmaService.instance.generate(prompt);
      setState(() => _recipe = result);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Recete olusturulamadi')),
        );
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }
}
