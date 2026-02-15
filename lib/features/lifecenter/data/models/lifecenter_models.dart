import 'package:uuid/uuid.dart';

const _uuid = Uuid();

// ─── LifeCenterEntry ─────────────────────────────────────────────

class LifeCenterEntry {
  final String id;
  final DateTime date;
  final String text;
  final String? category; // health, finance, career, discipline, learning
  final DateTime createdAt;

  LifeCenterEntry({
    String? id,
    required this.date,
    required this.text,
    this.category,
    DateTime? createdAt,
  })  : id = id ?? _uuid.v4(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': DateTime(date.year, date.month, date.day).toIso8601String(),
        'text': text,
        'category': category,
        'createdAt': createdAt.toIso8601String(),
      };

  factory LifeCenterEntry.fromJson(Map<String, dynamic> json) {
    return LifeCenterEntry(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      text: json['text'] as String? ?? '',
      category: json['category'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }
}

// ─── Life Center Categories ──────────────────────────────────────

class LifeCenterCategories {
  static const all = [
    'health',
    'finance',
    'career',
    'discipline',
    'learning',
  ];

  static String label(String cat) {
    switch (cat) {
      case 'health':
        return 'Health';
      case 'finance':
        return 'Finance';
      case 'career':
        return 'Career';
      case 'discipline':
        return 'Discipline';
      case 'learning':
        return 'Learning';
      default:
        return cat;
    }
  }
}

// ─── DailyAlignmentSnapshot ──────────────────────────────────────

class DailyAlignmentSnapshot {
  final DateTime date;
  final int score;

  DailyAlignmentSnapshot({required this.date, required this.score});

  Map<String, dynamic> toJson() => {
        'date': DateTime(date.year, date.month, date.day).toIso8601String(),
        'score': score,
      };

  factory DailyAlignmentSnapshot.fromJson(Map<String, dynamic> json) {
    return DailyAlignmentSnapshot(
      date: DateTime.parse(json['date'] as String),
      score: (json['score'] as num?)?.toInt() ?? 0,
    );
  }
}
