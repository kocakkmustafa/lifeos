import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PerformanceMetric {
  final String name;
  final int durationMs;
  final DateTime timestamp;

  PerformanceMetric({
    required this.name,
    required this.durationMs,
    required this.timestamp,
  });
}

class PerformanceLogger extends StateNotifier<List<PerformanceMetric>> {
  PerformanceLogger() : super([]);

  final Map<String, Stopwatch> _activeTimers = {};

  void startTimer(String name) {
    _activeTimers[name] = Stopwatch()..start();
  }

  void stopTimer(String name) {
    final stopwatch = _activeTimers.remove(name);
    if (stopwatch != null) {
      stopwatch.stop();
      final duration = stopwatch.elapsedMilliseconds;
      state = [
        ...state,
        PerformanceMetric(
          name: name,
          durationMs: duration,
          timestamp: DateTime.now(),
        )
      ];
      if (kDebugMode) {
        debugPrint('[PERF] $name: ${duration}ms');
      }
    }
  }

  void logDuration(String name, int durationMs) {
    state = [
      ...state,
      PerformanceMetric(
        name: name,
        durationMs: durationMs,
        timestamp: DateTime.now(),
      )
    ];
    if (kDebugMode) {
      debugPrint('[PERF] $name: ${durationMs}ms');
    }
  }
}

final performanceLoggerProvider =
    StateNotifierProvider<PerformanceLogger, List<PerformanceMetric>>((ref) {
  return PerformanceLogger();
});
