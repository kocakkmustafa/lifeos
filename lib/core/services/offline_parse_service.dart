/// Regex-based fallback parser for when Gemini API is unavailable.
/// Extracts trackable metrics from free-text journal entries.
class OfflineParseService {
  const OfflineParseService();

  /// Parse user text and return extracted metric items.
  List<Map<String, dynamic>> parse(String text) {
    final items = <Map<String, dynamic>>[];
    final lower = text.toLowerCase();

    // Water / hydration
    _matchPattern(
      lower,
      [
        RegExp(
          r'(\d+)\s*(?:ml|mililitre)\s*(?:su|water)',
          caseSensitive: false,
        ),
        RegExp(
          r'(\d+)\s*(?:bardak|glass(?:es)?)\s*(?:su|water)',
          caseSensitive: false,
        ),
        RegExp(
          r'(?:su|water)\s*(\d+)\s*(?:ml|bardak|glass)',
          caseSensitive: false,
        ),
      ],
      (match) {
        final value = int.parse(match.group(1)!);
        final isGlass = match.group(0)!.contains(RegExp(r'bardak|glass'));
        items.add({
          'type': 'TRACKABLE',
          'label': 'Water',
          'value': isGlass ? value * 250 : value,
          'unit': 'ml',
          'calories': 0,
        });
      },
    );

    // Coffee / caffeine
    _matchPattern(
      lower,
      [
        RegExp(r'(\d+)\s*(?:kahve|coffee|espresso)', caseSensitive: false),
        RegExp(r'(?:kahve|coffee|espresso)\s*(\d+)', caseSensitive: false),
      ],
      (match) {
        final value = int.parse(match.group(1)!);
        items.add({
          'type': 'TRACKABLE',
          'label': 'Coffee',
          'value': value,
          'unit': 'cup',
          'calories': value * 5,
        });
      },
    );

    // Running / cardio
    _matchPattern(
      lower,
      [
        RegExp(r'(\d+(?:\.\d+)?)\s*km\s*(?:kos|run|jog)', caseSensitive: false),
        RegExp(
          r'(?:kos|run|jog|ran)\s*(\d+(?:\.\d+)?)\s*km',
          caseSensitive: false,
        ),
      ],
      (match) {
        final value = double.parse(match.group(1)!);
        items.add({
          'type': 'TRACKABLE',
          'label': 'Running',
          'value': value,
          'unit': 'km',
          'calories': -(value * 60).round(),
        });
      },
    );

    // Sleep
    _matchPattern(
      lower,
      [
        RegExp(
          r'(\d+(?:\.\d+)?)\s*(?:saat|hour|hr)\s*(?:uyku|sleep|uyudum)',
          caseSensitive: false,
        ),
        RegExp(
          r'(?:uyku|sleep|uyudum|slept)\s*(\d+(?:\.\d+)?)\s*(?:saat|hour|hr)',
          caseSensitive: false,
        ),
      ],
      (match) {
        final value = double.parse(match.group(1)!);
        items.add({
          'type': 'TRACKABLE',
          'label': 'Sleep',
          'value': value,
          'unit': 'hours',
          'calories': 0,
        });
      },
    );

    // Steps
    _matchPattern(
      lower,
      [RegExp(r'(\d+)\s*(?:adim|step)', caseSensitive: false)],
      (match) {
        final value = int.parse(match.group(1)!);
        items.add({
          'type': 'TRACKABLE',
          'label': 'Steps',
          'value': value,
          'unit': 'steps',
          'calories': -(value * 0.04).round(),
        });
      },
    );

    // Calories consumed
    _matchPattern(
      lower,
      [RegExp(r'(\d+)\s*(?:kcal|kalori|calorie)', caseSensitive: false)],
      (match) {
        final value = int.parse(match.group(1)!);
        items.add({
          'type': 'TRACKABLE',
          'label': 'Calories',
          'value': value,
          'unit': 'kcal',
          'calories': value,
        });
      },
    );

    // Protein
    _matchPattern(
      lower,
      [
        RegExp(r'(\d+)\s*g?\s*protein', caseSensitive: false),
        RegExp(r'protein\s*(\d+)\s*g?', caseSensitive: false),
      ],
      (match) {
        final value = int.parse(match.group(1)!);
        items.add({
          'type': 'TRACKABLE',
          'label': 'Protein',
          'value': value,
          'unit': 'g',
          'calories': value * 4,
        });
      },
    );

    // Study / reading
    _matchPattern(
      lower,
      [
        RegExp(
          r'(\d+)\s*(?:dakika|min(?:ute)?|dk)\s*(?:calis|study|oku|read)',
          caseSensitive: false,
        ),
        RegExp(
          r'(?:calis|study|oku|read)\s*(\d+)\s*(?:dakika|min(?:ute)?|dk)',
          caseSensitive: false,
        ),
      ],
      (match) {
        final value = int.parse(match.group(1)!);
        items.add({
          'type': 'TRACKABLE',
          'label': 'Study',
          'value': value,
          'unit': 'min',
          'calories': 0,
        });
      },
    );

    // Pages read
    _matchPattern(
      lower,
      [RegExp(r'(\d+)\s*(?:sayfa|page)', caseSensitive: false)],
      (match) {
        final value = int.parse(match.group(1)!);
        items.add({
          'type': 'TRACKABLE',
          'label': 'Reading',
          'value': value,
          'unit': 'pages',
          'calories': 0,
        });
      },
    );

    // Weight
    _matchPattern(
      lower,
      [
        RegExp(r'(\d+(?:\.\d+)?)\s*kg\b', caseSensitive: false),
        RegExp(r'(?:kilo|weight)\s*(\d+(?:\.\d+)?)', caseSensitive: false),
      ],
      (match) {
        final value = double.parse(match.group(1)!);
        if (value > 20 && value < 300) {
          items.add({
            'type': 'TRACKABLE',
            'label': 'Weight',
            'value': value,
            'unit': 'kg',
            'calories': 0,
          });
        }
      },
    );

    // Meditation
    _matchPattern(
      lower,
      [
        RegExp(
          r'(\d+)\s*(?:dakika|min(?:ute)?|dk)\s*(?:meditasyon|meditat)',
          caseSensitive: false,
        ),
        RegExp(
          r'(?:meditasyon|meditat)\s*(\d+)\s*(?:dakika|min(?:ute)?|dk)',
          caseSensitive: false,
        ),
      ],
      (match) {
        final value = int.parse(match.group(1)!);
        items.add({
          'type': 'TRACKABLE',
          'label': 'Meditation',
          'value': value,
          'unit': 'min',
          'calories': 0,
        });
      },
    );

    return items;
  }

