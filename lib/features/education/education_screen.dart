import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'providers/education_provider.dart';
import 'widgets/dashboard/daily_progress_widget.dart';
import 'widgets/dashboard/active_courses_widget.dart';
import 'widgets/dashboard/assignments_tasks_widget.dart';
import 'widgets/dashboard/weekly_schedule_widget.dart';
import 'widgets/dashboard/tomorrow_plan_widget.dart';
import 'widgets/dashboard/completed_progress_widget.dart';
import 'screens/focus_session_screen.dart';
import 'screens/education_analytics_screen.dart';
import 'screens/weekly_planning_screen.dart';

class EducationScreen extends ConsumerWidget {
  const EducationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(educationProvider);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Education'),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
        actions: [
          IconButton(
            onPressed: () => context.push('/onboarding/education'),
            icon: const Icon(Icons.tune),
            tooltip: 'Update Education Setup',
          ),
          IconButton(
            onPressed: () {
               Navigator.push(context, MaterialPageRoute(builder: (_) => const WeeklyPlanningScreen()));
            }, 
            icon: const Icon(Icons.calendar_month),
            tooltip: "Weekly Plan",
          ),
          IconButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const EducationAnalyticsScreen()));
            }, 
            icon: const Icon(Icons.bar_chart),
            tooltip: "Analytics",
          ),
        ],
      ),
      body: state.isLoading 
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: () async {
              ref.read(educationProvider.notifier).refresh();
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const FocusSessionScreen()));
        },
        label: const Text('Start Focus'),
        icon: const Icon(Icons.timer),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
    );
  }
}

