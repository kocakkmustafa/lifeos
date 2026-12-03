import 'package:flutter_test/flutter_test.dart';

/// Wait for an OUTCOME, not for an assumed disk or network speed.
///
/// Real Hive/SQLite/remote-attempt IO runs outside FakeAsync, so a fixed
/// `Future.delayed(100 ms)` followed by `pumpAndSettle` is a race: on a loaded
/// machine the IO is still in flight, `pumpAndSettle` keeps pumping an
/// in-progress indicator until it times out, and the following expectations see
/// half-finished state (LIFE-185). Here real time passes in 10 ms slices
/// (`runAsync`) and the widget tree advances by a short frame between them,
/// until [done] holds. A condition that never holds fails after [timeout] with
/// [description]; nothing is retried and the timeout is not an assertion budget
/// (a healthy run returns at the first slice in which the outcome exists).
Future<void> pumpUntil(
  WidgetTester tester,
  bool Function() done, {
  required String description,
  Duration timeout = const Duration(seconds: 10),
}) async {
  final elapsed = Stopwatch()..start();
  while (!done()) {
    if (elapsed.elapsed >= timeout) {
      throw TestFailure('Timed out waiting for: $description');
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
}
