import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';

import 'package:lifeos/core/config/ai_config.dart';

/// What the AI mentor suggests for a routine the user is composing.
///
/// Surfaced as a live hint card in the Smart Routine Builder under the
/// name field. Faz 1.4 ships a rule-based stub (keyword matching against
/// the name + module heuristics) so the UI affordance exists and the
/// behaviour shape is locked in. Faz 1.4.1 will swap [AiRoutineSuggester]
/// for a real `GeminiService.suggestRoutineTiming(name, moduleType, ctx)`
/// call without changing this public surface.
enum RoutineSuggestionKind {
  mind,
  sleep,
  movement,
  nutrition,
  focus,
  financeWeekly,
  healthFallback,
  financeFallback,
  educationFallback,
}

class RoutineSuggestion {
  final RoutineSuggestionKind? kind;
  final String headline; // "Saat 07:00'ı dene"
  final String? rationale; // "Çoğu insan sabah meditasyona daha açık"
  final String? suggestedTime; // "07:00"

  const RoutineSuggestion({
    required this.headline,
    this.kind,
    this.rationale,
    this.suggestedTime,
  });
}

abstract class AiRoutineSuggester {
  /// Suggest a time-of-day + a one-line rationale based on the partial
  /// routine the user is typing. Returns `null` when the input is too
  /// thin to suggest anything useful (Builder hides the card).
  RoutineSuggestion? suggest({
    required String name,
    required String moduleType,
    String? frequencyType,
  });
}

/// Local rule-based suggester. Cheap, deterministic, no network — safe
/// to call on every keystroke. Replaces a Gemini call in Faz 1.4.1.
class RuleBasedRoutineSuggester implements AiRoutineSuggester {
  const RuleBasedRoutineSuggester();

  @override
  RoutineSuggestion? suggest({
    required String name,
    required String moduleType,
    String? frequencyType,
  }) {
    final n = name.toLowerCase().trim();
    if (n.length < 3) return null;

    // ── Mind / journaling / meditation keywords ────────────────────
    if (_hasAny(n, [
      'meditasyon',
      'mindful',
      'şükran',
      'gratitude',
      'journal',
      'günlük',
      'nefes',
      'breath',
    ])) {
      return const RoutineSuggestion(
        kind: RoutineSuggestionKind.mind,
        headline: 'Saat 07:00 — günün başında dene',
        rationale:
            'Zihinsel rutinler sabah yüksek-kortizol penceresinde daha az dağıtıcıdır.',
        suggestedTime: '07:00',
      );
    }

    // ── Sleep / wind-down keywords ─────────────────────────────────
    if (_hasAny(n, [
      'uyku',
      'sleep',
      'wind',
      'rüya',
      'ekran kapat',
      'akşam',
      'gece',
    ])) {
      return const RoutineSuggestion(
        kind: RoutineSuggestionKind.sleep,
        headline: 'Saat 22:00 — yatış öncesi 1 saat',
        rationale: 'Uyku rutinleri yatış öncesi sabit pencerede en etkili.',
        suggestedTime: '22:00',
      );
    }

    // ── Exercise / movement keywords ───────────────────────────────
    if (_hasAny(n, [
      'spor',
      'egzersiz',
      'koş',
      'yürü',
      'gym',
      'workout',
      'cardio',
      'kardiyo',
      'stretch',
      'esneme',
    ])) {
      return const RoutineSuggestion(
        kind: RoutineSuggestionKind.movement,
        headline: 'Saat 17:30 — geç öğleden sonra',
        rationale:
            'Çekirdek ısı tepe noktasında — performans + sakatlanma riski en iyi dengelenir.',
        suggestedTime: '17:30',
      );
    }

    // ── Hydration / nutrition keywords ─────────────────────────────
    if (_hasAny(n, [
      'su iç',
      'hidrasyon',
      'water',
      'vitamin',
      'supplement',
      'ilaç',
      'kahvaltı',
      'breakfast',
    ])) {
      return const RoutineSuggestion(
        kind: RoutineSuggestionKind.nutrition,
        headline: 'Saat 08:00 — kahvaltıya bağla',
        rationale:
            'Habit stacking: zaten yaptığın bir eyleme yapışmak başarı oranını ~2x artırır.',
        suggestedTime: '08:00',
      );
    }

    // ── Study / focus keywords ─────────────────────────────────────
    if (_hasAny(n, [
      'çalış',
      'study',
      'okuma',
      'reading',
      'kitap',
      'pomodoro',
      'odak',
      'focus',
      'kod',
      'yaz',
    ])) {
      return const RoutineSuggestion(
        kind: RoutineSuggestionKind.focus,
        headline: 'Saat 09:30 — sabahın derin iş bloğu',
        rationale:
            'Çoğu yetişkin için bilişsel pik 9:30–11:30 arası, dikkat geri kazanması zor.',
        suggestedTime: '09:30',
      );
    }

    // ── Finance / money keywords ───────────────────────────────────
    if (_hasAny(n, [
      'bütçe',
      'budget',
      'tasarruf',
      'savings',
      'gelir',
      'gider',
      'portfolio',
      'yatırım',
    ])) {
      return const RoutineSuggestion(
        kind: RoutineSuggestionKind.financeWeekly,
        headline: 'Pazar 20:00 — haftalık review',
        rationale:
            'Finans rutinleri haftalık ritimde daha sürdürülebilir — günlük kontrol stresi artırır.',
      );
    }

    // ── Module fallback ────────────────────────────────────────────
    switch (moduleType) {
      case 'health':
        return const RoutineSuggestion(
          kind: RoutineSuggestionKind.healthFallback,
          headline: 'Saat 07:30 önerisi',
          rationale:
              'Sağlık rutinleri sabit pencerede en yüksek tutarlılık gösterir.',
          suggestedTime: '07:30',
        );
      case 'finance':
        return const RoutineSuggestion(
          kind: RoutineSuggestionKind.financeFallback,
          headline: 'Haftalık review düşün',
          rationale:
              'Finans için günlük yerine haftalık ritim daha az yıpratıcı.',
        );
      case 'education':
        return const RoutineSuggestion(
          kind: RoutineSuggestionKind.educationFallback,
          headline: 'Saat 09:00 — sabah odak penceresi',
          rationale: 'Bilişsel rutinler sabah erkende daha iyi tutuyor.',
          suggestedTime: '09:00',
        );
      case 'life':
      default:
        return null;
    }
  }

