/// One answer per key, held in memory only: a second call with the same key
/// while the first runs, or after it succeeded, gets the first answer. A
/// failed answer is forgotten, so the key may be tried again.
class OneAnswerPerKey<T> {
  final Map<String, Future<T>> _held = {};

  /// The held answer for [key], else the answer of [start], held.
  Future<T> answer(String key, Future<T> Function() start) {
    final earlier = _held[key];
    if (earlier != null) return earlier;
    final answer = start();
    _held[key] = answer;
    answer.then<void>(
      (_) {},
      onError: (Object _) {
        if (identical(_held[key], answer)) _held.remove(key);
      },
    );
    return answer;
  }
}
