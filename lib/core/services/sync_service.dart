import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' as foundation;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/domain/category_models.dart' as models;
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/sync/conflict_resolver.dart';
import 'package:lifeos/core/services/supabase_dtos.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/core/services/tracker_erasure_service.dart';
import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/core/crypto/sync_envelope.dart';
import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_flags.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/sync_offline_guard.dart';
import 'package:lifeos/core/sync/sync_quota.dart';
import 'package:lifeos/core/sync/sync_resync.dart';

@foundation.immutable
class EncryptedPushCursorState {
  const EncryptedPushCursorState({
    required this.maxAcceptedAtEpochMs,
    this.hadSkippedWrite = false,
  });

  final int maxAcceptedAtEpochMs;
  final bool hadSkippedWrite;

  EncryptedPushCursorState record({
    required int candidateUpdatedAtEpochMs,
    required EncryptedSyncWriteOutcome outcome,
  }) {
    if (outcome == EncryptedSyncWriteOutcome.skipped) {
      return EncryptedPushCursorState(
        maxAcceptedAtEpochMs: maxAcceptedAtEpochMs,
        hadSkippedWrite: true,
      );
    }
    return EncryptedPushCursorState(
      maxAcceptedAtEpochMs: candidateUpdatedAtEpochMs > maxAcceptedAtEpochMs
          ? candidateUpdatedAtEpochMs
          : maxAcceptedAtEpochMs,
      hadSkippedWrite: hadSkippedWrite,
    );
  }
}

@foundation.visibleForTesting
int encryptedSyncNextRunCursor({
  required int previousCursor,
  required int maxSeen,
  required int wallClockNow,
  required bool hadSkippedWrite,
}) {
  if (hadSkippedWrite) return previousCursor;
  return maxSeen > wallClockNow ? maxSeen : wallClockNow;
}

class SyncService {
  @foundation.visibleForTesting
  static SupabaseClient? clientForTesting;

  static SupabaseClient get _client =>
      clientForTesting ?? SupabaseService.client;
  static bool get _isConfigured =>
      clientForTesting != null || SupabaseService.isConfigured;

  static bool _started = false;
  static bool _syncing = false;
  static Timer? _timer;
  static Timer? _debounce;
  static foundation.VoidCallback? _onDataChanged;
  static Duration _interval = const Duration(minutes: 1);
  static StreamSubscription<AuthState>? _authSub;

  static void setOnDataChanged(foundation.VoidCallback callback) {
    _onDataChanged = callback;
  }

  static void removeOnDataChanged(foundation.VoidCallback callback) {
    if (identical(_onDataChanged, callback)) _onDataChanged = null;
  }

  /// Yalnız testler: senkron motorunu sınayan testler bayrağı açar.
  @foundation.visibleForTesting
  static bool? debugCloudSyncAvailableOverride;

  static bool get cloudSyncAvailable =>
      debugCloudSyncAvailableOverride ?? kCloudSyncAvailable;

  static bool get isEnabled {
    if (!cloudSyncAvailable) return false;
    if (!HiveService.isInitialized) return false;
    final meta = HiveService.readScopedMeta();
    return (meta['syncEnabled'] as bool? ?? false) &&
        !kE2E &&
        _isConfigured &&
        isAuthenticated;
  }

  static Future<void> setEnabled(bool enabled) async {
    await HiveService.updateScopedMeta({
      'syncEnabled': enabled && cloudSyncAvailable,
    });
  }

  /// 26 Temmuz 2026'dan önceki sürümlerde giriş yapmak senkronu kendiliğinden
  /// açıyordu (e69d14e1 öncesi); o kullanıcılarda tercih hâlâ `true` olabilir.
  /// Senkron bu sürümde sunulmadığı için tercih kalıcı olarak sıfırlanır.
  static Future<void> dropUnavailableSyncPreference() async {
    if (cloudSyncAvailable || !HiveService.isInitialized) return;
    final meta = HiveService.readScopedMeta();
    if (meta['syncEnabled'] == true) {
      await HiveService.updateScopedMeta({'syncEnabled': false});
    }
  }

  /// Sunucu kotası dolunca otomatik senkron bu süre duraklar (kota ancak kullanıcı
  /// kayıt silince ya da limit yükselince boşalır; dakikada bir vurmanın anlamı yok).
  /// Elle "şimdi senkronla" her zaman dener.
  static const Duration quotaPauseWindow = Duration(hours: 24);

  /// Aktif kapsamda kota reddi alınmış ve duraklatma süresi dolmamış mı?
  static bool get isQuotaBlocked {
    if (!HiveService.isInitialized) return false;
    final meta = HiveService.readScopedMeta();
    // Duraklama son denemenin durumundan değil kota damgasından okunur: elle
    // "şimdi senkronla" geçici hatayla (çevrimdışı/sunucu) `error`a düşse bile
    // kota hâlâ boşalmış sayılmaz. Damga yalnız başarılı senkronda silinir.
    final at = meta['syncQuotaBlockedAtEpochMs'];
    if (at is! int) return meta['syncStatus'] == kSyncStatusQuotaExceeded;
    final blockedFor = DateTime.now().millisecondsSinceEpoch - at;
    // Saat geri alınmışsa (negatif süre) duraklama sonsuza uzamasın.
    return blockedFor >= 0 && blockedFor < quotaPauseWindow.inMilliseconds;
  }

  static bool get isAuthenticated =>
      _isConfigured && _client.auth.currentUser != null;

  static Future<void> startBackground() async {
    if (_started || !SupabaseService.isConfigured || kE2E) return;
    _started = true;
    await SupabaseService.initialize();
    _authSub ??= SupabaseService.client.auth.onAuthStateChange.listen((data) {
      if (data.session != null && isEnabled) {
        _timer ??= Timer.periodic(_interval, (_) => syncNow());
        syncNow();
      } else if (data.session == null) {
        _timer?.cancel();
        _timer = null;
      }
    });
    if (!isEnabled) return;
    syncNow();
    _timer = Timer.periodic(_interval, (_) => syncNow());
  }

  static void stopBackground() {
    _debounce?.cancel();
    _debounce = null;
    _timer?.cancel();
    _timer = null;
    _started = false;
  }

  static void setInterval(Duration interval) {
    _interval = interval;
    if (_timer != null) {
      _timer?.cancel();
      _timer = Timer.periodic(_interval, (_) => syncNow());
    }
  }

  static Future<void> scheduleSync({
    Duration delay = const Duration(seconds: 4),
  }) async {
    if (!isEnabled) return;
    _debounce?.cancel();
    _debounce = Timer(delay, () => syncNow());
  }

  /// [manual]: kullanıcı eylemi (Ayarlar → şimdi senkronla). Kota duraklaması
  /// yalnız otomatik tetikleyicileri (zamanlayıcı, yerel yazım, oturum) durdurur.
  static Future<void> syncNow({bool manual = false}) async {
    if (!cloudSyncAvailable) {
      await dropUnavailableSyncPreference();
      return;
    }
    if (_syncing || !isEnabled) return;
    if (!manual && isQuotaBlocked) return;
    final lifetime = _SyncLifetime(_client);
    if (!lifetime.isCurrent) return;
    _syncing = true;
    try {
      await lifetime.local(() => _setStatus('syncing', null));
      final result = await _syncOnce(lifetime);
      await _completeSync(lifetime, result);
    } on BackupOperationCancelled {
      // The old operation must not retry, publish or mark another scope failed.
      return;
    } on _SyncHistoryNeedsReview catch (e) {
      try {
        await _recordFailure(lifetime, e);
      } on BackupOperationCancelled {
        return;
      }
    } catch (error) {
      try {
        lifetime.checkCurrent();
        // Kota reddi geçici değildir: yeniden deneme yok, kendi durumu var.
        if (isSyncQuotaExceeded(error)) {
          await _recordQuotaBlock(lifetime);
          return;
        }
        await _retryOnce(lifetime);
      } on BackupOperationCancelled {
        return;
      } catch (retryError) {
        try {
          if (isSyncQuotaExceeded(retryError)) {
            await _recordQuotaBlock(lifetime);
            return;
          }
          await _recordFailure(lifetime, retryError);
        } on BackupOperationCancelled {
          return;
        }
      }
    } finally {
      _syncing = false;
    }
  }

  /// Diriltme korumasının tuttuğu (geri yazılmayan) kayıt sayısı; 0 = tutulan yok.
  static int get heldResurrectionCount =>
      HiveService.isInitialized ? _readResurrectionHeld().length : 0;

