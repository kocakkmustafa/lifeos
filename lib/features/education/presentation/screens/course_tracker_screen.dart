import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/atoms/app_progress_bar.dart';
import '../../../../core/widgets/molecules/empty_state.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';
import '../providers/education_providers.dart';

class CourseTrackerScreen extends ConsumerWidget {
  const CourseTrackerScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coursesAsync = ref.watch(coursesListProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Kurs Takibi'),
      floatingActionButton: FloatingActionButton(onPressed: () {}, child: const Icon(Icons.add)),
      body: coursesAsync.when(
        data: (courses) => courses.isEmpty
            ? const EmptyState(icon: Icons.school, title: 'Kurs yok', actionLabel: 'Kurs Ekle')
            : ListView.builder(
                padding: AppSpacing.screenPadding,
                itemCount: courses.length,
                itemBuilder: (_, i) {
                  final c = courses[i];
                  return Padding(padding: const EdgeInsets.only(bottom: AppSpacing.sm), child: AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Expanded(child: Text(c.name, style: AppTypography.bodyLarge)),
                      Text('${c.completionPercent.round()}%', style: AppTypography.mono.copyWith(color: AppColors.primary)),
                    ]),
                    if (c.platform.isNotEmpty) Text(c.platform, style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: AppSpacing.xs),
                    AppProgressBar(value: c.completionPercent / 100, color: AppColors.tertiary),
                  ])));
                },
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(child: Text('Hata')),
      ),
    );
  }
}
