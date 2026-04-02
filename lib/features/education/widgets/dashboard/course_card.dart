import 'package:flutter/material.dart';
import 'package:lifeos/features/education/models/education_models.dart';
import 'package:lifeos/features/education/screens/course_detail_screen.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

class CourseCard extends StatelessWidget {
  final EducationCourse course;

  const CourseCard({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    final progress = course.totalProgress;

    return GestureDetector(
      onTap: () {
        Navigator.push(context,
            MaterialPageRoute(builder: (_) => CourseDetailScreen(course: course)));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: GlassTheme.cardDecoration(radius: 16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: GlassTheme.educationColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  course.iconEmoji ?? '',
                  style: const TextStyle(fontSize: 24),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: GlassTheme.textPrimary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            backgroundColor: GlassTheme.cardGlass,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                GlassTheme.educationColor),
                            minHeight: 6,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${(progress * 100).toInt()}%',
                        style: const TextStyle(
                            color: GlassTheme.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${course.completedHoursThisWeek.toStringAsFixed(1)}/${course.weeklyHoursTarget} hrs this week',
                    style: const TextStyle(
                        color: GlassTheme.textTertiary, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: GlassTheme.textTertiary),
          ],
        ),
      ),
    );
  }
}
