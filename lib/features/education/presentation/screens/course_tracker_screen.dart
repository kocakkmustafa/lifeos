import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../providers/education_providers.dart';

class CourseTrackerScreen extends ConsumerWidget {
  const CourseTrackerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coursesAsync = ref.watch(coursesListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Kurslar')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.tertiary,
        onPressed: () => _showAddCourseDialog(context, ref),
        child: const Icon(Icons.add, color: AppColors.background),
      ),
      body: SafeArea(
        child: coursesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Hata: $e')),
          data: (courses) {
            if (courses.isEmpty) {
              return Center(
                child: Text(
                  'Henuz kurs yok.\n+ butonuyla ekle.',
                  style: AppTextStyles.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: courses.length,
              itemBuilder: (context, i) =>
                  _CourseCard(course: courses[i]),
            );
          },
        ),
      ),
    );
  }

  void _showAddCourseDialog(BuildContext context, WidgetRef ref) {
    final nameCtl = TextEditingController();
    final platformCtl = TextEditingController();
    final hoursCtl = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          top: AppSpacing.lg,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Yeni Kurs', style: AppTextStyles.titleMedium),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: nameCtl,
              autofocus: true,
              decoration: const InputDecoration(hintText: 'Kurs adi'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: platformCtl,
              decoration:
                  const InputDecoration(hintText: 'Platform (Udemy, vb.)'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: hoursCtl,
              keyboardType: TextInputType.number,
              decoration:
                  const InputDecoration(hintText: 'Toplam saat'),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () async {
                  if (nameCtl.text.isEmpty) return;
                  final userId =
                      await ref.read(currentUserIdProvider.future);
                  await ref.read(educationDaoProvider).insertCourse(
                        CoursesCompanion.insert(
                          userId: userId,
                          name: nameCtl.text,
                          platform: Value(platformCtl.text),
                          totalHours:
                              Value(double.tryParse(hoursCtl.text) ?? 0),
                          completionPercent: const Value(0),
                          createdAt: DateTime.now().toUtc(),
                        ),
                      );
                  ref.invalidate(coursesListProvider);
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text('Ekle'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CourseCard extends ConsumerWidget {
  const _CourseCard({required this.course});

  final Course course;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final percent = course.completionPercent.clamp(0, 100);
    final progress = percent / 100.0;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(course.name, style: AppTextStyles.bodyLarge),
                ),
                Text(
                  '$percent%',
                  style: AppTextStyles.titleSmall.copyWith(
                    color: percent >= 100
                        ? AppColors.primary
                        : AppColors.tertiary,
                  ),
                ),
              ],
            ),
            if (course.platform.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(course.platform, style: AppTextStyles.bodySmall),
            ],
            if (course.totalHours > 0) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${course.totalHours.toStringAsFixed(1)} saat',
                style: AppTextStyles.labelSmall,
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            // Progress bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: AppColors.surfaceMedium,
                color: percent >= 100
                    ? AppColors.primary
                    : AppColors.tertiary,
                minHeight: 6,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            // Slider to adjust completion
            SliderTheme(
              data: SliderThemeData(
                activeTrackColor: AppColors.tertiary,
                inactiveTrackColor: AppColors.surfaceMedium,
                thumbColor: AppColors.tertiary,
                overlayColor: AppColors.tertiary.withValues(alpha: 0.2),
                trackHeight: 4,
              ),
              child: Slider(
                value: percent.toDouble(),
                max: 100,
                divisions: 100,
                onChanged: (v) async {
                  await ref.read(educationDaoProvider).updateCourse(
                        CoursesCompanion(
                          id: Value(course.id),
                          userId: Value(course.userId),
                          name: Value(course.name),
                          completionPercent: Value(v.roundToDouble()),
                          createdAt: Value(course.createdAt),
                        ),
                      );
                  ref.invalidate(coursesListProvider);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
