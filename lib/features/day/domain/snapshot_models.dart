import 'metric_block.dart';

class DailySnapshot {
  final String dayId;
  final String userId;
  final DateTime date;
  
  final HealthSnapshot health;
  final EducationSnapshot education;
  final FinanceSnapshot finance;
  final LifeSnapshot life;
  final ComputedSnapshot computed;

  DailySnapshot({
    required this.dayId,
    required this.userId,
    required this.date,
    required this.health,
    required this.education,
    required this.finance,
    required this.life,
    required this.computed,
  });

  factory DailySnapshot.empty(String dayId, String userId, DateTime date) {
    return DailySnapshot(
      dayId: dayId,
      userId: userId,
      date: date,
      health: HealthSnapshot(
        workout: MetricBlock.empty(),
        cardio: MetricBlock.empty(),
        water: MetricBlock.empty(),
        diet: MetricBlock.empty(),
        sleep: MetricBlock.empty(),
        stress: MetricBlock.empty(),
        meds: MetricBlock.empty(),
      ),
      education: EducationSnapshot(
        focus: MetricBlock.empty(),
        tasks: MetricBlock.empty(),
      ),
      finance: FinanceSnapshot.empty(),
      life: LifeSnapshot.empty(),
      computed: ComputedSnapshot.empty(),
    );
  }

  DailySnapshot copyWith({
    String? dayId,
    String? userId,
    DateTime? date,
    HealthSnapshot? health,
    EducationSnapshot? education,
    FinanceSnapshot? finance,
    LifeSnapshot? life,
    ComputedSnapshot? computed,
  }) {
    return DailySnapshot(
      dayId: dayId ?? this.dayId,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      health: health ?? this.health,
      education: education ?? this.education,
      finance: finance ?? this.finance,
      life: life ?? this.life,
      computed: computed ?? this.computed,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'day_id': dayId,
      'user_id': userId,
      'date': date.toIso8601String(),
      'health': health.toJson(),
      'education': education.toJson(),
      'finance': finance.toJson(),
      'life': life.toJson(),
      'computed': computed.toJson(),
    };
  }

  factory DailySnapshot.fromJson(Map<String, dynamic> json) {
    return DailySnapshot(
      dayId: json['day_id'],
      userId: json['user_id'],
      date: DateTime.parse(json['date']),
      health: HealthSnapshot.fromJson(json['health'] ?? {}),
      education: EducationSnapshot.fromJson(json['education'] ?? {}),
      finance: FinanceSnapshot.fromJson(json['finance'] ?? {}),
      life: LifeSnapshot.fromJson(json['life'] ?? {}),
      computed: ComputedSnapshot.fromJson(json['computed'] ?? {}),
    );
  }
}

class HealthSnapshot {
  final MetricBlock workout;
  final MetricBlock cardio;
  final MetricBlock water;
  final MetricBlock diet;
  final MetricBlock sleep;
  final MetricBlock stress;
  final MetricBlock meds;

  HealthSnapshot({
    required this.workout,
    required this.cardio,
    required this.water,
    required this.diet,
    required this.sleep,
    required this.stress,
    required this.meds,
  });

  Map<String, dynamic> toJson() {
    return {
      'workout': workout.toJson(),
      'cardio': cardio.toJson(),
      'water': water.toJson(),
      'diet': diet.toJson(),
      'sleep': sleep.toJson(),
      'stress': stress.toJson(),
      'meds': meds.toJson(),
    };
  }

  factory HealthSnapshot.fromJson(Map<String, dynamic> json) {
    return HealthSnapshot(
      workout: MetricBlock.fromJson(json['workout'] ?? {}),
      cardio: MetricBlock.fromJson(json['cardio'] ?? {}),
      water: MetricBlock.fromJson(json['water'] ?? {}),
      diet: MetricBlock.fromJson(json['diet'] ?? {}),
      sleep: MetricBlock.fromJson(json['sleep'] ?? {}),
      stress: MetricBlock.fromJson(json['stress'] ?? {}),
      meds: MetricBlock.fromJson(json['meds'] ?? {}),
    );
  }

  HealthSnapshot copyWith({
    MetricBlock? workout,
    MetricBlock? cardio,
    MetricBlock? water,
    MetricBlock? diet,
    MetricBlock? sleep,
    MetricBlock? stress,
    MetricBlock? meds,
  }) {
    return HealthSnapshot(
      workout: workout ?? this.workout,
      cardio: cardio ?? this.cardio,
      water: water ?? this.water,
      diet: diet ?? this.diet,
      sleep: sleep ?? this.sleep,
      stress: stress ?? this.stress,
      meds: meds ?? this.meds,
    );
  }
}

