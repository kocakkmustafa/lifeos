import 'dart:async';

/// Süreç geneli sıra: işler verildikleri sırayla, biri bitmeden öteki
/// başlamadan koşar. Bir işin hatası yalnız onu bekleyene gider.
class ConsentQueue {
  Future<void> _tail = Future<void>.value();

  Future<T> run<T>(Future<T> Function() job) {
    final done = Completer<T>();
    _tail = _tail.then((_) async {
      try {
        done.complete(await job());
      } catch (e, s) {
        done.completeError(e, s);
      }
    });
    return done.future;
  }

  void reset() => _tail = Future<void>.value();

  /// İzin kaydını okuyup yazan HER iş (kararlar, hesap silme, açılış
  /// kapatması) buradan geçer (L2-023): sıra dışı bir yazım, eski görüntüyle
  /// sonradan verilen bir izni ezerdi.
  static final records = ConsentQueue();

  /// Sunucu istekleri (PUT / DELETE).
  static final server = ConsentQueue();

  /// Eşitleme izlerinin haritasını okuyup yazan işler. En içteki sıra: iş
  /// buradayken diğer sıralara girmez.
  static final synced = ConsentQueue();
}