  /// Yerel kayıtların karar özeti (izleyici/bitki/plan) + kimlik → tür.
  static List<ResyncLocal> _resyncLocals() => [
    for (final raw in HiveService.readTrackers())
      () {
        final t = models.Tracker.fromMap(raw);
        return ResyncLocal(
          id: t.id,
          kind: ResyncKind.tracker,
          updatedAtEpochMs: t.updatedAtEpochMs,
        );
      }(),
    for (final raw in HiveService.readTrackerEntries())
      () {
        final e = models.TrackerEntry.fromMap(raw);
        return ResyncLocal(
          id: e.id,
          kind: ResyncKind.entry,
          updatedAtEpochMs: e.updatedAtEpochMs,
          pendingLocalChange: raw['localSyncPending'] == true,
          parentId: e.trackerId,
        );
      }(),
    for (final raw in HiveService.readTrackerPlans())
      () {
        final p = models.TrackerPlan.fromMap(raw);
        return ResyncLocal(
          id: p.id,
          kind: ResyncKind.plan,
          updatedAtEpochMs: p.updatedAtEpochMs,
          parentId: p.trackerId,
        );
      }(),
  ];

  /// Kaydın şu anki özeti (silmeden hemen önce yeniden okunur).
  static ResyncLocal? _freshLocal(ResyncLocal r) {
    for (final f in _resyncLocals()) {
      if (f.id == r.id) return f;
    }
    return null;
  }

  /// Yedek geçmişi: son 3 çalıştırma tutulur; yenisi eskisini ezmez. Aynı
  /// çalıştırma kendi girdisini günceller (silmeden önce genişletilir).
  static Future<void> _persistResyncBackup(
    _SyncLifetime lifetime,
    String runId,
    Map<String, Map<String, dynamic>> raws,
    Map<String, ResyncLocal> byId,
  ) async {
    final existing = HiveService.readScopedMeta()[kResyncBackupMetaKey];
    final runs = <String, dynamic>{
      if (existing is Map)
        for (final e in existing.entries) e.key.toString(): e.value,
    };
    runs[runId] = {
      'at': DateTime.now().millisecondsSinceEpoch,
      'records': raws.map(
        (id, raw) => MapEntry(id, {'kind': byId[id]!.kind.name, 'record': raw}),
      ),
    };
    final keep = runs.keys.toList()..sort();
    while (keep.length > 3) {
      runs.remove(keep.removeAt(0));
    }
    await lifetime.local(
      () => HiveService.updateScopedMeta({kResyncBackupMetaKey: runs}),
    );
  }

  static Map<String, dynamic>? _rawFor(ResyncLocal r) => switch (r.kind) {
    ResyncKind.tracker => HiveService.readTracker(r.id),
    ResyncKind.entry => HiveService.readEntry(r.id),
    ResyncKind.plan => HiveService.readTrackerPlan(r.id),
  };

  static Future<void> _deleteLocal(ResyncLocal r) => switch (r.kind) {
    ResyncKind.tracker => HiveService.deleteTracker(r.id),
    ResyncKind.entry => HiveService.deleteTrackerEntry(r.id),
    ResyncKind.plan => HiveService.deleteTrackerPlan(r.id),
  };

  /// "Yeniden eşitle" (kullanıcı eylemi; diriltme korumasından çıkış).
  /// 1) Gönderilmemiş yerel değişiklikler + tutulan kayıtlar yedeğe (silinmez),
  /// 2) sunucudan tam çekim, sunucu otorite (silinmiş dirilmez; sunucuda olmayan
  /// tutulan kayıt yerelden kalkar, yedekte durur), 3) yedekteki gönderilmemiş
  /// değişiklikler yeniden kuyruğa; sunucuda tombstone'lu kimliğe ait
  /// güncellemeler atılır ve sayısı döner. Şifreli senkron kapalıysa null.
  static Future<ResyncResult?> resync() async {
    if (!cloudSyncAvailable || !isEnabled || !EncryptedSyncFlags.isEnabled) {
      return null;
    }
    if (_syncing) return null;
    final lifetime = _SyncLifetime(_client);
    if (!lifetime.isCurrent) return null;
    _syncing = true;
    ResyncResult? result;
    try {
      await lifetime.local(() => _setStatus('syncing', null));
      final userId = lifetime.userId;
      final deviceId = await lifetime.local(
        DeviceIdService.getOrCreateDeviceId,
      );
      final cursor = _getLastSyncForUser(userId);
      final heldMap = _readResurrectionHeld();

      // 1) Yedek (çekim yerel kaydı ezebilir; önce al).
      final before = _resyncLocals();
      final selection = selectResyncBackup(
        local: before,
        heldIds: heldMap.keys.toSet(),
        cursorEpochMs: cursor,
      );
      final byId = {for (final r in before) r.id: r};
      final beforeUpdated = {for (final r in before) r.id: r.updatedAtEpochMs};
      final backup = <String, Map<String, dynamic>>{
        for (final id in selection.backupIds)
          if (_rawFor(byId[id]!) != null) id: _rawFor(byId[id]!)!,
      };
      final runId = DateTime.now().millisecondsSinceEpoch.toString().padLeft(
        16,
        '0',
      );
      await _persistResyncBackup(lifetime, runId, backup, byId);

      // 2) Tam çekim; sunucu otorite.
      final observed = _PlainSyncSnapshot();
      await _pullRemoteEncrypted(
        lifetime,
        userId,
        deviceId,
        cursor,
        SyncConflictStats(),
        observed,
      );
      lifetime.checkCurrent();

      // 3) Plan: sunucuda olmayan tutulanlar kalkar; tombstone'lu güncellemeler
      // atılır; kalanlar normal gönderim kuyruğunda kalır.
      final after = _resyncLocals();
      final afterById = {for (final r in after) r.id: r};
      final plan = planResyncAfterPull(
        selection: selection,
        remoteIds: observed.remoteEncryptedIds,
        remoteTombstoneIds: observed.remoteTombstoneIds,
        absentUnchanged: absentUnchangedAfterPull(
          local: after,
          remoteIds: observed.remoteEncryptedIds,
          cursorEpochMs: cursor,
          nowEpochMs: DateTime.now().millisecondsSinceEpoch,
        ),
      );
      // Silinecekler: sunucuda olmayan tutulanlar + tombstone'lu güncellemeler,
      // ve silinen tracker'ın çocukları (yetim kayıt sunucuya gitmesin).
      // Çekim sırasında kullanıcı düzenlediyse (updatedAt/bekleyen değişti) o
      // kayıt silinmez. Karşılaştırma ÇEKİM ÖNCESİ özetle yapılır (`byId`):
      // `after` çekimden sonra kurulduğu için çekim sırasındaki düzenlemeyi zaten
      // içerir; onunla kıyaslamak düzenlemeyi görmezdi. Çekim öncesi özeti
      // olmayan (çekim sırasında doğan) kayıt silinmez.
      final toDelete = <String, ResyncLocal>{};
      bool unchangedSincePull(ResyncLocal r) {
        final prior = byId[r.id];
        final fresh = _freshLocal(r);
        return prior != null &&
            fresh != null &&
            fresh.updatedAtEpochMs == prior.updatedAtEpochMs &&
            fresh.pendingLocalChange == prior.pendingLocalChange;
      }

      void markChildren(String trackerId) {
        for (final child in after) {
          if (child.parentId == trackerId && unchangedSincePull(child)) {
            toDelete[child.id] = child;
          }
        }
      }

      void mark(String id) {
        final r = afterById[id];
        if (r == null || !unchangedSincePull(r)) return;
        toDelete[id] = r;
        if (r.kind == ResyncKind.tracker) markChildren(id);
      }

      plan.removeAbsent.forEach(mark);
      plan.discardTombstoned.forEach(mark);
      // Çekim tracker'ı tombstone ile zaten sildiyse (`deleteTracker` çocukları
      // silmez) altındaki yerel çocuklar yetim kalır ve son `syncNow` ile
      // yüklenirdi: çekim ÖNCESİ tracker listesinden bulunup temizlenir.
      for (final t in before) {
        if (t.kind == ResyncKind.tracker &&
            !afterById.containsKey(t.id) &&
            observed.remoteTombstoneIds.contains(t.id)) {
          markChildren(t.id);
        }
      }
      // Silmeden ÖNCE genişletilmiş yedek kalıcı yazılır (silinen her kayıt
      // yedekte); yazım başarısızsa silmeye geçilmez.
      for (final r in toDelete.values) {
        final raw = _rawFor(r);
        if (raw != null) {
          backup[r.id] = raw;
          byId[r.id] = r;
        }
      }
      await _persistResyncBackup(lifetime, runId, backup, byId);
      for (final r in toDelete.values) {
        await lifetime.local(() => _deleteLocal(r));
      }
      // Sayılar: atılan = tombstone'lu kimliğe ait gönderilmemiş güncellemeler
      // (çekim yerel kaydı zaten sildiyse de sayılır); yeniden gönderilecek =
      // hâlâ gönderilmemiş kalan değişiklikler.
      final discarded = plan.discardTombstoned.length;
      final removed = plan.removeAbsent
          .where((id) => toDelete.containsKey(id))
          .length;
      final requeued = plan.requeue.where((id) {
        final r = afterById[id];
        return r != null &&
            !toDelete.containsKey(id) &&
            // Çekim kaydı sunucu sürümüyle değiştirdiyse (updatedAt oynadı)
            // gönderilecek yerel değişiklik kalmamıştır.
            r.updatedAtEpochMs == beforeUpdated[id];
      }).length;
      await lifetime.local(
        () => HiveService.updateScopedMeta({
          kResurrectionHeldMetaKey: <String, int>{},
        }),
      );
      result = ResyncResult(
        backedUp: backup.length,
        removedAbsent: removed,
        discardedTombstoned: discarded,
        requeued: requeued,
      );
    } on BackupOperationCancelled {
      return null;
    } catch (error) {
      try {
        await _recordFailure(lifetime, error);
      } on BackupOperationCancelled {
        // eski işlem: sessiz
      }
      return null;
    } finally {
      _syncing = false;
    }
    // 4) Yeniden kuyruğa alınan değişiklikler normal gönderimle gider. Kullanıcı
    // eylemidir: kota duraklaması bu son gönderimi atlatmamalı (bkz. #346).
    await syncNow(manual: true);
    return result;
  }

