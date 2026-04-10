import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../providers/custom_metrics_providers.dart';

/// Screen to create a new custom metric definition.
class CreateMetricScreen extends ConsumerStatefulWidget {
  const CreateMetricScreen({super.key});

  @override
  ConsumerState<CreateMetricScreen> createState() => _CreateMetricScreenState();
}

class _CreateMetricScreenState extends ConsumerState<CreateMetricScreen> {
  final _nameCtrl = TextEditingController();
  final _unitCtrl = TextEditingController(text: 'puan');
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _unitCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;

    setState(() => _saving = true);
    try {
      final userId = await ref.read(currentUserIdProvider.future);
      await ref.read(customMetricsDaoProvider).insertMetric(
            CustomMetricsCompanion.insert(
              userId: userId,
              name: name,
              unit: _unitCtrl.text.trim(),
              createdAt: DateTime.now().toUtc(),
            ),
          );
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Yeni Metrik', style: AppTextStyles.titleLarge),
        backgroundColor: AppColors.background,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Metrik Adı', style: AppTextStyles.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _nameCtrl,
                  style: AppTextStyles.bodyMedium,
                  decoration: const InputDecoration(
                    hintText: 'Örn: Stres Seviyesi',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Birim', style: AppTextStyles.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _unitCtrl,
                  style: AppTextStyles.bodyMedium,
                  decoration: const InputDecoration(
                    hintText: 'Örn: puan, saat, km',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _saving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _saving
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text('Kaydet', style: AppTextStyles.titleSmall),
            ),
          ),
        ],
      ),
    );
  }
}
