/// Represents a saved Z-Report entry with all extracted data
class ZReportEntry {
  final String id;
  final DateTime date;
  final String transcript;
  final String sentiment; // positive, neutral, negative
  final String summary;
  final String advice;
  final List<String> domains; // Saglik, Finans, Egitim, Yasam
  final List<ExtractedItem> extractedItems;
  final int durationSeconds;

  const ZReportEntry({
    required this.id,
    required this.date,
    required this.transcript,
    required this.sentiment,
    required this.summary,
    required this.advice,
    required this.domains,
    required this.extractedItems,
    required this.durationSeconds,
  });

  /// Get mood score from sentiment (0.0 to 1.0)
  double get moodScore {
    switch (sentiment) {
      case 'positive':
        return 0.9;
      case 'negative':
        return 0.4;
      default:
        return 0.6;
    }
  }

  /// Format duration as MM:SS
  String get formattedDuration {
    final minutes = durationSeconds ~/ 60;
    final seconds = durationSeconds % 60;
    return '${minutes}:${seconds.toString().padLeft(2, '0')}';
  }

  /// Format date as Turkish locale
  String get formattedDate {
    final day = date.day;
    final month = _monthName(date.month);
    final year = date.year;
    return '$day $month $year';
  }

  static String _monthName(int month) {
    const monthNames = [
      'Ocak',
      'Subat',
      'Mart',
      'Nisan',
      'Mayis',
      'Haziran',
      'Temmuz',
      'Agustos',
      'Eylul',
      'Ekim',
      'Kasim',
      'Aralik',
    ];
    return monthNames[month - 1];
  }

  /// Convert to map for Hive serialization
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'transcript': transcript,
      'sentiment': sentiment,
      'summary': summary,
      'advice': advice,
      'domains': domains,
      'extractedItems': extractedItems.map((e) => e.toMap()).toList(),
      'durationSeconds': durationSeconds,
    };
  }

  /// Create from map for Hive deserialization
  factory ZReportEntry.fromMap(Map<String, dynamic> map) {
    return ZReportEntry(
      id: map['id'] as String,
      date: DateTime.parse(map['date'] as String),
      transcript: map['transcript'] as String,
      sentiment: map['sentiment'] as String,
      summary: map['summary'] as String,
      advice: map['advice'] as String,
      domains: List<String>.from(map['domains'] as List),
      extractedItems: (map['extractedItems'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map((e) => ExtractedItem.fromMap(e))
          .toList(),
      durationSeconds: map['durationSeconds'] as int,
    );
  }
}

/// Represents a single extracted data item from Z-Report
class ExtractedItem {
  final String domain; // Saglik, Finans, Egitim, Yasam
  final String value;

  const ExtractedItem({
    required this.domain,
    required this.value,
  });

  Map<String, dynamic> toMap() {
    return {
      'domain': domain,
      'value': value,
    };
  }

  factory ExtractedItem.fromMap(Map<String, dynamic> map) {
    return ExtractedItem(
      domain: map['domain'] as String,
      value: map['value'] as String,
    );
  }
}
