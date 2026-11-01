import 'package:flutter/foundation.dart';

/// Debug-only bootstrap milestones (T0..T5), measured from main().
/// These markers do not measure OS launch, the first presented frame, or
/// readiness of a user task. Release/profile/device acceptance is separate.
class StartupTracker {
  static final Stopwatch _stopwatch = Stopwatch();
  static final Map<String, int> _timings = {};

  static void start() {
    if (kReleaseMode) return;
    _stopwatch.start();
    _timings['T0: main() start'] = 0;
  }

  static void mark(String label) {
    if (kReleaseMode) return;
    final elapsed = _stopwatch.elapsedMilliseconds;
    _timings[label] = elapsed;
    debugPrint('⏱️ [Startup] $label: ${elapsed}ms');
  }

  static void report() {
    if (kReleaseMode) return;
    debugPrint('--- 🚀 Startup Performance Report ---');
    _timings.forEach((label, ms) {
      debugPrint('$label: ${ms}ms');
    });
    debugPrint('-------------------------------------');
  }
}
