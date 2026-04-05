import 'package:uuid/uuid.dart';

enum JournalMood { veryBad, bad, neutral, good, veryGood }

class JournalEntry {
  final String id;
  final DateTime date;
  final String title;
  final String content;
  final JournalMood? mood;
  final String sentiment; // positive, neutral, negative
  final List<String> tags;
  final List<String> extractedItems; // Auto-extracted activities, metrics, etc
  final DateTime createdAt;
  final DateTime updatedAt;

  const JournalEntry({
    required this.id,
    required this.date,
    required this.title,
    required this.content,
    this.mood,
    required this.sentiment,
    this.tags = const [],
    this.extractedItems = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  /// Factory constructor for creating new entries
  factory JournalEntry.create({
    required DateTime date,
    required String title,
    required String content,
    JournalMood? mood,
    String sentiment = 'neutral',
    List<String> tags = const [],
    List<String> extractedItems = const [],
  }) {
    final now = DateTime.now();
    return JournalEntry(
      id: const Uuid().v4(),
      date: date,
      title: title,
      content: content,
      mood: mood,
      sentiment: sentiment,
      tags: tags,
      extractedItems: extractedItems,
      createdAt: now,
      updatedAt: now,
    );
  }

  /// Convert to JSON-compatible map for storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'title': title,
      'content': content,
      'mood': mood?.name,
      'sentiment': sentiment,
      'tags': tags,
      'extractedItems': extractedItems,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Create from JSON-compatible map (for storage)
  factory JournalEntry.fromMap(Map<String, dynamic> map) {
    return JournalEntry(
      id: map['id'] as String? ?? const Uuid().v4(),
      date: map['date'] != null
          ? DateTime.parse(map['date'] as String)
          : DateTime.now(),
      title: map['title'] as String? ?? '',
      content: map['content'] as String? ?? '',
      mood: map['mood'] != null
          ? JournalMood.values.firstWhere(
              (m) => m.name == (map['mood'] as String),
              orElse: () => JournalMood.neutral,
            )
          : null,
      sentiment: map['sentiment'] as String? ?? 'neutral',
      tags: List<String>.from((map['tags'] as List?) ?? []),
      extractedItems:
          List<String>.from((map['extractedItems'] as List?) ?? []),
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'] as String)
          : DateTime.now(),
    );
  }

  /// Create a copy with modified fields
  JournalEntry copyWith({
    String? id,
    DateTime? date,
    String? title,
    String? content,
    JournalMood? mood,
    String? sentiment,
    List<String>? tags,
    List<String>? extractedItems,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return JournalEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      title: title ?? this.title,
      content: content ?? this.content,
      mood: mood ?? this.mood,
      sentiment: sentiment ?? this.sentiment,
      tags: tags ?? this.tags,
      extractedItems: extractedItems ?? this.extractedItems,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  /// Get the date key for legacy compatibility (YYYY-MM-DD)
  String get dateKey => date.toIso8601String().split('T').first;

  /// Get a short summary of the first 100 characters
  String get summary {
    final lines = content.split('\n');
    return lines.first.length > 100
        ? '${lines.first.substring(0, 100)}...'
        : lines.first;
  }

  /// Get mood emoji for display
  String get moodEmoji {
    switch (mood) {
      case JournalMood.veryBad:
        return '😢';
      case JournalMood.bad:
        return '😔';
      case JournalMood.neutral:
        return '😐';
      case JournalMood.good:
        return '😊';
      case JournalMood.veryGood:
        return '😄';
      default:
        return '📝';
    }
  }

  /// Get sentiment emoji
  String get sentimentEmoji {
    switch (sentiment) {
      case 'positive':
        return '😊';
      case 'negative':
        return '😔';
      default:
        return '😐';
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JournalEntry &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          date == other.date &&
          title == other.title &&
          content == other.content &&
          mood == other.mood &&
          sentiment == other.sentiment &&
          tags == other.tags &&
          extractedItems == other.extractedItems &&
          createdAt == other.createdAt &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode =>
      id.hashCode ^
      date.hashCode ^
      title.hashCode ^
      content.hashCode ^
      mood.hashCode ^
      sentiment.hashCode ^
      tags.hashCode ^
      extractedItems.hashCode ^
      createdAt.hashCode ^
      updatedAt.hashCode;

  @override
  String toString() =>
      'JournalEntry(id: $id, date: $date, title: $title, mood: $mood, sentiment: $sentiment)';
}
