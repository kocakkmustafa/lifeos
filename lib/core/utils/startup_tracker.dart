import 'package:flutter/foundation.dart';

/// A utility to measure cold start timings (T0..T5).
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
