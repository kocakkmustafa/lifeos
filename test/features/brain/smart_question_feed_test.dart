// LIFE-118c: ekrandaki akıllı sorunun girdisi, TÜR bazında kapalı varsayılan:
// bir türün tek hücresi bile kapalı/bilinmeyen alandaysa tür dışarıda; rutin
// kaynaklı tür sağlık anahtarına bağlı; kapalı türün serisine hiç bakılmaz;
// kaydı olmayan gün "bahsedilmedi"dir.
import 'dart:collection';

import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/insights/daily_observation.dart';
import 'package:lifeos/domain/insights/smart_question.dart';
import 'package:lifeos/domain/insights/smart_question_builder.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/smart_question_feed.dart';

final _today = DateTime(2026, 12, 16, 12);

String _key(int daysAgo) {
  final d = DateTime(_today.year, _today.month, _today.day - daysAgo);
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

/// 28 gün taban (6,7,8 dönüşümlü) + bugün [todayValue].
Map<String, double> _shift(double todayValue) => {
  for (var i = 1; i <= 28; i++) _key(i): 6.0 + (i % 3),
  _key(0): todayValue,
};

/// Önceki 14 günün 13'ünde kayıt, bugün yok.
Map<String, double> _gap() => {
  for (var i = 1; i <= 14; i++)
    if (i != 5) _key(i): 7.0,
};

class _Spy extends MapBase<String, Map<String, double>> {
  _Spy(this._inner, this.forbidden);
  final Map<String, Map<String, double>> _inner;
  final Set<String> forbidden;
  final read = <String>[];

  @override
  Map<String, double>? operator [](Object? key) {
    read.add('$key');
    if (forbidden.contains(key)) {
      throw StateError('forbidden series read: $key');
    }
    return _inner[key];
  }

  @override
  void operator []=(String key, Map<String, double> value) =>
      _inner[key] = value;
  @override
  void clear() => _inner.clear();
  @override
  Iterable<String> get keys => _inner.keys;
  @override
  Map<String, double>? remove(Object? key) => _inner.remove(key);
}

const _on = {'health', 'finance', 'relationships'};
bool _labelled(String k) => k != 'zr_kind';

Map<String, Set<LifeDomain>> _areas(Map<String, LifeDomain> m) => {
  for (final e in m.entries) e.key: {e.value},
};

SmartQuestion? _ask(
  Map<String, Map<String, double>> byKindDay,
  Map<String, Set<LifeDomain>> areas, {
  Set<String> enabled = _on,
  Set<String> routine = const {},
  Iterable<AskedQuestion> asked = const [],
}) => computeScreenSmartQuestion(
  byKindDay: byKindDay,
  kindAreas: areas,
  routineKinds: routine,
  hasLabel: _labelled,
  enabledSensitive: enabled,
  asked: asked,
  today: _today,
);

void main() {
  test(
    'askableMetricKeys: bilinmeyen alan yok, hassas alan anahtara bağlı',
    () {
      final areas = _areas({
        'water': LifeDomain.life,
        'sleep': LifeDomain.health,
        'spend': LifeDomain.finance,
        'read': LifeDomain.education,
        'km': LifeDomain.vehicle,
      });
      const kinds = ['water', 'sleep', 'spend', 'read', 'km', 'mystery'];
      Set<String> run(Set<String> enabled) => askableMetricKeys(
        kinds: kinds,
        kindAreas: areas,
        routineKinds: const {},
        hasLabel: (_) => true,
        enabledSensitive: enabled,
      );
      expect(run(_on), {'water', 'sleep', 'spend', 'read', 'km'});
      expect(run({'finance'}), {'water', 'spend', 'read', 'km'});
      expect(run(const {}), {'water', 'read', 'km'});
      expect(run({'relationships'}), {'water', 'read', 'km'});
    },
  );

  test(
    'dailySeriesEndingToday: eksik gün bahsedilmedi, sıra eskiden yeniye',
    () {
      final s = dailySeriesEndingToday(
        {_key(0): 5.0, _key(2): 0.0},
        _today,
        days: 4,
      );
      expect(s, hasLength(4));
      expect(s[0], isA<NotMentionedDay>());
      expect((s[1] as ValueDay).x, 0.0);
      expect(s[2], isA<NotMentionedDay>());
      expect((s[3] as ValueDay).x, 5.0);
    },
  );

  group('computeScreenSmartQuestion', () {
    final water = _areas({'water': LifeDomain.life});

    test('olağandışı kayma: ShiftQuestion', () {
      final q = _ask({'water': _shift(40)}, water);
      expect(q, isA<ShiftQuestion>());
      expect((q! as ShiftQuestion).direction, ShiftDirection.up);
    });

    test('bugün boşluk: GapQuestion', () {
      expect(_ask({'water': _gap()}, water), isA<GapQuestion>());
    });

    test('sıradan gün: soru yok', () {
      expect(_ask({'water': _shift(7)}, water), isNull);
    });

    test('hassas anahtar kapalı: o türün serisine hiç bakılmaz', () {
      final spy = _Spy(
        {'sleep': _shift(40), 'spend': _shift(40)},
        {'sleep', 'spend'},
      );
      final q = _ask(
        spy,
        _areas({'sleep': LifeDomain.health, 'spend': LifeDomain.finance}),
        enabled: const {},
      );
      expect(q, isNull);
      expect(spy.read, isEmpty, reason: 'değerler hesaba girmedi');
    });

    test('anahtar açık: aynı veri soru üretir', () {
      final q = _ask(
        {'sleep': _shift(40)},
        _areas({'sleep': LifeDomain.health}),
        enabled: {'health'},
      );
      expect(q, isA<ShiftQuestion>());
    });

    test('bilinmeyen alan (hiç alan yok): soru yok, seriye bakılmaz', () {
      final spy = _Spy({'mystery': _shift(40)}, {'mystery'});
      expect(_ask(spy, const {}), isNull);
      expect(spy.read, isEmpty);
    });

    test('etiketi olmayan tür: soru yok, seriye bakılmaz', () {
      final spy = _Spy({'zr_kind': _shift(40)}, {'zr_kind'});
      expect(_ask(spy, _areas({'zr_kind': LifeDomain.life})), isNull);
      expect(spy.read, isEmpty);
    });

    test(
      'KARIŞIK alan: sağlık hücreleri + sonraki life hücresi, sağlık kapalı',
      () {
        final spy = _Spy({'sleep': _shift(40)}, {'sleep'});
        final q = _ask(
          spy,
          {
            'sleep': {LifeDomain.health, LifeDomain.life},
          },
          enabled: {'finance', 'relationships'},
        );
        expect(q, isNull);
        expect(spy.read, isEmpty, reason: 'sağlık değerleri seriye girmedi');
      },
    );

    test('KARIŞIK alan: sağlık açıkken sorulabilir', () {
      final q = _ask(
        {'sleep': _shift(40)},
        {
          'sleep': {LifeDomain.health, LifeDomain.life},
        },
      );
      expect(q, isA<ShiftQuestion>());
    });

    test('türde bilinmeyen/boş alan kümesi: dışarıda', () {
      expect(_ask({'water': _shift(40)}, {'water': <LifeDomain>{}}), isNull);
    });

    test('rutin kaynaklı tür: sağlık kapalıyken yok, açıkken var', () {
      final byDay = {'routine_alkol': _shift(40)};
      final areas = _areas({'routine_alkol': LifeDomain.life});
      expect(
        _ask(
          byDay,
          areas,
          routine: {'routine_alkol'},
          enabled: {'finance', 'relationships'},
        ),
        isNull,
      );
      expect(
        _ask(byDay, areas, routine: {'routine_alkol'}),
        isA<ShiftQuestion>(),
      );
      // Rutin değilse aynı tür sağlık anahtarından bağımsız sorulur.
      expect(_ask(byDay, areas, enabled: const {}), isA<ShiftQuestion>());
    });

    test('sorulmuş (kapatılmış) soru aynı gün geri gelmez', () {
      final first = _ask({'water': _shift(40)}, water)!;
      expect(
        _ask({'water': _shift(40)}, water, asked: [first.asked(_today)]),
        isNull,
      );
    });
  });
}
