import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/domain/models/health/lab_panel.dart';
import 'package:lifeos/domain/models/health/lab_result.dart';
import 'package:lifeos/features/health/repositories/lab_results_repository.dart';

/// Singleton repository instance for lab results.
final labResultsRepositoryProvider = Provider<LabResultsRepository>((ref) {
  return LabResultsRepository();
});

/// Notifier that bumps when lab data changes, so dependent providers refresh.
final labResultsRevisionProvider = StateProvider<int>((_) => 0);

/// All panels (newest first). Optional [from] cutoff via family.
final labPanelsProvider = Provider<List<LabPanel>>((ref) {
  ref.watch(labResultsRevisionProvider);
  return ref.watch(labResultsRepositoryProvider).allPanels();
});

/// Most recent reading for a single marker.
final latestLabResultProvider =
    Provider.family<LabResult?, String>((ref, markerId) {
  ref.watch(labResultsRevisionProvider);
  return ref.watch(labResultsRepositoryProvider).latestForMarker(markerId);
});

/// Chronological history for a single marker (newest first).
final labMarkerHistoryProvider =
    Provider.family<List<LabResult>, String>((ref, markerId) {
  ref.watch(labResultsRevisionProvider);
  return ref.watch(labResultsRepositoryProvider).historyForMarker(markerId);
});

/// All results for a panel id, in stored order.
final labPanelResultsProvider =
    Provider.family<List<LabResult>, String>((ref, panelId) {
  ref.watch(labResultsRevisionProvider);
  return ref.watch(labResultsRepositoryProvider).resultsForPanel(panelId);
});

/// Linear trend summary for a marker.
final labTrendProvider =
    Provider.family<LabTrend, String>((ref, markerId) {
  ref.watch(labResultsRevisionProvider);
  return ref.watch(labResultsRepositoryProvider).computeTrend(markerId);
});
