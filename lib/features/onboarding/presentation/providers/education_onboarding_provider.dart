import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:drift/drift.dart' as drift;

import '../../../../domain/compute/education/education_compute_service.dart';
import '../../../../application/services/onboarding_service.dart';
import '../../../../data/models/models.dart';
import '../../../../core/database/database_provider.dart';
import '../../../../data/repositories/write/core_write_repository_impl.dart';
import '../../../../data/repositories/write/health_write_repository_impl.dart';
import '../../../../data/repositories/write/education_write_repository_impl.dart';
import '../../../../data/repositories/write/finance_write_repository_impl.dart';
import '../../../../data/repositories/write/life_write_repository_impl.dart';
import '../../../../data/repositories/write/cross_module_write_repository_impl.dart';

class CourseDraft {
  final String id;
  final String name;
  final String type;
  final String startDate;
  final String? endDate;
  final int? targetWeeklyMinutes;
  
  CourseDraft({
    required this.id,
    required this.name,
    required this.type,
    required this.startDate,
    this.endDate,
    this.targetWeeklyMinutes,
  });
}

class EducationOnboardingState {
  // 1. Profile
  final String? primaryFocus;
  final List<String> interestTags;
  final double weeklyTargetHours;

  // 2. Items
  final List<CourseDraft> courses;

  // 3. Availability
  final List<String> availableDays;

  // 4. Schedule (courseId -> {day -> minutes})
  final Map<String, Map<String, int>> studyProgram;

  // Status
  final bool isSubmitting;
  final String? error;

  const EducationOnboardingState({
    this.primaryFocus,
    this.interestTags = const [],
    this.weeklyTargetHours = 5.0,
    this.courses = const [],
    this.availableDays = const ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'],
    this.studyProgram = const {},
    this.isSubmitting = false,
    this.error,
  });

  EducationOnboardingState copyWith({
    String? primaryFocus,
    List<String>? interestTags,
    double? weeklyTargetHours,
    List<CourseDraft>? courses,
    List<String>? availableDays,
    Map<String, Map<String, int>>? studyProgram,
    bool? isSubmitting,
    String? error,
  }) {
    return EducationOnboardingState(
      primaryFocus: primaryFocus ?? this.primaryFocus,
      interestTags: interestTags ?? this.interestTags,
      weeklyTargetHours: weeklyTargetHours ?? this.weeklyTargetHours,
      courses: courses ?? this.courses,
      availableDays: availableDays ?? this.availableDays,
      studyProgram: studyProgram ?? this.studyProgram,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: error ?? this.error,
    );
  }
}

class EducationOnboardingNotifier extends StateNotifier<EducationOnboardingState> {
  final OnboardingService _onboardingService;
  final EducationComputeService _compute;
  final _uuid = const Uuid();

  EducationOnboardingNotifier(this._onboardingService, this._compute)
      : super(const EducationOnboardingState());

  void setProfile(String focus, List<String> tags, double hours) {
    state = state.copyWith(
      primaryFocus: focus,
      interestTags: tags,
      weeklyTargetHours: hours,
    );
    _recalculateSchedule();
  }

  void addCourse({
    required String name,
    required String type,
    int? targetWeeklyMinutes,
  }) {
    final newCourse = CourseDraft(
      id: _uuid.v4(),
      name: name,
      type: type,
      startDate: DateTime.now().toIso8601String().split('T')[0],
      targetWeeklyMinutes: targetWeeklyMinutes,
    );
    state = state.copyWith(courses: [...state.courses, newCourse]);
    _recalculateSchedule();
  }

  void removeCourse(String id) {
    final updated = state.courses.where((c) => c.id != id).toList();
    state = state.copyWith(courses: updated);
    _recalculateSchedule();
  }

  void toggleAvailableDay(String day) {
    final current = List<String>.from(state.availableDays);
    if (current.contains(day)) {
      current.remove(day);
    } else {
      current.add(day);
    }
    state = state.copyWith(availableDays: current);
    _recalculateSchedule();
  }

