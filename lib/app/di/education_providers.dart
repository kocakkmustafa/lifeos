import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/domain/core/clock.dart';

import 'package:lifeos/features/education/data/repositories/education_log_repository.dart';
import 'package:lifeos/features/education/data/repositories/education_plan_repository.dart';
import 'package:lifeos/features/education/data/repositories/education_settings_repository.dart';
import 'package:lifeos/features/education/data/repositories/education_task_repository.dart';
import 'package:lifeos/features/education/data/repositories/education_task_entity_repository.dart';
import 'package:lifeos/features/education/data/repositories/education_tracker_repository.dart';
import 'package:lifeos/features/education/data/repositories/routine_template_repository.dart';

export '../../features/education/data/repositories/education_log_repository.dart';
export '../../features/education/data/repositories/education_plan_repository.dart';
export '../../features/education/data/repositories/education_settings_repository.dart';
export '../../features/education/data/repositories/education_task_repository.dart';
export '../../features/education/data/repositories/education_task_entity_repository.dart';
export '../../features/education/data/repositories/education_tracker_repository.dart';
export '../../features/education/data/repositories/routine_template_repository.dart';

/// Composition root: education repositories. Presentation uses these providers.
final educationTrackerRepositoryProvider = Provider<EducationTrackerRepository>(
  (ref) {
    return EducationTrackerRepository();
  },
);

final educationTaskRepositoryProvider = Provider<EducationTaskRepository>((
  ref,
) {
  return EducationTaskRepository(const SystemClock());
});

final educationTaskEntityRepositoryProvider =
    Provider<EducationTaskEntityRepository>((ref) {
      return EducationTaskEntityRepository();
    });

final educationPlanRepositoryProvider = Provider<EducationPlanRepository>((
  ref,
) {
  return EducationPlanRepository();
});

final routineTemplateRepositoryProvider = Provider<RoutineTemplateRepository>((
  ref,
) {
  return RoutineTemplateRepository();
});

final educationSettingsRepositoryProvider =
    Provider<EducationSettingsRepository>((ref) {
      return EducationSettingsRepository();
    });

final educationLogRepositoryProvider = Provider<EducationLogRepository>((ref) {
  return EducationLogRepository();
});