  static Future<void> markSyncedNow() async {
    if (!_isConfigured) return;
    final lifetime = _SyncLifetime(_client);
    if (!lifetime.isCurrent) return;
    try {
      final now = DateTime.now().millisecondsSinceEpoch;
      await lifetime.local(() => _setLastSyncForUser(lifetime.userId, now));
      await lifetime.local(() => _setStatus('success', null));
      lifetime.checkCurrent();
      _onDataChanged?.call();
    } on BackupOperationCancelled {
      return;
    }
  }

  static Future<_SyncResult> _syncOnce(_SyncLifetime lifetime) async {
    final deviceId = await lifetime.local(DeviceIdService.getOrCreateDeviceId);
    lifetime.checkCurrent();
    if (!await TrackerErasureService.synchronize(client: lifetime.client)) {
      throw StateError('Remote erasure verification pending');
    }
    lifetime.checkCurrent();
    final userId = lifetime.userId;
    final lastSync = _getLastSyncForUser(userId);

    final stats = SyncConflictStats();
    final observed = _PlainSyncSnapshot();
    final pullMax = await _pullRemote(
      lifetime,
      userId,
      deviceId,
      lastSync,
      stats,
      observed,
    );
    lifetime.checkCurrent();
    // LIFEOS-P0-02 (roadmap §6.2/§9): while EncryptedSyncFlags is enabled,
    // writes go to encrypted_sync_records instead of plaintext trackers/
    // tracker_entries — "plaintext write yalnız migration rollback
    // penceresinde açık". Flag defaults OFF (see encrypted_sync_flags.dart);
    // this branch is unreachable in current production until a session
    // deliberately opts in.
    final int pushMax;
    var hadSkippedEncryptedWrite = false;
    if (EncryptedSyncFlags.isEnabled) {
      // Bekleme süresinden uzun çevrimdışı cihaz: sunucudan temizlenmiş bir
      // silmeyi görmemiş olabilir; sunucuda olmayan, değişmemiş kayıt geri
      // yazılmaz (bkz. sync_offline_guard.dart). Tutulan kayıtlar kalıcı listede
      // durur: sonraki senkron imleci ilerletse de diriltilmezler.
      final offlineTooLong = isOfflineBeyondTombstoneRetention(
        lastSyncEpochMs: lastSync,
        nowEpochMs: DateTime.now().millisecondsSinceEpoch,
      );
      final heldMap = _readResurrectionHeld();
      final heldBefore = jsonEncode(heldMap);
      final heldBeforeCount = heldMap.length;
      final encryptedPush = await _pushLocalEncrypted(
        lifetime,
        userId,
        deviceId,
        lastSync,
        remoteIds: observed.remoteEncryptedIds,
        guardActive: offlineTooLong,
        held: heldMap,
      );
      pushMax = encryptedPush.maxAcceptedAtEpochMs;
      hadSkippedEncryptedWrite = encryptedPush.hadSkippedWrite;
      if (jsonEncode(heldMap) != heldBefore) {
        await lifetime.local(
          () =>
              HiveService.updateScopedMeta({kResurrectionHeldMetaKey: heldMap}),
        );
        if (heldMap.length > heldBeforeCount) {
          await lifetime.local(
            () => HiveService.appendSyncLog({
              'at': DateTime.now().millisecondsSinceEpoch,
              'status': 'held_resurrection',
              'count': heldMap.length - heldBeforeCount,
            }),
          );
        }
      }
    } else {
      pushMax = await _pushLocal(
        lifetime,
        userId,
        deviceId,
        lastSync,
        stats,
        observed,
      );
    }
    // Display windows never authorize deleting the persisted history.
    final maxSeen = pullMax > pushMax ? pullMax : pushMax;
    return _SyncResult(
      maxSeen,
      stats,
      previousCursor: lastSync,
      hadSkippedEncryptedWrite: hadSkippedEncryptedWrite,
      hadUnreadableEncryptedRows: observed.hadUnreadableEncryptedRows,
    );
  }

  static Future<void> _retryOnce(_SyncLifetime lifetime) async {
    await Future<void>.delayed(const Duration(seconds: 2));
    lifetime.checkCurrent();
    final result = await _syncOnce(lifetime);
    await _completeSync(lifetime, result);
  }

  static Future<void> _completeSync(
    _SyncLifetime lifetime,
    _SyncResult result,
  ) async {
    lifetime.checkCurrent();
    // Diriltme korumasının bilinçli tuttuğu kayıt yüklenmez ve onaylanmaz; bekleme
    // bayrağı o yüzden sürer. Bu "ertelenmiş revizyon" değildir: yoksa her senkron
    // aynı hatayla düşer, imleç ilerlemez (kilitlenme). Düzenlenirse tutma
    // kalkar, kayıt yüklenir ve bayrak onayla iner.
    final intentionallyHeld = _readResurrectionHeld();
    if (result.hadSkippedEncryptedWrite ||
        result.hadUnreadableEncryptedRows ||
        HiveService.readTrackerEntries().any(
          (row) =>
              row['localSyncPending'] == true &&
              !intentionallyHeld.containsKey(row['id']),
        )) {
      throw StateError('Sync has deferred revisions; retry required');
    }
    // This is completion/conflict metadata, never an inbound or outbound filter.
    final nextSyncAt = encryptedSyncNextRunCursor(
      previousCursor: result.previousCursor,
      maxSeen: result.maxSeen,
      wallClockNow: DateTime.now().millisecondsSinceEpoch,
      hadSkippedWrite: result.hadSkippedEncryptedWrite,
    );
    await lifetime.local(
      () => _setLastSyncForUser(lifetime.userId, nextSyncAt),
    );
    await lifetime.local(() => _setStatus('success', null));
    await lifetime.local(
      () => HiveService.appendSyncLog({
        'at': DateTime.now().millisecondsSinceEpoch,
        'status': 'ok',
      }),
    );
    await lifetime.local(() => _logConflictStats(result.stats));
    lifetime.checkCurrent();
    _onDataChanged?.call();
  }

  static Future<void> _recordFailure(
    _SyncLifetime lifetime,
    Object error,
  ) async {
    await lifetime.local(() => _setStatus('error', error.toString()));
    await lifetime.local(
      () => HiveService.appendSyncLog({
        'at': DateTime.now().millisecondsSinceEpoch,
        'status': 'error',
        'message': error.toString(),
      }),
    );
  }

  /// Kota reddi: durum `quota_exceeded`, yerel veri ve bekleyen yazımlar olduğu
  /// gibi kalır (silinmez, imleç ilerlemez); otomatik senkron [quotaPauseWindow]
  /// boyunca durur. Hata iletisi sabit sözleşme kodudur, DETAIL saklanmaz.
  static Future<void> _recordQuotaBlock(_SyncLifetime lifetime) async {
    await lifetime.local(
      () => HiveService.updateScopedMeta({
        'syncStatus': kSyncStatusQuotaExceeded,
        'lastSyncError': kSyncQuotaMessage,
        'syncQuotaBlockedAtEpochMs': DateTime.now().millisecondsSinceEpoch,
      }),
    );
    await lifetime.local(
      () => HiveService.appendSyncLog({
        'at': DateTime.now().millisecondsSinceEpoch,
        'status': kSyncStatusQuotaExceeded,
        'message': kSyncQuotaMessage,
      }),
    );
  }

  static int _getLastSyncForUser(String userId) {
    final meta = HiveService.readScopedMeta();
    return (meta['lastSyncAtEpochMs'] as int?) ?? 0;
  }

  static Future<void> _setLastSyncForUser(String userId, int value) async {
    await HiveService.updateScopedMeta({'lastSyncAtEpochMs': value});
  }

  static Future<void> _setStatus(String status, String? error) async {
    await HiveService.updateScopedMeta({
      'syncStatus': status,
      'lastSyncError': error,
      // Başarılı senkron kotanın boşaldığını kanıtlar; duraklama damgası yalnız
      // burada kalkar (başarısız deneme onu korur, bkz. [isQuotaBlocked]).
      if (status == 'success') 'syncQuotaBlockedAtEpochMs': null,
    });
  }

