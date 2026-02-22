
class ScientificQuestion {
  final String id;
  final String scale; // cfpb, swls, panas_pa, panas_na, bscs, perma, vlq, psqi
  final String question;
  final List<String> options;
  final bool reverseScored;
  final int minScore; // e.g. 1
  final int maxScore; // e.g. 5

  const ScientificQuestion({
    required this.id,
    required this.scale,
    required this.question,
    required this.options,
    this.reverseScored = false,
    this.minScore = 1,
    this.maxScore = 5,
  });
}

// ScientificAnswer removed. Use scientific_domain_models.dart

class ScientificQuestionSet {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final List<ScientificQuestion> questions;

  const ScientificQuestionSet({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.questions,
  });
}
