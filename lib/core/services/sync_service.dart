import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' as foundation;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/domain/category_models.dart' as models;
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/age_lock.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/resync_backup_store.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/sync/bare_deletion.dart';
import 'package:lifeos/core/sync/conflict_resolver.dart';
import 'package:lifeos/core/services/supabase_dtos.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/core/services/tracker_erasure_service.dart';
import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/sync/encrypted_pull_place.dart';
import 'package:lifeos/core/sync/encrypted_read_place.dart';
import 'package:lifeos/core/sync/encrypted_sync_flags.dart';
import 'package:lifeos/core/sync/encrypted_sync_payloads.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/encrypted_sync_sender.dart';
import 'package:lifeos/core/sync/old_copy_versions.dart';
import 'package:lifeos/core/sync/plain_sync_pages.dart';
import 'package:lifeos/core/sync/record_sync_hook.dart';
import 'package:lifeos/core/sync/resync_local_records.dart';
import 'package:lifeos/core/sync/sync_offline_guard.dart';
import 'package:lifeos/core/sync/sync_pull_snapshot.dart';
import 'package:lifeos/core/sync/models/conflict_audit.dart';
import 'package:lifeos/core/sync/sync_conflicts.dart';
import 'package:lifeos/core/sync/sync_error_code.dart';
import 'package:lifeos/core/sync/sync_pull_refusals.dart';
import 'package:lifeos/core/sync/service_pause.dart';
import 'package:lifeos/core/sync/sync_quota.dart';
import 'package:lifeos/core/sync/sync_record_format.dart';
import 'package:lifeos/core/sync/sync_resync.dart';
import 'package:lifeos/core/sync/sync_run_root_steps.dart';
import 'package:lifeos/core/sync/sync_send_queue.dart';
import 'package:lifeos/data/repositories/tracker_sync_gate_writer.dart';

