import 'package:lifeos/domain/models/life/life_profile.dart';
import 'package:lifeos/domain/models/life/long_term_goal.dart';
import 'package:lifeos/domain/models/life/goal_progress_log.dart';
import 'package:lifeos/domain/models/life/daily_alignment_log.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:drift/drift.dart';

extension LifeProfileMapper on LifeProfile {
  static LifeProfile fromData(LifeProfileData data) {
    return LifeProfile(
      userId: data.userId,
      lifeScore: data.lifeScore,
      identityStatement: data.identityStatement,
      identityTags: data.identityTags,
      primaryFocusThisYear: data.primaryFocusThisYear,
      whatMustChange: data.whatMustChange,
      alignmentRule: data.alignmentRule,
      domainWeights: data.domainWeights,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
    );
  }

  LifeProfilesCompanion toCompanion() {
    return LifeProfilesCompanion(
      userId: Value(userId),
      lifeScore: Value(lifeScore),
      identityStatement: Value(identityStatement),
      identityTags: Value(identityTags),
      primaryFocusThisYear: Value(primaryFocusThisYear),
      whatMustChange: Value(whatMustChange),
      alignmentRule: Value(alignmentRule),
      domainWeights: Value(domainWeights),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}

extension LongTermGoalMapper on LongTermGoal {
  static LongTermGoal fromData(LongTermGoalData data) {
    return LongTermGoal(
      id: data.id,
      horizon: data.horizon,
      title: data.title,
      description: data.description,
      targetDate: data.targetDate,
      linkedModule: data.linkedModule,
      measurableTarget: data.measurableTarget,
      milestonesJson: data.milestonesJson,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
    );
  }

  LongTermGoalsCompanion toCompanion() {
    return LongTermGoalsCompanion(
      id: Value(id),
      horizon: Value(horizon),
      title: Value(title),
      description: Value(description),
      targetDate: Value(targetDate),
      linkedModule: Value(linkedModule),
      measurableTarget: Value(measurableTarget),
      milestonesJson: Value(milestonesJson),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}

extension GoalProgressLogMapper on GoalProgressLog {
  static GoalProgressLog fromData(GoalProgressLogData data) {
    return GoalProgressLog(
      id: data.id,
      goalId: data.goalId,
      date: data.date,
      progressPercent: data.progressPercent,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
    );
  }

  GoalProgressLogsCompanion toCompanion() {
    return GoalProgressLogsCompanion(
      id: Value(id),
      goalId: Value(goalId),
      date: Value(date),
      progressPercent: Value(progressPercent),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}

extension DailyAlignmentLogMapper on DailyAlignmentLog {
  static DailyAlignmentLog fromData(DailyAlignmentLogData data) {
    return DailyAlignmentLog(
      id: data.id,
      date: data.date,
      alignmentScore: data.alignmentScore,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
    );
  }

  DailyAlignmentLogsCompanion toCompanion() {
    return DailyAlignmentLogsCompanion(
      id: Value(id),
      date: Value(date),
      alignmentScore: Value(alignmentScore),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}
