import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/health/integrations/routine_health_sync.dart';
import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';

/// L2-167: the selected summary of the person's own records, made on the
/// device. Every kind whose source chain holds a health platform gives no
/// output ([mcpPlatformHealthKinds]); the rest as [buildMcpSnapshot] says.
final mcpSnapshotSourceProvider = Provider<McpSnapshotSource>((ref) {
  return (scope, periodDays) async {
    final view = await ref.read(brainCrossMetricInsightsProvider.future);
    final cells = await ref
        .read(brainRepositoryProvider)
        .queryCells(family: CellFamily.measurement);
    final routines = ref.read(routineRepositoryProvider);
    final excluded = await mcpPlatformHealthKinds(cells, (id) async {
      final r = await routines.byId(id);
      return r == null
          ? null
          : healthHintForMetadata(r.id, r.metadataJson) != null;
    });
    return buildMcpSnapshot(
      categories: scope,
      byKindDay: view.byKindDay,
      domains: view.domains,
      labels: view.labels,
      insights: view.insights,
      now: DateTime.now(),
      periodDays: periodDays,
      excludedKinds: excluded,
    );
  };
});

/// The first rows of a summary, newest day first: what the screen shows as a
/// sample of the output.
List<({String label, String date, num value})> mcpSampleRows(
  Map<String, Object?> snapshot, {
  int max = 5,
}) {
  final rows = <({String label, String date, num value})>[];
  final metrics = (snapshot['metrics'] as Map?) ?? const {};
  for (final m in metrics.values.cast<Map>()) {
    final label = m['label'] as String;
    final days = (m['days'] as Map).cast<String, num>();
    for (final e in days.entries) {
      rows.add((label: label, date: e.key, value: e.value));
    }
  }
  rows.sort((a, b) => b.date.compareTo(a.date));
  return rows.take(max).toList();
}
