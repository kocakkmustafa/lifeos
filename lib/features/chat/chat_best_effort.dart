/// Best-effort read for optional context: a failed read yields [fallback]
/// (the caller carries on with what it has locally); it never throws.
/// The failure is swallowed on purpose: these reads only add optional context,
/// and the chat still answers without them.
Future<T> readOr<T>(Future<T> Function() read, T fallback) async {
  try {
    return await read();
  } catch (_) {
    return fallback;
  }
}
