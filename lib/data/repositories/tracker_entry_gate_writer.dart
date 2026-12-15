/// LIFE-099c2b4 — izci kaydı (`tracker_entries`) yazımının tek yazma kapısı
/// girişi. `TrackerEntryWriter.addEntry/updateEntry` buraya devreder.
///
/// Kapı bağlıyken ([executor] dolu): `WriteGate.planHive` + `WriteGate.commit`
/// (günlük intent → adım → applied; hedef `tracker_entries/<kapsam>/<kimlik>`,
/// kapsam yazım anındaki oturum kapsamı). Değer, eski yoldaki
/// `HiveService.writeTrackerEntry` ile AYNI haritadır (localSync* bayrakları
/// burada hesaplanır; yürütücü haritayı olduğu gibi yazar).
///
/// Kapı bağlı değilken ([executor] null: test, kapı kurulumu henüz bitmemiş ya
/// da başarısız): ESKİ doğrudan yol (`HiveService.writeTrackerEntry`). Bu
/// bilinçli bir geçiştir: kurulum hatası kullanıcının kaydını düşürmez, davranış
/// bugünküyle aynı kalır ve dilim geri alınabilir. Aynı gerekçeyle kapı bağlıyken
/// commit ham istisna atarsa (ör. güvenli silme/aktarım sonrası kapanmış Drift)
/// ya da `rejected` dönerse (kapı hiçbir şey yazmadı) eski yol yazar;
/// `rolledBack`/`failed` ise StateError. Kompozisyon kökü
/// (`lib/app/di/write_gate_runtime.dart`) [executor]'ı bağlar ve çözer.
library;

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

abstract final class TrackerEntryGateWriter {
  /// Kompozisyon kökü bağlar; null = kapı yok, eski doğrudan yol.
  static StoreExecutor? executor;

  static const _uuid = Uuid();
  static const String kind = 'tracker_entry';

  /// [data] = `TrackerEntry.toMap()`. Kalıcı silinmiş kimlik/izci: StateError
  /// (eski yolla aynı). Kapı yazımı uygulanmazsa StateError (değer içermez).
  static Future<void> write(
    String id,
    Map<String, dynamic> data, {
    required WriteOp op,
    bool? pendingSync,
    bool? locallyCreated,
  }) async {
    Future<void> direct() => HiveService.writeTrackerEntry(
      id,
      data,
      pendingSync: pendingSync,
      locallyCreated: locallyCreated,
    );
    final ex = executor;
    if (ex == null) return direct();
    final trackerId = data['trackerId'] ?? data['categoryId'];
    if (HiveService.isPermanentlyErased(
      id,
      trackerId: trackerId is String ? trackerId : null,
    )) {
      throw StateError('Record was permanently erased');
    }
    final scope = HiveService.currentScope();
    final stored = _stored(scope, id, data, pendingSync, locallyCreated);
    final occurredAt = data['occurredAtEpochMs'];
    return commitRecord(
      ex,
      box: 'tracker_entries',
      kind: kind,
      label: 'tracker entry',
      scope: scope,
      id: id,
      stored: stored,
      op: op,
      occurredAt: occurredAt is int ? occurredAt : null,
      direct: direct,
    );
  }

  /// Ortak kapı akışı (izci girdisi ve planı paylaşır): planla, commit et,
  /// ham istisna/rejected'ta [direct], rolledBack/failed'da StateError.
  /// [occurredAt] null ise şimdi.
  static Future<void> commitRecord(
    StoreExecutor ex, {
    required String box,
    required String kind,
    required String label,
    required String scope,
    required String id,
    required Map<String, dynamic> stored,
    required WriteOp op,
    required int? occurredAt,
    required Future<void> Function() direct,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final res = WriteGate.planHive(
      HiveWriteRequest(
        target: TrackerHiveExecutor.target(box, scope, id),
        op: op,
        recordId: id,
        payload: Map<String, Object?>.from(stored),
        kind: kind,
        source: WriteSource.ui,
        origin: WriteOrigin.confirmed,
        occurredAt: occurredAt ?? now,
        idempotencyKey: _uuid.v4(),
      ),
      WriteContext(nowMs: now),
    );
    final plan = res.plan;
    if (plan == null) {
      throw StateError('$label write rejected: ${res.violations}');
    }
    final WriteResult result;
    try {
      result = await WriteGate.commit(plan, ex);
    } catch (e) {
      // Günlükte bu commit'in satırı varsa adım yazılmış olabilir: doğrudan
      // yol aynı değeri yazsa da Recovery intent satırını geri alıp kaydı
      // sessizce silerdi. O durumda hata görünür kalır (eski commit gibi).
      final bool journaled;
      try {
        journaled = await ex.getJournal(plan.journal.journalId) != null;
      } catch (_) {
        // Günlük okunamıyor (kapalı Drift): satır yazılamamıştır.
        debugPrint('${box}_gate: kapı hatası ${e.runtimeType}, doğrudan');
        return direct();
      }
      if (journaled) {
        throw StateError('$label write failed (${e.runtimeType})');
      }
      // Kapının kendisi çöktü (kapalı/yeniden açılmış Drift, JSON'a
      // çevrilemeyen değer, günlük hatası): kullanıcının kaydı düşmez, eski
      // doğrudan yol yazar. Yalnız tür adı; değer yok.
      debugPrint('${box}_gate: kapı hatası ${e.runtimeType}, doğrudan');
      return direct();
    }
    // rejected = kapı hiçbir şey yazmadı (ör. ters bilgi anahtarı yok):
    // eski yol (her zaman yazar) korunur.
    if (result.status == WriteStatus.rejected) {
      debugPrint('${box}_gate: kapı reddetti, doğrudan');
      return direct();
    }
    if (!result.ok) {
      throw StateError('$label write ${result.status.name}');
    }
  }

  /// `HiveService.writeTrackerEntry` bayrak kuralının kapı karşılığı: gelen
  /// localSync* alanları atılır; bekleyen/yerel-yaratım bayrakları argümandan,
  /// yoksa HEDEF kapsamdaki mevcut kayıttan gelir.
  static Map<String, dynamic> _stored(
    String scope,
    String id,
    Map<String, dynamic> data,
    bool? pendingSync,
    bool? locallyCreated,
  ) {
    final stored = Map<String, dynamic>.from(data)
      ..remove('localSyncPending')
      ..remove('localSyncCreated')
      ..remove('localSyncCreateAttempted');
    final current = HiveService.readTrackerRecordInScope(
      'tracker_entries',
      scope,
      id,
    );
    if (pendingSync ?? current?['localSyncPending'] == true) {
      stored['localSyncPending'] = true;
      if (locallyCreated ?? current?['localSyncCreated'] == true) {
        stored['localSyncCreated'] = true;
        if (current?['localSyncCreateAttempted'] == true) {
          stored['localSyncCreateAttempted'] = true;
        }
      }
    }
    return stored;
  }
}
