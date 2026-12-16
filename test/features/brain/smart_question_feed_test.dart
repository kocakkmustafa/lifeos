// LIFE-118c: ekrandaki akıllı sorunun girdisi. Sağlık/finans anahtarı kapalıyken
// o türün değerlerine hiç bakılmaz; bilinmeyen alan sorulmaz; kaydı olmayan gün
// "bahsedilmedi"dir.
import 'dart:collection';

import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/memory_category_preferences.dart';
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

void main() {
  test(
    'askableMetricKeys: bilinmeyen alan yok, hassas alan anahtara bağlı',
    () {
      const domains = {
        'water': LifeDomain.life,
        'sleep': LifeDomain.health,
        'spend': LifeDomain.finance,
        'read': LifeDomain.education,
        'km': LifeDomain.vehicle,
      };
      const kinds = ['water', 'sleep', 'spend', 'read', 'km', 'mystery'];
      expect(
        askableMetricKeys(
          kinds: kinds,
          domains: domains,
          enabledSensitive: _on,
        ),
        {'water', 'sleep', 'spend', 'read', 'km'},
        reason: 'bilinmeyen (alanı olmayan) ölçüm sorulmaz',
      );
      expect(
        askableMetricKeys(
          kinds: kinds,
          domains: domains,
          enabledSensitive: {'finance'},
        ),
        {'water', 'spend', 'read', 'km'},
      );
      expect(
        askableMetricKeys(
          kinds: kinds,
          domains: domains,
          enabledSensitive: const {},
        ),
        {'water', 'read', 'km'},
        reason: 'ilişkiler anahtarı bir ölçüm alanı açmaz',
      );
      expect(
        askableMetricKeys(
          kinds: kinds,
          domains: domains,
          enabledSensitive: {'relationships'},
        ),
        {'water', 'read', 'km'},
      );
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
      expect(s[1], isA<ValueDay>());
      expect((s[1] as ValueDay).x, 0.0);
      expect(s[2], isA<NotMentionedDay>());
      expect((s[3] as ValueDay).x, 5.0);
    },
  );

  group('computeScreenSmartQuestion', () {
    test('olağandışı kayma: ShiftQuestion', () {
      final q = computeScreenSmartQuestion(
        byKindDay: {'water': _shift(40)},
        domains: {'water': LifeDomain.life},
        enabledSensitive: _on,
        asked: const [],
        today: _today,
      );
      expect(q, isA<ShiftQuestion>());
      expect((q! as ShiftQuestion).direction, ShiftDirection.up);
      expect(q.metricKey, 'water');
    });

    test('bugün boşluk: GapQuestion', () {
      final q = computeScreenSmartQuestion(
        byKindDay: {'water': _gap()},
        domains: {'water': LifeDomain.life},
        enabledSensitive: _on,
        asked: const [],
        today: _today,
      );
      expect(q, isA<GapQuestion>());
    });

    test('sıradan gün: soru yok', () {
      final q = computeScreenSmartQuestion(
        byKindDay: {'water': _shift(7)},
        domains: {'water': LifeDomain.life},
        enabledSensitive: _on,
        asked: const [],
        today: _today,
      );
      expect(q, isNull);
    });

    test('hassas anahtar kapalı: o türün serisine hiç bakılmaz', () {
      final spy = _Spy(
        {'sleep': _shift(40), 'spend': _shift(40)},
        {'sleep', 'spend'},
      );
      final q = computeScreenSmartQuestion(
        byKindDay: spy,
        domains: {'sleep': LifeDomain.health, 'spend': LifeDomain.finance},
        enabledSensitive: const {},
        asked: const [],
        today: _today,
      );
      expect(q, isNull);
      expect(spy.read, isEmpty, reason: 'değerler hesaba girmedi');
    });

    test('anahtar açık: aynı veri soru üretir', () {
      final q = computeScreenSmartQuestion(
        byKindDay: {'sleep': _shift(40)},
        domains: {'sleep': LifeDomain.health},
        enabledSensitive: {'health'},
        asked: const [],
        today: _today,
      );
      expect(q, isA<ShiftQuestion>());
    });

    test('bilinmeyen alan: soru yok (seriye bakılmaz)', () {
      final spy = _Spy({'mystery': _shift(40)}, {'mystery'});
      final q = computeScreenSmartQuestion(
        byKindDay: spy,
        domains: const {},
        enabledSensitive: _on,
        asked: const [],
        today: _today,
      );
      expect(q, isNull);
      expect(spy.read, isEmpty);
    });

    test('sorulmuş (kapatılmış) soru aynı gün geri gelmez', () {
      final first = computeScreenSmartQuestion(
        byKindDay: {'water': _shift(40)},
        domains: {'water': LifeDomain.life},
        enabledSensitive: _on,
        asked: const [],
        today: _today,
      )!;
      final again = computeScreenSmartQuestion(
        byKindDay: {'water': _shift(40)},
        domains: {'water': LifeDomain.life},
        enabledSensitive: _on,
        asked: [first.asked(_today)],
        today: _today,
      );
      expect(again, isNull);
    });
  });
}
