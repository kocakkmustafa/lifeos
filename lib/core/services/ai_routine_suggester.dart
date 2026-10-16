import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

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

/// Retained constructor for callers/tests; automatic typing-triggered cloud
/// requests are retired. Explicit AI text tasks use the shared consent gate.
class GeminiRoutineSuggester implements AiRoutineSuggester {
  GeminiRoutineSuggester({AiRoutineSuggester? fallback, http.Client? client})
    : _fallback = fallback ?? const RuleBasedRoutineSuggester();
  final AiRoutineSuggester _fallback;
  @override
  RoutineSuggestion? suggest({
    required String name,
    required String moduleType,
    String? frequencyType,
  }) {
    if (name.trim().length < 3) return null;
    return _fallback.suggest(
      name: name,
      moduleType: moduleType,
      frequencyType: frequencyType,
    );
  }
}

final aiRoutineSuggesterProvider = Provider<AiRoutineSuggester>(
  (ref) => const RuleBasedRoutineSuggester(),
);