  /// Detect sentiment from text (simple keyword-based).
  String detectSentiment(String text) {
    final lower = text.toLowerCase();
    final positiveWords = [
      'harika',
      'mukemmel',
      'guzel',
      'iyi',
      'mutlu',
      'great',
      'amazing',
      'good',
      'happy',
      'wonderful',
      'excellent',
      'fantastic',
      'awesome',
      'productive',
      'verimli',
      'basarili',
      'successful',
    ];
    final negativeWords = [
      'kotu',
      'berbat',
      'uzgun',
      'yorgun',
      'stresli',
      'bad',
      'terrible',
      'sad',
      'tired',
      'stressed',
      'awful',
      'horrible',
      'exhausted',
      'sick',
      'hasta',
      'agri',
      'pain',
    ];

    int positiveCount = 0;
    int negativeCount = 0;
    for (final w in positiveWords) {
      if (lower.contains(w)) positiveCount++;
    }
    for (final w in negativeWords) {
      if (lower.contains(w)) negativeCount++;
    }

    if (positiveCount > negativeCount) return 'positive';
    if (negativeCount > positiveCount) return 'negative';
    return 'neutral';
  }

  void _matchPattern(
    String text,
    List<RegExp> patterns,
    void Function(RegExpMatch match) onMatch,
  ) {
    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        onMatch(match);
        return; // Only match once per category
      }
    }
  }
}
