// v2 L3 — apply-service yönlendirme sözleşmesi.
//
// Dürüstlük kilitleri: unknown/sayısız parça ASLA yazılmaz; her tip doğru
// sink'e gider (kullanıcının GÖRDÜĞÜ yüzey + korelasyon köprüsü); uyku
// saat→dakika çevrimi Hive tracker sözleşmesine (sleep_tst_min) uyar.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/today/domain/quick_capture_apply_service.dart';
import '../../helpers/health_value_gate_fake.dart';

class _Rec {
  final String sink;
  final Object a;
  final Object? b;
  const _Rec(this.sink, this.a, [this.b]);
  @override
  String toString() => '$sink($a${b == null ? '' : ', $b'})';
}

class _FakeSinks implements QuickCaptureSinks {
  @override
  Future<void> addExpense(double amount, String? note, DateTime date) async {
    await addFinance('expense', amount, note, date);
    await brainIngest(CaptureType.expense, amount, date);
  }

  final List<_Rec> calls = [];

  @override
  Future<void> addFinance(
    String type,
    double amount,
    String? note,
    DateTime date,
  ) async => calls.add(_Rec('finance', type, amount));

  @override
  Future<void> addHealthEntry(
    String trackerType,
    double value,
    String? unit,
    DateTime date,
  ) async => calls.add(_Rec('health', trackerType, value));

  @override
  Future<void> setMood(int mood, DateTime date) async =>
      calls.add(_Rec('mood', mood));

  @override
  Future<void> brainIngest(
    CaptureType type,
    double amount,
    DateTime date,
  ) async => calls.add(_Rec('brain', type.name, amount));
}

CapturedEntry _e(CaptureType t, double? amount, {bool confident = true}) =>
    CapturedEntry(type: t, raw: 'x', amount: amount, confident: confident);

