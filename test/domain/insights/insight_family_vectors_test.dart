// L2-224: whole scans as the Dart code calculates them. `cargo test` reads the
// same file, so the Rust answer is held to the Dart answer case by case.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/insights/insight_confidence.dart';

typedef Json = Map<String, Object?>;

void main() {
  final doc =
      jsonDecode(
            File(
              'test/fixtures/insights/family_vectors.json',
            ).readAsStringSync(),
          )
          as Json;
  final families = (doc['families']! as List).cast<Json>();

  test('every status, level and sign conflict occurs', () {
    Set<Object?> all(String column) => {
      for (final f in families) ...(f['expected']! as Json)[column]! as List,
    };
    expect(families, hasLength(24));
    expect(all('status'), {for (final s in LagTestStatus.values) s.wireName});
    expect(all('level'), {
      for (final l in InsightConfidence.values) l.wireName,
    });
    expect(all('sign_conflict'), {true, false});
  });

  for (final f in families) {
    test('${f['name']}', () {
      final got = confidenceFamilyOf([
        for (final s in (f['series']! as List).cast<Json>()) _series(s),
      ], kInsightLags);
      final want = f['expected']! as Json;
      List<Object?> column(String name) => want[name]! as List;
      expect([for (final t in got) t.n], column('n'));
      expect([for (final t in got) t.status.wireName], column('status'));
      expect([for (final t in got) t.level.wireName], column('level'));
      expect([for (final t in got) t.signConflict], column('sign_conflict'));
      _expectClose([for (final t in got) t.rho], column('rho'));
      _expectClose([for (final t in got) t.p], column('p'));
      _expectClose([for (final t in got) t.q], column('q'));
    });
  }
}

DaySeries _series(Json s) {
  final first = DateTime.parse('${s['start']}T00:00:00Z');
  return DaySeries.of({
    for (final (i, v) in (s['values']! as List).cast<num?>().indexed)
      if (v != null)
        first.add(Duration(days: i)).toIso8601String().substring(0, 10): v
            .toDouble(),
  });
}

/// The relative tolerance of `confidence_vectors.json`.
void _expectClose(List<double?> got, List<Object?> want) {
  expect(got, hasLength(want.length));
  for (final (i, w) in want.cast<num?>().indexed) {
    final g = got[i];
    if (w == null || g == null) {
      expect(g, w, reason: 'test $i');
    } else {
      final bound = 1e-9 * math.max(w.abs(), g.abs()) + 1e-300;
      expect((g - w).abs(), lessThanOrEqualTo(bound), reason: 'test $i: $g $w');
    }
  }
}
