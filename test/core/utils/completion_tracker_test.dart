import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/utils/completion_tracker.dart';

/// LIFE-254: izleyici üretim davranışını DEĞİŞTİRMEZ (aynı değer, aynı hata,
/// bekleyensiz işin hatası yine yakalanmamış hata) ve işin bittiğini
/// belirlenimci bildirir.
void main() {
  test('değer aynen akar; iş sürerken busy, bitince settled', () async {
    final t = CompletionTracker();
    final c = Completer<int>();
    final tracked = t.track(c.future);
    expect(t.isBusy, isTrue);
    expect(t.startedCount, 1);

    var settled = false;
    unawaited(t.settled.then((_) => settled = true));
    await Future<void>.delayed(Duration.zero);
    expect(settled, isFalse);

    c.complete(7);
    expect(await tracked, 7);
    await t.settled;
    expect(t.isBusy, isFalse);
    expect(settled, isTrue);
  });

  test(
    'bekleyen varsa hata ona fırlar; hata sonrası temizlik yapılır',
    () async {
      final t = CompletionTracker();
      await expectLater(
        t.track<void>(Future<void>.error(StateError('x'))),
        throwsStateError,
      );
      await t.settled;
      expect(t.isBusy, isFalse);
    },
  );

  test('bekleyensiz işin hatası bölgeye (yakalanmamış hata) ulaşır', () async {
    final t = CompletionTracker();
    final reached = <Object>[];
    await runZonedGuarded(() async {
      t.track<void>(Future<void>.error(StateError('sessiz-olmamalı')));
      await t.settled;
      await Future<void>.delayed(Duration.zero);
    }, (e, _) => reached.add(e));
    expect(reached, hasLength(1));
    expect(reached.single, isA<StateError>());
    expect(t.isBusy, isFalse);
  });

  test('eşzamanlı işler: hepsi bitince settled; biri hata verse de', () async {
    final t = CompletionTracker();
    final a = Completer<void>();
    final b = Completer<void>();
    final tracked = [t.track(a.future), t.track(b.future)];
    final errors = <Object>[];
    for (final f in tracked) {
      unawaited(f.catchError((Object e) => errors.add(e)));
    }
    var done = false;
    unawaited(t.settled.then((_) => done = true));

    a.completeError(StateError('a'));
    await Future<void>.delayed(Duration.zero);
    expect(done, isFalse, reason: 'b sürüyor');
    expect(t.isBusy, isTrue);
    b.complete();
    await t.settled;
    expect(done, isTrue);
    expect(t.isBusy, isFalse);
    expect(errors, hasLength(1));
    expect(t.startedCount, 2);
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
