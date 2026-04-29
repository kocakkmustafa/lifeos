import 'package:lifeos/domain/models/education/education_profile.dart';
import 'package:lifeos/domain/models/education/course.dart';
import 'package:lifeos/domain/models/education/study_program.dart';
import 'package:lifeos/domain/models/education/study_daily_log.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:drift/drift.dart';

extension EducationProfileMapper on EducationProfile {
  static EducationProfile fromData(EducationProfileData data) {
    return EducationProfile(
      userId: data.userId,
      primaryFocus: data.primaryFocus,
      interestTags: data.interestTags,
      weeklyTargetHours: data.weeklyTargetHours,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
    );
  }

  EducationProfilesCompanion toCompanion() {
    return EducationProfilesCompanion(
      userId: Value(userId),
      primaryFocus: Value(primaryFocus),
      interestTags: Value(interestTags),
      weeklyTargetHours: Value(weeklyTargetHours),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}

extension CourseMapper on Course {
  static Course fromData(CourseData data) {
    return Course(
      id: data.id,
      name: data.name,
      type: data.type,
      startDate: data.startDate,
      endDate: data.endDate,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
    );
  }

  CoursesCompanion toCompanion() {
    return CoursesCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      startDate: Value(startDate),
      endDate: Value(endDate),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}

extension StudyProgramMapper on StudyProgram {
  static StudyProgram fromData(StudyProgramData data) {
    return StudyProgram(
      id: data.id,
      courseId: data.courseId,
      scheduledDay: data.scheduledDay,
      plannedMinutes: data.plannedMinutes,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
    );
  }

  StudyProgramsCompanion toCompanion() {
    return StudyProgramsCompanion(
      id: Value(id),
      courseId: Value(courseId),
      scheduledDay: Value(scheduledDay),
      plannedMinutes: Value(plannedMinutes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}

extension StudyDailyLogMapper on StudyDailyLog {
  static StudyDailyLog fromData(StudyDailyLogData data) {
    return StudyDailyLog(
      id: data.id,
      date: data.date,
      courseId: data.courseId,
      minutesStudied: data.minutesStudied,
      completed: data.completed,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
    );
  }

  StudyDailyLogsCompanion toCompanion() {
    return StudyDailyLogsCompanion(
      id: Value(id),
      date: Value(date),
      courseId: Value(courseId),
      minutesStudied: Value(minutesStudied),
      completed: Value(completed),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}
