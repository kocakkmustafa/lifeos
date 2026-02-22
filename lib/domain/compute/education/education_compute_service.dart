class EducationComputeService {
  /// Distributes `targetWeeklyHours` evenly into daily minutes over the given `availableDays`.
  /// For instance: 10 target hours = 600 minutes. 
  /// Across 5 available days = 120 minutes/day.
  int calculateDailyBaseMinutes({
    required double targetWeeklyHours,
    required List<String> availableDays,
  }) {
    if (availableDays.isEmpty || targetWeeklyHours <= 0) return 0;
    
    final totalWeeklyMinutes = (targetWeeklyHours * 60).round();
    final dailyMinutes = (totalWeeklyMinutes / availableDays.length).round();
    
    return dailyMinutes;
  }

  /// Takes a list of selected courses and available days, and calculates
  /// how many minutes to assign per course per day to reach the overall weekly target.
  /// If a course has a `targetWeeklyMinutes` specified, it isolates those minutes first.
  Map<String, Map<String, int>> distributeStudyMinutes({
    required double targetWeeklyHours,
    required List<String> availableDays,
    required List<Map<String, dynamic>> courses, // expected: id, targetWeeklyMinutes (optional)
  }) {
    if (availableDays.isEmpty || courses.isEmpty) return {};

    final result = <String, Map<String, int>>{};
    
    int totalWeeklyTarget = (targetWeeklyHours * 60).round();
    
    // First pass: fulfill strict targets if any exist.
    for (var course in courses) {
      final courseId = course['id'] as String;
      final strictTarget = course['targetWeeklyMinutes'] as int?;
      
      if (strictTarget != null && strictTarget > 0) {
        final dailyStrict = (strictTarget / availableDays.length).round();
        result[courseId] = { for (var day in availableDays) day : dailyStrict };
        totalWeeklyTarget -= strictTarget;
      }
    }

    if (totalWeeklyTarget <= 0) return result; // We ran out of time allocating strict targets.
    
    // Remaining courses (without a custom strict target) get the leftovers split evenly.
    final remainingCourses = courses.where((c) => (c['targetWeeklyMinutes'] as int?) == null).toList();
    if (remainingCourses.isEmpty) return result;

    final leftoverPerCourse = (totalWeeklyTarget / remainingCourses.length).round();
    final leftoverPerDay = (leftoverPerCourse / availableDays.length).round();

    for (var course in remainingCourses) {
      final courseId = course['id'] as String;
      result[courseId] ??= {};
      for (var day in availableDays) {
        result[courseId]![day] = leftoverPerDay;
      }
    }

    return result;
  }
}
