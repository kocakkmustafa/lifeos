import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/sync_error_code.dart';
import 'package:lifeos/core/sync/sync_quota.dart';

/// L2-223: sunucu senkronu tek anahtarla durdurulabilir
/// (supabase/migrations/20261224000000_service_stop_switch.sql,
/// docs/SERVICE_STOP.md). Durdurulunca hesabın kendi satırına dokunan her
/// istek HTTP 423, kod `PT423`, ileti `service_paused` ile reddedilir; satır
/// gizlenmez, yazılmaz, silinmez.
const String kServicePausedCode = 'PT423';
const String kServicePausedMessage = 'service_paused';

/// `Hive` kapsamlı meta: senkron durumu bu değerdeyken otomatik senkron
/// [kServicePauseWindow] boyunca bekler.
const String kSyncStatusServicePaused = 'service_paused';

/// Durdurma bir olay müdahalesidir; dakikada bir sormak sunucuya yük olur ve
/// bir şey kazandırmaz. Elle "şimdi senkronla" her zaman dener.
const Duration kServicePauseWindow = Duration(minutes: 15);

/// Başarılı bir senkron iki duraklamayı da kaldırır (kota, durdurma).
const Map<String, Object?> kSyncBlockStampsCleared = {
  'syncQuotaBlockedAtEpochMs': null,
  'syncServicePausedAtEpochMs': null,
};

/// Hata, sunucunun "senkron durduruldu" yanıtı mı? Hem kod hem ileti tutmalı:
/// başka bir 423 ya da 503 durdurma değildir ve eski yolundan gider. 503 bilerek
/// seçilmedi: istemci kitaplığı 503 alan okumayı üç kez daha dener.
bool isServicePausedError(Object error) =>
    error is PostgrestException &&
    error.code == kServicePausedCode &&
    error.message == kServicePausedMessage;

/// Yeniden denemenin anlamı olmayan iki ret: kota doldu, sunucu durdurdu.
bool isSyncBlocked(Object error) =>
    isSyncQuotaExceeded(error) || isServicePausedError(error);

/// Aktif kapsamda sunucu senkronu durdurmuş ve bekleme süresi dolmamış mı?
/// Damga yalnız başarılı senkronda silinir.
bool servicePauseActive() {
  if (!HiveService.isInitialized) return false;
  final at = HiveService.readScopedMeta()['syncServicePausedAtEpochMs'];
  if (at is! int) return false;
  final pausedFor = DateTime.now().millisecondsSinceEpoch - at;
  // Saat geri alınmışsa (negatif süre) bekleme sonsuza uzamasın.
  return pausedFor >= 0 && pausedFor < kServicePauseWindow.inMilliseconds;
}

/// [isSyncBlocked] bir reddi kaydeder. Yerel veri ve bekleyen yazımlar olduğu
/// gibi kalır (silinmez, imleç ilerlemez); otomatik senkron kotada
/// `SyncService.quotaPauseWindow`, durdurmada [kServicePauseWindow] boyunca
/// durur. Kayda yalnız sabit kod yazılır, sunucu metni ve DETAIL saklanmaz.
Future<void> recordSyncBlock(Object error) async {
  final paused = isServicePausedError(error);
  final now = DateTime.now().millisecondsSinceEpoch;
  final status = paused ? kSyncStatusServicePaused : kSyncStatusQuotaExceeded;
  final code = paused ? kSyncErrServer : kSyncQuotaMessage;
  // Each key is written by name: the guard of the account keys reads them.
  await HiveService.updateScopedMeta({
    'syncStatus': status,
    'lastSyncError': code,
    if (paused) 'syncServicePausedAtEpochMs': now,
    if (!paused) 'syncQuotaBlockedAtEpochMs': now,
  });
  await HiveService.appendSyncLog({'at': now, 'status': status, 'code': code});
}
