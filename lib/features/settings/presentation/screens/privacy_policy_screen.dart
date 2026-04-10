import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';

/// Privacy policy placeholder screen.
/// Will be updated with the actual URL / WebView once published.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Gizlilik Politikası'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.privacy_tip_outlined,
                  color: AppColors.secondary,
                  size: 48,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Gizlilik Politikası',
                  style: AppTextStyles.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Gizlilik Politikası \u2014 URL yayınlandığında güncellenecek.',
                  style: AppTextStyles.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'LifeOS, kullanıcı verilerini yalnızca cihazda (local-first) '
                  'saklar. Verileriniz varsayılan olarak cihazınızdan çıkmaz. '
                  'Opsiyonel bulut senkronizasyonu etkinleştirildiğinde veriler '
                  'şifreli olarak aktarılır.',
                  style: AppTextStyles.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Bu ekran, gizlilik politikası URL\'si yayınlandığında '
                  'tam metin veya WebView ile güncellenecektir.',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
