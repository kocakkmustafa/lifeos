import 'dart:async';

/// LIFE-254: sürmekte olan işlerin tamamlanmasını izler; testler "iş bitti mi"
/// sorusunu ekran/saat yoklamasıyla değil işin kendisine bağlayarak bekler.
///
/// Hata YUTULMAZ: [track] işin sonucunu (değer ya da hata) `whenComplete` ile
/// aynen taşıyan Future'ı döndürür. Çağıran beklemiyorsa hata eskisi gibi
/// yakalanmamış hata olarak bölgeye ulaşır; bekliyorsa ona fırlar. İzleme
/// kendi (asla hata vermeyen) işareti üzerinden yapılır.
class CompletionTracker {
  final Set<Future<void>> _pending = {};
  int _started = 0;

  /// İşin hâlâ sürüp sürmediği.
  bool get isBusy => _pending.isNotEmpty;

  /// Şimdiye dek izlenmeye alınan iş sayısı (işin BAŞLADIĞINI görmek için).
  int get startedCount => _started;

  /// [work]'ü izlemeye alır; sonucu aynen taşıyan Future'ı döndürür.
  Future<T> track<T>(Future<T> work) {
    _started++;
    final done = Completer<void>();
    final mark = done.future;
    _pending.add(mark);
    return work.whenComplete(() {
      _pending.remove(mark);
      done.complete();
    });
  }

  /// İzlenen bütün işler (sırada sonradan eklenenler dahil) bitince tamamlanır.
  Future<void> get settled async {
    while (_pending.isNotEmpty) {
      await Future.wait(_pending.toList());
    }
  }
}