  static Future<int> _pullRemote(
    _SyncLifetime lifetime,
    String userId,
    String deviceId,
    int lastSync,
    SyncConflictStats stats,
    _PlainSyncSnapshot observed,
  ) async {
    lifetime.checkCurrent();
    // updated_at is an author timestamp, not an arrival/change sequence. A
    // late offline upload can be older than our last successful wall clock.
    // Reconcile the complete owner scope on each run until a server-issued
    // change sequence exists. Stable ID keysets also survive server row caps.
    int maxSeen = lastSync;
    await for (final row in _remotePages(lifetime, 'trackers', userId)) {
      final dto = TrackerDto.fromRow(row);
      observed.trackers[dto.id] = dto.toLocal();
      maxSeen = _maxIso(maxSeen, dto.updatedAtIso);
      await lifetime.local(() => _applyRemoteTracker(dto, deviceId));
    }
    await for (final row in _remotePages(lifetime, 'tracker_entries', userId)) {
      final dto = TrackerEntryDto.fromRow(row);
      observed.entries[dto.id] = dto.toLocal();
      maxSeen = _maxIso(maxSeen, dto.updatedAtIso);
      await lifetime.local(
        () => _applyRemoteEntry(
          dto,
          deviceId,
          lastSync,
          stats,
          lifetime.checkCurrent,
        ),
      );
    }

    // LIFEOS-P0-02: dual-read — pull encrypted_sync_records too, so a
    // device that has already migrated still sees what other devices
    // wrote there, on top of the plaintext pull above. Gated by the same
    // flag as the push side (see _syncOnce); with the flag off (current
    // production default) this table is unconditionally empty for every
    // user anyway, since nothing has ever written to it.
    lifetime.checkCurrent();
    if (EncryptedSyncFlags.isEnabled) {
      final encryptedMax = await _pullRemoteEncrypted(
        lifetime,
        userId,
        deviceId,
        lastSync,
        stats,
        observed,
      );
      if (encryptedMax > maxSeen) maxSeen = encryptedMax;
    }
    return maxSeen;
  }

  static Stream<Map<String, dynamic>> _remotePages(
    _SyncLifetime lifetime,
    String table,
    String userId,
  ) async* {
    String? afterId;
    for (var page = 0; page < 1000; page++) {
      lifetime.checkCurrent();
      var query = lifetime.client.from(table).select().eq('user_id', userId);
      if (afterId != null) query = query.gt('id', afterId);
      final rows = await query
          .order('id', ascending: true)
          .limit(200)
          .timeout(const Duration(seconds: 15));
      lifetime.checkCurrent();
      if (rows.isEmpty) return;
      for (final raw in rows) {
        lifetime.checkCurrent();
        final row = Map<String, dynamic>.from(raw);
        final id = row['id'];
        if (id is! String ||
            id.isEmpty ||
            (afterId != null && id.compareTo(afterId) <= 0) ||
            row['user_id'] != userId) {
          throw StateError('Invalid sync page ordering or owner');
        }
        afterId = id;
        yield row;
      }
      // A server may enforce a cap below 200. A short page is not completion;
      // only an empty page after the last observed key proves this pass ended.
      // Inserts behind the key are found by the next full reconciliation.
    }
    throw StateError('Sync page budget exhausted before completion');
  }

  /// LIFEOS-P0-02 dual-read: decrypts and applies encrypted_sync_records
  /// rows via NEW, encrypted-path-specific apply methods (below) rather
  /// than reusing _applyRemoteTracker/_applyRemoteEntry — those are the
  /// existing, live, untested-but-proven-in-production plaintext path;
  /// duplicating their (small) conflict-resolution logic here keeps this
  /// new, unreviewed code from being able to affect it at all.
  static Future<int> _pullRemoteEncrypted(
    _SyncLifetime lifetime,
    String userId,
    String localDeviceId,
    int lastSync,
    SyncConflictStats stats,
    _PlainSyncSnapshot observed,
  ) async {
    lifetime.checkCurrent();
    final repo = EncryptedSyncRepository(
      lifetime.client,
      checkCurrent: lifetime.checkCurrent,
    );
    final result = await repo.pullAll(
      userId: userId,
      keyResolver: (owner, version) =>
          lifetime.local(() => SyncKeyService.getKeyForVersion(owner, version)),
    );
    lifetime.checkCurrent();
    // Sunucuda var olan her kimlik (çözülemeyenler dahil): diriltme korumasının
    // "sunucuda yok" kararı yalnız bu kümeye dayanır.
    observed.remoteEncryptedIds
      ..addAll(result.records.map((r) => r.meta.id))
      ..addAll(result.failedRowIds);
    observed.remoteTombstoneIds.addAll(
      result.records
          .where((r) => r.meta.recordType == 'tombstone')
          .map((r) => r.meta.id),
    );
    if (result.failedRowIds.isNotEmpty) {
      observed.hadUnreadableEncryptedRows = true;
      await lifetime.local(
        () => HiveService.appendLog({
          'level': 'warn',
          'tag': 'encrypted_sync',
          'message': 'undecryptable_rows_skipped',
          'timestamp': DateTime.now().toIso8601String(),
          'data': {
            'count': result.failedRowIds.length,
            'ids': result.failedRowIds,
          },
        }),
      );
    }
    var maxSeen = lastSync;
    for (final record in result.records) {
      final updatedMs = record.meta.updatedAt.millisecondsSinceEpoch;
      if (updatedMs > maxSeen) maxSeen = updatedMs;
      switch (record.meta.recordType) {
        case 'tracker':
          await lifetime.local(
            () => _applyRemoteEncryptedTracker(
              models.Tracker.fromMap(record.payload),
              record.meta.deviceId,
              localDeviceId,
            ),
          );
        case 'entry':
          await lifetime.local(
            () => _applyRemoteEncryptedEntry(
              models.TrackerEntry.fromMap(record.payload),
              record.meta.deviceId,
              localDeviceId,
              lastSync,
              stats,
              lifetime.checkCurrent,
            ),
          );
        case 'plan':
          await lifetime.local(
            () => _applyRemoteEncryptedPlan(record, lifetime.checkCurrent),
          );
        case 'tombstone':
          await lifetime.local(
            () => _applyRemoteEncryptedTombstone(record, lifetime.checkCurrent),
          );
        default:
          observed.hadUnreadableEncryptedRows = true;
          // Unknown future record kinds stay fail-closed until their local
          // apply semantics are explicitly implemented and tested.
          break;
      }
    }
    return maxSeen;
  }

  static Future<void> _applyRemoteEncryptedTracker(
    models.Tracker remote,
    String remoteDeviceId,
    String localDeviceId,
  ) async {
    if (remote.id.isEmpty || HiveService.isPermanentlyErased(remote.id)) return;
    final local = HiveService.readTracker(remote.id);
    final localModel = local == null ? null : models.Tracker.fromMap(local);
    if (local != null) {
      final localUpdated = local['updatedAtEpochMs'] as int? ?? 0;
      if (!_isRemoteNewer(
        remote.updatedAtEpochMs,
        localUpdated,
        remoteDeviceId,
        local['deviceId'] as String? ?? '',
        localContent: Map<String, dynamic>.from(local),
        remoteContent: remote.toMap(),
      )) {
        return;
      }
    }
    final merged = remote.toMap();
    if (localModel?.pinnedRank != null) {
      merged['pinnedRank'] = localModel!.pinnedRank;
    }
    if (localModel?.targetValue != null) {
      merged['targetValue'] = localModel!.targetValue;
    }
    if (localModel != null) {
      merged['targetDirection'] = localModel.targetDirection;
      merged['aggregation'] = localModel.aggregation;
    }
    await HiveService.writeTracker(remote.id, merged);
  }

  static Future<void> _applyRemoteEncryptedEntry(
    models.TrackerEntry remote,
    String remoteDeviceId,
    String localDeviceId,
    int lastSync,
    SyncConflictStats stats,
    void Function() checkCurrent,
  ) async {
    if (remote.id.isEmpty ||
        HiveService.isPermanentlyErased(
          remote.id,
          trackerId: remote.trackerId,
        )) {
      return;
    }
    final localMap = HiveService.readEntry(remote.id);
    if (localMap == null) {
      await HiveService.writeTrackerEntry(remote.id, remote.toMap());
      return;
    }
    final local = models.TrackerEntry.fromMap(localMap);
    if (!_shouldResolve(local, remote, lastSync)) {
      if (!_isRemoteNewer(
        remote.updatedAtEpochMs,
        local.updatedAtEpochMs,
        remoteDeviceId,
        local.deviceId ?? '',
        localContent: local.toMap(),
        remoteContent: remote.toMap(),
      )) {
        return;
      }
      await HiveService.writeTrackerEntry(remote.id, remote.toMap());
      return;
    }
    final result = ConflictResolver().resolveEntry(
      local: local,
      remote: remote,
      lastSyncedAtEpochMs: lastSync,
      localDeviceId: localDeviceId,
      remoteDeleted: false,
    );
    await _applyResolution(result, stats, checkCurrent);
  }

