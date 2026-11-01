import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Wait for one actionable target, not an assumed disk speed or all animations.
/// A missing/disabled button still fails after a bounded timeout; no action is
/// retried and disabled non-button probes (e.g. back icons) remain possible.
Future<void> tapWhenReady(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 10),
}) async {
  final elapsed = Stopwatch()..start();
  while (true) {
    final targets = finder.hitTestable().evaluate();
    if (targets.isNotEmpty) {
      final widget = targets.last.widget;
      if (widget is! ButtonStyleButton || widget.enabled) break;
    }
    if (elapsed.elapsed >= timeout) {
      throw TestFailure('Timed out waiting for an actionable target: $finder');
    }
    // Real SQLite/Hive IO runs outside FakeAsync; pump only advances frames.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  await tester.runAsync(() => tester.tap(finder.hitTestable().last));
}
