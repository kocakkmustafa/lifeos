import 'dart:convert';
import '../../lib/domain/insights/insight_confidence.dart';

int seed = 12345;
double rnd() {
  seed = (seed * 1103515245 + 12345) & 0x7fffffff;
  return seed / 0x7fffffff;
}

String key(String start, int off) {
  final p = start.split('-');
  final d = DateTime.utc(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]))
      .add(Duration(days: off));
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

Map<String, double> toMap(Map<String, Object?> s) {
  final start = s['start']! as String;
  final vals = s['values']! as List;
  return {
    for (var i = 0; i < vals.length; i++)
      if (vals[i] != null) key(start, i): (vals[i]! as num).toDouble(),
  };
}

Map<String, Object?> ser(String start, List<num?> v) => {'start': start, 'values': v};

List<num?> noisy(int n, num Function(int) f, double noise, {Set<int> gaps = const {}}) => [
  for (var i = 0; i < n; i++)
    if (gaps.contains(i)) null else double.parse((f(i) + (rnd() - 0.5) * noise).toStringAsFixed(2)),
];

void main() {
  final cases = <Map<String, Object?>>[];
  void add(String name, Map<String, Object?> x, Map<String, Object?> y, int lag) {
    final r = assessLag(toMap(x), toMap(y), lag);
    cases.add({
      'name': name, 'x': x, 'y': y, 'lag': lag,
      'expected': {
        'n': r.n, 'status': r.status.wireName, 'rho': r.rho, 'p': r.p,
      },
    });
  }

  final s = '2026-03-01';
  add('lag0 pozitif gurultulu n=30', ser(s, noisy(30, (i) => i.toDouble(), 20)), ser(s, noisy(30, (i) => i * 2.0, 20)), 0);
  add('lag0 negatif gurultulu n=30', ser(s, noisy(30, (i) => i.toDouble(), 20)), ser(s, noisy(30, (i) => 60.0 - i * 2, 20)), 0);
  add('mukemmel monoton rho=1 n=20', ser(s, [for (var i = 0; i < 20; i++) i * i + 1]), ser(s, [for (var i = 0; i < 20; i++) 3 * i + 7]), 0);
  add('mukemmel ters rho=-1 n=20', ser(s, [for (var i = 0; i < 20; i++) i + 1]), ser(s, [for (var i = 0; i < 20; i++) 100 - i * i]), 0);
  add('monoton dogrusal olmayan us n=25', ser(s, noisy(25, (i) => i.toDouble(), 0)), ser(s, [for (var i = 0; i < 25; i++) double.parse((i * i * i / 100).toStringAsFixed(3))]), 0);
  add('n=13 yetersiz', ser(s, noisy(13, (i) => i.toDouble(), 5)), ser(s, noisy(13, (i) => i.toDouble(), 5)), 0);
  add('n=14 sinir', ser(s, noisy(14, (i) => i.toDouble(), 6)), ser(s, noisy(14, (i) => i.toDouble(), 6)), 0);
  add('n=15 sinirin ustu zayif', ser(s, noisy(15, (i) => 0, 10)), ser(s, noisy(15, (i) => 0, 10)), 0);
  add('x sabit', ser(s, List<num?>.filled(20, 5)), ser(s, noisy(20, (i) => i.toDouble(), 3)), 0);
  add('y sabit', ser(s, noisy(20, (i) => i.toDouble(), 3)), ser(s, List<num?>.filled(20, 0)), 0);
  add('ikisi de sabit', ser(s, List<num?>.filled(16, 1)), ser(s, List<num?>.filled(16, 2)), 0);
  add('cok bagli siralar ikili 0/1', ser(s, [for (var i = 0; i < 24; i++) i % 3 == 0 ? 0 : 1]), ser(s, [for (var i = 0; i < 24; i++) i % 4 == 0 ? 0 : 1]), 0);
  add('ikili ile sayisal ilişki', ser(s, [for (var i = 0; i < 30; i++) i % 2]), ser(s, noisy(30, (i) => (i % 2) * 5.0, 4)), 0);
  add('x bagli, y tekil', ser(s, [for (var i = 0; i < 20; i++) (i ~/ 4)]), ser(s, [for (var i = 0; i < 20; i++) i]), 0);
  add('lag1 iliski dunun x i yarinin y si', ser(s, noisy(30, (i) => (i * 7 % 11).toDouble(), 0.5)), ser(s, [null, ...noisy(29, (i) => ((i * 7 % 11)) * 3.0, 2)]), 1);
  add('lag1 ayni veri lag0 da zayif', ser(s, noisy(30, (i) => (i * 7 % 11).toDouble(), 0.5)), ser(s, [null, ...noisy(29, (i) => ((i * 7 % 11)) * 3.0, 2)]), 0);
  add('lag2 iliski', ser(s, noisy(32, (i) => (i * 5 % 13).toDouble(), 0.5)), ser(s, [null, null, ...noisy(30, (i) => ((i * 5 % 13)) * -2.0, 2)]), 2);
  add('lag2 n=13 yetersiz', ser(s, noisy(15, (i) => i.toDouble(), 2)), ser(s, noisy(15, (i) => i.toDouble(), 2)), 2);
  add('lag1 eslesen n=14 tam sinir', ser(s, noisy(15, (i) => i.toDouble(), 2)), ser(s, noisy(15, (i) => i.toDouble(), 2)), 1);
  add('eksik gunler iki seride', ser(s, noisy(40, (i) => i.toDouble(), 12, gaps: {3, 4, 10, 22, 23, 30})), ser(s, noisy(40, (i) => i * 1.5, 12, gaps: {5, 10, 11, 25, 33})), 0);
  add('ortusme yok n=0', ser('2026-01-01', noisy(20, (i) => i.toDouble(), 1)), ser('2026-06-01', noisy(20, (i) => i.toDouble(), 1)), 0);
  add('bos seri', ser(s, []), ser(s, noisy(20, (i) => i.toDouble(), 1)), 0);
  add('n=2 cok kucuk', ser(s, [1, 2]), ser(s, [2, 1]), 0);
  add('x y den uzun fazlasi dislanir', ser(s, noisy(50, (i) => i.toDouble(), 10)), ser('2026-03-11', noisy(25, (i) => i.toDouble(), 10)), 0);
  add('yil siniri lag2', ser('2027-12-10', noisy(30, (i) => (i * 3 % 7).toDouble(), 0.4)), ser('2027-12-10', [null, null, ...noisy(28, (i) => (i * 3 % 7) * 2.0, 1)]), 2);
  add('artik gun subat 2028 lag1', ser('2028-02-10', noisy(30, (i) => (i * 3 % 7).toDouble(), 0.4)), ser('2028-02-10', [null, ...noisy(29, (i) => (i * 3 % 7) * 2.0, 1)]), 1);
  add('olmayan gun anahtari yok sayilir', ser('2026-12-20', noisy(20, (i) => i.toDouble(), 2)), ser('2026-12-20', noisy(20, (i) => i.toDouble(), 2)), 0);
  add('buyuk n=120 zayif pozitif', ser(s, noisy(120, (i) => (i % 9).toDouble(), 30)), ser(s, noisy(120, (i) => (i % 9) * 0.6, 30)), 0);
  add('n=28 guclu', ser(s, noisy(28, (i) => i.toDouble(), 8)), ser(s, noisy(28, (i) => i * 3.0, 8)), 0);
  add('n=27 guclu', ser(s, noisy(27, (i) => i.toDouble(), 8)), ser(s, noisy(27, (i) => i * 3.0, 8)), 0);

  // Aileler: BH-FDR tam akis.
  final fams = <Map<String, Object?>>[];
  void fam(String name, List<Map<String, Object?>> tests) {
    final res = applyFdr([
      for (final t in tests) assessLag(toMap(t['x']! as Map<String, Object?>), toMap(t['y']! as Map<String, Object?>), t['lag']! as int),
    ]);
    fams.add({
      'name': name, 'tests': tests,
      'expected': [
        for (final r in res) {'n': r.n, 'status': r.status.wireName, 'rho': r.rho, 'p': r.p, 'q': r.q, 'level': r.level.wireName},
      ],
    });
  }

  Map<String, Object?> t(Map<String, Object?> x, Map<String, Object?> y, int lag) => {'x': x, 'y': y, 'lag': lag};
  final base = ser(s, noisy(40, (i) => i.toDouble(), 6));
  fam('karisik aile: guclu, orta, zayif, yetersiz, sabit', [
    t(base, ser(s, noisy(40, (i) => i * 2.0, 8)), 0),
    t(base, ser(s, noisy(40, (i) => i * 1.0, 60)), 0),
    t(base, ser(s, noisy(40, (i) => (i * 7 % 13).toDouble(), 1)), 0),
    t(base, ser(s, noisy(10, (i) => i.toDouble(), 1)), 0),
    t(base, ser(s, List<num?>.filled(40, 3)), 0),
    t(base, ser(s, noisy(40, (i) => i * 1.0, 25)), 1),
    t(base, ser(s, noisy(40, (i) => -i * 1.0, 40)), 2),
  ]);
  fam('tek test ok', [t(base, ser(s, noisy(40, (i) => i * 2.0, 8)), 0)]);
  fam('hepsi yetersiz', [t(ser(s, [1, 2, 3]), ser(s, [3, 2, 1]), 0)]);
  fam('orta ve dusuk duzey araligi', [
    t(base, ser(s, noisy(40, (i) => i * 1.0, 45)), 0),
    t(base, ser(s, noisy(40, (i) => i * 1.0, 55)), 1),
    t(base, ser(s, noisy(40, (i) => i * 1.0, 70)), 2),
    t(base, ser(s, noisy(40, (i) => (i * 5 % 17).toDouble(), 1)), 0),
    t(base, ser(s, noisy(40, (i) => (i * 11 % 19).toDouble(), 1)), 1),
  ]);

  final out = StringBuffer('{\n');
  out.writeln('  "cases": [');
  for (var i = 0; i < cases.length; i++) {
    out.writeln('    ${jsonEncode(cases[i])}${i < cases.length - 1 ? ',' : ''}');
  }
  out.writeln('  ],');
  out.writeln('  "families": [');
  for (var i = 0; i < fams.length; i++) {
    out.writeln('    ${jsonEncode(fams[i])}${i < fams.length - 1 ? ',' : ''}');
  }
  out.writeln('  ]');
  out.writeln('}');
  print(out);
}
