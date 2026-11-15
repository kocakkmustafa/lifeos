/// CORE-P1-02 v1 olay sözleşmesi: Ostinato -> LifeOS `practice.completed`.
/// Yalnız alıcı tarafı; LifeOS çıkış olayı yoktur.
library;

const int kPermittedEventVersion = 1;
const String kOriginOstinato = 'ostinato';
const String kTargetLifeos = 'lifeos';
const String kKindPracticeCompleted = 'practice.completed';
const String kPurposeDailyActivitySummary = 'daily-activity-summary';
const String kScopeDuration = 'practice.completed:duration';
const String kScopeInstrumentCategory =
    'practice.completed:instrument_category';
const int kMinDurationSeconds = 1;
const int kMaxDurationSeconds = 14400;

enum InstrumentCategory {
  keys,
  strings,
  voice,
  other;

  static InstrumentCategory? tryParse(Object? raw) {
    for (final c in values) {
      if (c.name == raw) return c;
    }
    return null;
  }
}

/// Doğrulanmış (şemaya uygun) olay. `toString` değer sızdırmaz.
class PermittedEvent {
  const PermittedEvent({
    required this.eventId,
    required this.userSubjectId,
    required this.consentId,
    required this.scope,
    required this.issuedAt,
    required this.expiresAt,
    required this.durationSeconds,
    required this.idempotencyKey,
    this.instrumentCategory,
  });

  final String eventId;
  final String userSubjectId;
  final String consentId;
  final List<String> scope;
  final DateTime issuedAt;
  final DateTime expiresAt;
  final int durationSeconds;
  final InstrumentCategory? instrumentCategory;
  final String idempotencyKey;

  @override
  String toString() => 'PermittedEvent(redacted)';
}
