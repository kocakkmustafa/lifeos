



enum VisionTimeframe { year1, year3, year5, year10 }
enum LifeArea { health, wealth, relationships, growth, contribution, lifestyle }
enum ProjectCategory { financial, body, career, skill, relationship, other }
enum TraitLevel { novice, developing, proficient, advanced, mastery }

class LifeVision {
  final String id;
  final VisionTimeframe timeframe;
  final Map<LifeArea, String> pillarDescriptions;
  final double desiredIncome;
  final String desiredLocation;
  final String desiredLifestyle;
  final List<String> successMetrics;

  LifeVision({
    required this.id,
    required this.timeframe,
    this.pillarDescriptions = const {},
    this.desiredIncome = 0.0,
    this.desiredLocation = '',
    this.desiredLifestyle = '',
    this.successMetrics = const [],
  });
}

class CharacterTrait {
  final String id;
  final String name;
  final String description;
  final int currentLevel; // 1-10 scale
  final int targetLevel; // 1-10 scale
  final List<String> linkedHabits;

  CharacterTrait({
    required this.id,
    required this.name,
    required this.description,
    this.currentLevel = 1,
    this.targetLevel = 10,
    this.linkedHabits = const [],
  });

  double get progress => currentLevel / targetLevel.clamp(1, 10);
}

class LifeProject {
  final String id;
  final String title;
  final ProjectCategory category;
  final DateTime? deadline;
  final double progress; // 0.0 - 1.0
  final List<String> milestones;
  final bool isCompleted;

  LifeProject({
    required this.id,
    required this.title,
    required this.category,
    this.deadline,
    this.progress = 0.0,
    this.milestones = const [],
    this.isCompleted = false,
  });
}

class LifeMetric {
  final String label;
  final double value; // 0 - 100
  final double trend; // positive or negative change
  final String unit;

  LifeMetric({
    required this.label,
    required this.value,
    this.trend = 0.0,
    this.unit = '',
  });
}

class LifeLog {
  final String id;
  final DateTime date;
  final int moodScore; // 1-10
  final String gratitude;
  final String wins;
  final String lessons;

  LifeLog({
    required this.id,
    required this.date,
    this.moodScore = 5,
    this.gratitude = '',
    this.wins = '',
    this.lessons = '',
  });
}
