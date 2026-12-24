import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/migration/legacy_copy_codec.dart';

// L2-045 · the text form of an old value in the protected area loses
// nothing: every value comes back equal, one value has one text.

void main() {
  void same(Object? v) {
    final back = legacyDecode(legacyEncode(v));
    expect(legacyDeepEquals(back, v), isTrue, reason: '$v → $back');
    expect(
      back.runtimeType == v.runtimeType ||
          v is Map ||
          v is List ||
          v is Set ||
          v is Uint8List,
      isTrue,
      reason: '${v.runtimeType}',
    );
  }

  test('every kind of value comes back equal', () {
    for (final v in <Object?>[
      null,
      true,
      '',
      'Merhaba, günlük notu',
      0,
      -42,
      9007199254740991,
      9007199254740993,
      -9223372036854775808,
      1.5,
      2.0,
      -0.0,
      0.0,
      double.nan,
      double.infinity,
      double.negativeInfinity,
      DateTime.utc(2026, 1, 2, 3, 4, 5, 6, 7),
      DateTime(2026, 12, 23, 23, 59),
      Uint8List.fromList([0, 1, 255]),
      [1, 'a', null, 2.0],
      {'b', 'a', 3},
      {'amount': 1250, 'currency': 'TRY', 'at': DateTime.utc(2026)},
      {1: 'int key', 'x': 2},
      {r'$int': 'a person wrote this key', 'y': 1},
      {r'$dt': '5', r'$utc': true},
      const LegacyTyped('FinanceTransaction', {0: 'id-1', 3: 1999, 7: null}),
      {
        'nested': [
          {'d': DateTime.utc(2025, 5, 5)},
          const LegacyTyped('Tag', {0: 'x'}),
        ],
      },
    ]) {
      same(v);
    }
  });

  test('money and time keep their exact value', () {
    final back =
        legacyDecode(
              legacyEncode({
                'minor': 9007199254740993,
                'rate': 2.0,
                'at': DateTime.utc(2026, 3, 1, 0, 0, 0, 0, 1),
              }),
            )!
            as Map;
    expect(back['minor'], 9007199254740993);
    expect(back['rate'], isA<double>());
    expect((back['at'] as DateTime).microsecond, 1);
    expect((back['at'] as DateTime).isUtc, isTrue);
  });

  test('one value has one text, whatever the order of its keys', () {
    final a = legacyDigestText({
      'a': 1,
      'b': {2: 'x', 1: 'y'},
      's': {2, 1},
    });
    final b = legacyDigestText({
      's': {1, 2},
      'b': {1: 'y', 2: 'x'},
      'a': 1,
    });
    expect(a, b);
    expect(legacyDigestText({'a': 1}), isNot(legacyDigestText({'a': 1.0})));
  });

  test('a value it cannot hold is refused, never copied in part', () {
    expect(
      () => legacyEncode({'ok': 1, 'bad': Object()}),
      throwsA(isA<LegacyCodecRefused>()),
    );
    expect(
      () => legacyEncode(Duration.zero),
      throwsA(isA<LegacyCodecRefused>()),
    );
  });

  test('deep equality sees what a copy could lose', () {
    expect(legacyDeepEquals(1, 1.0), isFalse);
    expect(legacyDeepEquals(Uint8List.fromList([1]), [1]), isFalse);
    expect(legacyDeepEquals({'a': 1}, {'a': 1.0}), isFalse);
    expect(legacyDeepEquals(-0.0, 0.0), isFalse);
    expect(legacyDeepEquals(double.nan, double.nan), isTrue);
    expect(
      legacyDeepEquals(DateTime.utc(2026), DateTime(2026).toUtc()),
      DateTime(2026).toUtc() == DateTime.utc(2026),
    );
    expect(legacyDeepEquals({'a': 1}, {'a': 1, 'b': null}), isFalse);
    expect(legacyDeepEquals([1, 2], [2, 1]), isFalse);
    expect(
      legacyDeepEquals(
        const LegacyTyped('T', {0: 1}),
        const LegacyTyped('T', {0: 1, 1: null}),
      ),
      isFalse,
    );
  });
}