export 'package:lifeos/core/sync/encrypted_sync_sender.dart'
    show EncryptedPushCursorState;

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
    if (AgeLock.holds(HiveService.readAppMeta())) return false;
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
    // Turned on after the app has started: the regular runs begin now.
    if (enabled && _started) {
      _timer ??= Timer.periodic(_interval, (_) => syncNow());
    }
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

  /// Whether records of the open account wait because the cloud has no room for
  /// them (L2-130). The runs go on: deletions and smaller versions are sent, and
  /// what other devices changed arrives. A full account is asked again after a
  /// growing pause, at once when a deletion made room, and by "sync now".
  static bool get isQuotaBlocked =>
      HiveService.isInitialized &&
      SyncSendQueue.read().has(SyncSendReason.quota);

  static bool get isAuthenticated =>
      _isConfigured && _client.auth.currentUser != null;

  static Future<void> startBackground() async {
    if (_started || !SupabaseService.isConfigured || kE2E) return;
    _started = true;
    await SupabaseService.initializeClient();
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
    if (!manual && servicePauseActive()) return;
    final lifetime = _SyncLifetime(_client);
    if (!lifetime.isCurrent) return;
    _syncing = true;
    try {
      await lifetime.local(() => _setStatus('syncing', null));
      final result = await _syncOnce(lifetime, manual: manual);
      await _completeSync(lifetime, result);
    } on BackupOperationCancelled {
      // The old operation must not retry, publish or mark another scope failed.
      return;
    } on _PlainPathClosed catch (e) {
      // Kapı hatası geçici değildir: 2 sn bekleyip yeniden deneme yok.
      try {
        await _recordFailure(lifetime, e);
      } on BackupOperationCancelled {
        return;
      }
    } catch (error) {
      try {
        lifetime.checkCurrent();
        // Sunucu durdurması (L2-223): yeniden deneme yok.
        if (isServicePausedError(error)) {
          await lifetime.local(() => recordServicePause());
          return;
        }
        await _retryOnce(lifetime, manual: manual);
      } on BackupOperationCancelled {
        return;
      } catch (retryError) {
        try {
          if (isServicePausedError(retryError)) {
            await lifetime.local(() => recordServicePause());
            return;
          }
          await _recordFailure(lifetime, retryError);
        } on BackupOperationCancelled {
          return;
        }
      }
    } finally {
      _syncing = false;
      await lifetime.leave();
    }
  }

  /// Diriltme korumasının tuttuğu (geri yazılmayan) kayıt sayısı; 0 = tutulan yok.
  static int get heldResurrectionCount =>
      HiveService.isInitialized ? _readResurrectionHeld().length : 0;

  /// Karar anındaki sürüm hâlâ duruyorsa siler; araya giren düzenleme kalır.
  static Future<bool> _deleteLocal(ResyncLocal r, void Function() verify) =>
      TrackerSyncGateWriter.delete(
        switch (r.kind) {
          ResyncKind.tracker => TrackerSyncGateWriter.trackers,
          ResyncKind.entry => TrackerSyncGateWriter.entries,
          ResyncKind.plan => TrackerSyncGateWriter.plans,
        },
        r.id,
        verify: verify,
        decide: (local) {
          final at = local?['updatedAtEpochMs'];
          return at is! int || at == r.updatedAtEpochMs;
        },
      );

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
      final guardCursor = _guardCursor(cursor);
      final heldMap = _readResurrectionHeld();
      await _timeOldCopies(lifetime, userId, cursor);

      // 1) Yedek (çekim yerel kaydı ezebilir; önce al).
      final before = resyncLocals();
      final selection = selectResyncBackup(
        local: before,
        heldIds: heldMap.keys.toSet(),
        cursorEpochMs: guardCursor,
      );
      final byId = {for (final r in before) r.id: r};
      final beforeUpdated = {for (final r in before) r.id: r.updatedAtEpochMs};
      final backup = <String, Map<String, dynamic>>{
        for (final id in withTheirTrackers(selection.backupIds, byId))
          if (resyncRowOf(byId[id]!) != null) id: resyncRowOf(byId[id]!)!,
      };
      final runId = ResyncBackupStore.nextRunId();
      await lifetime.local(() => keepResyncBackup(runId, backup, byId));

      // 2) Tam çekim; sunucu otorite.
      await _steps(lifetime).fillOlderBeforePull(userId);
      final observed = SyncPullSnapshot();
      final conflicts = SyncConflicts.read(deviceId, cursor);
      await lifetime.local(EncryptedReadPlace.forget);
      await _pullRemoteEncrypted(
        lifetime,
        userId,
        cursor,
        conflicts,
        observed,
        resume: false,
      );
      lifetime.checkCurrent();

      // 3) Plan: sunucuda olmayan tutulanlar kalkar; tombstone'lu güncellemeler
      // atılır; kalanlar normal gönderim kuyruğunda kalır.
      final onServer = {
        ...observed.remoteEncryptedIds,
        ...await plainSyncIds(lifetime.client, userId, lifetime.checkCurrent),
      };
      final after = resyncLocals();
      final afterById = {for (final r in after) r.id: r};
      final plan = planResyncAfterPull(
        selection: selection,
        remoteIds: onServer,
        remoteTombstoneIds: observed.remoteTombstoneIds,
        absentUnchanged: absentUnchangedAfterPull(
          local: after,
          remoteIds: onServer,
          cursorEpochMs: guardCursor,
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
        final fresh = freshResyncLocal(r);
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
        final raw = resyncRowOf(r);
        if (raw != null) {
          backup[r.id] = raw;
          byId[r.id] = r;
        }
      }
      await lifetime.local(() => keepResyncBackup(runId, backup, byId));
      for (final r in toDelete.values.toList()) {
        await conflicts.keepBeforeDeletion(
          r,
          resyncRowOf(r),
          lifetime.checkCurrent,
        );
        final deleted = await lifetime.local(
          () => _deleteLocal(r, lifetime.checkCurrent),
        );
        // Bu sırada düzenlenen kayıt yerelde kaldı: silinen sayılmaz.
        if (!deleted) toDelete.remove(r.id);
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
      await lifetime.leave();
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

  /// Sabit ileti: kimlik, içerik ya da sunucu yanıtı taşımaz.
  static const String kPlainPathClosedMessage =
      'Plain sync write path is closed (LIFE-096); encrypted sync is not enabled';

  static Future<_SyncResult> _syncOnce(
    _SyncLifetime lifetime, {
    required bool manual,
  }) async {
    // LIFE-096 (SEC-01, K3 "şifreleme şartı"): düz `trackers`/`tracker_entries`
    // yazım yolu kodda KAPALIDIR. Şifreli yol açık değilse hiçbir şey yazılmaz
    // ve okunmaz; sessiz "başarı" yerine hata verilir (eski düz yol buraya
    // düşmez). Şifreli yolu tek kapıdan açmak LIFE-096a'nın işidir.
    if (!EncryptedSyncFlags.isEnabled) {
      throw const _PlainPathClosed();
    }
    final deviceId = await lifetime.local(DeviceIdService.getOrCreateDeviceId);
    lifetime.checkCurrent();
    if (!await TrackerErasureService.synchronizeForSync(
      lifetime.client,
      readAll: manual,
    )) {
      throw StateError('Remote erasure verification pending');
    }
    lifetime.checkCurrent();
    final userId = lifetime.userId;
    final lastSync = _getLastSyncForUser(userId);

    await _timeOldCopies(lifetime, userId, lastSync);
    await _steps(lifetime).fillOlderBeforePull(userId);
    final stats = SyncConflicts.read(deviceId, lastSync);
    final observed = SyncPullSnapshot();
    final pullMax = await _pullRemote(
      lifetime,
      userId,
      lastSync,
      stats,
      observed,
      manual: manual,
    );
    lifetime.checkCurrent();
    // LIFE-096: yazım yalnız `encrypted_sync_records`a gider (yukarıdaki kapı
    // şifreli yol açık değilse buraya hiç gelinmez).
    // Bekleme süresinden uzun çevrimdışı cihaz: sunucudan temizlenmiş bir
    // silmeyi görmemiş olabilir; sunucuda olmayan, değişmemiş kayıt geri
    // yazılmaz (bkz. sync_offline_guard.dart). Tutulan kayıtlar kalıcı listede
    // durur: sonraki senkron imleci ilerletse de diriltilmezler.
    final guardCursor = _guardCursor(lastSync);
    final offlineTooLong = isOfflineBeyondTombstoneRetention(
      lastSyncEpochMs: guardCursor,
      nowEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    final heldMap = _readResurrectionHeld();
    final heldBefore = jsonEncode(heldMap);
    final heldBeforeCount = heldMap.length;
    final sender = await _sender(
      lifetime,
      userId,
      deviceId,
      observed: observed,
      conflicts: stats,
      hold: ResurrectionHold(
        held: heldMap,
        remoteIds: observed.remoteEncryptedIds,
        plainIds: observed.plainIds,
        guardActive: offlineTooLong,
        cutoffEpochMs: resurrectionCutoffEpochMs(
          cursorEpochMs: guardCursor,
          nowEpochMs: DateTime.now().millisecondsSinceEpoch,
        ),
        sentVersions: stats.sentVersions,
      ),
      manual: manual,
    );
    final encryptedPush = await sender.run(lastSync);
    final int pushMax = encryptedPush.maxAcceptedAtEpochMs;
    final hadSkippedEncryptedWrite = encryptedPush.hadSkippedWrite;
    // The server has a later version of a record that did not arrive as new.
    if (hadSkippedEncryptedWrite) {
      await lifetime.local(EncryptedReadPlace.forget);
    }
    if (jsonEncode(heldMap) != heldBefore) {
      await lifetime.local(
        () => HiveService.updateScopedMeta({kResurrectionHeldMetaKey: heldMap}),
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
    await _steps(lifetime).retireOldRecoveryCodes(userId);
    final records = await RecordSyncHook.run(lifetime.client, sender);
    // Display windows never authorize deleting the persisted history.
    final maxSeen = pullMax > pushMax ? pullMax : pushMax;
    return _SyncResult(
      maxSeen,
      stats,
      previousCursor: lastSync,
      hadSkippedEncryptedWrite: hadSkippedEncryptedWrite,
      observed: observed,
      sender: sender,
      records: records,
    );
  }

  static Future<void> _retryOnce(
    _SyncLifetime lifetime, {
    required bool manual,
  }) async {
    await Future<void>.delayed(const Duration(seconds: 2));
    lifetime.checkCurrent();
    final result = await _syncOnce(lifetime, manual: manual);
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
    // L2-131: a record of the send queue waits by itself: a new run at once
    // would change nothing about it.
    final queue = result.sender.queue;
    if (result.hadSkippedEncryptedWrite ||
        result.observed.hadUnreadableEncryptedRows ||
        HiveService.readTrackerEntries().any(
          (row) =>
              row['localSyncPending'] == true &&
              !queue.contains('${row['id']}') &&
              !intentionallyHeld.containsKey(row['id']),
        )) {
      throw StateError('Sync has deferred revisions; retry required');
    }
    // This is completion/conflict metadata, never an inbound or outbound filter.
    // The queue and the cursor are one write: the cursor never passes a record
    // that nothing remembers as unsent.
    final now = DateTime.now().millisecondsSinceEpoch;
    final nextSyncAt = encryptedSyncNextRunCursor(
      previousCursor: result.previousCursor,
      maxSeen: result.maxSeen,
      wallClockNow: now,
      hadSkippedWrite: result.hadSkippedEncryptedWrite,
    );
    await lifetime.local(() {
      result.sender.queueChangedSince(now);
      return HiveService.updateScopedMeta({
        'lastSyncAtEpochMs': nextSyncAt,
        kSyncRunAtMetaKey: now,
        kSyncSendQueueMetaKey: queue.toMeta(),
        kSyncSentVersionsMetaKey: {
          ...SyncConflicts.sentNow(queue, intentionallyHeld),
          ...EncryptedReadPlace.next(
            readUpTo: result.observed.readUpTo,
            allReadAt: result.observed.place?.allReadAt ?? now,
            runAt: now,
            deviceId: result.stats.deviceId,
            dealtWith: result.sender.hasDealtWith,
          ),
        },
      });
    });
    // Everything else is done, but a refused record is still only here: that
    // is no success. A newer format is no fault either: it waits for an update.
    final code = queue.errorCode ?? result.records.errorCode;
    final status = code == kSyncQuotaMessage
        ? kSyncStatusQuotaExceeded
        : code != null
        ? 'error'
        : queue.has(SyncSendReason.newerFormat) ||
              result.observed.waitsForUpdate ||
              result.records.waitsForUpdate
        ? kSyncStatusUpdateApp
        : 'success';
    await lifetime.local(() => _setStatus(status, code));
    await lifetime.local(
      () => HiveService.appendSyncLog({
        'at': DateTime.now().millisecondsSinceEpoch,
        'status': status == 'success' ? 'ok' : status,
        'code': ?code,
      }),
    );
    await lifetime.local(result.stats.logSummary);
    lifetime.checkCurrent();
    _onDataChanged?.call();
  }

  static Future<void> _recordFailure(
    _SyncLifetime lifetime,
    Object error,
  ) async {
    if (isServicePausedError(error)) {
      return lifetime.local(() => recordServicePause());
    }
    if (error is EncryptedSyncPageException &&
        error.refusal == SyncRefusal.notYours) {
      await lifetime.local(SyncPullRefusals.recordNotYours);
    }
    // YENİ-10e: düz `app_meta`ya ham metin yazılmaz; yalnız sabit kod.
    final code = error is _PlainPathClosed
        ? kSyncErrPlainPathClosed
        : classifySyncError(error);
    await lifetime.local(() => _setStatus('error', code));
    await lifetime.local(
      () => HiveService.appendSyncLog({
        'at': DateTime.now().millisecondsSinceEpoch,
        'status': 'error',
        'code': code,
      }),
    );
  }

  static int _getLastSyncForUser(String userId) {
    final meta = HiveService.readScopedMeta();
    return (meta['lastSyncAtEpochMs'] as int?) ?? 0;
  }

  /// 0 (no guard) before the first complete encrypted run: an older app left
  /// plans and entries unsent, so a missing record says nothing. An entry
  /// deleted elsewhere is sent and goes when that deletion arrives; one whose
  /// deletion left no trace on any phone comes back (L2-133).
  static int _guardCursor(int cursor) =>
      HiveService.readScopedMeta()[kSyncRunAtMetaKey] is int
      ? guardCursorEpochMs(HiveService.readScopedMeta(), cursor)
      : 0;

  static Future<void> _setLastSyncForUser(String userId, int value) async {
    await HiveService.updateScopedMeta({'lastSyncAtEpochMs': value});
  }

  static Future<void> _setStatus(String status, String? error) async {
    await HiveService.updateScopedMeta({
      'syncStatus': status,
      'lastSyncError': error,
      // Biten bir çalışma sunucunun yeniden açık olduğunu kanıtlar.
      if (status != 'syncing' && status != 'error') ...kSyncBlockStampsCleared,
    });
  }

  static Future<void> _timeOldCopies(_SyncLifetime l, String user, int at) =>
      timeOldCopies(l.client, user, at, l.checkCurrent, l.local);

  static SyncRunRootSteps _steps(_SyncLifetime l) =>
      SyncRunRootSteps(l.client, l.checkCurrent, l.local);

  static Future<int> _pullRemote(
    _SyncLifetime lifetime,
    String userId,
    int lastSync,
    SyncConflicts stats,
    SyncPullSnapshot observed, {
    required bool manual,
  }) async {
    lifetime.checkCurrent();
    // updated_at is an author timestamp, not an arrival/change sequence. A
    // late offline upload can be older than our last successful wall clock.
    // The plain tables have no change number of the server, so their complete
    // owner scope is reconciled on each run; stable ID keysets survive server
    // row caps. The encrypted records are read from the place of the last
    // complete run on (L2-227).
    observed.place = await EncryptedReadPlace.open(
      readAll: manual,
      deviceId: stats.deviceId,
      cursorEpochMs: lastSync,
      nowEpochMs: DateTime.now().millisecondsSinceEpoch,
      write: lifetime.local,
    );
    int maxSeen = lastSync;
    // LIFEOS-P0-02: dual-read. The encrypted records come first: a plain row
    // is weighed against what is known of its record (L2-133).
    lifetime.checkCurrent();
    if (EncryptedSyncFlags.isEnabled) {
      final encryptedMax = await _pullRemoteEncrypted(
        lifetime,
        userId,
        lastSync,
        stats,
        observed,
      );
      if (encryptedMax > maxSeen) maxSeen = encryptedMax;
    }
    await for (final row in plainSyncPages(
      lifetime.client,
      'trackers',
      userId,
      lifetime.checkCurrent,
    )) {
      final dto = TrackerDto.fromRow(row);
      observed.plainIds.add(dto.id);
      final at = dto.toLocal().updatedAtEpochMs;
      maxSeen = _max(maxSeen, at);
      if (await observed.plainIsKnown('tracker', dto.id, at)) continue;
      await _takePlain(lifetime, observed, 'tracker', dto.id, at, () {
        return _applyRemoteTracker(dto, stats, lifetime.checkCurrent);
      });
    }
    await for (final row in plainSyncPages(
      lifetime.client,
      'tracker_entries',
      userId,
      lifetime.checkCurrent,
    )) {
      final dto = TrackerEntryDto.fromRow(row);
      observed.plainIds.add(dto.id);
      final at = dto.toLocal().updatedAtEpochMs;
      maxSeen = _max(maxSeen, at);
      if (await observed.plainIsKnown('entry', dto.id, at)) continue;
      final again = observed.pulledEntries.contains(dto.id);
      await _takePlain(lifetime, observed, 'entry', dto.id, at, () {
        return _pullEntry(
          dto.toLocal(),
          at,
          dto.deviceId ?? '',
          lastSync,
          stats,
          lifetime.checkCurrent,
          pulledBefore: again || observed.pullGoesOn,
        );
      });
    }
    return maxSeen;
  }

  /// A version that comes from a plain row is not among the encrypted records
  /// yet and carries no mark of that: this run sends it, and until a run is
  /// complete the place of the last one does not hold.
  static Future<void> _takePlain(
    _SyncLifetime lifetime,
    SyncPullSnapshot observed,
    String kind,
    String id,
    int at,
    Future<void> Function() apply,
  ) async {
    if (observed.place != null &&
        !observed.placeForgotten &&
        !SyncConflicts.hasLaterVersion(kind, id, at)) {
      await lifetime.local(EncryptedReadPlace.forget);
      observed.placeForgotten = true;
    }
    await lifetime.local(apply);
    if (SyncConflicts.hasVersion(kind, id, at)) observed.fromPlain.add(id);
  }

  /// LIFEOS-P0-02 dual-read: decrypts and applies encrypted_sync_records
  /// rows via NEW, encrypted-path-specific apply methods (below) rather
  /// than reusing _applyRemoteTracker/_applyRemoteEntry — those are the
  /// existing, live, untested-but-proven-in-production plaintext path;
  /// duplicating their (small) conflict-resolution logic here keeps this
  /// new, unreviewed code from being able to affect it at all.
  ///
  /// Each page is applied, then its place is kept: an interrupted pull goes on
  /// there, also after a restart. A pull that was not interrupted begins at
  /// [SyncPullSnapshot.place]. [resume] false reads everything ("yeniden
  /// eşitle" needs every tombstone).
  static Future<int> _pullRemoteEncrypted(
    _SyncLifetime lifetime,
    String userId,
    int lastSync,
    SyncConflicts stats,
    SyncPullSnapshot observed, {
    bool resume = true,
  }) async {
    lifetime.checkCurrent();
    final repo = EncryptedSyncRepository(
      lifetime.client,
      checkCurrent: lifetime.checkCurrent,
    );
    final place = observed.place;
    final broken = resume ? EncryptedPullPlace.read() : 0;
    final goesOn = broken > (place?.after ?? 0);
    final after = goesOn ? broken : place?.after ?? 0;
    observed.pullGoesOn = stats.resumed = goesOn;
    final failedRowIds = <String>[];
    final refused = EncryptedPullPlace.refusedBefore(goesOn ? broken : 0);
    final refusedBefore = refused.count > 0;
    var lastChange = after;
    var maxSeen = lastSync;
    await for (final page in repo.pages(
      userId: userId,
      after: after,
      keyResolver: (owner, version) => lifetime.local(
        () => SyncKeyService.getReadKeyForVersion(owner, version),
      ),
    )) {
      lifetime.checkCurrent();
      failedRowIds.addAll(page.failedRowIds);
      if (failedRowIds.isNotEmpty) observed.hadUnreadableEncryptedRows = true;
      refused.addPage(page);
      lastChange = page.lastChange;
      maxSeen = page.newestAuthoredAt(maxSeen);
      await _applyEncryptedPage(lifetime, page, lastSync, stats, observed);
      // Okunamayan satırın önünde kalınır: devam eden çekim onu yeniden görür.
      if (resume && !observed.hadUnreadableEncryptedRows) {
        await lifetime.local(
          () => EncryptedPullPlace.keep(page.lastChange, refused),
        );
      }
    }
    observed.pullEnded(lastChange, refusedBefore: refusedBefore);
    // "Not on the server" is only said about the whole set of ids.
    observed.hasAllIds =
        after == 0 ||
        place == null ||
        _readResurrectionHeld().isNotEmpty ||
        SyncSendQueue.read().asksForAbsence;
    observed.readIds = () => repo.readIds(userId);
    if (after > 0 && observed.hasAllIds) {
      observed.remoteEncryptedIds.addAll(await repo.readIds(userId));
    }
    await lifetime.local(() async {
      await EncryptedPullPlace.finish(lastChange, refused);
      await EncryptedReadPlace.recount();
    });
    observed.waitsForUpdate = SyncPullRefusals.read().newerFormatCount > 0;
    if (failedRowIds.isNotEmpty) {
      await lifetime.local(() => EncryptedPullPlace.logSkipped(failedRowIds));
    }
    return maxSeen;
  }

  static Future<void> _applyEncryptedPage(
    _SyncLifetime lifetime,
    EncryptedSyncPage result,
    int lastSync,
    SyncConflicts stats,
    SyncPullSnapshot observed,
  ) async {
    // Sunucuda var olan her kimlik (çözülemeyenler dahil): diriltme korumasının
    // "sunucuda yok" kararı yalnız bu kümeye dayanır.
    observed.sawPage(result);
    observed.remoteTombstoneIds.addAll(
      result.records
          .where((r) => r.meta.recordType == 'tombstone')
          .map((r) => r.meta.id),
    );
    result.failedRowIds.forEach(observed.pulledVersions.remove);
    result.newerFormat.keys.forEach(observed.pulledVersions.remove);
    for (final record in result.records) {
      observed.pulledVersions.add(record);
      switch (record.meta.recordType) {
        case 'tracker':
          await lifetime.local(
            () => _applyRemoteEncryptedTracker(
              models.Tracker.fromMap(_withAuthor(record)),
              record,
              stats,
              lifetime.checkCurrent,
            ),
          );
        case 'entry':
          final entry = models.TrackerEntry.fromMap(_withAuthor(record));
          final again = !observed.pulledEntries.add(entry.id);
          await lifetime.local(
            () => _pullEntry(
              entry,
              entry.updatedAtEpochMs,
              record.meta.deviceId,
              lastSync,
              stats,
              lifetime.checkCurrent,
              pulledBefore: again || observed.pullGoesOn,
              record: record,
            ),
          );
        case 'plan':
          await lifetime.local(
            () =>
                _applyRemoteEncryptedPlan(record, stats, lifetime.checkCurrent),
          );
        case 'tombstone':
          await lifetime.local(
            () => _applyRemoteEncryptedTombstone(
              record,
              stats,
              lifetime.checkCurrent,
            ),
          );
        default:
          observed.hadUnreadableEncryptedRows = true;
          // Unknown future record kinds stay fail-closed until their local
          // apply semantics are explicitly implemented and tested.
          break;
      }
      stats.arrived.add(record.meta.id);
    }
  }

  /// Sunucu sırayı satırın cihazıyla kurar; eski kayıtta yazar yazılı değildir.
  static Map<String, dynamic> _withAuthor(DecryptedSyncRecord record) => {
    ...record.payload,
    'deviceId': record.meta.deviceId,
  };

  static Future<void> _applyRemoteEncryptedTracker(
    models.Tracker remote,
    DecryptedSyncRecord record,
    SyncConflicts conflicts,
    void Function() checkCurrent,
  ) => _pullTracker(
    remote.id,
    SyncRecordFormat.stored('tracker', remote.toMap(), record.payload),
    remote.updatedAtEpochMs,
    record.meta.deviceId,
    conflicts,
    checkCurrent,
    record: record,
  );

  /// Ortak izci çekişi. Karar [TrackerSyncGateWriter] içinde yazım anındaki
  /// yerel satırla yeniden verilir; yerel hedef ve sabitleme korunur.
  static Future<void> _pullTracker(
    String id,
    Map<String, dynamic> remote,
    int remoteUpdated,
    String remoteDeviceId,
    SyncConflicts conflicts,
    void Function() checkCurrent, {
    DecryptedSyncRecord? record,
  }) async {
    if (id.isEmpty) return;
    ConflictAudit? lost;
    await TrackerSyncGateWriter.apply(
      TrackerSyncGateWriter.trackers,
      id,
      verify: checkCurrent,
      decide: (local) {
        lost = null;
        final next = conflicts.unlessDeletedHere(remote, record);
        if (local == null || next.row == null) {
          lost = next.heldBack;
          return next.row;
        }
        final readable = SyncConflicts.isReadable('tracker', local);
        final takesRemote =
            !readable ||
            _isRemoteNewer(
              remoteUpdated,
              local['updatedAtEpochMs'] as int? ?? 0,
              remoteDeviceId,
              local['deviceId'] as String? ?? '',
              localContent: SyncRecordFormat.wireOf('tracker', local),
              remoteContent: SyncRecordFormat.wireOf('tracker', remote),
            );
        lost = conflicts.auditOf(
          'tracker',
          record: record,
          local: local,
          remote: remote,
          takesRemote: takesRemote,
        );
        if (!takesRemote) return null;
        if (!readable) return remote;
        final model = models.Tracker.fromMap(local);
        return {
          ...remote,
          if (model.pinnedRank != null) 'pinnedRank': model.pinnedRank,
          if (model.targetValue != null) 'targetValue': model.targetValue,
          'targetDirection': model.targetDirection,
          'aggregation': model.aggregation,
        };
      },
      keep: () => conflicts.keep(lost, checkCurrent),
    );
  }

  /// Ortak girdi çekişi; çakışma birleştirmesi de yazım anındaki satırla.
  /// [pulledBefore]: this pull may have brought the local version itself, so
  /// without an unsent edit it is no change of this device.
  static Future<void> _pullEntry(
    models.TrackerEntry remote,
    int remoteUpdated,
    String remoteDeviceId,
    int lastSync,
    SyncConflicts conflicts,
    void Function() checkCurrent, {
    bool pulledBefore = false,
    DecryptedSyncRecord? record,
  }) async {
    if (remote.id.isEmpty) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    var payload = record?.payload ?? const <String, dynamic>{};
    var pulled = SyncRecordFormat.stored('entry', remote.toMap(), payload);
    final bare = BareDeletion.isBare(payload);
    ConflictAudit? lost;
    await TrackerSyncGateWriter.apply(
      TrackerSyncGateWriter.entries,
      remote.id,
      verify: checkCurrent,
      decide: (raw) {
        lost = null;
        if (bare && raw != null && SyncConflicts.isReadable('entry', raw)) {
          if (BareDeletion.isSame(remote, raw)) return null;
          payload = BareDeletion.filled(remote, raw);
          remote = models.TrackerEntry.fromMap(payload);
          pulled = SyncRecordFormat.stored('entry', remote.toMap(), payload);
        }
        final next = conflicts.unlessDeletedHere(pulled, record);
        if (raw == null || next.row == null) {
          lost = next.heldBack;
          return next.row;
        }
        if (!SyncConflicts.isReadable('entry', raw)) {
          lost = conflicts.auditOf(
            'entry',
            record: record,
            local: raw,
            remote: pulled,
            takesRemote: true,
          );
          return pulled;
        }
        final local = models.TrackerEntry.fromMap(raw);
        final remoteNewer = _isRemoteNewer(
          remoteUpdated,
          local.updatedAtEpochMs,
          remoteDeviceId,
          local.deviceId ?? '',
          localContent: SyncRecordFormat.wireOf('entry', raw),
          remoteContent: SyncRecordFormat.wireOf('entry', pulled),
        );
        // An unsent edit is a change of this device, also when the cursor has
        // passed it because the record waits in the send queue (L2-131).
        final at = local.updatedAtEpochMs;
        final synced = raw['localSyncPending'] == true
            ? (at > lastSync ? lastSync : at - 1)
            : (pulledBefore && at > lastSync ? at : lastSync);
        if (!_shouldResolve(local, remote, synced)) {
          return remoteNewer ? pulled : null;
        }
        final result = ConflictResolver().resolveEntry(
          local: local,
          remote: remote,
          lastSyncedAtEpochMs: synced,
          localDeviceId: conflicts.deviceId,
          remoteDeleted: false,
          localChanged:
              raw['localSyncPending'] == true ||
              (!pulledBefore && conflicts.changedHere('entry', local.id, raw)),
          remoteChanged: record?.meta.change == null
              ? null
              : conflicts.changedThere(record!),
          localUnsent: conflicts.unsentHere('entry', local.id, raw),
          localStored: SyncRecordFormat.carryUnknown(raw, local.toMap()),
          remoteStored: pulled,
        );
        lost = result.audit;
        return _withUnknownOfWinner(result.merged, local, remote, raw, payload)
          ..['lastSyncedAtEpochMs'] = now;
      },
      keep: () => conflicts.keep(lost, checkCurrent),
    );
  }

  /// The whole winner with the unknown fields of the side it came from; when
  /// both sides have its known content, those of the side with more fields.
  static Map<String, dynamic> _withUnknownOfWinner(
    models.TrackerEntry merged,
    models.TrackerEntry local,
    models.TrackerEntry remote,
    Map<String, dynamic> raw,
    Map<String, dynamic> payload,
  ) {
    final mine = SyncRecordFormat.carryUnknown(raw, merged.toMap());
    final theirs = SyncRecordFormat.stored('entry', merged.toMap(), payload);
    final key = syncContentKey(merged);
    if (key != syncContentKey(local)) return theirs;
    if (key != syncContentKey(remote)) return mine;
    String wire(Map<String, dynamic> m) =>
        syncContentKeyFromMap(SyncRecordFormat.wireOf('entry', m));
    return wire(mine).compareTo(wire(theirs)) >= 0 ? mine : theirs;
  }

  @foundation.visibleForTesting
  static Future<void> applyRemoteEncryptedPlanForTesting(
    DecryptedSyncRecord record,
  ) => BackupLifecycle.run(
    (lease) => _applyRemoteEncryptedPlan(
      record,
      SyncConflicts.read('', 0),
      lease.checkCurrent,
    ),
  );

  static Future<void> _applyRemoteEncryptedPlan(
    DecryptedSyncRecord record,
    SyncConflicts conflicts,
    void Function() checkCurrent,
  ) async {
    if (record.meta.recordType != 'plan' ||
        record.meta.deletedAt != null ||
        record.meta.id.isEmpty) {
      return;
    }

    final models.TrackerPlan remote;
    try {
      remote = models.TrackerPlan.fromMap(_withAuthor(record));
    } catch (_) {
      return;
    }
    final remoteUpdated = record.meta.updatedAt.millisecondsSinceEpoch;
    if (remote.id != record.meta.id ||
        remote.updatedAtEpochMs != remoteUpdated ||
        (record.payload['deviceId'] ?? remote.deviceId) != remote.deviceId) {
      return;
    }

    final remoteMap = SyncRecordFormat.stored(
      'plan',
      remote.toMap(),
      record.payload,
    );
    if (HiveService.isPermanentlyErased(
      remote.id,
      trackerId: remote.trackerId,
    )) {
      return;
    }
    final remoteVersion = EncryptedSyncVersion(
      updatedAt: record.meta.updatedAt,
      deviceId: record.meta.deviceId,
      payload: SyncRecordFormat.wireOf('plan', remoteMap),
    );
    int against(Map<String, dynamic>? local, String timestampKey) =>
        orderAgainst(remoteVersion, local, timestampKey);
    final id = record.meta.id;
    ConflictAudit? lost;
    await TrackerSyncGateWriter.apply(
      TrackerSyncGateWriter.plans,
      id,
      verify: checkCurrent,
      // Aynı sürüm yeniden yazılmaz ama kalmış eski iz yine kalkar.
      decide: (local) {
        lost = null;
        final order = against(
          local == null || !SyncConflicts.isReadable('plan', local)
              ? null
              : SyncRecordFormat.wireOf('plan', local),
          'updatedAtEpochMs',
        );
        final mark = HiveService.readTombstone(id);
        final takesRemote = order >= 0 && against(mark, 'deletedAtEpochMs') > 0;
        if (mark != null && against(mark, 'deletedAtEpochMs') <= 0) {
          // Also while the deleted row is still here: a kill came in between.
          lost = conflicts.auditOfHeldBack(record);
        } else if (local != null && order != 0) {
          lost = conflicts.auditOf(
            'plan',
            record: record,
            local: local,
            remote: remoteMap,
            takesRemote: takesRemote,
          );
        }
        if (!takesRemote) return null;
        return order == 0 ? local : remoteMap;
      },
      keep: () => conflicts.keep(lost, checkCurrent),
      // Yalnız yenilen iz kalkar: yazımdan sonra gelen yeni silme durur.
      then: () async {
        final mark = HiveService.readTombstone(id);
        if (mark != null && against(mark, 'deletedAtEpochMs') > 0) {
          await HiveService.deleteTombstone(id);
        }
      },
    );
  }

  @foundation.visibleForTesting
  static Future<void> applyRemoteEncryptedTombstoneForTesting(
    DecryptedSyncRecord record,
  ) => BackupLifecycle.run(
    (lease) => _applyRemoteEncryptedTombstone(
      record,
      SyncConflicts.read('', 0),
      lease.checkCurrent,
    ),
  );

  static Future<void> _applyRemoteEncryptedTombstone(
    DecryptedSyncRecord record,
    SyncConflicts conflicts,
    void Function() checkCurrent,
  ) async {
    final tombstone = encryptedTombstoneOf(record);
    if (tombstone == null) return;
    if (HiveService.isPermanentlyErased(record.meta.id)) return;

    final remoteVersion = EncryptedSyncVersion(
      updatedAt: record.meta.updatedAt,
      deviceId: record.meta.deviceId,
      payload: tombstone,
    );
    bool wins(Map<String, dynamic>? local, String timestampKey) =>
        orderAgainst(remoteVersion, local, timestampKey) > 0;
    final id = record.meta.id;
    final box = tombstonedBoxOf(tombstone['entityType'] as String);
    ConflictAudit? lost;
    await TrackerSyncGateWriter.delete(
      box,
      id,
      verify: checkCurrent,
      decide: (local) {
        final deletes =
            wins(local, 'updatedAtEpochMs') &&
            // The same deletion again still removes a row it is later than.
            orderAgainst(
                  remoteVersion,
                  HiveService.readTombstone(id),
                  'deletedAtEpochMs',
                ) >=
                0;
        lost = deletes
            ? conflicts.auditOfDeletion(kindOfTrackerBox(box), local, tombstone)
            : null;
        return deletes;
      },
      keep: () => conflicts.keep(lost, checkCurrent),
      // Silme sürerken gelen daha yeni iz durur.
      then: () async {
        if (wins(HiveService.readTombstone(id), 'deletedAtEpochMs')) {
          await HiveService.writeTombstoneRaw(tombstone);
        }
      },
    );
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

  /// LIFEOS-P0-02 encrypted push. Each record is read, compared and replaced
  /// only from the version that was read (L2-129): of two devices writing the
  /// same id one is stored, the other reads again. A losing version is not
  /// merged here; the next pull does that.
  static Future<EncryptedSyncSender> _sender(
    _SyncLifetime lifetime,
    String userId,
    String deviceId, {
    required SyncPullSnapshot observed,
    required SyncConflicts conflicts,
    required ResurrectionHold hold,
    required bool manual,
  }) async {
    lifetime.checkCurrent();
    // LIFE-217 / L2-123: kök anahtar yalnız SyncRootGate'ten gelir. Sunucu
    // hesabın kökünü, kaydını ya da sarmalını bilip cihazda o anahtar yoksa
    // `SyncRootNeedsPairing`: hiçbir şey yazılmaz, yeni kök üretilmez.
    // L2-124: records are written under the version of the newest root.
    final root = await _steps(lifetime).gate.root(userId);
    lifetime.checkCurrent();
    return EncryptedSyncSender(
      repository: EncryptedSyncRepository(
        lifetime.client,
        checkCurrent: lifetime.checkCurrent,
      ),
      checkCurrent: lifetime.checkCurrent,
      runLocal: lifetime.local,
      userId: userId,
      deviceId: deviceId,
      key: root.key,
      keyVersion: root.version,
      pulled: observed.pulledVersions,
      hold: hold,
      queue: SyncSendQueue.read(),
      conflicts: conflicts,
      manual: manual,
      isKnownThere: observed.isKnownThere,
      hasAllIds: observed.hasAllIds,
    );
  }

  static Future<void> _applyRemoteTracker(
    TrackerDto dto,
    SyncConflicts conflicts,
    void Function() checkCurrent,
  ) => _pullTracker(
    dto.id,
    dto.toLocal().toMap(),
    dto.toLocal().updatedAtEpochMs,
    dto.deviceId ?? '',
    conflicts,
    checkCurrent,
  );

  static int _max(int a, int b) => a > b ? a : b;

  /// Last-write-wins with a tiebreak on the two ROWS' authoring devices.
  ///
  /// [localRowDeviceId] must be the device that last wrote the LOCAL ROW, not
  /// the device running this code. Passing the running device made the rule
  /// asymmetric as soon as a third device had touched the record — each side
  /// kept its own value and no later sync repaired it.
  /// A row that never carried one counts as ''.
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
    // row forever.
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
    return syncContentKey(local) != syncContentKey(remote);
  }
}

/// Immutable initiating account/session plus the existing scope/wipe clock.
/// Network requests do not own a drain lease; only awaited local IO does.
final class _SyncLifetime {
  _SyncLifetime(this.client)
    : session = client.auth.currentSession,
      userId = client.auth.currentUser?.id ?? '',
      revision = BackupLifecycle.revision,
      restores = BackupLifecycle.restoreRevision;

  final SupabaseClient client;
  final Session? session;
  final String userId;
  final int revision;
  final int restores;

  bool get isCurrent =>
      _sameAccount && !_restored && !BackupLifecycle.isRestoring;

  /// A backup file replaced the rows since this run began.
  bool get _restored => BackupLifecycle.restoreRevision != restores;

  /// A run that a restore ended leaves no "syncing" behind; the next one reads
  /// the rows of the file.
  Future<void> leave() async {
    if (!_restored || !_sameAccount) return;
    await HiveService.updateScopedMeta({'syncStatus': 'idle'});
  }

  bool get _sameAccount =>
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

class _SyncResult {
  final int maxSeen;
  final SyncConflicts stats;
  final int previousCursor;
  final bool hadSkippedEncryptedWrite;
  final SyncPullSnapshot observed;
  final EncryptedSyncSender sender;
  final RecordSyncResult records;

  const _SyncResult(
    this.maxSeen,
    this.stats, {
    required this.previousCursor,
    required this.hadSkippedEncryptedWrite,
    required this.observed,
    required this.sender,
    required this.records,
  });
}

/// LIFE-096: şifreli yol açık değilken eşitleme çağrısı. Yeniden denenmez;
/// ileti sabittir (içerik, kimlik ya da sunucu yanıtı taşımaz).
final class _PlainPathClosed implements Exception {
  const _PlainPathClosed();
  @override
  String toString() => SyncService.kPlainPathClosedMessage;
}
