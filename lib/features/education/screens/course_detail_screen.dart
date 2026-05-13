import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/models/education_models.dart';
import 'package:lifeos/features/education/widgets/skill_tree/skill_tree_widget.dart';
import 'package:lifeos/features/education/screens/lesson_detail_screen.dart';
import 'package:lifeos/features/education/screens/focus_session_screen.dart';

class CourseDetailScreen extends ConsumerWidget {
  final EducationCourse course;

  const CourseDetailScreen({super.key, required this.course});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(course.title),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert)),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Color(0xFF5A6B8E),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(course.iconEmoji ?? '🎓',
                      style: const TextStyle(fontSize: 32)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(course.description,
                          style: const TextStyle(color: Color(0xFF8A887F))),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildTag(course.priority.name.toUpperCase(),
                              Color(0xFFC86B3C)),
                          const SizedBox(width: 8),
                          _buildTag('${course.weeklyHoursTarget} hrs/week',
                              Color(0xFF5A6B8E)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Progress
            const Text("Course Progress",
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: course.totalProgress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
              backgroundColor: Color(0xFF8A887F),
              color: Color(0xFF5A6B8E),
            ),
            const SizedBox(height: 4),
            Text('${(course.totalProgress * 100).toInt()}% Complete',
                style: const TextStyle(color: Color(0xFF8A887F), fontSize: 12)),
            const SizedBox(height: 32),

            // Skill Tree
            SkillTreeWidget(nodes: course.skillTree),
            const SizedBox(height: 32),

            // Modules list
            const Text("Modules",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: course.modules.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return _buildModuleCard(context, course.modules[index]);
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => FocusSessionScreen(course: course)));
        },
        label: const Text('Study Now'),
        icon: const Icon(Icons.play_arrow),
        backgroundColor: Color(0xFF5A6B8E),
      ),
    );
  }

  Widget _buildTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildModuleCard(BuildContext context, EducationModule module) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Color(0xFF8A887F)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircularProgressIndicator(
                value: module.progress,
                backgroundColor: Color(0xFF8A887F),
                strokeWidth: 4,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(module.title,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text('${module.lessons.length} lessons',
                        style:
                            const TextStyle(color: Color(0xFF8A887F), fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          if (module.lessons.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(),
            ...module.lessons.map((lesson) => ListTile(
                  title:
                      Text(lesson.title, style: const TextStyle(fontSize: 14)),
                  leading: Icon(
                      lesson.isCompleted
                          ? Icons.check_circle
                          : Icons.play_circle_outline,
                      color: lesson.isCompleted ? Color(0xFF6B8E5A) : Color(0xFF8A887F),
                      size: 20),
                  trailing: const Icon(Icons.chevron_right,
                      size: 16, color: Color(0xFF8A887F)),
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => LessonDetailScreen(
                                lesson: lesson, courseTitle: course.title)));
                  },
                )),
          ]
        ],
      ),
    );
  }
}
