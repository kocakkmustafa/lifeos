import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/utils/completion_tracker.dart';

/// LIFE-254: izleyici üretim davranışını DEĞİŞTİRMEZ (aynı Future, aynı değer,
/// aynı hata) ve işin bittiğini belirlenimci bildirir.
void main() {
  test(
    'track aynı Future\'ı döndürür; iş sürerken busy, bitince settled',
    () async {
      final t = CompletionTracker();
      final c = Completer<int>();
      final work = c.future;
      expect(identical(t.track(work), work), isTrue);
      expect(t.isBusy, isTrue);

      var settled = false;
      unawaited(t.settled.then((_) => settled = true));
      await Future<void>.delayed(Duration.zero);
      expect(settled, isFalse);

      c.complete(7);
      expect(await work, 7);
      await t.settled;
      expect(t.isBusy, isFalse);
    },
  );

  test('hata çağırana akar; izleyici yakalanmamış hata üretmez', () async {
    final t = CompletionTracker();
    final work = t.track<void>(Future<void>.error(StateError('x')));
    await expectLater(work, throwsStateError);
    await t.settled;
    expect(t.isBusy, isFalse);
  });

  test('settled, beklerken eklenen işi de bekler', () async {
    final t = CompletionTracker();
    final first = Completer<void>();
    final second = Completer<void>();
    t.track(first.future);
    var done = false;
    unawaited(t.settled.then((_) => done = true));
    t.track(second.future);
    first.complete();
    await Future<void>.delayed(Duration.zero);
    expect(done, isFalse);
    second.complete();
    await t.settled;
    expect(done, isTrue);
  });
}