  void updateScheduleMinutes(String courseId, String day, int minutes) {
    final Map<String, Map<String, int>> current = {};
    state.studyProgram.forEach((key, map) {
      current[key] = Map.from(map);
    });

    current[courseId] ??= {};
    current[courseId]![day] = minutes;
    
    // Cleanup 0 minutes
    if (minutes <= 0) {
      current[courseId]!.remove(day);
    }

    state = state.copyWith(studyProgram: current);
  }

  void _recalculateSchedule() {
    if (state.availableDays.isEmpty || state.courses.isEmpty || state.weeklyTargetHours <= 0) {
      state = state.copyWith(studyProgram: {});
      return;
    }

    final mappedCourses = state.courses.map((c) => {
      'id': c.id,
      'targetWeeklyMinutes': c.targetWeeklyMinutes,
    }).toList();

    final newSchedule = _compute.distributeStudyMinutes(
      targetWeeklyHours: state.weeklyTargetHours,
      availableDays: state.availableDays,
      courses: mappedCourses,
    );

    state = state.copyWith(studyProgram: newSchedule);
  }

  Future<void> submit() async {
    if (state.primaryFocus == null) {
      state = state.copyWith(error: 'Primary focus is required.');
      return;
    }

    state = state.copyWith(isSubmitting: true, error: null);

    try {
      final userId = 'local_user';

      // 1. AppSettings
      final settingsProfile = AppSettingsCompanion.insert(
        themeMode: const drift.Value('system'),
        onboardingCompleted: const drift.Value(true),
      );

      // 2. Education Profile
      final mTags = state.interestTags.isNotEmpty ? state.interestTags.join(',') : null;
      final eduProfile = EducationProfilesCompanion.insert(
        userId: userId,
        primaryFocus: state.primaryFocus!,
        interestTags: drift.Value(mTags),
        weeklyTargetHours: state.weeklyTargetHours,
      );

      // 3. Courses
      final driftCourses = state.courses.map((c) => CoursesCompanion.insert(
        id: c.id,
        name: c.name,
        type: c.type,
        startDate: c.startDate,
        endDate: c.endDate != null ? drift.Value(c.endDate) : const drift.Value.absent(),
      )).toList();

      // 4. Study Programs
      final driftPrograms = <StudyProgramsCompanion>[];
      state.studyProgram.forEach((courseId, days) {
        days.forEach((day, minutes) {
          if (minutes > 0) {
             driftPrograms.add(StudyProgramsCompanion.insert(
               id: _uuid.v4(),
               courseId: courseId,
               scheduledDay: day,
               plannedMinutes: minutes,
             ));
          }
        });
      });

      // 5. Initial Today Entry
      final todayDate = DateTime.now().toIso8601String().split('T')[0];
      final initialDailyEntry = DailyEntriesCompanion.insert(
        date: todayDate,
        hasHealthEntry: false, 
        hasFinanceEntry: false,
        hasEducationEntry: false,
        hasLifeEntry: false,
      );

      await _onboardingService.completeEducationOnboarding(
        eduProfile: eduProfile,
        settingsProfile: settingsProfile,
        courses: driftCourses,
        studyPrograms: driftPrograms,
        initialDailyEntry: initialDailyEntry,
      );

      state = state.copyWith(isSubmitting: false);
    } catch (e) {
      state = state.copyWith(isSubmitting: false, error: e.toString());
    }
  }
}

// ── Dependency Providers ──────────────────────────────────────────────────

final educationComputeProvider = Provider<EducationComputeService>((ref) {
  return EducationComputeService();
});

final educationOnboardingServiceProvider = Provider<OnboardingService>((ref) {
  final db = ref.watch(appDatabaseV2Provider);
  return OnboardingService(
    CoreWriteRepositoryImpl(db),
    HealthWriteRepositoryImpl(db),
    EducationWriteRepositoryImpl(db),
    FinanceWriteRepositoryImpl(db),
    LifeWriteRepositoryImpl(db),
    CrossModuleWriteRepositoryImpl(db),
  );
});

final educationOnboardingProvider = StateNotifierProvider<EducationOnboardingNotifier, EducationOnboardingState>((ref) {
  final service = ref.watch(educationOnboardingServiceProvider);
  final compute = ref.watch(educationComputeProvider);
  return EducationOnboardingNotifier(service, compute);
});