  @foundation.visibleForTesting
  static Future<void> applyRemoteEncryptedPlanForTesting(
    DecryptedSyncRecord record,
  ) => BackupLifecycle.run(
    (lease) => _applyRemoteEncryptedPlan(record, lease.checkCurrent),
  );

  static Future<void> _applyRemoteEncryptedPlan(
    DecryptedSyncRecord record,
    void Function() checkCurrent,
  ) async {
    if (record.meta.recordType != 'plan' ||
        record.meta.deletedAt != null ||
        record.meta.id.isEmpty) {
      return;
    }

    final models.TrackerPlan remote;
    try {
      remote = models.TrackerPlan.fromMap(record.payload);
    } catch (_) {
      return;
    }
    final remoteUpdated = record.meta.updatedAt.millisecondsSinceEpoch;
    if (remote.id != record.meta.id ||
        remote.updatedAtEpochMs != remoteUpdated ||
        (remote.deviceId ?? '') != record.meta.deviceId) {
      return;
    }

    final remoteMap = remote.toMap();
    if (HiveService.isPermanentlyErased(
      remote.id,
      trackerId: remote.trackerId,
    )) {
      return;
    }
    final remoteVersion = EncryptedSyncVersion(
      updatedAt: record.meta.updatedAt,
      deviceId: record.meta.deviceId,
      payload: remoteMap,
    );
    final localPlan = HiveService.readTrackerPlan(record.meta.id);
    if (localPlan != null &&
        compareEncryptedSyncVersions(
              remoteVersion,
              _localVersion(localPlan, 'updatedAtEpochMs'),
            ) <=
            0) {
      return;
    }
    final localTombstone = HiveService.readTombstone(record.meta.id);
    if (localTombstone != null &&
        compareEncryptedSyncVersions(
              remoteVersion,
              _localVersion(localTombstone, 'deletedAtEpochMs'),
            ) <=
            0) {
      return;
    }

    await HiveService.writeTrackerPlan(record.meta.id, remoteMap);
    checkCurrent();
    if (localTombstone != null) {
      await HiveService.deleteTombstone(record.meta.id);
    }
  }

  @foundation.visibleForTesting
  static Future<void> applyRemoteEncryptedTombstoneForTesting(
    DecryptedSyncRecord record,
  ) => BackupLifecycle.run(
    (lease) => _applyRemoteEncryptedTombstone(record, lease.checkCurrent),
  );

  static Future<void> _applyRemoteEncryptedTombstone(
    DecryptedSyncRecord record,
    void Function() checkCurrent,
  ) async {
    final tombstone = _validatedRemoteTombstone(record);
    if (tombstone == null) return;
    if (HiveService.isPermanentlyErased(record.meta.id)) return;

    final remoteVersion = EncryptedSyncVersion(
      updatedAt: record.meta.updatedAt,
      deviceId: record.meta.deviceId,
      payload: tombstone,
    );
    final localTombstone = HiveService.readTombstone(record.meta.id);
    if (localTombstone != null &&
        compareEncryptedSyncVersions(
              remoteVersion,
              _localVersion(localTombstone, 'deletedAtEpochMs'),
            ) <=
            0) {
      return;
    }

    final localLive = _readTombstonedEntity(
      tombstone['entityType'] as String,
      record.meta.id,
    );
    if (localLive != null &&
        compareEncryptedSyncVersions(
              remoteVersion,
              _localVersion(localLive, 'updatedAtEpochMs'),
            ) <=
            0) {
      return;
    }

    if (localLive != null) {
      await _deleteTombstonedEntity(
        tombstone['entityType'] as String,
        record.meta.id,
      );
    }
    checkCurrent();
    await HiveService.writeTombstoneRaw(tombstone);
  }

  static EncryptedSyncVersion _localVersion(
    Map<String, dynamic> payload,
    String timestampKey,
  ) {
    final timestamp = payload[timestampKey] as int? ?? 0;
    return EncryptedSyncVersion(
      updatedAt: DateTime.fromMillisecondsSinceEpoch(timestamp, isUtc: true),
      deviceId: payload['deviceId'] as String? ?? '',
      payload: payload,
    );
  }

  static Map<String, dynamic>? _validatedRemoteTombstone(
    DecryptedSyncRecord record,
  ) {
    if (record.meta.recordType != 'tombstone' || record.meta.id.isEmpty) {
      return null;
    }
    final id = record.payload['id'];
    final entityType = record.payload['entityType'];
    final deletedAt = record.payload['deletedAtEpochMs'];
    final deviceId = record.payload['deviceId'];
    final metaDeletedAt = record.meta.deletedAt?.millisecondsSinceEpoch;
    final metaUpdatedAt = record.meta.updatedAt.millisecondsSinceEpoch;
    if (id != record.meta.id ||
        entityType is! String ||
        !_supportedTombstoneEntityTypes.contains(entityType) ||
        deletedAt is! int ||
        deletedAt != metaUpdatedAt ||
        deletedAt != metaDeletedAt ||
        deviceId != record.meta.deviceId) {
      return null;
    }
    return <String, dynamic>{
      'id': id,
      'entityType': entityType,
      'deletedAtEpochMs': deletedAt,
      'deviceId': deviceId,
    };
  }

  static const Set<String> _supportedTombstoneEntityTypes = <String>{
    'tracker',
    'category',
    'entry',
    'tracker_entry',
    'category_entry',
    'plan',
    'tracker_plan',
    'category_plan',
  };

  static Map<String, dynamic>? _readTombstonedEntity(
    String entityType,
    String id,
  ) {
    switch (entityType) {
      case 'tracker':
      case 'category':
        return HiveService.readTracker(id);
      case 'entry':
      case 'tracker_entry':
      case 'category_entry':
        return HiveService.readEntry(id);
      case 'plan':
      case 'tracker_plan':
      case 'category_plan':
        return HiveService.readTrackerPlan(id);
    }
    return null;
  }

  static Future<void> _deleteTombstonedEntity(
    String entityType,
    String id,
  ) async {
    switch (entityType) {
      case 'tracker':
      case 'category':
        await HiveService.deleteTracker(id);
      case 'entry':
      case 'tracker_entry':
      case 'category_entry':
        await HiveService.deleteTrackerEntry(id);
      case 'plan':
      case 'tracker_plan':
      case 'category_plan':
        await HiveService.deleteTrackerPlan(id);
    }
  }

  /// LIFEOS-P0-02 encrypted push. KNOWN SIMPLIFICATION vs _pushLocal: this
  /// does a direct upsert per changed record with no read-before-write
  /// conflict check — two devices racing to write the SAME id both land,
  /// last network arrival wins outright, no merge. _pushLocal's entry
  /// path is careful about this (reads the remote row first, runs it
  /// through ConflictResolver); replicating that exactly for the
  /// encrypted table is deferred rather than rushed. Acceptable for now
  /// because EncryptedSyncFlags defaults OFF — this path is not reachable
  /// in production until a session deliberately enables it — but MUST be
  /// closed before that happens for real. Flagged in EVIDENCE-LEDGER.md.
  /// Fixed 2026-08-19 (independent R2 review of ac98fb3, self-found gap):
  /// `Tracker.toMap()` alone would leak `pinnedRank`/`targetValue`/
  /// `targetDirection`/`aggregation` into the synced payload — the
  /// plaintext path (`TrackerDto.toRow`) deliberately excludes exactly
  /// these four, because `_applyRemoteTracker`/`_applyRemoteEncryptedTracker`
  /// both treat them as LOCAL-ONLY (preserved from the existing local row
  /// on every remote apply, never overwritten by what's pulled). Pushing
  /// them here would let device A's pin/target silently override device
  /// B's on B's next pull. Strips the same four fields TrackerDto.toRow
  /// omits, keeping the encrypted and plaintext sync contracts aligned.
  static Map<String, dynamic> _encryptedTrackerPayload(models.Tracker t) {
    final map = t.toMap();
    map.remove('pinnedRank');
    map.remove('targetValue');
    map.remove('targetDirection');
    map.remove('aggregation');
    return map;
  }

  /// Diriltme korumasının kalıcı "tutulan kayıt" listesi (kimlik → tutulduğu
  /// andaki updatedAt). Hesap kapsamlı meta; bozuksa boş sayılır.
  static Map<String, int> _readResurrectionHeld() {
    final raw = HiveService.readScopedMeta()[kResurrectionHeldMetaKey];
    if (raw is! Map) return <String, int>{};
    return <String, int>{
      for (final e in raw.entries)
        if (e.key is String && e.value is int) e.key as String: e.value as int,
    };
  }

