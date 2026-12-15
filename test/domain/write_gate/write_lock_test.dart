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
}
