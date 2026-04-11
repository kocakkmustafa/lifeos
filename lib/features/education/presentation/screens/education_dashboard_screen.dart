import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/molecules/metric_card.dart';
import '../../../../core/widgets/molecules/section_header.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';
import '../../../../core/widgets/organisms/widget_grid.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../providers/education_providers.dart';
import 'pomodoro_screen.dart';
import 'reading_list_screen.dart';
import 'course_tracker_screen.dart';
import 'flashcard_screen.dart';

class EducationDashboardScreen extends ConsumerWidget {
  const EducationDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionsAsync = ref.watch(studySessionsProvider);
    final booksAsync = ref.watch(booksListProvider);
    final coursesAsync = ref.watch(coursesListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Egitim'),
      body: ListView(padding: AppSpacing.screenPadding, children: [
        WidgetGrid(children: [
          MetricCard(label: 'Pomodoro', value: sessionsAsync.when(data: (s) => '${s.length}', loading: () => '-', error: (_, _) => '0'), icon: Icons.timer, color: AppColors.error),
          MetricCard(label: 'Kitap', value: booksAsync.when(data: (b) => '${b.length}', loading: () => '-', error: (_, _) => '0'), icon: Icons.menu_book, color: AppColors.secondary),
          MetricCard(label: 'Kurs', value: coursesAsync.when(data: (c) => '${c.length}', loading: () => '-', error: (_, _) => '0'), icon: Icons.school, color: AppColors.tertiary),
          MetricCard(label: 'Odak', value: sessionsAsync.when(data: (s) => '${s.fold<int>(0, (sum, e) => sum + e.durationMinutes)}', loading: () => '-', error: (_, _) => '0'), unit: 'dk', icon: Icons.psychology, color: AppColors.primary),
        ]),
        const SizedBox(height: AppSpacing.lg),
        const SectionHeader(title: 'Moduller'),
        _NavTile(icon: Icons.timer, title: 'Pomodoro', color: AppColors.error, onTap: () => _push(context, const PomodoroScreen())),
        _NavTile(icon: Icons.menu_book, title: 'Okuma Listesi', color: AppColors.secondary, onTap: () => _push(context, const ReadingListScreen())),
        _NavTile(icon: Icons.school, title: 'Kurs Takibi', color: AppColors.tertiary, onTap: () => _push(context, const CourseTrackerScreen())),
        _NavTile(icon: Icons.style, title: 'Flashcards', color: AppColors.primary, onTap: () => _push(context, const FlashcardScreen())),
      ]),
    );
  }

  void _push(BuildContext ctx, Widget s) => Navigator.push(ctx, MaterialPageRoute<void>(builder: (_) => s));
}

class _NavTile extends StatelessWidget {
  const _NavTile({required this.icon, required this.title, required this.color, this.onTap});
  final IconData icon; final String title; final Color color; final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.only(bottom: AppSpacing.xs), child: AppCard(onTap: onTap, child: Row(children: [
      Container(width: 36, height: 36, decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: AppSpacing.borderRadiusMd), child: Icon(icon, size: 20, color: color)),
      const SizedBox(width: AppSpacing.sm), Expanded(child: Text(title, style: AppTypography.bodyLarge)),
      Icon(Icons.chevron_right, color: AppColors.textTertiary),
    ])));
  }
}
