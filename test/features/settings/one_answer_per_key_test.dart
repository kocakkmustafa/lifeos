import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/settings/domain/one_answer_per_key.dart';

void main() {
  test('a second call with the same key gets the first answer', () async {
    final held = OneAnswerPerKey<int>();
    var runs = 0;
    final a = held.answer('k', () async => ++runs);
    final b = held.answer('k', () async => ++runs);
    expect(identical(a, b), isTrue);
    expect(await a, 1);
    expect(await held.answer('k', () async => ++runs), 1);
    expect(runs, 1);
  });

  test('another key starts its own answer', () async {
    final held = OneAnswerPerKey<int>();
    expect(await held.answer('a', () async => 1), 1);
    expect(await held.answer('b', () async => 2), 2);
  });

  test('a failed answer is forgotten and may be tried again', () async {
    final held = OneAnswerPerKey<int>();
    final failed = held.answer('k', () async => throw StateError('no'));
    await expectLater(failed, throwsStateError);
    await Future<void>.delayed(Duration.zero);
    expect(await held.answer('k', () async => 7), 7);
  });
}
