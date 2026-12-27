// L2-167: the approval screen names what leaves the phone in the person's
// language. Every kind the app itself writes as a measurement has the app's
// own word in every language; a kind without one gives no word, so it does
// not go, also when the person named it.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/brain/presentation/insight_text.dart';
import 'package:lifeos/features/settings/mcp_snapshot_source.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Every kind literal a measurement writer of `lib/` names: `kind: 'x'`,
/// `=> 'x'` (type to kind maps), `put('x'` and the keys of the routine name map.
Set<String> _writtenKinds() {
  final kinds = <String>{...kTrackedMetricKinds};
  final literal = RegExp(r"""(?:kind:\s*|=>\s*|put\()'([a-z][a-z0-9_]*)'""");
  final groupKey = RegExp(
    r"""^\s*'([a-z][a-z0-9_]*)':\s*\[""",
    multiLine: true,
  );
  for (final f in Directory('lib').listSync(recursive: true)) {
    if (f is! File || !f.path.endsWith('.dart')) continue;
    if (f.path.contains(
      '${Platform.pathSeparator}l10n${Platform.pathSeparator}',
    )) {
      continue;
    }
    final src = f.readAsStringSync();
    if (f.path.endsWith('routine_metric_mapper.dart')) {
      kinds.addAll(groupKey.allMatches(src).map((m) => m.group(1)!));
    }
    if (f.path.endsWith('z_report_pipeline.dart')) {
      // The kinds a z-report writes as `kind: group.key`: its unit map.
      final units = RegExp(
        r'_canonicalUnits = \{([^}]*)\}',
      ).firstMatch(src)!.group(1)!;
      kinds.addAll(
        RegExp(
          r"'([a-z][a-z0-9_]*)':",
        ).allMatches(units).map((m) => m.group(1)!),
      );
    }
    if (!src.contains('CellFamily.measurement')) continue;
    // Only the writers of the brain and of the start-up bindings.
    if (!f.path.contains('features${Platform.pathSeparator}brain') &&
        !f.path.contains('app${Platform.pathSeparator}di')) {
      continue;
    }
    for (final m in literal.allMatches(src)) {
      // A `kind:` of a cell counts when the nearest family before it is a
      // measurement (identity and cycle files also write other families).
      if (m.group(0)!.startsWith('kind')) {
        final before = src.substring(0, m.start);
        final at = before.lastIndexOf(RegExp(r'family:\s*CellFamily\.'));
        if (at >= 0 &&
            !before
                .substring(at)
                .startsWith(RegExp(r'family:\s*CellFamily\.measurement'))) {
          continue;
        }
      }
      kinds.add(m.group(1)!);
    }
  }
  return kinds;
}

void main() {
  final written = _writtenKinds();

  test('the scan finds the writers', () {
    // A scan that finds nothing would prove nothing.
    expect(
      written,
      containsAll(<String>[
        'mood',
        'energy',
        'anxiety',
        'height',
        'weight',
        'cycle_phase',
        'water',
        'spending',
        'meditation',
        'calories',
      ]),
    );
  });

  for (final locale in AppLocalizations.supportedLocales) {
    test('every kind the app writes has its own word in $locale', () {
      final l10n = lookupAppLocalizations(locale);
      final missing = [
        for (final k in written)
          if ((canonicalInsightLabel(l10n, k) ?? '').trim().isEmpty) k,
      ]..sort();
      expect(missing, isEmpty);
    });
  }

  test('L2-175: only the app\'s own words; a kind it has no word for, a '
      'routine the person named too, gives none', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      expect(mcpKindWords(l10n, ['mood', 'routine_kosu', 'model_x']), {
        'mood': l10n.brainMetricMood,
      }, reason: '$locale');
    }
  });
}
