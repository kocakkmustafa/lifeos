import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/insights/insight_confidence.dart';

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

  void expectNum(Object? expected, double? actual, double t, String what) {
    if (expected == null) {
      expect(actual, isNull, reason: what);
    } else {
      expect(actual, isNotNull, reason: what);
      expect(actual!, closeTo((expected as num).toDouble(), t), reason: what);
    }
  }

  void expectResult(Map<String, Object?> e, LagTestResult r, String name) {
    expect(r.n, e['n'], reason: '$name n');
    expect(r.status.wireName, e['status'], reason: '$name status');
    expectNum(e['rho'], r.rho, tol, '$name rho');
    expectNum(e['p'], r.p, tol, '$name p');
    if (e.containsKey('q')) {
      expectNum(e['q'], r.q, tol, '$name q');
      expect(r.level.wireName, e['level'], reason: '$name level');
    }
  }

  test('vektör sayıları ve adların benzersizliği', () {
    expect(cases.length, greaterThanOrEqualTo(25));
    expect(cases.length, 30);
    expect(families.length, 4);
    final names = [...cases, ...families].map((c) => c['name']).toList();
    expect(names.toSet().length, names.length);
    expect(doc['tolerance'], 1e-9);
  });

  test('sabitler (Rust ile aynı olmak zorunda)', () {
    expect(kMinConfidenceDays, 14);
    expect(kHighConfidenceDays, 28);
    expect(kHighConfidenceQ, 0.01);
    expect(kMediumConfidenceQ, 0.05);
    expect(kLowConfidenceQ, 0.10);
    expect(kInsightLags, [0, 1, 2]);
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
        expect(
          studentTTwoSidedP((v['t']! as num).toDouble(), v['df']! as int),
          closeTo((v['expected']! as num).toDouble(), tol),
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
