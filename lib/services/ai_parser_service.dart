class ParsedAction {
  final String action;
  final dynamic value;
  final String module;

  ParsedAction({
    required this.action,
    required this.value,
    required this.module,
  });

  @override
  String toString() {
    return 'ParsedAction(action: $action, value: $value, module: $module)';
  }
}

class AIParserService {
  Future<List<ParsedAction>> parseJournalEntry(String text,
      {dynamic image}) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    // Mock parsed response based on simple keyword matching for demonstration
    final List<ParsedAction> actions = [];
    final lowerText = text.toLowerCase();

    if (lowerText.contains('calorie') ||
        lowerText.contains('ate') ||
        lowerText.contains('meal')) {
      actions.add(ParsedAction(
          action: 'update_calories', value: 850, module: 'Health'));
    }
    if (lowerText.contains('bought') ||
        lowerText.contains('spent') ||
        lowerText.contains('\$')) {
      actions.add(
          ParsedAction(action: 'log_expense', value: 45.0, module: 'Finance'));
    }
    if (lowerText.contains('read') || lowerText.contains('book')) {
      actions.add(ParsedAction(
          action: 'update_reading_pages', value: 30, module: 'Education'));
    }
    if (lowerText.contains('workout') || lowerText.contains('gym')) {
      actions.add(ParsedAction(
          action: 'complete_workout', value: true, module: 'Health'));
    }

    if (actions.isEmpty) {
      actions.add(ParsedAction(
          action: 'log_journal_only', value: text, module: 'Life'));
    }

    return actions;
  }
}
