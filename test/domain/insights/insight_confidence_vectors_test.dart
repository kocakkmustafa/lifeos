import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/insights/insight_confidence.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';

/// Dart↔Rust ortak vektörleri (`test/fixtures/insights/confidence_vectors.json`).
/// Biçim dosyanın `format` alanında belgelidir.

Map<String, Object?> _m(Object? o) => Map<String, Object?>.from(o! as Map);

String _key(String start, int off) {
  final p = start.split('-');
  final d = DateTime.utc(
    int.parse(p[0]),
    int.parse(p[1]),
    int.parse(p[2]),
  ).add(Duration(days: off));
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

Map<String, double> _series(Object? s, Map<String, Object?> shared) {
  final m = s is String ? _m(shared[s]) : _m(s);
  final start = m['start']! as String;
  final vals = m['values']! as List;
  return {
    for (var i = 0; i < vals.length; i++)
      if (vals[i] != null) _key(start, i): (vals[i]! as num).toDouble(),
  };
}

List<double> _nums(Object? o) =>
    (o! as List).map((e) => (e as num).toDouble()).toList();

void main() {
  final doc = _m(
    jsonDecode(
      File('test/fixtures/insights/confidence_vectors.json').readAsStringSync(),
    ),
  );
  final tol = (doc['tolerance']! as num).toDouble();
  final rhoTol = (doc['rho_hand_tolerance']! as num).toDouble();
  final shared = _m(doc['shared']);
  final cases = (doc['cases']! as List).map(_m).toList();
  final families = (doc['families']! as List).map(_m).toList();
  final scanFamilies = (doc['scan_families']! as List).map(_m).toList();

  void expectNum(Object? expected, double? actual, double t, String what) {
    if (expected == null) {
      expect(actual, isNull, reason: what);
    } else {
      expect(actual, isNotNull, reason: what);
      expect(actual!, closeTo((expected as num).toDouble(), t), reason: what);
    }
  }

  /// p/q için GÖRELİ tolerans: |a−b| ≤ t·max(|a|,|b|) + 1e-300. Kuyrukta p
  /// 1e-30 gibi değerlere iner; mutlak 1e-9 orada her yanlış değeri geçirirdi.
  void expectRel(Object? expected, double? actual, double t, String what) {
    if (expected == null) {
      expect(actual, isNull, reason: what);
    } else {
      expect(actual, isNotNull, reason: what);
      final e = (expected as num).toDouble();
      final a = actual!;
      final bound = t * math.max(e.abs(), a.abs()) + 1e-300;
      expect(
        (a - e).abs() <= bound,
        isTrue,
        reason: '$what: beklenen $e, bulunan $a',
      );
    }
  }

  void expectResult(Map<String, Object?> e, LagTestResult r, String name) {
    expect(r.n, e['n'], reason: '$name n');
    expect(r.status.wireName, e['status'], reason: '$name status');
    expectNum(e['rho'], r.rho, tol, '$name rho');
    expectRel(e['p'], r.p, tol, '$name p');
    expect(
      r.signConflict,
      e['sign_conflict'] ?? false,
      reason: '$name sign_conflict',
    );
    if (e.containsKey('q')) {
      expectRel(e['q'], r.q, tol, '$name q');
      expect(r.level.wireName, e['level'], reason: '$name level');
    }
  }

  test('vektör sayıları ve adların benzersizliği', () {
    expect(cases.length, greaterThanOrEqualTo(25));
    expect(cases.length, 34);
    expect(families.length, 6);
    expect(scanFamilies.length, 3);
    final names = [
      ...cases,
      ...families,
      ...scanFamilies,
    ].map((c) => c['name']).toList();
    expect(names.toSet().length, names.length);
    expect(doc['tolerance'], 1e-9);
  });

  test('sabitler (Rust ile aynı olmak zorunda)', () {
    expect(kMinConfidenceDays, 14);
    expect(kHighConfidenceDays, 28);
    expect(kHighConfidenceQ, 0.01);
    expect(kMediumConfidenceQ, 0.05);
    expect(kLowConfidenceQ, 0.10);
    expect(kInsightLags, [0, 1, 2, 3, 4, 5, 6, 7]);
  });

  for (final c in cases) {
    test('case: ${c['name']}', () {
      final r = assessLag(
        _series(c['x'], shared),
        _series(c['y'], shared),
        c['lag']! as int,
      );
      expectResult(_m(c['expected']), r, c['name']! as String);
      // q/p yokken NaN sızmaz.
      for (final v in [r.rho, r.p]) {
        if (v != null) expect(v.isNaN, isFalse);
      }
    });
  }

  for (final f in families) {
    test('family: ${f['name']}', () {
      final tests = (f['tests']! as List).map(_m).toList();
      final res = applyFdr([
        for (final t in tests)
          assessLag(
            _series(t['x'], shared),
            _series(t['y'], shared),
            t['lag']! as int,
          ),
      ]);
      final exp = (f['expected']! as List).map(_m).toList();
      expect(res.length, exp.length);
      for (var i = 0; i < res.length; i++) {
        expectResult(exp[i], res[i], '${f['name']}[$i]');
      }
    });
  }

  // LIFE-119b: aile BİLEŞİMİ (hangi testler, hangi sırayla) Rust ile aynı.
  for (final (i, f) in scanFamilies.indexed) {
    test('scan_family: ${f['name']}', () {
      final kinds = (f['kinds']! as List).cast<String>();
      final lags = (f['lags']! as List).cast<int>();
      final sm = _m(f['series']);
      final res = BrainInsightService.confidenceFamilyForLags(kinds, {
        for (final k in kinds) k: _series(sm[k], shared),
      }, lags);
      final exp = (f['expected']! as List).map(_m).toList();
      final k = kinds.length;
      expect(exp.length, [45, 45, 30][i]);
      expect(exp.length, k * (k - 1) ~/ 2 + k * (k - 1) * (lags.length - 1));
      expect(res.length, exp.length, reason: 'sayı');
      final entries = res.entries.toList();
      for (var n = 0; n < exp.length; n++) {
        final p = entries[n].key.split('\u0000');
        final r = entries[n].value;
        final e = exp[n];
        final what = '${f['name']}[$n]';
        expect(p[0], e['a'], reason: '$what a');
        expect(p[1], e['b'], reason: '$what b');
        expect(int.parse(p[2]), e['lag'], reason: '$what lag');
        expect(r.n, e['n'], reason: '$what n');
        expect(r.status.wireName, e['status'], reason: '$what status');
        expectRel(e['q'], r.q, tol, '$what q');
        expect(r.level.wireName, e['level'], reason: '$what level');
      }
    });
  }

  group('bağımsız (elle/ders kitabı) doğrulama', () {
    for (final v in (doc['rho_hand']! as List).map(_m)) {
      test('rho: ${v['name']}', () {
        expect(
          spearmanRho(_nums(v['x']), _nums(v['y']))!,
          closeTo((v['expected']! as num).toDouble(), rhoTol),
        );
      });
    }
    for (final v in (doc['tdist_textbook']! as List).map(_m)) {
      test('t dağılımı: ${v['name']}', () {
        expectRel(
          v['expected'],
          studentTTwoSidedP((v['t']! as num).toDouble(), v['df']! as int),
          tol,
          '${v['name']}',
        );
      });
    }
    for (final v in (doc['bh_hand']! as List).map(_m)) {
      test('BH: ${v['name']}', () {
        final q = benjaminiHochberg(_nums(v['p']));
        final e = _nums(v['expected']);
        expect(q.length, e.length);
        for (var i = 0; i < q.length; i++) {
          expect(q[i], closeTo(e[i], 1e-12));
        }
      });
    }
    for (final v in (doc['classify']! as List).map(_m)) {
      test('düzey: q=${v['q']} n=${v['n']}', () {
        expect(
          classifyConfidence(
            (v['q']! as num).toDouble(),
            v['n']! as int,
          ).wireName,
          v['level'],
        );
      });
    }
    for (final v in (doc['days']! as List).map(_m)) {
      test('gün numarası: ${v['key']}', () {
        expect(dayNumber(v['key']! as String), v['expected']);
      });
    }
  });

  test('ρ=±1 kenarı: p tam 0, q 0', () {
    final c = cases.firstWhere(
      (c) => c['name'] == 'mukemmel monoton rho=1 n=20',
    );
    final r = applyFdr([
      assessLag(_series(c['x'], shared), _series(c['y'], shared), 0),
    ]).single;
    expect(r.rho, 1.0);
    expect(r.p, 0.0);
    expect(r.q, 0.0);
    // n=20 < 28 olduğundan q=0 olsa da en çok "orta".
    expect(r.level, InsightConfidence.medium);
  });

  test('işaret uyuşmazlığı: q<0.05 olsa da düzey "belirsiz", p/ρ değişmez', () {
    final f = families.firstWhere(
      (f) => (f['name']! as String).startsWith('isaret uyusmazligi'),
    );
    final t = _m((f['tests']! as List).single);
    final raw = assessLag(_series(t['x'], shared), _series(t['y'], shared), 0);
    expect(raw.signConflict, isTrue);
    final r = applyFdr([raw]).single;
    expect(r.rho! < 0, isTrue);
    expect(r.q! < kMediumConfidenceQ, isTrue);
    // Kural olmasaydı sınıflandırma "orta" olurdu (n=14 < 28).
    expect(classifyConfidence(r.q!, r.n), InsightConfidence.medium);
    expect(r.level, InsightConfidence.uncertain);
  });

  test('n<14: yalnız n raporlanır, ρ/p/q yok, düzey yetersiz', () {
    final r = applyFdr([
      assessLag(
        _series(cases[5]['x'], shared),
        _series(cases[5]['y'], shared),
        0,
      ),
    ]).single;
    expect(r.n, 13);
    expect(r.rho, isNull);
    expect(r.p, isNull);
    expect(r.q, isNull);
    expect(r.level, InsightConfidence.insufficient);
  });
}
