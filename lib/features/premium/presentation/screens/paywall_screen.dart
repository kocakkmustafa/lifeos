import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';

class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key});

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  bool _isYearly = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Premium'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.md),

              // Branding
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: 0.2),
                      AppColors.tertiary.withValues(alpha: 0.2),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.diamond,
                  size: 48,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('LifeOS Premium', style: AppTextStyles.displayMedium),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Tum potansiyelini ac.',
                style: AppTextStyles.bodyLarge
                    .copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Feature comparison
              GlassCard(
                child: Column(
                  children: [
                    _ComparisonHeader(),
                    const SizedBox(height: AppSpacing.md),
                    _FeatureRow(
                        feature: 'Gunluk check-in',
                        free: true,
                        premium: true),
                    _FeatureRow(
                        feature: 'Aliskanlik takibi',
                        free: true,
                        premium: true),
                    _FeatureRow(
                        feature: 'Temel istatistik',
                        free: true,
                        premium: true),
                    _FeatureRow(
                        feature: 'AI Koc (sinirsiz)',
                        free: false,
                        premium: true),
                    _FeatureRow(
                        feature: 'Kronobiyoloji analizi',
                        free: false,
                        premium: true),
                    _FeatureRow(
                        feature: 'Tukenmislik tahmini',
                        free: false,
                        premium: true),
                    _FeatureRow(
                        feature: 'Korelasyon motoru',
                        free: false,
                        premium: true),
                    _FeatureRow(
                        feature: 'Yasam gunlugu',
                        free: false,
                        premium: true),
                    _FeatureRow(
                        feature: 'Karar arsivi + AI',
                        free: false,
                        premium: true),
                    _FeatureRow(
                        feature: 'Alter Ego',
                        free: false,
                        premium: true),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Pricing toggle
              GlassCard(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Aylik',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: _isYearly
                                ? AppColors.textTertiary
                                : AppColors.textPrimary,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm),
                          child: Switch(
                            value: _isYearly,
                            onChanged: (v) =>
                                setState(() => _isYearly = v),
                            activeThumbColor: AppColors.primary,
                            inactiveThumbColor: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          'Yillik',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: _isYearly
                                ? AppColors.textPrimary
                                : AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      _isYearly ? '449,99 TL / yil' : '49,99 TL / ay',
                      style: AppTextStyles.headlineLarge
                          .copyWith(color: AppColors.primary),
                    ),
                    if (_isYearly) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '37,50 TL / ay — %25 tasarruf',
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.success),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // CTA button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.background,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    // TODO: Integrate RevenueCat [MANUAL]
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'RevenueCat entegrasyonu gerekli (manuel adim).'),
                      ),
                    );
                  },
                  child: Text(
                    '30 Gun Ucretsiz Dene',
                    style: AppTextStyles.titleLarge
                        .copyWith(color: AppColors.background),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Deneme suresi sonunda otomatik ucretlendirilir.\nIstediginiz zaman iptal edebilirsiniz.',
                style: AppTextStyles.labelSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComparisonHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Text('Ozellik', style: AppTextStyles.titleSmall),
        ),
        Expanded(
          child: Center(
            child: Text('Free',
                style: AppTextStyles.labelSmall
                    .copyWith(color: AppColors.textSecondary)),
          ),
        ),
        Expanded(
          child: Center(
            child: Text('Pro',
                style: AppTextStyles.labelSmall
                    .copyWith(color: AppColors.primary)),
          ),
        ),
      ],
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.feature,
    required this.free,
    required this.premium,
  });

  final String feature;
  final bool free;
  final bool premium;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(feature, style: AppTextStyles.bodySmall),
          ),
          Expanded(
            child: Center(
              child: Icon(
                free ? Icons.check_circle : Icons.remove_circle_outline,
                size: 18,
                color: free ? AppColors.success : AppColors.textDisabled,
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: Icon(
                premium
                    ? Icons.check_circle
                    : Icons.remove_circle_outline,
                size: 18,
                color: premium
                    ? AppColors.primary
                    : AppColors.textDisabled,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
