/// Provides daily, weekly, and monthly reflection prompts.
/// Prompts rotate deterministically so the same day always shows the same prompt.
class ReflectionPromptService {
  const ReflectionPromptService();

  static const _morningPrompts = [
    'What is one thing you are looking forward to today?',
    'What intention will guide your actions today?',
    'What is one thing you can do today that your future self will thank you for?',
    'What strength will you lean into today?',
    'What would make today feel successful?',
    'Who can you help or connect with today?',
    'What is the most important thing you need to focus on?',
  ];

  static const _eveningPrompts = [
    'What are 3 things you are grateful for today?',
    'What was the highlight of your day?',
    'What did you learn today?',
    'What would you do differently if you could redo today?',
    'Who made a positive impact on your day?',
    'What challenged you today, and how did you respond?',
    'What progress did you make toward your goals today?',
    'What moment brought you the most joy?',
    'Did you take care of yourself today? How?',
    'What is one thing you accomplished that you are proud of?',
  ];

  static const _weeklyPrompts = [
    'What was your biggest win this week?',
    'What pattern do you notice in your mood this week?',
    'What habit served you best this week?',
    'What is one thing you want to stop, start, and continue?',
    'Rate your week 1-10. What would make next week a 10?',
    'What relationship did you invest in this week?',
    'What did you spend the most time on? Was it worth it?',
  ];

  static const _monthlyPrompts = [
    'What are your top 3 accomplishments this month?',
    'What area of your life improved the most?',
    'What area needs the most attention next month?',
    'Did you stay aligned with your values? Where did you stray?',
    'What would you tell yourself at the beginning of this month?',
  ];

  static const _gratitudePrompts = [
    'What small thing made you smile today?',
    'Who are you thankful for and why?',
    'What ability or skill are you grateful to have?',
    'What experience this week are you most thankful for?',
    'What about your home or surroundings are you grateful for?',
  ];

  String morningPrompt(DateTime date) =>
      _morningPrompts[_dayIndex(date) % _morningPrompts.length];

  String eveningPrompt(DateTime date) =>
      _eveningPrompts[_dayIndex(date) % _eveningPrompts.length];

  String weeklyPrompt(DateTime date) =>
      _weeklyPrompts[_weekIndex(date) % _weeklyPrompts.length];

  String monthlyPrompt(DateTime date) =>
      _monthlyPrompts[(date.month - 1) % _monthlyPrompts.length];

  String gratitudePrompt(DateTime date) =>
      _gratitudePrompts[_dayIndex(date) % _gratitudePrompts.length];

  /// Get all prompts applicable for a given time.
  List<PromptItem> getPrompts(DateTime date, {required bool isEvening}) {
    final items = <PromptItem>[];

    items.add(PromptItem(
      type: PromptType.gratitude,
      prompt: gratitudePrompt(date),
    ));

    items.add(PromptItem(
      type: isEvening ? PromptType.evening : PromptType.morning,
      prompt: isEvening ? eveningPrompt(date) : morningPrompt(date),
    ));

    if (date.weekday == DateTime.sunday) {
      items.add(PromptItem(
        type: PromptType.weekly,
        prompt: weeklyPrompt(date),
      ));
    }

    if (date.day == DateTime.daysPerWeek) {
      items.add(PromptItem(
        type: PromptType.monthly,
        prompt: monthlyPrompt(date),
      ));
    }

    return items;
  }

  int _dayIndex(DateTime date) =>
      date.difference(DateTime(2024, 1, 1)).inDays;

  int _weekIndex(DateTime date) => _dayIndex(date) ~/ 7;
}

class PromptItem {
  final PromptType type;
  final String prompt;

  const PromptItem({required this.type, required this.prompt});
}

enum PromptType { morning, evening, weekly, monthly, gratitude }
