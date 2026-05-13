import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/models/education_models.dart';
import 'package:lifeos/features/education/providers/education_provider.dart';

class LessonDetailScreen extends ConsumerWidget {
  final EducationLesson lesson;
  final String courseTitle;

  const LessonDetailScreen({
    super.key,
    required this.lesson,
    required this.courseTitle,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(courseTitle),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Icon(Icons.play_circle_fill,
                    color: Colors.white.withValues(alpha: 0.8), size: 64),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              lesson.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.access_time, size: 16, color: Color(0xFF8A887F)),
                const SizedBox(width: 4),
                Text('${lesson.duration.inMinutes} min',
                    style: const TextStyle(color: Color(0xFF8A887F))),
                const SizedBox(width: 16),
                if (lesson.isCompleted)
                  const Chip(
                      label: Text("Completed"),
                      backgroundColor: Color(0xFF6B8E5A))
              ],
            ),
            const SizedBox(height: 24),
            const Text("AI Summary",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xFF5A6B8E),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                lesson.contentSummary ??
                    "No summary available yet. Start the lesson to generate insights.",
                style: TextStyle(color: Color(0xFF5A6B8E), height: 1.5),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Log a focus session for the lesson duration
          ref.read(educationProvider.notifier).logFocusSession(
                minutes: lesson.duration.inMinutes,
                focusScore: 8,
                notes: 'Completed: ${lesson.title}',
              );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Lesson marked as complete!')),
          );
          Navigator.pop(context);
        },
        label: const Text("Complete Lesson"),
        icon: const Icon(Icons.check),
      ),
    );
  }
}
