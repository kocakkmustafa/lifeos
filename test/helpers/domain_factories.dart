import 'package:uuid/uuid.dart';
import 'package:lifeos/domain/models/core/user_profile.dart';
import 'package:lifeos/domain/models/core/app_setting.dart';
import 'package:lifeos/domain/models/health/health_profile.dart';
import 'package:lifeos/domain/models/finance/finance_profile.dart';
import 'package:lifeos/domain/models/finance/asset.dart';
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/domain/models/education/education_profile.dart';
import 'package:lifeos/domain/models/education/course.dart';
import 'package:lifeos/domain/models/education/study_daily_log.dart';
import 'package:lifeos/domain/models/life/life_profile.dart';
import 'package:lifeos/domain/models/life/daily_alignment_log.dart';
import 'package:lifeos/domain/models/cross_module/daily_entry.dart';
import 'package:lifeos/domain/models/cross_module/routine_log.dart';

const _uuid = Uuid();

UserProfile testUserProfile({
  String? id,
  DateTime? createdAt,
  DateTime? updatedAt,
  String? name,
  int? age,
  String? gender,
  double? heightCm,
  double? weightKg,
}) {
  final now = DateTime.now();
  return UserProfile(
    id: id ?? _uuid.v4(),
    createdAt: createdAt ?? now,
    updatedAt: updatedAt ?? now,
    name: name ?? 'Test User',
    age: age ?? 30,
    gender: gender ?? 'Male',
    heightCm: heightCm ?? 180.0,
    weightKg: weightKg ?? 75.0,
  );
}

AppSetting testAppSetting({
  int? id,
  String? themeMode,
  bool? reduceMotion,
  bool? onboardingCompleted,
}) {
  return AppSetting(
    id: id ?? 1,
    themeMode: themeMode ?? 'system',
    reduceMotion: reduceMotion ?? false,
    onboardingCompleted: onboardingCompleted ?? true,
  );
}

