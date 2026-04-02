import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/today/presentation/widgets/marble_background.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/education/providers/education_provider.dart';
import 'package:lifeos/features/education/widgets/dashboard/daily_progress_widget.dart';
import 'package:lifeos/features/education/widgets/dashboard/active_courses_widget.dart';
import 'package:lifeos/features/education/widgets/dashboard/assignments_tasks_widget.dart';
import 'package:lifeos/features/education/widgets/dashboard/weekly_schedule_widget.dart';
import 'package:lifeos/features/education/widgets/dashboard/tomorrow_plan_widget.dart';
import 'package:lifeos/features/education/widgets/dashboard/completed_progress_widget.dart';
import 'package:lifeos/features/education/screens/focus_session_screen.dart';
import 'package:lifeos/features/education/screens/education_analytics_screen.dart';
import 'package:lifeos/features/education/screens/weekly_planning_screen.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/ai_micro_tip.dart';
import 'package:lifeos/shared/widgets/module_empty_state.dart';

class EducationScreen extends ConsumerWidget {
  const EducationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(educationProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Education',
            style: TextStyle(
                color: GlassTheme.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: GlassTheme.textPrimary,
        actions: [
          IconButton(
            onPressed: () => context.push('/onboarding/education'),
            icon: const Icon(Icons.tune),
            tooltip: 'Update Education Setup',
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const WeeklyPlanningScreen()));
            },
            icon: const Icon(Icons.calendar_month),
            tooltip: "Weekly Plan",
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const EducationAnalyticsScreen()));
            },
            icon: const Icon(Icons.bar_chart),
            tooltip: "Analytics",
          ),
        ],
      ),
      body: MarbleBackground(
        child: SafeArea(
          child: state.isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                      color: GlassTheme.educationColor))
              : (state.courses.isEmpty && state.tasks.isEmpty && state.recentSessions.isEmpty)
              ? ModuleEmptyState(
                  icon: Icons.school_outlined,
                  title: 'Hen\u00fcz e\u011fitim verisi yok',
                  subtitle: 'Kurs ekleyerek veya odaklanma oturumu ba\u015flatarak \u00f6\u011frenme yolculu\u011funa ba\u015fla.',
                  ctaLabel: 'Odaklanma Ba\u015flat',
                  accentColor: GlassTheme.educationColor,
                  onCtaTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FocusSessionScreen()),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () async {
                    ref.read(educationProvider.notifier).refresh();
                  },
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // AI Micro Tip
                      const AiMicroTip(
                        message: 'Son 3 g\u00fcnde ortalama 45dk \u00e7al\u0131\u015ft\u0131n. Bug\u00fcn 1 saat hedefle!',
                        module: 'education',
                      ),
                      const SizedBox(height: 16),

                      // 1. Daily Progress Widget (FIXED)
                      DailyProgressWidget(snapshot: state.dailySnapshot),
                      const SizedBox(height: 24),

                      // 2. Active Courses Widget (Expandable)
                      const ActiveCoursesWidget(),
                      const SizedBox(height: 24),

                      // 3. Assignments & Tasks Widget (Expandable)
                      const AssignmentsTasksWidget(),
                      const SizedBox(height: 24),

                      // 4. Weekly Schedule Widget (Expandable)
                      const WeeklyScheduleWidget(),
                      const SizedBox(height: 24),

                      // 5. Tomorrow Plan Widget
                      const TomorrowPlanWidget(),
                      const SizedBox(height: 24),

                      // 6. Completed Progress Widget
                      CompletedProgressWidget(snapshot: state.dailySnapshot),
                      const SizedBox(height: 80), // Padding for FAB
                    ],
                  ),
                ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => const FocusSessionScreen()));
        },
        label: const Text('Start Focus'),
        icon: const Icon(Icons.timer),
        backgroundColor: GlassTheme.educationColor,
        foregroundColor: GlassTheme.bgPrimary,
      ),
    );
  }
}