void main() {
  test(
    'overflowing offline amounts stay unknown and cannot reach storage',
    () async {
      final huge = List.filled(400, '9').join();
      for (final text in [
        'steps $huge',
        'income $huge TL',
        'expense $huge TL',
        'coffee $huge',
      ]) {
        final entries = parseQuickCapture(text);
        expect(
          entries.every((e) => e.type == CaptureType.unknown),
          isTrue,
          reason: text,
        );
        final target = _FakeSinks();
        expect(
          await QuickCaptureApplyService(target).apply(entries, DateTime(2026)),
          0,
        );
        expect(target.calls, isEmpty);
      }
    },
  );
  for (final type in CaptureType.values.where(
    (t) => t != CaptureType.unknown,
  )) {
    test(
      'direct $type rejects invalid numeric amounts before any sink',
      () async {
        final target = _FakeSinks();
        final entries = [
          double.nan,
          double.infinity,
          double.negativeInfinity,
          -1.0,
          0.0,
        ].map((value) => _e(type, value)).toList();
        expect(
          await QuickCaptureApplyService(target).apply(entries, DateTime(2026)),
          0,
        );
        expect(target.calls, isEmpty);
      },
    );
  }
  test('direct durations cannot exceed the parser day limits', () async {
    final target = _FakeSinks();
    expect(
      await QuickCaptureApplyService(target).apply([
        _e(CaptureType.sleep, 25),
        _e(CaptureType.workout, 1441),
      ], DateTime(2026)),
      0,
    );
    expect(target.calls, isEmpty);
  });

  late _FakeSinks sinks;
  late QuickCaptureApplyService svc;
  final day = DateTime(2026, 7, 19);

  setUp(() {
    sinks = _FakeSinks();
    svc = QuickCaptureApplyService(sinks);
  });

  test(
    'review durations write only valid normalized tracker and brain values',
    () async {
      final count = await svc.apply(
        parseQuickCapture(
          'sleep -.5h; run −.5h; run1h30; sleep20sec; sleep 20 s; sleep 20 secs; sleep .5h',
        ),
        day,
      );
      expect(count, 1);
      expect(sinks.calls.map((c) => '$c'), [
        'health(sleep_tst_min, 30.0)',
        'brain(sleep, 0.5)',
      ]);
    },
  );

  test(
    'parsed durations reach trackers and insight bridge in matching units',
    () async {
      final count = await svc.apply(
        parseQuickCapture(
          'uyku 7 saat 30 dk; walk 1h30min; su -500 ml; coffee 0',
        ),
        day,
      );
      expect(count, 2);
      expect(sinks.calls.map((c) => '$c'), [
        'health(sleep_tst_min, 450.0)',
        'brain(sleep, 7.5)',
        'brain(workout, 90.0)',
      ]);
    },
  );

  test(
    'harcama → finans yüzeyi + spending köprüsü; gelir → yalnız finans',
    () async {
      final n = await svc.apply([
        _e(CaptureType.expense, 45),
        _e(CaptureType.income, 1000),
      ], day);

      expect(n, 2);
      expect(sinks.calls.map((c) => '$c'), [
        'finance(expense, 45.0)',
        'brain(expense, 45.0)',
        'finance(income, 1000.0)',
      ]);
    },
  );

  test(
    'su → hydration_ml + köprü; uyku → saat*60 dk yüzeye, SAAT köprüye',
    () async {
      await svc.apply([
        _e(CaptureType.water, 500),
        _e(CaptureType.sleep, 7.5),
      ], day);

      expect(sinks.calls.map((c) => '$c'), [
        'health(hydration_ml, 500.0)',
        'brain(water, 500.0)',
        'health(sleep_tst_min, 450.0)',
        'brain(sleep, 7.5)',
      ]);
    },
  );

  test(
    'kafein/egzersiz/adım → yalnız köprü (uydurma UI yüzeyi açılmaz)',
    () async {
      await svc.apply([
        _e(CaptureType.caffeine, 2),
        _e(CaptureType.workout, 30),
        _e(CaptureType.steps, 8000),
      ], day);

      expect(sinks.calls.every((c) => c.sink == 'brain'), isTrue);
      expect(sinks.calls.length, 3);
    },
  );

  test('mood → setMood(int)', () async {
    await svc.apply([_e(CaptureType.mood, 4)], day);
    expect(sinks.calls.single.sink, 'mood');
    expect(sinks.calls.single.a, 4);
  });

  test(
    'direct invalid mood entries make no sink calls and are not counted',
    () async {
      final count = await svc.apply([
        for (final amount in [
          1.5,
          3.5,
          4.999,
          -1.0,
          0.0,
          6.0,
          double.nan,
          double.infinity,
          double.negativeInfinity,
        ])
          _e(CaptureType.mood, amount),
      ], day);
      expect(count, 0);
      expect(sinks.calls, isEmpty);
    },
  );

  test('every valid mood reaches the sink as the same integer', () async {
    final count = await svc.apply([
      for (var mood = 1; mood <= 5; mood++)
        _e(CaptureType.mood, mood.toDouble()),
    ], day);
    expect(count, 5);
    expect(sinks.calls.map((c) => c.sink), everyElement('mood'));
    expect(sinks.calls.map((c) => c.a), [1, 2, 3, 4, 5]);
  });

  test(
    'invalid mood is skipped while separate valid entries still apply',
    () async {
      final count = await svc.apply([
        _e(CaptureType.mood, 3.5),
        _e(CaptureType.water, 500),
        _e(CaptureType.mood, 5),
      ], day);
      expect(count, 2);
      expect(sinks.calls.map((c) => '$c'), [
        'health(hydration_ml, 500.0)',
        'brain(water, 500.0)',
        'mood(5)',
      ]);
    },
  );

  test(
    'unknown ve sayısız parçalar YAZILMAZ; sayaç yalnız yazılanları sayar',
    () async {
      final n = await svc.apply([
        _e(CaptureType.unknown, null),
        _e(CaptureType.water, null), // sayı çıkarılamadı → yazma
        _e(CaptureType.water, 300),
      ], day);

      expect(n, 1);
      expect(sinks.calls.map((c) => c.sink), ['health', 'brain']);
    },
  );

  group('L2-173: without the consent', () {
    test('a mixed line: asked once, health left out, money written', () async {
      final asked = bindFakeHealthGate();
      final target = _FakeSinks();
      final n = await QuickCaptureApplyService(target).apply(
        [
          _e(CaptureType.water, 500),
          _e(CaptureType.expense, 85),
          _e(CaptureType.mood, 4),
        ],
        DateTime(2026),
        currencyCode: 'TRY',
      );
      expect(n, 1);
      expect(target.calls.map((c) => c.sink), ['finance', 'brain']);
      expect(asked.asked, hasLength(1));
    });

    test('only money: nothing is asked; a yes writes everything', () async {
      final asked = bindFakeHealthGate(yes: true);
      final target = _FakeSinks();
      final service = QuickCaptureApplyService(target);
      await service.apply(
        [_e(CaptureType.expense, 85)],
        DateTime(2026),
        currencyCode: 'TRY',
      );
      expect(asked.asked, isEmpty);
      expect(
        await service.apply([_e(CaptureType.water, 500)], DateTime(2026)),
        1,
      );
      expect(asked.asked, hasLength(1));
    });

    test('every type is health or money, never forgotten', () {
      expect(
        [
          for (final t in CaptureType.values)
            if (!QuickCaptureApplyService.isHealth(t)) t,
        ],
        [CaptureType.expense, CaptureType.income, CaptureType.unknown],
      );
    });
  });
}
