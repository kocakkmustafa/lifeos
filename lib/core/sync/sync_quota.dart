import 'package:supabase_flutter/supabase_flutter.dart';

/// Sunucu kotası sözleşmesi (docs/CLOUD_SYNC_QUOTA_POLICY.md §2): büyüten bir
/// yazım SQLSTATE `53400` ve `sync_quota_exceeded` iletisiyle reddedilir;
/// DETAIL `records=5/4 bytes=250/1000` ya da `record_bytes=… limit=…` taşır.
const String kSyncQuotaSqlState = '53400';
const String kSyncQuotaMessage = 'sync_quota_exceeded';

/// `Hive` kapsamlı meta: senkron durumu bu değerdeyken otomatik senkron durur.
const String kSyncStatusQuotaExceeded = 'quota_exceeded';

/// Hata, sunucunun "bulut alanı doldu" reddi mi?
///
/// `53400` tek başına yetmez (başka yapılandırma sınırları da bu koda düşebilir);
/// ileti ya da DETAIL kota sözleşmesini taşımalıdır. Geçici sunucu/ağ hataları
/// kota sayılmaz: onlar yeniden denenir.
bool isSyncQuotaExceeded(Object error) {
  if (error is! PostgrestException) return false;
  if (error.message.contains(kSyncQuotaMessage)) return true;
  if (error.code != kSyncQuotaSqlState) return false;
  final details = error.details?.toString() ?? '';
  return details.contains('records=') || details.contains('record_bytes=');
}
