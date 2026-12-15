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
    final ex = executor;
    if (ex == null) {
      return HiveService.writeTrackerEntry(
        id,
        data,
        pendingSync: pendingSync,
        locallyCreated: locallyCreated,
      );
    }
    final trackerId = data['trackerId'] ?? data['categoryId'];
    if (HiveService.isPermanentlyErased(
      id,
      trackerId: trackerId is String ? trackerId : null,
    )) {
      throw StateError('Record was permanently erased');
    }
    final scope = HiveService.currentScope();
    final stored = _stored(scope, id, data, pendingSync, locallyCreated);
    // Doğrudan yol PLANDAKİ kapsama yazar: arada hesap değişse de kayıt
    // yanlış hesaba gitmez (HiveService.writeTrackerEntry kapsamı yeniden okur).
    Future<void> direct() => HiveService.putTrackerRecordInScope(
      'tracker_entries',
      scope,
      id,
      stored,
    );
    final occurredAt = data['occurredAtEpochMs'];
    final now = DateTime.now().millisecondsSinceEpoch;
    final res = WriteGate.planHive(
      HiveWriteRequest(
        target: TrackerHiveExecutor.target('tracker_entries', scope, id),
        op: op,
        recordId: id,
        payload: Map<String, Object?>.from(stored),
        kind: kind,
        source: WriteSource.ui,
        origin: WriteOrigin.confirmed,
        occurredAt: occurredAt is int ? occurredAt : now,
        idempotencyKey: _uuid.v4(),
      ),
      WriteContext(nowMs: now),
    );
    final plan = res.plan;
    if (plan == null) {
      throw StateError('tracker entry write rejected: ${res.violations}');
    }
    final WriteResult result;
    try {
      result = await WriteGate.commit(plan, ex);
    } catch (e) {
      // Günlükte bu commit'in satırı varsa adım yazılmış olabilir: doğrudan
      // yol aynı değeri yazsa da Recovery intent satırını geri alıp kaydı
      // sessizce silerdi. O durumda hata görünür kalır (eski commit gibi).
      if (await _journaled(ex, plan.journal.journalId)) {
        throw StateError('tracker entry write failed (${e.runtimeType})');
      }
      // Kapının kendisi çöktü (kapalı/yeniden açılmış Drift, JSON'a
      // çevrilemeyen değer, günlük hatası): kullanıcının kaydı düşmez, eski
      // doğrudan yol yazar. Yalnız tür adı; değer yok.
      debugPrint('tracker_entry_gate: kapı hatası ${e.runtimeType}, doğrudan');
      return direct();
    }
    // rejected = kapı hiçbir şey yazmadı (ör. ters bilgi anahtarı yok):
    // eski yol (her zaman yazar) korunur.
    if (result.status == WriteStatus.rejected) {
      debugPrint('tracker_entry_gate: kapı reddetti, doğrudan');
      return direct();
    }
    if (!result.ok) {
      // Günlükte satır yoksa hiçbir şey yazılmamıştır (ör. ön koşul okuması
      // fırlatıp `failed` döndü): kullanıcının kaydı düşmez, doğrudan yol.
      if (!await _journaled(ex, plan.journal.journalId)) {
        debugPrint(
          'tracker_entry_gate: ${result.status.name}, günlükte satır yok, doğrudan',
        );
        return direct();
      }
      throw StateError('tracker entry write ${result.status.name}');
    }
  }

  /// Günlükte bu commit'in satırı var mı. "Yok" yalnız günlük BAŞARIYLA
  /// okunup satır bulunamadığında ya da günlük kapalıysa (StateError: kapalı
  /// Drift) döner. Başka okuma hatası (geçici Drift hatası, bozuk satır
  /// FormatException) satırın varlığını bilemez: StateError atılır, doğrudan
  /// yol İKİNCİ kez yazmaz.
  static Future<bool> _journaled(StoreExecutor ex, String journalId) async {
    try {
      return await ex.getJournal(journalId) != null;
    } on StateError {
      return false;
    } catch (e) {
      throw StateError(
        'tracker entry write journal unreadable (${e.runtimeType})',
      );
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
