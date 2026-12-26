import 'dart:convert';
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

/// The word of every kind in [kinds] that has one ([mcpKindWord]): the app's
/// own word, or the name the person gave a routine ([personNames]). A kind
/// left out here does not go.
Map<String, String> mcpKindWords(
  AppLocalizations l10n,
  Iterable<String> kinds,
  Map<String, String> personNames,
) {
  final words = <String, String>{};
  for (final kind in kinds) {
    final word = mcpKindWord(
      l10n,
      kind,
      storedLabel: personNames[kind],
      personNamed: personNames.containsKey(kind),
    );
    if (word != null) words[kind] = word;
  }
  return words;
}

/// L2-167: kind → the name the person gave the routine that writes it, read
/// from the routine itself (its current name), never from a cell label. A
/// routine made from a template or by the first-run setup carries a name the
/// app wrote, so it names nothing here.
Future<Map<String, String>> mcpPersonNamedKinds(
  Iterable<Cell> cells,
  Future<({String name, String? metadataJson})?> Function(String routineId)
  routineById,
) async {
  final names = <String, String>{};
  final seen = <String>{};
  for (final c in cells) {
    final id = c.data['routineId'];
    if (id is! String || !seen.add('${c.kind}\n$id')) continue;
    final r = await routineById(id);
    if (r == null || !mcpRoutineNamedByPerson(r.metadataJson)) continue;
    final name = r.name.trim();
    if (name.isEmpty) continue;
    // Two routines behind one kind: the first name in a stable order.
    final had = names[c.kind];
    if (had == null || name.compareTo(had) < 0) names[c.kind] = name;
  }
  return names;
}

/// Whether a routine's name came from the person: not from a template and
/// not from the first-run setup.
bool mcpRoutineNamedByPerson(String? metadataJson) {
  if (metadataJson == null || metadataJson.trim().isEmpty) return true;
  try {
    final m = jsonDecode(metadataJson);
    if (m is! Map) return true;
    return !m.containsKey('templateSource') && m['source'] != 'onboarding_v2';
  } on FormatException {
    return false;
  }
}

/// What the approval screen shows and what is sealed: the summary, and how
/// many kinds of the scope have records but no word, so they do not go. Both
/// come from one read of the records.
typedef McpPreview = ({Map<String, Object?> summary, int withheld});

/// L2-167: the selected summary of the person's own records, made on the
/// device, with the count of kinds left out for want of a word. Every kind
/// whose source chain holds a health platform gives no output
/// ([mcpPlatformHealthKinds]); the rest as [buildMcpSnapshot] says.
final mcpPreviewProvider =
    Provider<Future<McpPreview> Function(Set<McpCategory>, int)>((ref) {
      return (scope, periodDays) async {
        // Read again each time: a record removed since the last read is not
        // in the summary.
        ref.invalidate(brainCrossMetricInsightsProvider);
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
        final names = await mcpPersonNamedKinds(cells, (id) async {
          final r = await routines.byId(id);
          return r == null
              ? null
              : (name: r.name, metadataJson: r.metadataJson);
        });
        final words = mcpKindWords(
          ref.read(mcpLocalizationsProvider),
          view.byKindDay.keys,
          names,
        );
        final now = DateTime.now();
        final summary = await buildMcpSummary(
          categories: scope,
          view: view,
          now: now,
          periodDays: periodDays,
          excludedKinds: excluded,
          words: words,
          insightsOf: (series) async => (await BrainInsightService(
            ref.read(brainRepositoryProvider),
            series: FixedInsightSeriesSource(series),
          ).scanV2(series.keys.toList(), domains: view.domains)).insights,
        );
        // Every kind the scope would hold if each had a word.
        final all = buildMcpSnapshot(
          categories: scope,
          byKindDay: view.byKindDay,
          domains: view.domains,
          labels: {for (final k in view.byKindDay.keys) k: k},
          insights: const [],
          now: now,
          periodDays: periodDays,
          excludedKinds: excluded,
          kindAreas: view.kindAreas,
        );
        final kinds = ((all['metrics'] as Map?) ?? const {}).keys;
        return (
          summary: summary,
          withheld: kinds.where((k) => !words.containsKey(k)).length,
        );
      };
    });

/// The summary alone, for the connect service.
final mcpSnapshotSourceProvider = Provider<McpSnapshotSource>((ref) {
  final preview = ref.watch(mcpPreviewProvider);
  return (scope, periodDays) async =>
      (await preview(scope, periodDays)).summary;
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
