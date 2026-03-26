import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/providers/education_provider.dart';
import 'package:lifeos/features/education/widgets/common/expandable_dashboard_widget.dart';
import 'package:lifeos/features/education/widgets/dashboard/course_card.dart';

class ActiveCoursesWidget extends ConsumerWidget {
  const ActiveCoursesWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(educationProvider);
    final courses = state.courses;

    // Logic for "Top 3 Progress"
    final sortedCourses = [...courses]
      ..sort((a, b) => b.totalProgress.compareTo(a.totalProgress));
    final top3 = sortedCourses.take(3).toList();

    return ExpandableDashboardWidget(
      title: 'Active Courses',
      icon: Icons.school,
      color: Colors.blueAccent,
      collapsedChild: Column(
        children: top3.isEmpty
            ? [const Text("No active courses yet.")]
            : top3.map((course) => CourseCard(course: course)).toList(),
      ),
      expandedChild: Column(
        children: [
          ...courses.map((course) => CourseCard(course: course)),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () {
              // Navigate to Add Course Screen
            },
            icon: const Icon(Icons.add),
            label: const Text('Add New Course'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
          ),
        ],
      ),
      onAddPressed: () {
        // Navigate to Add Course Screen
      },
    );
  }
}