class EducationSnapshot {
  final MetricBlock focus;
  final MetricBlock tasks;

  EducationSnapshot({required this.focus, required this.tasks});

  Map<String, dynamic> toJson() {
    return {
      'focus': focus.toJson(),
      'tasks': tasks.toJson(),
    };
  }

  factory EducationSnapshot.fromJson(Map<String, dynamic> json) {
    return EducationSnapshot(
      focus: MetricBlock.fromJson(json['focus'] ?? {}),
      tasks: MetricBlock.fromJson(json['tasks'] ?? {}),
    );
  }

  EducationSnapshot copyWith({MetricBlock? focus, MetricBlock? tasks}) {
    return EducationSnapshot(
      focus: focus ?? this.focus,
      tasks: tasks ?? this.tasks,
    );
  }
}

class FinanceSnapshot {
  final MetricBlock income;
  final MetricBlock expense;
  final MetricBlock transactions;

  FinanceSnapshot({
    required this.income,
    required this.expense,
    required this.transactions,
  });

  factory FinanceSnapshot.empty() {
    return FinanceSnapshot(
      income: MetricBlock.empty(),
      expense: MetricBlock.empty(),
      transactions: MetricBlock.empty(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'income': income.toJson(),
      'expense': expense.toJson(),
      'transactions': transactions.toJson(),
    };
  }

  factory FinanceSnapshot.fromJson(Map<String, dynamic> json) {
    return FinanceSnapshot(
      income: MetricBlock.fromJson(json['income'] ?? {}),
      expense: MetricBlock.fromJson(json['expense'] ?? {}),
      transactions: MetricBlock.fromJson(json['transactions'] ?? {}),
    );
  }
  
  FinanceSnapshot copyWith({
    MetricBlock? income,
    MetricBlock? expense,
    MetricBlock? transactions,
  }) {
    return FinanceSnapshot(
      income: income ?? this.income,
      expense: expense ?? this.expense,
      transactions: transactions ?? this.transactions,
    );
  }
}

class LifeSnapshot {
  final MetricBlock habits;
  final MetricBlock reflection;
  
  LifeSnapshot({required this.habits, required this.reflection});

  factory LifeSnapshot.empty() {
    return LifeSnapshot(
      habits: MetricBlock.empty(),
      reflection: MetricBlock.empty(),
    );
  }

  Map<String, dynamic> toJson() => {
    'habits': habits.toJson(),
    'reflection': reflection.toJson(),
  };

  factory LifeSnapshot.fromJson(Map<String, dynamic> json) {
    return LifeSnapshot(
      habits: MetricBlock.fromJson(json['habits'] ?? {}),
      reflection: MetricBlock.fromJson(json['reflection'] ?? {}),
    );
  }

  LifeSnapshot copyWith({MetricBlock? habits, MetricBlock? reflection}) {
      return LifeSnapshot(habits: habits ?? this.habits, reflection: reflection ?? this.reflection);
  }
}

class ComputedSnapshot {
  final int stressScore;
  final double stressConfidence;
  final List<String> stressBreakdown;
  final int alignmentScore;
  final String? alignmentText;

  ComputedSnapshot({
    this.stressScore = 0,
    this.stressConfidence = 0.0,
    this.stressBreakdown = const [],
    this.alignmentScore = 0,
    this.alignmentText,
  });
  
  factory ComputedSnapshot.empty() {
    return ComputedSnapshot();
  }

  Map<String, dynamic> toJson() {
    return {
      'stressScore': stressScore,
      'stressConfidence': stressConfidence,
      'stressBreakdown': stressBreakdown,
      'alignmentScore': alignmentScore,
      'alignmentText': alignmentText,
    };
  }

  factory ComputedSnapshot.fromJson(Map<String, dynamic> json) {
    return ComputedSnapshot(
      stressScore: json['stressScore'] ?? 0,
      stressConfidence: (json['stressConfidence'] ?? 0).toDouble(),
      stressBreakdown: (json['stressBreakdown'] as List?)?.cast<String>() ?? [],
      alignmentScore: json['alignmentScore'] ?? 0,
      alignmentText: json['alignmentText'],
    );
  }
  
  ComputedSnapshot copyWith({
    int? stressScore,
    double? stressConfidence,
    List<String>? stressBreakdown,
    int? alignmentScore,
    String? alignmentText,
  }) {
      return ComputedSnapshot(
        stressScore: stressScore ?? this.stressScore,
        stressConfidence: stressConfidence ?? this.stressConfidence,
        stressBreakdown: stressBreakdown ?? this.stressBreakdown,
        alignmentScore: alignmentScore ?? this.alignmentScore,
        alignmentText: alignmentText ?? this.alignmentText,
      );
  }
}
