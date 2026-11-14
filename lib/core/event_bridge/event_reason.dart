/// Ret nedenleri (CORE-P1-02 `reason_code`). Hiçbiri kullanıcı verisi taşımaz.
enum EventReason {
  schemaInvalid('SCHEMA_INVALID'),
  unknownVersion('UNKNOWN_VERSION'),
  tooLarge('EVENT_TOO_LARGE'),
  scopeExceeded('SCOPE_EXCEEDED'),
  ttlInvalid('EVENT_TTL_INVALID'),
  eventExpired('EVENT_EXPIRED'),
  clockSkew('CLOCK_SKEW'),
  noConsent('NO_CONSENT'),
  consentRevoked('CONSENT_REVOKED'),
  consentExpired('CONSENT_EXPIRED'),
  consentSubjectMismatch('CONSENT_SUBJECT_MISMATCH'),
  replay('REPLAY');

  const EventReason(this.code);
  final String code;
}
