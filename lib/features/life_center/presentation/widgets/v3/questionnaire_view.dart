import 'package:flutter/material.dart';
import '../../../../home/presentation/widgets/glass_container.dart';
import 'package:lifeos/features/life_center/domain/models/scoring/scientific_questions.dart';
import 'package:lifeos/features/life_center/domain/models/scientific/scientific_domain_models.dart';

class QuestionnaireView extends StatefulWidget {
  final ScientificQuestionSet questionSet;
  final Function(ScientificAnswer) onAnswerChanged;
  final Map<String, dynamic> currentAnswers;

  const QuestionnaireView({
    super.key,
    required this.questionSet,
    required this.onAnswerChanged,
    required this.currentAnswers,
  });

  @override
  State<QuestionnaireView> createState() => _QuestionnaireViewState();
}

class _QuestionnaireViewState extends State<QuestionnaireView> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              Text(
                widget.questionSet.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                widget.questionSet.subtitle,
                style: TextStyle(
                  color: Colors.purpleAccent.withValues(alpha: 0.8),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                widget.questionSet.description,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 14,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),

        // Questions List
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: widget.questionSet.questions.length,
          itemBuilder: (context, index) {
            final question = widget.questionSet.questions[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 24.0),
              child: GlassContainer(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${index + 1}. ${question.question}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 16),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          // Adaptive layout based on number of options
                          int crossAxisCount = question.options.length > 5 ? 5 : question.options.length;
                          // If too many options for row (e.g. 0-10), use Wrap or Grid
                          if (question.options.length > 7) crossAxisCount = 6;
                          
                          return Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: List.generate(question.options.length, (optIndex) {
                              final optionLabel = question.options[optIndex]; // Display text
                              // Value logic: most scales involve 1-based index or 0-based.
                              // We will store the RAW index value relative to minScore.
                              // e.g. minScore=1, index=0 -> value=1
                              // e.g. minScore=0, index=0 -> value=0
                              final value = question.minScore + optIndex;
                              final isSelected = widget.currentAnswers[question.id] == value;

                              // Simplified label for buttons (just number) if it's a long Likert
                              String buttonText = value.toString();
                              // Or full text if short options (Yes/No, etc - though here mostly Likert)
                              // If optionLabel contains number at start, use that.
                              // E.g. "1 Not at all" -> "1"
                              // For display below button, we can show full text for first/last.

                              return InkWell(
                                onTap: () {
                                  widget.onAnswerChanged(ScientificAnswer(
                                    questionId: question.id, 
                                    value: value, 
                                    answeredAt: DateTime.now()
                                  ));
                                },
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: isSelected ? Colors.purpleAccent : Colors.white.withValues(alpha: 0.05),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected ? Colors.purpleAccent : Colors.white.withValues(alpha: 0.2),
                                    ),
                                  ),
                                  child: Text(
                                    buttonText,
                                    style: TextStyle(
                                      color: isSelected ? Colors.white : Colors.white70,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                      // Labels for Min/Max
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(child: Text(question.options.first.replaceAll(RegExp(r'^[0-9]+ '), ''), style: TextStyle(color: Colors.white30, fontSize: 10))),
                          Flexible(child: Text(question.options.last.replaceAll(RegExp(r'^[0-9]+ '), ''), style: TextStyle(color: Colors.white30, fontSize: 10), textAlign: TextAlign.right)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