  static Future<EncryptedPushCursorState> _pushLocalEncrypted(
    _SyncLifetime lifetime,
    String userId,
    String deviceId,
    int lastSync, {
    Set<String> remoteIds = const <String>{},
    bool guardActive = false,
    Map<String, int>? held,
  }) async {
    final cutoff = resurrectionCutoffEpochMs(
      cursorEpochMs: lastSync,
      nowEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    // Sunucuda yok ve (a) önceden tutulmuş + değişmemiş, (b) ebeveyni tutulmuş
    // ya da (c) koruma açıkken silinmiş-sanılan kayıt geri yazılmaz. Sunucuda
    // beliren ya da kullanıcının düzenlediği (updatedAt değişen) kayıt serbest
    // kalır: düzenleme bilinçli yeni veridir, kilitlenme olmaz.
    bool hold(
      String id,
      int updatedAtEpochMs, {
      bool pending = false,
      String? parentId,
    }) {
      if (held == null) return false;
      if (remoteIds.contains(id)) {
        held.remove(id);
        return false;
      }
      if (parentId != null && held.containsKey(parentId)) {
        held[id] = updatedAtEpochMs;
        return true;
      }
      final prior = held[id];
      if (prior != null) {
        if (prior == updatedAtEpochMs) return true;
        held.remove(id);
        return false;
      }
      if (!guardActive) return false;
      if (mustNotResurrect(
        remoteIds: remoteIds,
        id: id,
        updatedAtEpochMs: updatedAtEpochMs,
        cutoffEpochMs: cutoff,
        hasPendingLocalChange: pending,
      )) {
        held[id] = updatedAtEpochMs;
        return true;
      }
      return false;
    }

    lifetime.checkCurrent();
    final repo = EncryptedSyncRepository(
      lifetime.client,
      checkCurrent: lifetime.checkCurrent,
    );
    final key = await lifetime.local(
      () => SyncKeyService.getOrCreateActiveKey(userId),
    );
    lifetime.checkCurrent();
    var cursor = EncryptedPushCursorState(maxAcceptedAtEpochMs: lastSync);

    final trackers = HiveService.readTrackers()
        .map(models.Tracker.fromMap)
        .toList();
    for (final t in trackers) {
      lifetime.checkCurrent();
      if (HiveService.isPermanentlyErased(t.id)) continue;
      if (hold(t.id, t.updatedAtEpochMs)) continue;
      final outcome = await repo.upsertRecord(
        payload: _encryptedTrackerPayload(t),
        key: key,
        context: SyncRecordContext(
          userId: userId,
          recordType: 'tracker',
          id: t.id,
          schemaVersion: 1,
          keyVersion: SyncKeyService.currentKeyVersion,
          updatedAt: DateTime.fromMillisecondsSinceEpoch(t.updatedAtEpochMs),
        ),
        deviceId: t.deviceId ?? deviceId,
        keyResolver: (owner, version) => lifetime.local(
          () => SyncKeyService.getKeyForVersion(owner, version),
        ),
      );
      lifetime.checkCurrent();
      cursor = cursor.record(
        candidateUpdatedAtEpochMs: t.updatedAtEpochMs,
        outcome: outcome,
      );
    }

    lifetime.checkCurrent();
    final entries = HiveService.readTrackerEntries()
        .map(models.TrackerEntry.fromMap)
        .toList();
    for (final e in entries) {
      lifetime.checkCurrent();
      if (HiveService.isPermanentlyErased(e.id, trackerId: e.trackerId)) {
        continue;
      }
      if (hold(
        e.id,
        e.updatedAtEpochMs,
        pending: HiveService.readEntry(e.id)?['localSyncPending'] == true,
        parentId: e.trackerId,
      )) {
        continue;
      }
      final outcome = await repo.upsertRecord(
        payload: e.toMap(),
        key: key,
        context: SyncRecordContext(
          userId: userId,
          recordType: 'entry',
          id: e.id,
          schemaVersion: 1,
          keyVersion: SyncKeyService.currentKeyVersion,
          updatedAt: DateTime.fromMillisecondsSinceEpoch(e.updatedAtEpochMs),
        ),
        deviceId: e.deviceId ?? deviceId,
        keyResolver: (owner, version) => lifetime.local(
          () => SyncKeyService.getKeyForVersion(owner, version),
        ),
      );
      lifetime.checkCurrent();
      cursor = cursor.record(
        candidateUpdatedAtEpochMs: e.updatedAtEpochMs,
        outcome: outcome,
      );
      if (outcome != EncryptedSyncWriteOutcome.skipped) {
        await _acknowledgeEntry(
          lifetime,
          e,
          createdRemotely: outcome == EncryptedSyncWriteOutcome.inserted,
        );
      }
    }

    lifetime.checkCurrent();
    final plans = HiveService.readTrackerPlans()
        .map(models.TrackerPlan.fromMap)
        .toList();
    for (final plan in plans) {
      lifetime.checkCurrent();
      if (HiveService.isPermanentlyErased(plan.id, trackerId: plan.trackerId)) {
        continue;
      }
      if (hold(plan.id, plan.updatedAtEpochMs, parentId: plan.trackerId)) {
        continue;
      }
      final outcome = await repo.upsertRecord(
        payload: plan.toMap(),
        key: key,
        context: SyncRecordContext(
          userId: userId,
          recordType: 'plan',
          id: plan.id,
          schemaVersion: 1,
          keyVersion: SyncKeyService.currentKeyVersion,
          updatedAt: DateTime.fromMillisecondsSinceEpoch(plan.updatedAtEpochMs),
        ),
        deviceId: plan.deviceId ?? deviceId,
        keyResolver: (owner, version) => lifetime.local(
          () => SyncKeyService.getKeyForVersion(owner, version),
        ),
      );
      lifetime.checkCurrent();
      cursor = cursor.record(
        candidateUpdatedAtEpochMs: plan.updatedAtEpochMs,
        outcome: outcome,
      );
    }

    lifetime.checkCurrent();
    final tombstones = HiveService.readTombstones();
    for (final raw in tombstones) {
      lifetime.checkCurrent();
      if (raw['permanent'] == true) continue;
      final id = raw['id'];
      final entityType = raw['entityType'];
      final deletedAt = raw['deletedAtEpochMs'];
      final authorDeviceId = raw['deviceId'];
      if (id is! String ||
          id.isEmpty ||
          entityType is! String ||
          !_supportedTombstoneEntityTypes.contains(entityType) ||
          deletedAt is! int ||
          authorDeviceId is! String ||
          authorDeviceId.isEmpty) {
        continue;
      }
      final payload = <String, dynamic>{
        'id': id,
        'entityType': entityType,
        'deletedAtEpochMs': deletedAt,
        'deviceId': authorDeviceId,
      };
      final deletedAtInstant = DateTime.fromMillisecondsSinceEpoch(deletedAt);
      final outcome = await repo.upsertRecord(
        payload: payload,
        key: key,
        context: SyncRecordContext(
          userId: userId,
          recordType: 'tombstone',
          id: id,
          schemaVersion: 1,
          keyVersion: SyncKeyService.currentKeyVersion,
          updatedAt: deletedAtInstant,
        ),
        deviceId: authorDeviceId,
        deletedAt: deletedAtInstant,
        keyResolver: (owner, version) => lifetime.local(
          () => SyncKeyService.getKeyForVersion(owner, version),
        ),
      );
      lifetime.checkCurrent();
      cursor = cursor.record(
        candidateUpdatedAtEpochMs: deletedAt,
        outcome: outcome,
      );
    }

    await lifetime.local(
      () => HiveService.appendLog({
        'level': 'info',
        'tag': 'encrypted_sync',
        'message': 'push_completed',
        'timestamp': DateTime.now().toIso8601String(),
        'data': {
          'trackers': trackers.length,
          'entries': entries.length,
          'plans': plans.length,
          'tombstones': tombstones.length,
        },
      }),
    );
    return cursor;
  }

  static String _entryRevision(models.TrackerEntry entry) =>
      '${entry.createdAtEpochMs}:${entry.updatedAtEpochMs}:${entry.deviceId}:'
      '${syncContentKeyFromMap(entry.toMap())}';

  static bool _entryStillCurrent(models.TrackerEntry snapshot) {
    final raw = HiveService.readEntry(snapshot.id);
    return raw != null &&
        _entryRevision(models.TrackerEntry.fromMap(raw)) ==
            _entryRevision(snapshot);
  }

  static Future<void> _acknowledgeEntry(
    _SyncLifetime lifetime,
    models.TrackerEntry sent, {
    bool createdRemotely = false,
  }) => lifetime.local(() async {
    final raw = HiveService.readEntry(sent.id);
    if (raw == null) return;
    if (raw['localSyncPending'] != true && raw['localSyncCreated'] != true) {
      return;
    }
    final unchanged = _entryStillCurrent(sent);
    if (!unchanged && !createdRemotely) return;
    // No await between the revision check and enqueueing the Hive put. An
    // intervening same-ID edit stays pending, even when its timestamp ties.
    final keepPending = !unchanged && raw['localSyncPending'] == true;
    final next = Map<String, dynamic>.from(raw)..remove('localSyncCreated');
    await HiveService.writeTrackerEntry(
      sent.id,
      next,
      pendingSync: keepPending,
      locallyCreated: false,
    );
  });

  // Compare the complete observed user content, including equal-time edits.
  // A concurrent remote write must not be overwritten by our stale SELECT.
  static Future<bool> _replaceObservedRow(
    _SyncLifetime lifetime,
    String table,
    String userId,
    Map<String, dynamic> observed,
    Map<String, dynamic>? replacement,
  ) async {
    lifetime.checkCurrent();
    var query = replacement == null
        ? lifetime.client.from(table).delete()
        : lifetime.client.from(table).update(replacement);
    query = query.eq('user_id', userId).eq('id', observed['id'] as String);
    final columns = table == 'trackers'
        ? const [
            'title',
            'icon',
            'color',
            'sort_order',
            'is_archived',
            'value_type',
            'unit',
            'scale_min',
            'scale_max',
            'device_id',
            'created_at',
            'updated_at',
          ]
        : const [
            'tracker_id',
            'occurred_at',
            'value_num',
            'value_bool',
            'value_text',
            'note',
            'meta',
            'device_id',
            'created_at',
            'updated_at',
          ];
    for (final column in columns) {
      final value = observed[column];
      query = value == null
          ? query.isFilter(column, null)
          : query.filter(
              column,
              'eq',
              value is Map || value is List ? jsonEncode(value) : value,
            );
    }
    final rows = await query.select('id').timeout(const Duration(seconds: 15));
    lifetime.checkCurrent();
    return rows.length == 1 && rows.single['id'] == observed['id'];
  }

  static Future<bool> _insertAbsentRow(
    _SyncLifetime lifetime,
    String table,
    Map<String, dynamic> row,
  ) async {
    lifetime.checkCurrent();
    try {
      await lifetime.client
          .from(table)
          .insert(row)
          .timeout(const Duration(seconds: 15));
      lifetime.checkCurrent();
      return true;
    } on PostgrestException catch (error) {
      lifetime.checkCurrent();
      if (error.code == '23505') return false;
      rethrow;
    }
  }

  static Future<int> _pushLocal(
    _SyncLifetime lifetime,
    String userId,
    String deviceId,
    int lastSync,
    SyncConflictStats stats,
    _PlainSyncSnapshot pulled,
  ) async {
    lifetime.checkCurrent();
    final client = lifetime.client;
    var deferred = 0;
    var ambiguous = 0;
    final trackers = HiveService.readTrackers()
        .map(models.Tracker.fromMap)
        .toList();
    for (final tracker in trackers) {
      lifetime.checkCurrent();
      if (HiveService.isPermanentlyErased(tracker.id)) continue;
      final candidate = TrackerDto.toRow(
        userId: userId,
        deviceId: deviceId,
        local: tracker,
      );
      final normalized = TrackerDto.fromRow(candidate).toLocal();
      final seen = pulled.trackers[tracker.id];
      if (seen != null &&
          seen.updatedAtEpochMs == normalized.updatedAtEpochMs &&
          syncContentKeyFromMap(seen.toMap()) ==
              syncContentKeyFromMap(normalized.toMap())) {
        continue;
      }
      final rows = await client
          .from('trackers')
          .select()
          .eq('user_id', userId)
          .eq('id', tracker.id)
          .limit(1)
          .timeout(const Duration(seconds: 15));
      lifetime.checkCurrent();
      if (rows.isEmpty) {
        if (!await _insertAbsentRow(lifetime, 'trackers', candidate)) {
          deferred++;
        }
        continue;
      }
      final observed = Map<String, dynamic>.from(rows.single);
      final remote = TrackerDto.fromRow(observed).toLocal();
      if (_isRemoteNewer(
        remote.updatedAtEpochMs,
        normalized.updatedAtEpochMs,
        remote.deviceId,
        normalized.deviceId ?? '',
        localContent: normalized.toMap(),
        remoteContent: remote.toMap(),
      )) {
        await lifetime.local(
          () => _applyRemoteTracker(TrackerDto.fromRow(observed), deviceId),
        );
        continue;
      }
      if (syncContentKeyFromMap(remote.toMap()) ==
              syncContentKeyFromMap(normalized.toMap()) &&
          remote.updatedAtEpochMs == normalized.updatedAtEpochMs) {
        continue;
      }
      if (!await _replaceObservedRow(
        lifetime,
        'trackers',
        userId,
        observed,
        candidate,
      )) {
        deferred++;
      }
    }

    lifetime.checkCurrent();
    final localEntries = HiveService.readTrackerEntries()
        .map(models.TrackerEntry.fromMap)
        .toList();
    for (final entry in localEntries) {
      lifetime.checkCurrent();
      if (HiveService.isPermanentlyErased(
        entry.id,
        trackerId: entry.trackerId,
      )) {
        continue;
      }
      final seen = pulled.entries[entry.id];
      if (!entry.isDeleted &&
          seen != null &&
          _entryRevision(seen) == _entryRevision(entry)) {
        await _acknowledgeEntry(lifetime, entry);
        continue;
      }
      final remoteRows = await client
          .from('tracker_entries')
          .select()
          .eq('user_id', userId)
          .eq('id', entry.id)
          .limit(1)
          .timeout(const Duration(seconds: 15));
      lifetime.checkCurrent();
      // A manual writer may have replaced this ID while the GET was waiting.
      if (!_entryStillCurrent(entry)) {
        deferred++;
        continue;
      }
      final raw = HiveService.readEntry(entry.id)!;
      if (remoteRows.isEmpty) {
        if (entry.isDeleted) {
          await _acknowledgeEntry(lifetime, entry);
        } else if (raw['localSyncCreated'] == true &&
            raw['localSyncCreateAttempted'] != true) {
          // A lost POST response cannot prove whether the server committed.
          // Consume automatic create eligibility durably before sending. If
          // readback is absent later, retain the row for review rather than
          // recreating a row another device may already have deleted.
          await lifetime.local(
            () => HiveService.writeTrackerEntry(
              entry.id,
              raw,
              pendingSync: true,
              locallyCreated: true,
              createAttempted: true,
            ),
          );
          final created = await _insertAbsentRow(
            lifetime,
            'tracker_entries',
            TrackerEntryDto.toRow(
              userId: userId,
              deviceId: deviceId,
              local: entry,
            ),
          );
          if (created) {
            await _acknowledgeEntry(lifetime, entry, createdRemotely: true);
          } else {
            deferred++;
          }
        } else {
          // Absence cannot distinguish a legacy unsent row from another
          // device's physical delete. Preserve it without guessing either way.
          ambiguous++;
        }
        continue;
      }
      final observed = Map<String, dynamic>.from(remoteRows.single);
      final remote = TrackerEntryDto.fromRow(observed).toLocal();
      if (!entry.isDeleted && _entryRevision(remote) == _entryRevision(entry)) {
        await _acknowledgeEntry(lifetime, entry);
        continue;
      }
      final result = ConflictResolver().resolveEntry(
        local: entry,
        remote: remote,
        lastSyncedAtEpochMs: lastSync,
        localDeviceId: deviceId,
        remoteDeleted: false,
      );
      final accepted = await _replaceObservedRow(
        lifetime,
        'tracker_entries',
        userId,
        observed,
        result.merged.isDeleted
            ? null
            : TrackerEntryDto.toRow(
                userId: userId,
                deviceId: deviceId,
                local: result.merged,
              ),
      );
      if (!accepted) {
        deferred++;
        continue;
      }
      // The HTTP write acknowledged the captured revision, never a later edit.
      await lifetime.local(() async {
        if (!_entryStillCurrent(entry)) {
          deferred++;
          return;
        }
        await _applyResolution(result, stats, lifetime.checkCurrent);
      });
      await _acknowledgeEntry(lifetime, result.merged);
    }
    if (ambiguous != 0) throw _SyncHistoryNeedsReview(ambiguous);
    if (deferred != 0) {
      throw StateError('Sync changed during transfer; retry required');
    }
    final maxTracker = trackers.fold(
      lastSync,
      (m, t) => t.updatedAtEpochMs > m ? t.updatedAtEpochMs : m,
    );
    final maxEntry = localEntries.fold(
      lastSync,
      (m, e) => e.updatedAtEpochMs > m ? e.updatedAtEpochMs : m,
    );
    return maxTracker > maxEntry ? maxTracker : maxEntry;
  }

  static Future<void> _applyRemoteTracker(
    TrackerDto dto,
    String localDeviceId,
  ) async {
    if (dto.id.isEmpty || HiveService.isPermanentlyErased(dto.id)) return;
    final updatedAt = _parseUpdatedAt(dto.updatedAtIso);
    final local = HiveService.readTracker(dto.id);
    final localModel = local == null ? null : models.Tracker.fromMap(local);
    if (local != null) {
      final localUpdated = local['updatedAtEpochMs'] as int? ?? 0;
      if (!_isRemoteNewer(
        updatedAt,
        localUpdated,
        dto.deviceId,
        local['deviceId'] as String? ?? '',
        localContent: Map<String, dynamic>.from(local),
        remoteContent: dto.toLocal().toMap(),
      )) {
        return;
      }
    }
    final merged = dto.toLocal().toMap();
    if (localModel?.pinnedRank != null) {
      merged['pinnedRank'] = localModel!.pinnedRank;
    }
    if (localModel?.targetValue != null) {
      merged['targetValue'] = localModel!.targetValue;
    }
    if (localModel != null) {
      merged['targetDirection'] = localModel.targetDirection;
      merged['aggregation'] = localModel.aggregation;
    }
    await HiveService.writeTracker(dto.id, merged);
  }

  static Future<void> _applyRemoteEntry(
    TrackerEntryDto dto,
    String localDeviceId,
    int lastSync,
    SyncConflictStats stats,
    void Function() checkCurrent,
  ) async {
    if (dto.id.isEmpty ||
        HiveService.isPermanentlyErased(dto.id, trackerId: dto.trackerId)) {
      return;
    }
    final remote = dto.toLocal();
    final localMap = HiveService.readEntry(dto.id);
    if (localMap == null) {
      await HiveService.writeTrackerEntry(dto.id, remote.toMap());
      return;
    }
    final local = models.TrackerEntry.fromMap(localMap);
    if (!_shouldResolve(local, remote, lastSync)) {
      final updatedAt = _parseUpdatedAt(dto.updatedAtIso);
      final localUpdated = local.updatedAtEpochMs;
      if (!_isRemoteNewer(
        updatedAt,
        localUpdated,
        dto.deviceId,
        local.deviceId ?? '',
        localContent: local.toMap(),
        remoteContent: remote.toMap(),
      )) {
        return;
      }
      await HiveService.writeTrackerEntry(dto.id, remote.toMap());
      return;
    }
    final result = ConflictResolver().resolveEntry(
      local: local,
      remote: remote,
      lastSyncedAtEpochMs: lastSync,
      localDeviceId: localDeviceId,
      remoteDeleted: false,
    );
    await _applyResolution(result, stats, checkCurrent);
  }

  static int _parseUpdatedAt(String? value, {int fallback = 0}) {
    if (value == null) return fallback;
    final dt = DateTime.tryParse(value);
    if (dt != null) return dt.millisecondsSinceEpoch;
    return fallback;
  }

  static int _maxIso(int current, String? iso) {
    final next = _parseUpdatedAt(iso, fallback: current);
    return next > current ? next : current;
  }

  /// Last-write-wins with a tiebreak on the two ROWS' authoring devices.
  ///
  /// [localRowDeviceId] must be the device that last wrote the LOCAL ROW, not
  /// the device running this code. Passing the running device made the rule
  /// asymmetric as soon as a third device had touched the record — each side
  /// kept its own value and no later sync repaired it. Same defect, and same
  /// fix, as ConflictResolver._chooseSide (independent review, 2026-08-19).
  /// Callers fall back to the running device only when the local row has never
  /// carried one.
  @foundation.visibleForTesting
  static bool isRemoteNewerForTesting(
    int remoteUpdated,
    int localUpdated,
    String? remoteDeviceId,
    String localRowDeviceId, {
    required Map<String, dynamic> localContent,
    required Map<String, dynamic> remoteContent,
  }) => _isRemoteNewer(
    remoteUpdated,
    localUpdated,
    remoteDeviceId,
    localRowDeviceId,
    localContent: localContent,
    remoteContent: remoteContent,
  );

  static bool _isRemoteNewer(
    int remoteUpdated,
    int localUpdated,
    String? remoteDeviceId,
    String localDeviceId, {
    required Map<String, dynamic> localContent,
    required Map<String, dynamic> remoteContent,
  }) {
    if (remoteUpdated > localUpdated) return true;
    if (remoteUpdated < localUpdated) return false;

    // Everything below compares the two ROWS, never this machine. Falling back
    // to the running device's id makes each side substitute a different value,
    // so the two devices stop asking the same question and each keeps its own
    // row forever. See syncTiebreak's doc for the measured cases.
    final byDevice = (remoteDeviceId ?? '').compareTo(localDeviceId);
    if (byDevice != 0) return byDevice > 0;

    // REQUIRED, not optional. The first version made these nullable and fell
    // through to `return false` when either was missing — and one of the four
    // call sites (_applyRemoteTracker, the plaintext tracker pull) passed only
    // the local side. That call answered "keep mine" on BOTH devices: the exact
    // permanent divergence this tiebreak exists to prevent, on a live path,
    // reintroduced by the very fix for it. Making them required moves the
    // mistake from runtime to the compiler.
    return syncContentKeyFromMap(
          remoteContent,
        ).compareTo(syncContentKeyFromMap(localContent)) >
        0;
  }

  static bool _shouldResolve(
    models.TrackerEntry local,
    models.TrackerEntry remote,
    int lastSync,
  ) {
    if (local.updatedAtEpochMs != remote.updatedAtEpochMs) return true;
    if (local.updatedAtEpochMs > lastSync) return true;
    return false;
  }

  static Future<void> _applyResolution(
    ResolutionResult result,
    SyncConflictStats stats,
    void Function() checkCurrent,
  ) async {
    final mergedMap = result.merged.toMap();
    mergedMap['lastSyncedAtEpochMs'] = DateTime.now().millisecondsSinceEpoch;
    await HiveService.writeTrackerEntry(result.merged.id, mergedMap);
    checkCurrent();
    if (result.audit != null) {
      await HiveService.appendConflictAudit(result.audit!.toMap());
      checkCurrent();
      await HiveService.appendLog({
        'level': 'warn',
        'tag': 'sync',
        'message': 'Entry conflict detected',
        'timestamp': DateTime.now().toIso8601String(),
        'data': {
          'entryId': result.audit!.entityId,
          'strategy': result.audit!.strategyUsed,
          'needsReview': result.audit!.needsReview,
        },
      });
    }
    if (result.audit != null) {
      stats.total++;
      if (result.strategy == 'auto-merge') stats.autoMerged++;
      if (result.strategy == 'delete-wins') stats.deleteWins++;
      if (result.needsReview) stats.manualNeeded++;
    }
  }

  static Future<void> _logConflictStats(SyncConflictStats stats) async {
    if (stats.total == 0) return;
    await HiveService.appendLog({
      'level': 'info',
      'tag': 'sync',
      'message': 'Sync conflicts summary',
      'timestamp': DateTime.now().toIso8601String(),
      'data': {
        'total': stats.total,
        'autoMerged': stats.autoMerged,
        'deleteWins': stats.deleteWins,
        'manualNeeded': stats.manualNeeded,
      },
    });
  }
}

/// Immutable initiating account/session plus the existing scope/wipe clock.
/// Network requests do not own a drain lease; only awaited local IO does.
final class _SyncLifetime {
  _SyncLifetime(this.client)
    : session = client.auth.currentSession,
      userId = client.auth.currentUser?.id ?? '',
      revision = BackupLifecycle.revision;

