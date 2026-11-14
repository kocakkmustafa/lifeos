// Sentetik olay fikstürleri (CORE-P1-02 §4 biçimi). Gerçek veri yok.
import 'package:lifeos/domain/core/clock.dart';

final DateTime kFixtureNow = DateTime.utc(2026, 11, 8, 10);
final Clock kFixtureClock = FixedClock(kFixtureNow);

const String kCanary = 'CANARY-PII-7f3a';

/// Saat enjeksiyonu: testte ilerletilebilir `Clock`.
class TestClock implements Clock {
  TestClock(this.current);
  DateTime current;
  void advance(Duration d) => current = current.add(d);
  @override
  DateTime now() => current;
}

String iso(DateTime t) => t.toUtc().toIso8601String().replaceAll('.000', '');

/// `now` anında verilmiş, 10 dk TTL'li geçerli olay.
Map<String, Object?> eventAt(
  DateTime now, {
  String eventId = '11111111-1111-4111-8111-111111111111',
  String idempotencyKey = '22222222-2222-4222-8222-222222222222',
  String consentId = 'cns_0123456789abcdef',
  String subject = '0123456789abcdef0123456789abcdef',
  List<String> scope = const ['practice.completed:duration'],
  Map<String, Object?>? payload,
}) => validEvent(
  eventId: eventId,
  idempotencyKey: idempotencyKey,
  consentId: consentId,
  subject: subject,
  scope: scope,
  payload: payload,
  issuedAt: iso(now),
  expiresAt: iso(now.add(const Duration(minutes: 10))),
);

Map<String, Object?> validEvent({
  String eventId = '11111111-1111-4111-8111-111111111111',
  String idempotencyKey = '22222222-2222-4222-8222-222222222222',
  String consentId = 'cns_0123456789abcdef',
  String subject = '0123456789abcdef0123456789abcdef',
  List<String> scope = const ['practice.completed:duration'],
  Map<String, Object?>? payload,
  String issuedAt = '2026-11-08T10:00:00Z',
  String expiresAt = '2026-11-08T10:10:00Z',
}) => {
  'event_id': eventId,
  'version': 1,
  'origin_app': 'ostinato',
  'target_app': 'lifeos',
  'kind': 'practice.completed',
  'user_subject_id': subject,
  'consent_id': consentId,
  'purpose': 'daily-activity-summary',
  'scope': scope,
  'issued_at': issuedAt,
  'expires_at': expiresAt,
  'payload': payload ?? {'duration_seconds': 1500},
  'idempotency_key': idempotencyKey,
};
