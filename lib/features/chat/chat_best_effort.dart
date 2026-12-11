/// Best-effort read for optional context: a failed read yields [fallback]
/// (the caller carries on with what it has locally); it never throws.
Future<T> readOr<T>(Future<T> Function() read, T fallback) async {
  try {
    return await read();
  } catch (_) {
    return fallback;
  }
}
