import 'package:flutter_riverpod/misc.dart' show ProviderOrFamily;
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/domain/services/study_plan_service.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';

/// Eğitim ekranlarının okuduğu çalışma kaydı (Drift `study_daily_logs` +
/// `courses`) sağlayıcıları. Sohbet ya da günlük `education_log` yazınca
/// [invalidateEducationProviders] çağırır; ayrı ayrı liste tutulmaz.
/// `invalidate` olarak `ref.invalidate` ya da `container.invalidate` verilir.
List<ProviderOrFamily> get educationProvidersToRefresh => [
  educationRangeStatsProvider,
  todayStudyLogsProvider,
  studyHeatmapProvider,
  coursesListProvider,
  weeklyReviewStatsProvider,
];

void invalidateEducationProviders(void Function(ProviderOrFamily) invalidate) {
  for (final p in educationProvidersToRefresh) {
    invalidate(p);
  }
}
