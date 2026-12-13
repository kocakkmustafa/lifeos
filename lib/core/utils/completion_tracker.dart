/// LIFE-254: sürmekte olan işlerin Future'larını tutar; testler "iş bitti mi"
/// sorusunu ekran/saat yoklamasıyla değil işin kendisine bağlayarak bekler.
///
/// Üretim davranışı değişmez: [track] verilen Future'ı AYNEN döndürür (hata
/// ve değer aynı kalır); izlenen kopyanın hatası yutulur ki yakalanmamış hata
/// üretmesin (asıl hata çağırana akmaya devam eder).
class CompletionTracker {
  final Set<Future<void>> _pending = {};

  /// İşin hâlâ sürüp sürmediği.
  bool get isBusy => _pending.isNotEmpty;

  /// [work]'ü izlemeye alır ve aynısını döndürür.
  Future<T> track<T>(Future<T> work) {
    late final Future<void> mark;
    mark = work.then<void>((_) {}, onError: (Object _) {}).whenComplete(() {
      _pending.remove(mark);
    });
    _pending.add(mark);
    return work;
  }

  /// İzlenen bütün işler (sırada sonradan eklenenler dahil) bitince tamamlanır.
  Future<void> get settled async {
    while (_pending.isNotEmpty) {
      await Future.wait(_pending.toList());
    }
  }
}