  bool _hasAny(String haystack, List<String> needles) {
    for (final n in needles) {
      if (haystack.contains(n)) return true;
    }
    return false;
  }
}

/// Gemini-backed suggester (faz 1.4.1). Composite pattern:
///   - Cache hit  → return Gemini's previous answer instantly
///   - Cache miss → kick off a background HTTP call to Gemini, fall
///                  back to the rule-based stub for the current call
///
/// The rule-based fallback keeps the UX responsive even on cold cache
/// or while waiting for the network. Subsequent keystrokes pick up the
/// Gemini result. This avoids changing the `AiRoutineSuggester`
/// interface from sync to async (which would touch every call site).
///
/// API quota guard: in-flight requests are deduplicated, and the cache
/// is per-process (lives the session). For a heavier production setup,
/// a 24h disk cache + debounce wrapper around the Builder onChanged
/// would be the next step.
class GeminiRoutineSuggester implements AiRoutineSuggester {
  GeminiRoutineSuggester({AiRoutineSuggester? fallback, http.Client? client})
    : _fallback = fallback ?? const RuleBasedRoutineSuggester(),
      _client = client ?? http.Client();

  final AiRoutineSuggester _fallback;
  final http.Client _client;
  final _cache = <String, RoutineSuggestion>{};
  final _inFlight = <String>{};
  final _log = Logger('GeminiRoutineSuggester');

  // Model uses the AiConfig dart-define so users can swap to a different
  // Gemini variant without code changes (e.g. gemini-1.5-pro).

  @override
  RoutineSuggestion? suggest({
    required String name,
    required String moduleType,
    String? frequencyType,
  }) {
    final n = name.trim().toLowerCase();
    if (n.length < 3) return null;
    final key = '$n|$moduleType';

    // Cache hit?
    final cached = _cache[key];
    if (cached != null) return cached;

    // Cache miss — kick off background fetch (don't await).
    if (!_inFlight.contains(key)) {
      _inFlight.add(key);
      unawaited(
        _fetchFromGemini(name, moduleType)
            .then((result) {
              _inFlight.remove(key);
              if (result != null) _cache[key] = result;
            })
            .catchError((Object e) {
              _inFlight.remove(key);
              _log.warning('gemini fetch failed for "$key": $e');
            }),
      );
    }

    // Synchronous fallback so the UI never blocks waiting on the network.
    return _fallback.suggest(
      name: name,
      moduleType: moduleType,
      frequencyType: frequencyType,
    );
  }

  Future<RoutineSuggestion?> _fetchFromGemini(
    String name,
    String moduleType,
  ) async {
    if (!AiConfig.isConfigured) return null;
    final apiKey = AiConfig.apiKey;

    final prompt =
        'Habit name: "$name"\nDomain: $moduleType (health/life/education/finance)\n\n'
        'Suggest the optimal time-of-day to perform this habit and a one-line '
        'behavioural-science rationale. Reply in valid raw JSON ONLY, no '
        'markdown. Schema: {"headline": "<short Turkish phrase like \'Saat 07:00 — günün başında dene\'>", '
        '"rationale": "<one Turkish sentence>", "suggestedTime": "<HH:mm or null>"}.';

    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/${AiConfig.modelName}:generateContent',
    );
    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {'text': prompt},
          ],
        },
      ],
      'generationConfig': {'temperature': 0.4, 'maxOutputTokens': 200},
    });

    final resp = await _client
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': apiKey,
          },
          body: body,
        )
        .timeout(const Duration(seconds: 8));
    if (resp.statusCode != 200) {
      _log.fine('gemini ${resp.statusCode}: ${resp.body}');
      return null;
    }
    final data = jsonDecode(resp.body);
    final text =
        data['candidates']?[0]?['content']?['parts']?[0]?['text'] as String?;
    if (text == null) return null;
    final cleaned = text.replaceAll('```json', '').replaceAll('```', '').trim();
    try {
      final j = jsonDecode(cleaned);
      if (j is Map<String, dynamic>) {
        return RoutineSuggestion(
          headline: (j['headline'] as String?) ?? '',
          rationale: j['rationale'] as String?,
          suggestedTime: j['suggestedTime'] as String?,
        );
      }
    } catch (_) {}
    return null;
  }
}

final aiRoutineSuggesterProvider = Provider<AiRoutineSuggester>((ref) {
  // Cloud suggestions require BOTH explicit enablement and a key. Default
  // store builds keep local, instant suggestions without cloud traffic.
  if (AiConfig.isConfigured) {
    return GeminiRoutineSuggester();
  }
  return const RuleBasedRoutineSuggester();
});
