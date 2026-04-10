import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/ai/gemma_service.dart';
import '../../../today/data/datasources/today_dao.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../../domain/usecases/generate_weekly_summary.dart';

final weeklySummaryProvider = FutureProvider<String>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId < 0) return 'Kullanıcı bulunamadı.';
  final db = ref.watch(databaseProvider);
  final todayDao = TodayDao(db);
  final gemma = GemmaService.instance;
  final useCase = GenerateWeeklySummary(todayDao, gemma, db);
  return useCase(userId);
});

class WeeklyReviewScreen extends ConsumerWidget {
  const WeeklyReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(weeklySummaryProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Haftalık Özet')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: summaryAsync.when(
            loading: () =>
                const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Hata: $e'),
            data: (summary) => GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('AI HAFTALIK ÖZET', style: AppTextStyles.label),
                  const SizedBox(height: AppSpacing.md),
                  Text(summary, style: AppTextStyles.bodyMedium),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
