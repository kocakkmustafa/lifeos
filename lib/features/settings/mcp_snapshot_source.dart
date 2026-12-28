import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/core/localization/locale_preferences.dart';
import 'package:lifeos/core/localization/stored_locale.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';
import 'package:lifeos/features/brain/insight_scan_runner.dart';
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

/// The word of every kind in [kinds] that the app itself has a word for. A
/// kind left out here does not go.
///
/// L2-175: a name the person wrote (their own routine's) never goes. It is
/// free text that can tell of a closed area or of a crisis, and nothing here
/// can judge that for certain; the kind with only such a name stays out.
Map<String, String> mcpKindWords(
  AppLocalizations l10n,
  Iterable<String> kinds,
) => {for (final kind in kinds) kind: ?canonicalInsightLabel(l10n, kind)};

/// What the approval screen shows and what is sealed: the summary, and how
/// many kinds of the scope have records that do not go, for want of a word or
/// of a source that is surely the person. Both come from one read of the
/// records.
typedef McpPreview = ({Map<String, Object?> summary, int withheld});

/// L2-167: the selected summary of the person's own records, made on the
/// device, with the count of kinds left out. Every kind
/// whose source chain holds a health platform gives no output
/// ([mcpPlatformHealthKinds]); the rest as [buildMcpSnapshot] says.
final mcpPreviewProvider =
    Provider<Future<McpPreview> Function(Set<McpCategory>, int)>((ref) {
      return (scope, periodDays) async {
        // Read again each time: a record removed since the last read is not
        // in the summary.
        // L2-175: every cell of any family is checked, before and after the
        // days are read, so one removed or added in between still counts.
        final repo = ref.read(brainRepositoryProvider);
        final session = ref.read(brainSessionProvider);
        final before = await repo.queryCells();
        ref.invalidate(brainCrossMetricInsightsProvider);
        // Listened to while it is read: without a listener a provider that
        // has to begin again (account changed, records erased) never does,
        // and the reader would wait for ever.
        final reading = ref.listen(
          brainCrossMetricInsightsProvider.future,
          (_, _) {},
        );
        final BrainInsightsView view;
        try {
          view = await reading.read();
        } finally {
          reading.close();
        }
        final cells = [...before, ...await repo.queryCells()];
        final routines = ref.read(routineRepositoryProvider);
        final excluded = await mcpPlatformHealthKinds(cells, (id) async {
          final r = await routines.byId(id);
          return r == null
              ? null
              : healthHintForMetadata(r.id, r.metadataJson) != null;
        });
        final words = mcpKindWords(
          ref.read(mcpLocalizationsProvider),
          view.byKindDay.keys,
        );
        final now = DateTime.now();
        final summary = await buildMcpSummary(
          categories: scope,
          view: view,
          now: now,
          periodDays: periodDays,
          excludedKinds: excluded,
          words: words,
          insightsOf: (series) async =>
              (await ref.read(insightScanRunnerProvider)((
                kinds: series.keys.toList(),
                byKindDay: series,
                domains: view.domains,
              ))).insights,
        );
        // Every kind the scope would hold if each had a word and a known
        // source.
        final all = buildMcpSnapshot(
          categories: scope,
          byKindDay: view.byKindDay,
          domains: view.domains,
          labels: {for (final k in view.byKindDay.keys) k: k},
          insights: const [],
          now: now,
          periodDays: periodDays,
          excludedKinds: kMcpPlatformOnlyKinds,
          kindAreas: view.kindAreas,
          kindArea: {
            for (final k in view.byKindDay.keys)
              k: ?kMcpKindArea[k] ?? mcpCategoryOfDomain(view.domains[k]),
          },
        );
        // L2-222: the scan runs beside the screen, so the records may be
        // erased or the account changed since they were read: no summary then.
        session.checkCurrent();
        final kinds = ((all['metrics'] as Map?) ?? const {}).keys;
        final going = (summary['metrics'] as Map?) ?? const {};
        return (
          summary: summary,
          withheld: kinds.where((k) => !going.containsKey(k)).length,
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
