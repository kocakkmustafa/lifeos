/// Analyzes chronobiology patterns: peak performance hours and stress triggers.
class ChronobiologyAnalyzer {
  /// Returns top 3 peak performance hours sorted by performance descending.
  ///
  /// Each entry is (hour, performance) where hour is 0-23 and
  /// performance is a normalized score.
  List<int> findPeakHours(List<(int hour, double performance)> data) {
    if (data.isEmpty) return [];

    final sorted = List<(int, double)>.from(data)
      ..sort((a, b) => b.$2.compareTo(a.$2));

    return sorted.take(3).map((e) => e.$1).toList();
  }

  /// Returns stress triggers sorted by frequency descending.
  ///
  /// Each entry is (trigger, count). Returns all triggers sorted.
  List<String> findStressPatterns(List<(String trigger, int count)> data) {
    if (data.isEmpty) return [];

    final sorted = List<(String, int)>.from(data)
      ..sort((a, b) => b.$2.compareTo(a.$2));

    return sorted.map((e) => e.$1).toList();
  }
}
