import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/data/repositories/summary_repository.dart';
import 'package:lifeos/domain/summary/entities/weekly_summary.dart' as domain;
import 'package:lifeos/domain/summary/summary_recompute_runner.dart';
import 'package:lifeos/application/summary/summary_orchestrator.dart';
import 'package:lifeos/application/summary/summary_event_listener.dart';
import 'package:lifeos/application/providers/event_bus_providers.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/domain/core/clock.dart';

/// Composition root: summary repository and orchestrator (no domain imports of data/core/database).
final summaryRepositoryProvider = Provider<SummaryRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return SummaryRepository(db);
});

final summaryOrchestratorProvider = Provider<SummaryRecomputeRunner>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final repo = ref.watch(summaryRepositoryProvider);
  return SummaryOrchestrator(db, repo, const SystemClock());
});

final summaryEventListenerProvider = Provider<SummaryEventListener>((ref) {
  final bus = ref.watch(domainEventBusProvider);
  final runner = ref.watch(summaryOrchestratorProvider);
  final listener = SummaryEventListener(bus, runner);
  listener.listen();
  ref.onDispose(() => listener.dispose());
  return listener;
});

final currentWeeklySummaryProvider =
    FutureProvider.family<domain.WeeklySummary?, String>((ref, startDate) {
  final repo = ref.watch(summaryRepositoryProvider);
  return repo.getWeeklySummary(startDate);
});
