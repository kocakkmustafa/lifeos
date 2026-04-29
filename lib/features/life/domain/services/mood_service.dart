import 'package:lifeos/core/storage/hive_service.dart';

/// Manages daily mood tracking with activity tagging and trend analysis.
class MoodService {
  const MoodService();

  static const moodEmojis = ['😣', '😔', '😐', '😊', '😄'];
  static const moodLabels = ['Awful', 'Bad', 'Meh', 'Good', 'Great'];

  static const defaultActivities = [
    'Exercise', 'Work', 'Social', 'Rest', 'Creative',
    'Nature', 'Reading', 'Family', 'Travel', 'Gaming',
    'Cooking', 'Music', 'Shopping', 'Meditation',
  ];

  Future<void> saveMoodEntry(MoodEntry entry) async {
    final dateKey = entry.date.toIso8601String().split('T')[0];
    final existing = _readMoodEntries();
    existing[dateKey] = entry.toMap();
    await _writeMoodEntries(existing);
  }

  MoodEntry? getTodayMood() {
    final dateKey = DateTime.now().toIso8601String().split('T')[0];
    final entries = _readMoodEntries();
    final data = entries[dateKey];
    if (data == null) return null;
    return MoodEntry.fromMap(data);
  }

  List<MoodEntry> getRecentMoods(int days) {
    final entries = _readMoodEntries();
    final cutoff = DateTime.now().subtract(Duration(days: days));
    final cutoffStr = cutoff.toIso8601String().split('T')[0];

    return entries.entries
        .where((e) => e.key.compareTo(cutoffStr) >= 0)
        .map((e) => MoodEntry.fromMap(e.value))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  MoodTrend analyzeTrend(int days) {
    final moods = getRecentMoods(days);
    if (moods.isEmpty) {
      return const MoodTrend(
          avgMood: 0, trend: 0, dominantMood: 3, entryCount: 0);
    }

    final avgMood =
        moods.fold<double>(0, (s, m) => s + m.level) / moods.length;

    // 7-day vs 30-day trend
    final recent = moods.where((m) =>
        m.date.isAfter(DateTime.now().subtract(const Duration(days: 7))));
    final recentAvg = recent.isEmpty
        ? avgMood
        : recent.fold<double>(0, (s, m) => s + m.level) / recent.length;
    final trend = recentAvg - avgMood;

    // Most common mood level
    final counts = <int, int>{};
    for (final m in moods) {
      counts[m.level] = (counts[m.level] ?? 0) + 1;
    }
    final dominant =
        counts.entries.reduce((a, b) => a.value > b.value ? a : b).key;

    return MoodTrend(
      avgMood: avgMood,
      trend: trend,
      dominantMood: dominant,
      entryCount: moods.length,
    );
  }

  /// Find activities correlated with higher mood.
  List<ActivityCorrelation> analyzeActivityCorrelations(int days) {
    final moods = getRecentMoods(days);
    if (moods.length < 7) return [];

    final activityMoods = <String, List<int>>{};
    final noActivityMoods = <String, List<int>>{};

    final allActivities = <String>{};
    for (final m in moods) {
      allActivities.addAll(m.activities);
    }

    for (final activity in allActivities) {
      activityMoods[activity] = [];
      noActivityMoods[activity] = [];
      for (final m in moods) {
        if (m.activities.contains(activity)) {
          activityMoods[activity]!.add(m.level);
        } else {
          noActivityMoods[activity]!.add(m.level);
        }
      }
    }

    final correlations = <ActivityCorrelation>[];
    for (final activity in allActivities) {
      final with_ = activityMoods[activity]!;
      final without = noActivityMoods[activity]!;
      if (with_.length < 3 || without.length < 3) continue;

      final avgWith = with_.fold<double>(0, (s, v) => s + v) / with_.length;
      final avgWithout =
          without.fold<double>(0, (s, v) => s + v) / without.length;
      final diff = avgWith - avgWithout;

      if (diff.abs() > 0.3) {
        correlations.add(ActivityCorrelation(
          activity: activity,
          moodDelta: diff,
          occurrences: with_.length,
        ));
      }
    }

    correlations.sort((a, b) => b.moodDelta.abs().compareTo(a.moodDelta.abs()));
    return correlations;
  }

  Map<String, Map<String, dynamic>> _readMoodEntries() {
    try {
      final meta = HiveService.readAppMeta() ?? {};
      final raw = meta['moodEntries'] as Map<dynamic, dynamic>? ?? {};
      return raw.map((k, v) =>
          MapEntry(k.toString(), Map<String, dynamic>.from(v as Map)));
    } catch (_) {
      return {};
    }
  }

  Future<void> _writeMoodEntries(
      Map<String, Map<String, dynamic>> entries) async {
    final meta = HiveService.readAppMeta() ?? {};
    await HiveService.writeAppMeta({...meta, 'moodEntries': entries});
  }
}

class MoodEntry {
  final DateTime date;
  final int level; // 1-5
  final List<String> activities;
  final String? note;
  final int? energyLevel;

  const MoodEntry({
    required this.date,
    required this.level,
    this.activities = const [],
    this.note,
    this.energyLevel,
  });

  Map<String, dynamic> toMap() => {
        'date': date.toIso8601String(),
        'level': level,
        'activities': activities,
        'note': note,
        'energyLevel': energyLevel,
      };

  factory MoodEntry.fromMap(Map<String, dynamic> map) => MoodEntry(
        date: DateTime.parse(map['date'] as String),
        level: map['level'] as int,
        activities: List<String>.from(map['activities'] ?? []),
        note: map['note'] as String?,
        energyLevel: map['energyLevel'] as int?,
      );
}

class MoodTrend {
  final double avgMood;
  final double trend;
  final int dominantMood;
  final int entryCount;

  const MoodTrend({
    required this.avgMood,
    required this.trend,
    required this.dominantMood,
    required this.entryCount,
  });
}

class ActivityCorrelation {
  final String activity;
  final double moodDelta;
  final int occurrences;

  const ActivityCorrelation({
    required this.activity,
    required this.moodDelta,
    required this.occurrences,
  });
}
