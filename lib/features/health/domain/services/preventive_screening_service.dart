/// Preventive Screening & Checkup Reminder Engine.
///
/// Generates age-based, non-clinical screening reminders.
/// Uses simple interval logic — does NOT prescribe medical necessity.
///
/// DISCLAIMER: These are general health awareness reminders.
/// Always consult your healthcare provider for personalized
/// screening recommendations.

/// Types of preventive screenings.
enum ScreeningType {
  annualCheckup,
  bloodPanel,
  dental,
  eyeExam,
  skinCheck,
  colonScreening,
  lipidPanel,
  bloodPressureCheck,
  diabetesScreening,
}

/// A single preventive screening reminder.
class PreventiveReminder {
  final ScreeningType type;
  final String title;
  final Duration recommendedInterval;
  final DateTime? lastCompleted;
  final DateTime? nextDue;
  final bool isOverdue;
  final String ageRationale;
  final String disclaimer;

  const PreventiveReminder({
    required this.type,
    required this.title,
    required this.recommendedInterval,
    this.lastCompleted,
    this.nextDue,
    this.isOverdue = false,
    this.ageRationale = '',
    this.disclaimer =
        'General health awareness reminder. Consult your healthcare '
        'provider for personalized screening recommendations.',
  });

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'title': title,
        'recommendedIntervalDays': recommendedInterval.inDays,
        'lastCompleted': lastCompleted?.toIso8601String(),
        'nextDue': nextDue?.toIso8601String(),
        'isOverdue': isOverdue,
        'ageRationale': ageRationale,
      };
}

/// Health milestone event for the lifetime timeline.
class HealthMilestoneEvent {
  final HealthMilestoneType type;
  final DateTime date;
  final String description;
  final String? details;

  const HealthMilestoneEvent({
    required this.type,
    required this.date,
    required this.description,
    this.details,
  });

  Map<String, dynamic> toJson() => {
        'type': type.name,
        'date': date.toIso8601String(),
        'description': description,
        'details': details,
      };
}

/// Types of health milestones for the timeline.
enum HealthMilestoneType {
  labChange,
  fitnessMilestone,
  injury,
  weightMilestone,
  riskShift,
  screeningCompleted,
}

/// Service for preventive screening reminders.
class PreventiveScreeningService {
  PreventiveScreeningService._();

  /// Generate age-appropriate screening reminders.
  ///
  /// [age]: user's current age
  /// [completedScreenings]: map of ScreeningType -> last completed date
  static List<PreventiveReminder> generateReminders({
    required int age,
    Map<ScreeningType, DateTime> completedScreenings = const {},
  }) {
    final now = DateTime.now();
    final reminders = <PreventiveReminder>[];

    // Annual checkup — all adults
    reminders.add(_reminder(
      type: ScreeningType.annualCheckup,
      title: 'Annual Health Checkup',
      interval: const Duration(days: 365),
      lastCompleted: completedScreenings[ScreeningType.annualCheckup],
      now: now,
      rationale: 'Recommended annually for all adults.',
    ));

    // Blood panel — annually for 18+
    reminders.add(_reminder(
      type: ScreeningType.bloodPanel,
      title: 'Annual Blood Panel',
      interval: const Duration(days: 365),
      lastCompleted: completedScreenings[ScreeningType.bloodPanel],
      now: now,
      rationale: 'Annual comprehensive blood work for baseline tracking.',
    ));

    // Dental — every 6 months
    reminders.add(_reminder(
      type: ScreeningType.dental,
      title: 'Dental Checkup',
      interval: const Duration(days: 180),
      lastCompleted: completedScreenings[ScreeningType.dental],
      now: now,
      rationale: 'Recommended every 6 months for oral health.',
    ));

    // Eye exam — every 1-2 years
    reminders.add(_reminder(
      type: ScreeningType.eyeExam,
      title: 'Eye Examination',
      interval: Duration(days: age >= 60 ? 365 : 730),
      lastCompleted: completedScreenings[ScreeningType.eyeExam],
      now: now,
      rationale: age >= 60
          ? 'Annual eye exams recommended for adults 60+.'
          : 'Eye exams recommended every 1-2 years.',
    ));

    // Blood pressure — at least annually, more if elevated
    reminders.add(_reminder(
      type: ScreeningType.bloodPressureCheck,
      title: 'Blood Pressure Check',
      interval: const Duration(days: 180),
      lastCompleted:
          completedScreenings[ScreeningType.bloodPressureCheck],
      now: now,
      rationale: 'Regular BP monitoring recommended for all adults.',
    ));

    // Lipid panel — every 5 years (20-39), every 1-2 years (40+)
    reminders.add(_reminder(
      type: ScreeningType.lipidPanel,
      title: 'Lipid Panel',
      interval: Duration(days: age >= 40 ? 365 : 1825),
      lastCompleted: completedScreenings[ScreeningType.lipidPanel],
      now: now,
      rationale: age >= 40
          ? 'Annual lipid testing recommended for adults 40+.'
          : 'Lipid screening every 4-6 years for adults under 40.',
    ));

    // Diabetes screening — every 3 years (45+), or if overweight
    if (age >= 35) {
      reminders.add(_reminder(
        type: ScreeningType.diabetesScreening,
        title: 'Diabetes Screening (HbA1c/Fasting Glucose)',
        interval: const Duration(days: 1095),
        lastCompleted:
            completedScreenings[ScreeningType.diabetesScreening],
        now: now,
        rationale: 'Diabetes screening recommended every 3 years for adults 35+.',
      ));
    }

    // Colon screening — starting at 45
    if (age >= 45) {
      reminders.add(_reminder(
        type: ScreeningType.colonScreening,
        title: 'Colorectal Cancer Screening',
        interval: const Duration(days: 3650), // every 10 years
        lastCompleted:
            completedScreenings[ScreeningType.colonScreening],
        now: now,
        rationale: 'Colorectal screening recommended starting at age 45.',
      ));
    }

    // Skin check — annually for 30+
    if (age >= 30) {
      reminders.add(_reminder(
        type: ScreeningType.skinCheck,
        title: 'Skin Cancer Screening',
        interval: const Duration(days: 365),
        lastCompleted: completedScreenings[ScreeningType.skinCheck],
        now: now,
        rationale: 'Annual skin examination recommended.',
      ));
    }

    return reminders;
  }

  static PreventiveReminder _reminder({
    required ScreeningType type,
    required String title,
    required Duration interval,
    required DateTime? lastCompleted,
    required DateTime now,
    required String rationale,
  }) {
    DateTime? nextDue;
    bool isOverdue = false;

    if (lastCompleted != null) {
      nextDue = lastCompleted.add(interval);
      isOverdue = now.isAfter(nextDue);
    } else {
      isOverdue = true; // Never completed
    }

    return PreventiveReminder(
      type: type,
      title: title,
      recommendedInterval: interval,
      lastCompleted: lastCompleted,
      nextDue: nextDue,
      isOverdue: isOverdue,
      ageRationale: rationale,
    );
  }
}
