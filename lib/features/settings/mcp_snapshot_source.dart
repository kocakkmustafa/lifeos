import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/core/localization/locale_preferences.dart';
import 'package:lifeos/core/localization/stored_locale.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';
import 'package:lifeos/features/brain/domain/insight_series_source.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/brain/presentation/insight_text.dart';
import 'package:lifeos/features/health/integrations/routine_health_sync.dart';
import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// L2-167: the language the summary names its kinds in, the one the app
/// shows; the approval screen shows exactly these words.
final mcpLocalizationsProvider = Provider<AppLocalizations>((ref) {
  final preferred =
      ref.watch(localePreferencesProvider).locale ??
      storedOrDeviceLocale(PlatformDispatcher.instance.locales);
  return lookupAppLocalizations(
    AppLocale.resolve([preferred], AppLocalizations.supportedLocales),
  );
});

/// The word of every kind of [view] that has one ([mcpKindWord]): the app's
/// own word, or the name the person gave a routine. A kind left out here
/// does not go.
Map<String, String> mcpKindWords(
  AppLocalizations l10n,
  BrainInsightsView view,
) {
  final words = <String, String>{};
  for (final kind in view.byKindDay.keys) {
    final word = mcpKindWord(
      l10n,
      kind,
      storedLabel: view.labels[kind],
      personNamed: view.routineKinds.contains(kind),
    );
    if (word != null) words[kind] = word;
  }
  return words;
}

typedef _Inputs = ({
  BrainInsightsView view,
  Set<String> excluded,
  Map<String, String> words,
});

Future<_Inputs> _readInputs(Ref ref) async {
  // Read again each time: a record removed since the last read is not in
  // the summary.
  ref.invalidate(brainCrossMetricInsightsProvider);
  final view = await ref.read(brainCrossMetricInsightsProvider.future);
  final cells = await ref
      .read(brainRepositoryProvider)
      .queryCells(family: CellFamily.measurement);
  final excluded = await mcpPlatformHealthKinds(cells, (id) async {
    final r = await ref.read(routineRepositoryProvider).byId(id);
    return r == null
        ? null
        : healthHintForMetadata(r.id, r.metadataJson) != null;
  });
  return (
    view: view,
    excluded: excluded,
    words: mcpKindWords(ref.read(mcpLocalizationsProvider), view),
  );
}

/// L2-167: the selected summary of the person's own records, made on the
/// device. Every kind whose source chain holds a health platform gives no
/// output ([mcpPlatformHealthKinds]); the rest as [buildMcpSnapshot] says.
final mcpSnapshotSourceProvider = Provider<McpSnapshotSource>((ref) {
  return (scope, periodDays) async {
    final input = await _readInputs(ref);
    final view = input.view;
    final now = DateTime.now();
    return buildMcpSummary(
      categories: scope,
      view: view,
      now: now,
      periodDays: periodDays,
      excludedKinds: input.excluded,
      words: input.words,
      insightsOf: (series) async => (await BrainInsightService(
        ref.read(brainRepositoryProvider),
        series: FixedInsightSeriesSource(series),
      ).scanV2(series.keys.toList(), domains: view.domains)).insights,
    );
  };
});

/// The summary of [scope] for [periodDays]: the kinds as [buildMcpSnapshot]
/// keeps them (also every area of a kind chosen), and the patterns between
/// them found again by [insightsOf] from the days inside the period only, so
/// no number of the summary comes from a day outside it.
Future<Map<String, Object?>> buildMcpSummary({
  required Set<McpCategory> categories,
  required BrainInsightsView view,
  required DateTime now,
  required int periodDays,
  required Set<String> excludedKinds,
  required Map<String, String> words,
  required Future<List<CrossMetricInsight>> Function(
    Map<String, Map<String, double>> series,
  )
  insightsOf,
}) async {
  Map<String, Object?> build(List<CrossMetricInsight> insights) =>
      buildMcpSnapshot(
        categories: categories,
        byKindDay: view.byKindDay,
        domains: view.domains,
        labels: words,
        insights: insights,
        now: now,
        periodDays: periodDays,
        excludedKinds: excludedKinds,
        kindAreas: view.kindAreas,
      );
  final metrics = (build(const [])['metrics']! as Map).cast<String, Map>();
  if (metrics.length < 2) return build(const []);
  final series = <String, Map<String, double>>{
    for (final e in metrics.entries)
      e.key: (e.value['days']! as Map).cast<String, double>(),
  };
  return build(await insightsOf(series));
}

/// L2-167: how many kinds of [scope] in [periodDays] have records but no
/// word in the person's language, so they do not go; the screen says so.
final mcpWithheldKindsProvider =
    Provider<Future<int> Function(Set<McpCategory> scope, int periodDays)>((
      ref,
    ) {
      return (scope, periodDays) async {
        final input = await _readInputs(ref);
        final view = input.view;
        final all = buildMcpSnapshot(
          categories: scope,
          byKindDay: view.byKindDay,
          domains: view.domains,
          labels: {for (final k in view.byKindDay.keys) k: k},
          insights: const [],
          now: DateTime.now(),
          periodDays: periodDays,
          excludedKinds: input.excluded,
          kindAreas: view.kindAreas,
        );
        final kinds = ((all['metrics'] as Map?) ?? const {}).keys;
        return kinds.where((k) => !input.words.containsKey(k)).length;
      };
    });

/// Every kind a summary holds, by its label in order, and whether patterns
/// between them go too: what the screen names before the approval.
({List<String> labels, bool patterns}) mcpSharedKinds(
  Map<String, Object?> snapshot,
) {
  final metrics = (snapshot['metrics'] as Map?) ?? const {};
  final labels = [
    for (final m in metrics.values.cast<Map>()) m['label'] as String,
  ]..sort();
  final insights = (snapshot['insights'] as List?) ?? const [];
  return (labels: labels, patterns: insights.isNotEmpty);
}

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
