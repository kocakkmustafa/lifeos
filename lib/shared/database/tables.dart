import 'package:drift/drift.dart';

/// Users table.
class Users extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  IntColumn get age => integer().nullable()();
  TextColumn get focusAreas => text().withDefault(const Constant(''))();
  BoolColumn get onboardingComplete =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
}

/// Today check-in entries.
@TableIndex(name: 'idx_today_entries_user_date', columns: {#userId, #date})
class TodayEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  DateTimeColumn get date => dateTime()();
  IntColumn get mood => integer().nullable()();
  IntColumn get energy => integer().nullable()();
  TextColumn get intention => text().nullable()();
  IntColumn get dayRating => integer().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get achievements => text().nullable()();
  TextColumn get tomorrowIntention => text().nullable()();
  TextColumn get aiResponse => text().nullable()();
  IntColumn get streakDays => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
}

/// Sleep logs.
@TableIndex(name: 'idx_sleep_logs_user_date', columns: {#userId, #sleepStart})
class SleepLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  DateTimeColumn get sleepStart => dateTime()();
  DateTimeColumn get sleepEnd => dateTime()();
  IntColumn get quality => integer()(); // 1-5
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Workout logs.
@TableIndex(name: 'idx_workout_logs_user_date', columns: {#userId, #performedAt})
class WorkoutLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get activityType => text()();
  IntColumn get durationMinutes => integer()();
  TextColumn get intensity => text()(); // low, medium, high
  TextColumn get notes => text().nullable()();
  DateTimeColumn get performedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Nutrition logs.
@TableIndex(name: 'idx_nutrition_logs_user_date', columns: {#userId, #consumedAt})
class NutritionLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get mealName => text()();
  IntColumn get calories => integer().nullable()();
  RealColumn get protein => real().nullable()();
  RealColumn get carbs => real().nullable()();
  RealColumn get fat => real().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get consumedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Finance entries.
@TableIndex(name: 'idx_finance_entries_user_date', columns: {#userId, #occurredAt})
class FinanceEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  RealColumn get amount => real()();
  TextColumn get category => text()();
  TextColumn get description => text().nullable()();
  BoolColumn get isIncome =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get occurredAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Monthly budgets.
class Budgets extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  RealColumn get monthlyBudget => real()();
  IntColumn get year => integer()();
  IntColumn get month => integer()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Habits.
class Habits extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get name => text()();
  TextColumn get icon => text().withDefault(const Constant('✓'))();
  TextColumn get color => text().withDefault(const Constant('#4ade80'))();
  TextColumn get frequency => text()(); // daily, weekly
  IntColumn get goal => integer().withDefault(const Constant(1))();
  BoolColumn get isActive =>
      boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
}

/// Habit completion logs.
@TableIndex(name: 'idx_habit_logs_habit_date', columns: {#habitId, #performedAt})
class HabitLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get habitId => integer().references(Habits, #id)();
  DateTimeColumn get performedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Goals.
class Goals extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get title => text()();
  TextColumn get area => text()(); // health, finance, career, etc.
  DateTimeColumn get deadline => dateTime().nullable()();
  TextColumn get subtasks => text().withDefault(const Constant('[]'))();
  BoolColumn get isCompleted =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
}

/// User-defined locations (geofences).
class UserLocations extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get name => text()(); // ev, spor salonu, iş
  TextColumn get locationType =>
      text()(); // home, gym, work, shopping, custom
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  RealColumn get radiusMeters =>
      real().withDefault(const Constant(150.0))();
  BoolColumn get isActive =>
      boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
}

/// Location event logs (entry/exit).
class LocationEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  IntColumn get locationId => integer().references(UserLocations, #id)();
  TextColumn get eventType => text()(); // enter, exit
  DateTimeColumn get eventAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Daily Life Score.
@TableIndex(name: 'idx_life_scores_user_date', columns: {#userId, #date})
class LifeScores extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  DateTimeColumn get date => dateTime()();
  RealColumn get score => real()(); // 0-100
  RealColumn get healthScore => real().nullable()();
  RealColumn get financeScore => real().nullable()();
  RealColumn get habitsScore => real().nullable()();
  RealColumn get moodScore => real().nullable()();
  RealColumn get sleepScore => real().nullable()();
  RealColumn get fitnessScore => real().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

/// AI Coach chat messages.
@TableIndex(name: 'idx_chat_messages_user_sent', columns: {#userId, #sentAt})
class ChatMessages extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get role => text()(); // user, assistant
  TextColumn get content => text()();
  DateTimeColumn get sentAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Correlation results (cached).
class Correlations extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get metricA => text()(); // sleep_quality, mood, etc.
  TextColumn get metricB => text()();
  RealColumn get coefficient => real()(); // -1 to 1
  IntColumn get windowDays => integer()(); // 7, 14, 30
  TextColumn get aiInsight => text().nullable()();
  DateTimeColumn get calculatedAt => dateTime()();
}

/// AI-generated insights.
class Insights extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get insightType =>
      text()(); // correlation, pattern, warning, suggestion
  TextColumn get title => text()();
  TextColumn get body => text()();
  BoolColumn get isRead =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
}

/// Alter Ego personas.
class AlterEgos extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get name => text()();
  TextColumn get traits => text()(); // JSON array of traits
  TextColumn get tone => text()(); // inspiring, strict, kind, pragmatic
  BoolColumn get isActive =>
      boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
}

/// Commitments (Shadow Tracking).
class Commitments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get commitment => text()();
  DateTimeColumn get committedAt => dateTime()();
  DateTimeColumn get reviewAt => dateTime()();
  TextColumn get status => text().withDefault(const Constant('active'))(); // active, reviewed
  TextColumn get reviewNotes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Decisions archive.
class Decisions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get title => text()();
  TextColumn get area => text()(); // finance, career, health, relationship
  TextColumn get context => text().nullable()();
  DateTimeColumn get decidedAt => dateTime()();
  TextColumn get outcomeNotes => text().nullable()();
  TextColumn get aiAnalysis => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Life Journal monthly stories.
class JournalEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  IntColumn get year => integer()();
  IntColumn get month => integer()();
  TextColumn get narrative => text()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Dashboards for organizing routines and widgets.
class Dashboards extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get title => text()();
  TextColumn get icon => text().withDefault(const Constant('📋'))();
  TextColumn get color => text().withDefault(const Constant('#4ade80'))();
  IntColumn get orderIndex => integer().withDefault(const Constant(0))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
}

/// Dashboard widgets configuration.
class DashboardWidgets extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get dashboardId => integer().references(Dashboards, #id)();
  TextColumn get widgetType =>
      text()(); // metric, streak, progress, checklist, chart, countdown, habit_grid, timer, custom_text
  TextColumn get configJson =>
      text().withDefault(const Constant('{}'))();
  IntColumn get orderIndex => integer().withDefault(const Constant(0))();
  BoolColumn get isVisible =>
      boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
}

/// Daily routines.
@TableIndex(name: 'idx_routines_dashboard', columns: {#dashboardId})
class Routines extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  TextColumn get frequency => text()(); // daily, weekly, monthly, custom
  TextColumn get daysOfWeek =>
      text().withDefault(const Constant('[]'))(); // JSON array [1,2,3,4,5]
  TextColumn get scheduledTime => text().nullable()(); // HH:mm
  IntColumn get durationMinutes =>
      integer().withDefault(const Constant(15))();
  TextColumn get unit => text().withDefault(const Constant('min'))();
  TextColumn get notes => text().nullable()();
  IntColumn get dashboardId =>
      integer().nullable().references(Dashboards, #id)();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime()();
}

/// Today's checklist items (generated daily from routines).
@TableIndex(name: 'idx_today_checklist_routine_date', columns: {#routineId, #date})
class TodayChecklist extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get routineId => integer().references(Routines, #id)();
  DateTimeColumn get date => dateTime()();
  BoolColumn get isCompleted =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get completedAt => dateTime().nullable()();
}

/// Vault items (personal storage).
class VaultItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get title => text()();
  TextColumn get category =>
      text()(); // documents, notes, media, tickets, health, finance, custom
  TextColumn get filePath => text().nullable()();
  TextColumn get thumbnailPath => text().nullable()();
  TextColumn get tags => text().withDefault(const Constant('[]'))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Custom user-defined metrics.
class CustomMetrics extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get name => text()();
  TextColumn get unit => text()();
  TextColumn get color => text().withDefault(const Constant('#4ade80'))();
  TextColumn get icon => text().withDefault(const Constant('📊'))();
  IntColumn get dashboardId =>
      integer().nullable().references(Dashboards, #id)();
  DateTimeColumn get createdAt => dateTime()();
}

/// Custom metric log entries.
class CustomMetricLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get metricId => integer().references(CustomMetrics, #id)();
  RealColumn get value => real()();
  DateTimeColumn get date => dateTime()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Work session logs.
class WorkSessionLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get taskTitle => text()();
  IntColumn get durationMinutes => integer()();
  IntColumn get focusScore => integer().nullable()(); // 1-10
  TextColumn get notes => text().nullable()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Bloodwork logs.
class BloodworkLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get testName => text()();
  RealColumn get value => real()();
  TextColumn get unit => text()();
  RealColumn get referenceMin => real().nullable()();
  RealColumn get referenceMax => real().nullable()();
  DateTimeColumn get testedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Micro nutrient logs.
class MicroNutrientLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  DateTimeColumn get date => dateTime()();
  RealColumn get vitaminD => real().nullable()();
  RealColumn get vitaminB12 => real().nullable()();
  RealColumn get iron => real().nullable()();
  RealColumn get magnesium => real().nullable()();
  RealColumn get omega3 => real().nullable()();
  RealColumn get zinc => real().nullable()();
  RealColumn get calcium => real().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Study sessions for pomodoro timer.
class StudySessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  IntColumn get durationMinutes => integer()();
  IntColumn get pomodoroCount => integer().withDefault(const Constant(0))();
  TextColumn get subject => text().nullable()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Books for reading list.
class Books extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get title => text()();
  TextColumn get author => text().withDefault(const Constant(''))();
  TextColumn get genre => text().withDefault(const Constant(''))();
  IntColumn get totalPages => integer().withDefault(const Constant(0))();
  IntColumn get currentPage => integer().withDefault(const Constant(0))();
  TextColumn get status =>
      text().withDefault(const Constant('toRead'))(); // toRead, reading, completed
  DateTimeColumn get createdAt => dateTime()();
}

/// Course tracking.
class Courses extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get name => text()();
  TextColumn get platform => text().withDefault(const Constant(''))();
  RealColumn get totalHours => real().withDefault(const Constant(0))();
  RealColumn get completionPercent => real().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime()();
}

/// Flashcards for spaced repetition.
class Flashcards extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  TextColumn get front => text()();
  TextColumn get back => text()();
  IntColumn get intervalDays => integer().withDefault(const Constant(1))();
  RealColumn get easeFactor =>
      real().withDefault(const Constant(2.5))();
  DateTimeColumn get nextReviewAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
}

/// Flashcard review history.
class FlashcardReviews extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get flashcardId => integer().references(Flashcards, #id)();
  TextColumn get difficulty =>
      text()(); // easy, medium, hard
  DateTimeColumn get reviewedAt => dateTime()();
}

/// Weekly AI summaries (immutable after creation).
class WeeklySummaries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(Users, #id)();
  DateTimeColumn get weekStart => dateTime()();
  DateTimeColumn get weekEnd => dateTime()();
  TextColumn get summaryText => text()();
  TextColumn get strengths => text().withDefault(const Constant('[]'))();
  TextColumn get improvements =>
      text().withDefault(const Constant('[]'))();
  RealColumn get overallScore => real().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}
