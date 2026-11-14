/// Ret nedenleri (CORE-P1-02 `reason_code`). Hiçbiri kullanıcı verisi taşımaz.
enum EventReason {
  schemaInvalid('SCHEMA_INVALID'),
  unknownVersion('UNKNOWN_VERSION'),
  tooLarge('EVENT_TOO_LARGE'),
  scopeExceeded('SCOPE_EXCEEDED'),
  ttlInvalid('EVENT_TTL_INVALID'),
  eventExpired('EVENT_EXPIRED'),
  clockSkew('CLOCK_SKEW');

  const EventReason(this.code);
  final String code;
}
