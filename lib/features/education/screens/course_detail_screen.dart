import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/models/education_models.dart';
import 'package:lifeos/features/education/widgets/skill_tree/skill_tree_widget.dart';
import 'package:lifeos/features/education/screens/lesson_detail_screen.dart';
import 'package:lifeos/features/education/screens/focus_session_screen.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

class CourseDetailScreen extends ConsumerWidget {
  final EducationCourse course;

  const CourseDetailScreen({super.key, required this.course});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: 'Eğitim · ${course.title}',
        trailing: [
          InkWell(
            onTap: () {},
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Icon(Icons.more_vert,
                  size: 18, color: LifeTokens.inkSecondary),
            ),
          ),
        ],
      ),
      floatingAction: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => FocusSessionScreen(course: course)));
        },
        label: const Text('Çalış'),
        icon: const Icon(Icons.play_arrow),
        backgroundColor: LifeTokens.accent,
        foregroundColor: LifeTokens.bgPrimary,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: LifeTokens.bgInset,
                    borderRadius:
                        BorderRadius.circular(LifeTokens.radiusInput),
                    border: Border.all(color: LifeTokens.line),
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
                          style: LifeType.caption(context)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildTag(context,
                              course.priority.name.toUpperCase(),
                              LifeTokens.accent),
                          const SizedBox(width: 8),
                          _buildTag(
                              context,
                              '${course.weeklyHoursTarget} saat/hafta',
                              LifeTokens.inkSecondary),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Progress
            Text('DERS İLERLEMESİ',
                style: LifeType.sectionLabel(context)),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: course.totalProgress,
                minHeight: 6,
                backgroundColor: LifeTokens.line,
                color: LifeTokens.accent,
              ),
            ),
            const SizedBox(height: 6),
            Text(
                '${(course.totalProgress * 100).toInt()}% tamamlandı',
                style: LifeType.numCaption(context)),
            const SizedBox(height: 24),

            // Skill Tree
            SkillTreeWidget(nodes: course.skillTree),
            const SizedBox(height: 24),

            // Modules list
            Text('MODÜLLER',
                style: LifeType.sectionLabel(context)),
            const SizedBox(height: 10),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: course.modules.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                return _buildModuleCard(context, course.modules[index]);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(BuildContext context, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label,
          style: LifeType.caption(context).copyWith(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w700)),
    );
  }

  Widget _buildModuleCard(BuildContext context, EducationModule module) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LifeTokens.bgInset,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: LifeTokens.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  value: module.progress,
                  backgroundColor: LifeTokens.line,
                  color: LifeTokens.accent,
                  strokeWidth: 3,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(module.title,
                        style: LifeType.body(context).copyWith(
                            fontWeight: FontWeight.w600)),
                    Text('${module.lessons.length} ders',
                        style: LifeType.caption(context)),
                  ],
                ),
              ),
            ],
          ),
          if (module.lessons.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(color: LifeTokens.line, height: 1),
            const SizedBox(height: 4),
            ...module.lessons.map((lesson) => InkWell(
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => LessonDetailScreen(
                                lesson: lesson,
                                courseTitle: course.title)));
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        Icon(
                          lesson.isCompleted
                              ? Icons.check_circle
                              : Icons.play_circle_outline,
                          color: lesson.isCompleted
                              ? LifeTokens.success
                              : LifeTokens.inkTertiary,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(lesson.title,
                              style: LifeType.body(context).copyWith(
                                  fontSize: 14)),
                        ),
                        const Icon(Icons.chevron_right,
                            size: 16, color: LifeTokens.inkTertiary),
                      ],
                    ),
                  ),
                )),
          ]
        ],
      ),
    );
  }
}