HealthProfile testHealthProfile({
  String? userId,
  double? bmr,
  double? tdee,
  String? goalType,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final now = DateTime.now();
  return HealthProfile(
    userId: userId ?? _uuid.v4(),
    bmr: bmr ?? 1800.0,
    tdee: tdee ?? 2500.0,
    goalType: goalType ?? 'maintenance',
    createdAt: createdAt ?? now,
    updatedAt: updatedAt ?? now,
  );
}

FinanceProfile testFinanceProfile({
  String? userId,
  double? monthlyIncome,
  double? monthlyFixedExpense,
  String? riskProfile,
  String? incomeType,
  String? payFrequency,
  String? currency,
  String? investmentHorizon,
  double? targetSavingsRatePercent,
  int? emergencyFundMonths,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final now = DateTime.now();
  return FinanceProfile(
    userId: userId ?? _uuid.v4(),
    monthlyIncome: monthlyIncome ?? 5000.0,
    monthlyFixedExpense: monthlyFixedExpense ?? 2000.0,
    riskProfile: riskProfile ?? 'moderate',
    incomeType: incomeType ?? 'salary',
    payFrequency: payFrequency ?? 'monthly',
    currency: currency ?? 'USD',
    investmentHorizon: investmentHorizon ?? 'long_term',
    targetSavingsRatePercent: targetSavingsRatePercent ?? 20.0,
    emergencyFundMonths: emergencyFundMonths ?? 6,
    createdAt: createdAt ?? now,
    updatedAt: updatedAt ?? now,
  );
}

EducationProfile testEducationProfile({
  String? userId,
  String? primaryFocus,
  double? weeklyTargetHours,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final now = DateTime.now();
  return EducationProfile(
    userId: userId ?? _uuid.v4(),
    primaryFocus: primaryFocus ?? 'Software Engineering',
    weeklyTargetHours: weeklyTargetHours ?? 10.0,
    createdAt: createdAt ?? now,
    updatedAt: updatedAt ?? now,
  );
}

LifeProfile testLifeProfile({
  String? userId,
  double? lifeScore,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final now = DateTime.now();
  return LifeProfile(
    userId: userId ?? _uuid.v4(),
    lifeScore: lifeScore ?? 0.0,
    createdAt: createdAt ?? now,
    updatedAt: updatedAt ?? now,
  );
}

Asset testAsset({
  String? id,
  String? assetName,
  String? assetType,
  double? quantity,
  double? avgPrice,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final now = DateTime.now();
  return Asset(
    id: id ?? _uuid.v4(),
    assetName: assetName ?? 'Stock',
    assetType: assetType ?? 'equity',
    quantity: quantity ?? 10.0,
    avgPrice: avgPrice ?? 150.0,
    createdAt: createdAt ?? now,
    updatedAt: updatedAt ?? now,
  );
}

FinanceTransaction testFinanceTransaction({
  String? id,
  String? date,
  String? type,
  double? amount,
  String? category,
  String? note,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final now = DateTime.now();
  return FinanceTransaction(
    id: id ?? _uuid.v4(),
    date: date ?? '2024-01-01',
    type: type ?? 'expense',
    amount: amount ?? 50.0,
    category: category ?? 'Food',
    note: note ?? '',
    createdAt: createdAt ?? now,
    updatedAt: updatedAt ?? now,
  );
}

Course testCourse({
  String? id,
  String? name,
  String? type,
  String? startDate,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final now = DateTime.now();
  return Course(
    id: id ?? _uuid.v4(),
    name: name ?? 'Flutter Course',
    type: type ?? 'academic',
    startDate: startDate ?? '2024-01-01',
    createdAt: createdAt ?? now,
    updatedAt: updatedAt ?? now,
  );
}

StudyDailyLog testStudyDailyLog({
  String? id,
  String? date,
  String? courseId,
  int? minutesStudied,
  bool? completed,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final now = DateTime.now();
  return StudyDailyLog(
    id: id ?? _uuid.v4(),
    date: date ?? '2024-01-01',
    courseId: courseId ?? _uuid.v4(),
    minutesStudied: minutesStudied ?? 60,
    completed: completed ?? false,
    createdAt: createdAt ?? now,
    updatedAt: updatedAt ?? now,
  );
}

DailyAlignmentLog testDailyAlignmentLog({
  String? id,
  String? date,
  double? alignmentScore,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final now = DateTime.now();
  return DailyAlignmentLog(
    id: id ?? _uuid.v4(),
    date: date ?? '2024-01-01',
    alignmentScore: alignmentScore ?? 8.0,
    createdAt: createdAt ?? now,
    updatedAt: updatedAt ?? now,
  );
}

DailyEntry testDailyEntry({
  String? id,
  String? date,
  bool? hasHealthEntry,
  bool? hasEducationEntry,
  bool? hasFinanceEntry,
  bool? hasLifeEntry,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final now = DateTime.now();
  return DailyEntry(
    id: id ?? _uuid.v4(),
    date: date ?? '2024-01-01',
    hasHealthEntry: hasHealthEntry ?? false,
    hasEducationEntry: hasEducationEntry ?? false,
    hasFinanceEntry: hasFinanceEntry ?? false,
    hasLifeEntry: hasLifeEntry ?? false,
    createdAt: createdAt ?? now,
    updatedAt: updatedAt ?? now,
  );
}

RoutineLog testRoutineLog({
  String? id,
  String? routineId,
  String? date,
  bool? completed,
  DateTime? createdAt,
  DateTime? updatedAt,
}) {
  final now = DateTime.now();
  return RoutineLog(
    id: id ?? _uuid.v4(),
    routineId: routineId ?? _uuid.v4(),
    date: date ?? '2024-01-01',
    completed: completed ?? false,
    createdAt: createdAt ?? now,
    updatedAt: updatedAt ?? now,
  );
}
