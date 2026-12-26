/// Uzun çevrimdışı kalan cihazın silinmiş kaydı diriltmesine karşı koruma
/// (docs/CLOUD_SYNC_QUOTA_POLICY.md §3 "Açık risk").
///
/// Sunucu temizliği, bekleme süresini aşmış silinmiş satırları kalıcı siler;
/// o süreden uzun çevrimdışı kalan bir cihaz silmeyi hiç göremez. Yerelinde duran
/// kayıt sunucuda yokken "yeni kayıt" gibi geri yazılırsa silinmiş veri dirilir.
///
/// Sunucu bekleme süresi varsayılan 180 gün, alt sınırı 30 gündür (SQL taslağı).
/// İstemci sunucunun ayarını bilemez; en kötü durum olan alt sınır eşik alınır.
const Duration kSyncOfflineGuardThreshold = Duration(days: 30);

/// Hesap kapsamlı meta anahtarı: tutulan (geri yazılmayan) kayıtlar,
/// kimlik → tutulduğu andaki `updatedAt` (ms). Kayıt düzenlenince ya da
/// sunucuda belirince listeden düşer.
const String kResurrectionHeldMetaKey = 'syncResurrectionHeld';

/// Account meta key: the clock of this device when its last sync was complete.
const String kSyncRunAtMetaKey = 'syncRunAtEpochMs';

/// The cursor as the guard may use it. Another device whose clock runs ahead
/// pushes the cursor into the future; a tracker made here after the last sync
/// would then count as "synced before, so deleted elsewhere" (L2-131).
int guardCursorEpochMs(Map<String, dynamic> meta, int cursorEpochMs) {
  final ranAt = meta[kSyncRunAtMetaKey];
  return ranAt is int && ranAt > 0 && ranAt < cursorEpochMs
      ? ranAt
      : cursorEpochMs;
}

/// Son başarılı senkron imleci eşikten eskiyse cihaz "uzun çevrimdışı"dır.
/// İmleç 0 = hiç senkronlanmamış cihaz (silinmiş kaydı olamaz): koruma kapalı.
bool isOfflineBeyondTombstoneRetention({
  required int lastSyncEpochMs,
  required int nowEpochMs,
}) =>
    lastSyncEpochMs > 0 &&
    nowEpochMs - lastSyncEpochMs > kSyncOfflineGuardThreshold.inMilliseconds;

/// Kesim noktası: imleç ve "şimdi − eşik"in küçüğü. İmleç gelecek tarihli uzak
/// `updatedAt` ya da geri alınmış saat yüzünden ileri kayabilir; yeni (eşikten
/// genç) kayıt hiçbir zaman silinmiş sayılmaz.
int resurrectionCutoffEpochMs({
  required int cursorEpochMs,
  required int nowEpochMs,
}) {
  final youngest = nowEpochMs - kSyncOfflineGuardThreshold.inMilliseconds;
  return cursorEpochMs < youngest ? cursorEpochMs : youngest;
}

/// Kayıt geri yazılmamalı mı?
///
/// Sunucuda yok VE son başarılı senkrondan beri yerelde değişmemiş (bekleyen
/// yerel değişiklik yok, `updatedAt` kesim noktasını geçmiyor) kayıt, önceki
/// senkronda sunucuyla eşitlenmişti: yokluğu "başka cihaz sildi, tombstone
/// temizlendi" demektir. Kesimden sonra oluşturulan/düzenlenen kayıt gerçekten
/// yenidir ve yüklenir.
bool mustNotResurrect({
  required Set<String> remoteIds,
  required String id,
  required int updatedAtEpochMs,
  required int cutoffEpochMs,
  bool hasPendingLocalChange = false,
}) =>
    !hasPendingLocalChange &&
    updatedAtEpochMs <= cutoffEpochMs &&
    !remoteIds.contains(id);