  final SupabaseClient client;
  final Session? session;
  final String userId;
  final int revision;

  bool get isCurrent =>
      session != null &&
      userId.isNotEmpty &&
      ScopeService.currentUserId() == userId &&
      identical(client.auth.currentSession, session) &&
      BackupLifecycle.revision == revision &&
      !BackupLifecycle.isWiping;

  void checkCurrent() {
    if (!isCurrent) throw const BackupOperationCancelled();
  }

  Future<T> local<T>(Future<T> Function() action) =>
      BackupLifecycle.run((lease) async {
        checkCurrent();
        final result = await action();
        checkCurrent();
        return result;
      });
}

class SyncConflictStats {
  int total = 0;
  int autoMerged = 0;
  int deleteWins = 0;
  int manualNeeded = 0;
}

class _SyncResult {
  final int maxSeen;
  final SyncConflictStats stats;
  final int previousCursor;
  final bool hadSkippedEncryptedWrite;
  final bool hadUnreadableEncryptedRows;

  const _SyncResult(
    this.maxSeen,
    this.stats, {
    required this.previousCursor,
    required this.hadSkippedEncryptedWrite,
    required this.hadUnreadableEncryptedRows,
  });
}

final class _SyncHistoryNeedsReview implements Exception {
  const _SyncHistoryNeedsReview(this.count);
  final int count;
  @override
  String toString() =>
      'Sync needs review: $count local records have unknown remote history; local data retained.';
}

final class _PlainSyncSnapshot {
  bool hadUnreadableEncryptedRows = false;

  /// Şifreli tablodaki tüm kimlikler (diriltme koruması için).
  final remoteEncryptedIds = <String>{};

  /// Sunucuda tombstone olan kimlikler ("yeniden eşitle" için).
  final remoteTombstoneIds = <String>{};

  final trackers = <String, models.Tracker>{};
  final entries = <String, models.TrackerEntry>{};
}
