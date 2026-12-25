import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';

void main() {
  test('FIFO: aynı anahtarda gövdeler geliş sırasıyla çalışır', () async {
    final lock = KeyedFifoLock();
    final order = <int>[];
    final gate = Completer<void>();
    final futures = <Future<void>>[
      for (var i = 0; i < 4; i++)
        lock.synchronized(['a'], () async {
          order.add(i);
          if (i == 0) await gate.future;
          await Future<void>.delayed(Duration.zero);
          order.add(i + 10);
        }),
    ];
    await Future<void>.delayed(Duration.zero);
    expect(order, [0]); // diğerleri bekler
    gate.complete();
    await Future.wait(futures);
    expect(order, [0, 10, 1, 11, 2, 12, 3, 13]);
  });

  test('istisna ve Error: kilit bırakılır, sonraki bekleyen ilerler', () async {
    final lock = KeyedFifoLock();
    final a = lock.synchronized<void>(['k'], () async {
      throw Exception('gövde hatası');
    });
    final b = lock.synchronized<void>(['k'], () async {
      throw StateError('Error türü');
    });
    final c = lock.synchronized<int>(['k'], () async => 7);
    await expectLater(a, throwsException);
    await expectLater(b, throwsStateError);
    expect(await c, 7);
  });

  test('iş bitince iç kuyruk boşalır', () async {
    final lock = KeyedFifoLock();
    await Future.wait([
      lock.synchronized(['a', 'b'], () async {}),
      lock.synchronized(['b', 'c'], () async {}),
      lock
          .synchronized<void>(['a'], () async => throw Exception('x'))
          .then<void>((_) {}, onError: (Object _) {}),
    ]);
    expect(lock.pendingKeyCount, 0);
  });

  test('ters sıralı anahtar kümeleri: kilitlenme yok', () async {
    final lock = KeyedFifoLock();
    final done = <String>[];
    final f = Future.wait([
      lock.synchronized(['a', 'b'], () async {
        await Future<void>.delayed(Duration.zero);
        done.add('ab');
      }),
      lock.synchronized(['b', 'a'], () async {
        await Future<void>.delayed(Duration.zero);
        done.add('ba');
      }),
    ]);
    await f.timeout(const Duration(seconds: 5));
    expect(done, ['ab', 'ba']);
    expect(lock.pendingKeyCount, 0);
  });

  group('re-entrant per call chain', () {
    const limit = Duration(seconds: 5);

    test('a body takes its own key again without waiting', () async {
      final lock = KeyedFifoLock();
      final v = await lock
          .synchronized(['erase:x'], () {
            return lock.synchronized(['erase:x', 'rec:x'], () async => 7);
          })
          .timeout(limit);
      expect(v, 7);
      expect(lock.pendingKeyCount, 0);
    });

    test('another caller still waits for the whole outer body', () async {
      final lock = KeyedFifoLock();
      final go = Completer<void>();
      final order = <String>[];
      final outer = lock.synchronized(['k'], () async {
        await lock.synchronized(['k'], () async => order.add('inner'));
        await go.future;
        order.add('outer end');
      });
      await Future<void>.delayed(Duration.zero);
      final other = lock.synchronized(['k'], () async => order.add('other'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(order, ['inner']);
      go.complete();
      await Future.wait([outer, other]).timeout(limit);
      expect(order, ['inner', 'outer end', 'other']);
    });

    test(
      'work the body left behind waits once the body has returned',
      () async {
        final lock = KeyedFifoLock();
        late Future<void> leftBehind;
        final order = <String>[];
        final after = Completer<void>();
        await lock.synchronized(['k'], () async {
          leftBehind = after.future.then(
            (_) => lock.synchronized(['k'], () async => order.add('left')),
          );
        });
        final hold = Completer<void>();
        final other = lock.synchronized(['k'], () async {
          order.add('other start');
          await hold.future;
          order.add('other end');
        });
        await Future<void>.delayed(Duration.zero);
        after.complete();
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(order, ['other start'], reason: 'the left work waits');
        hold.complete();
        await Future.wait([other, leftBehind]).timeout(limit);
        expect(order, ['other start', 'other end', 'left']);
      },
    );

    test('two locks do not share what is held', () async {
      final a = KeyedFifoLock();
      final b = KeyedFifoLock();
      final go = Completer<void>();
      final holder = b.synchronized(['k'], () => go.future);
      var ran = false;
      final inner = a.synchronized(['k'], () {
        return b.synchronized(['k'], () async => ran = true);
      });
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(ran, isFalse);
      go.complete();
      await Future.wait([holder, inner]).timeout(limit);
      expect(ran, isTrue);
    });

    test('an inner call begun before the body returned keeps the key until '
        'it ends', () async {
      final lock = KeyedFifoLock();
      final go = Completer<void>();
      final order = <String>[];
      late Future<void> inner;
      final outer = lock.synchronized(['k'], () async {
        inner = lock.synchronized(['k'], () async {
          await go.future;
          order.add('inner end');
        });
      });
      await Future<void>.delayed(Duration.zero);
      final other = lock.synchronized(['k'], () async => order.add('other'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(order, isEmpty, reason: 'the key is not let go under the inner');
      go.complete();
      await Future.wait([outer, inner, other]).timeout(limit);
      expect(order, ['inner end', 'other']);
      expect(lock.pendingKeyCount, 0);
    });
  });
}
