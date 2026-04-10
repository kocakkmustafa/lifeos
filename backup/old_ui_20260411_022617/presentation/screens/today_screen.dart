import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../providers/today_providers.dart';
import 'evening_reflection_screen.dart';
import 'morning_checkin_screen.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entryAsync = ref.watch(todayEntryProvider);
    final streakAsync = ref.watch(streakProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Today')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Streak card
              GlassCard(
                child: Row(
                  children: [
                    const Text('🔥', style: TextStyle(fontSize: 32)),
                    const SizedBox(width: AppSpacing.md),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Streak', style: AppTextStyles.label),
                        streakAsync.when(
                          data: (s) => Text(
                            '$s gün',
                            style: AppTextStyles.headlineLarge
                                .copyWith(color: AppColors.primary),
                          ),
                          loading: () => Text('...', style: AppTextStyles.headlineLarge),
                          error: (_, _) => Text('0', style: AppTextStyles.headlineLarge),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Today's entry or action buttons
              entryAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('Hata: $e'),
                data: (entry) {
                  if (entry != null) {
                    return _EntryCard(entry: entry);
                  }
                  return _ActionButtons();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.entry});
  final dynamic entry;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      active: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Bugünün Kaydı', style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          if (entry.mood != null)
            Text('Ruh hali: ${entry.mood}/10', style: AppTextStyles.bodyMedium),
          if (entry.energy != null)
            Text('Enerji: ${entry.energy}/10', style: AppTextStyles.bodyMedium),
          if (entry.intention != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text('Niyet: ${entry.intention}',
                style: AppTextStyles.bodyMedium),
          ],
          if (entry.aiResponse != null) ...[
            const SizedBox(height: AppSpacing.md),
            GlassCard(
              active: true,
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('AI', style: AppTextStyles.label),
                  const SizedBox(height: AppSpacing.xs),
                  Text(entry.aiResponse!, style: AppTextStyles.bodyMedium),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                  builder: (_) => const MorningCheckinScreen()),
            ),
            icon: const Icon(Icons.wb_sunny),
            label: const Text('Sabah Check-in'),
          ),
        ),
        if (hour >= 17) ...[
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                    builder: (_) => const EveningReflectionScreen()),
              ),
              icon: const Icon(Icons.nightlight_round),
              label: const Text('Akşam Değerlendirme'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.secondary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
