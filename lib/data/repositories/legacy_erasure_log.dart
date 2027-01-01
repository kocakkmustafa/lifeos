/// The erasures of single records that ran while the app is open, each as the
/// step that takes the record out of the protected copy. The copy of the old
/// store reads a page first and writes it later: a record erased in between
/// would come back with that page, so the copy repeats the steps logged since
/// its read, inside the transaction that writes the page.
abstract final class LegacyErasureLog {
  static final List<Future<void> Function()> _steps = [];

  /// Where the log ends now.
  static int get mark => _steps.length;

  static void add(Future<void> Function() step) => _steps.add(step);

  /// Repeats every step logged since [mark].
  static Future<void> repeatSince(int mark) async {
    for (var i = mark; i < _steps.length; i++) {
      await _steps[i]();
    }
  }
}
