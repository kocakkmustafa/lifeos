import 'package:supabase_flutter/supabase_flutter.dart';

/// Sunucu kotası sözleşmesi (docs/CLOUD_SYNC_QUOTA_POLICY.md §3): büyüten bir
/// yazım HTTP 413, SQLSTATE `PT413` ve `sync_quota_exceeded` iletisiyle
/// reddedilir; DETAIL `records=5/4 deletions=0 bytes=250/1000` ya da `record_bytes=…
/// limit=…` taşır. İlk taslağın kodu `53400` idi; o da tanınır.
const String kSyncQuotaSqlState = '53400';
const String kSyncQuotaMessage = 'sync_quota_exceeded';

/// `syncStatus` of a run that did everything else, but the account has no room
/// for some records of this device.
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
  return details.contains('records=') || details.contains(_oneRecord);
}

const String _oneRecord = 'record_bytes=';

/// Whether [error], a refusal of [isSyncQuotaExceeded], is about the size of
/// this one record and says nothing about the room of the account.
bool isSyncRecordTooLarge(Object error) =>
    error is PostgrestException &&
    (error.details?.toString() ?? '').contains(_oneRecord);
