/// LIFE-P2-02 köprü yapılandırması. Değerler kurucu kararına kadar VARSAYILANDIR
/// (tasarım notu §5.5); koda dağılmasın diye tek yerde adlandırılmıştır.
class EventBridgeConfig {
  const EventBridgeConfig({
    this.eventTtl = const Duration(minutes: 15),
    this.clockSkewTolerance = const Duration(seconds: 60),
    this.maxEventBytes = 2048,
    this.consentValidity = const Duration(days: 90),
    this.eventRetention = const Duration(days: 30),
  });

  /// Kabul edilen olayın alıcıda saklanma süresi (varsayılan 30 gün,
  /// kurucu kararına kadar).
  final Duration eventRetention;

  /// Rıza süresi: `expires_at = granted_at + consentValidity` (varsayılan 90 gün,
  /// kurucu kararına kadar).
  final Duration consentValidity;

  /// `expires_at - issued_at` en çok bu kadar olabilir (CORE-P1-02: 15 dk).
  final Duration eventTtl;

  /// `issued_at > now + tolerans` olay `CLOCK_SKEW` ile reddedilir.
  final Duration clockSkewTolerance;

  /// Ham olayın UTF-8 JSON boyut üst sınırı (bayt).
  final int maxEventBytes;
}
