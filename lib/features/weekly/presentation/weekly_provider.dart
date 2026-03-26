import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';

import 'package:lifeos/features/weekly/domain/services/weekly_compute_service.dart';
export '../domain/services/weekly_compute_service.dart';

final weeklySummaryProvider = Provider<WeeklySummary>((ref) {
  ref.watch(appRefreshProvider);
  final categories = ref.watch(categoriesProvider);
  final entries = ref.watch(categoryEntriesProvider);

  return WeeklySummaryComputeService.compute(
    now: DateTime.now(),
    categories: categories,
    entries: entries,
  );
});
