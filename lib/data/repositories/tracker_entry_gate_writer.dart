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
import 'package:lifeos/core/sync/sync_record_format.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/domain/write_gate/inverse_cipher.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_commit.dart'
    show kKeyOfOtherOwner, kKeyOfOtherRecord, kOpenStepOfRecord;
import 'package:lifeos/domain/write_gate/write_gate.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

abstract final class TrackerEntryGateWriter {
  /// Kompozisyon kökü bağlar; null = kapı yok, eski doğrudan yol.
  static StoreExecutor? executor;

  static const _uuid = Uuid();
  static const String kind = 'tracker_entry';

  /// Kullanıcı düzenlemesi, aynı kaydın saklı sürümünden KESİN sonra damgalanır:
  /// saklı sürüm bu cihazın saatinden ileride olabilir (başka cihaz ya da geri
  /// yükleme) ve LWW düzenlemeyi ancak daha yeniyse korur. Yazımdan hemen önce
  /// yeniden çağrılabilir; satır yoksa [data] olduğu gibi döner.
  static Map<String, dynamic> laterThanStored(
    String box,
    String scope,
    String id,
    Map<String, dynamic> data,
  ) {
    final current = HiveService.readTrackerRecordInScope(box, scope, id);
    // L2-127: fields a newer app wrote stay with the record through the edit.
    final edit = SyncRecordFormat.carryUnknown(current, data);
    final stored = current?['updatedAtEpochMs'];
    final at = edit['updatedAtEpochMs'];
    if (stored is! int || (at is int && at > stored)) return edit;
    return {...edit, 'updatedAtEpochMs': stored + 1};
  }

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
    final scope = HiveService.currentScope();
    Map<String, dynamic> edited() => op == WriteOp.update
        ? laterThanStored('tracker_entries', scope, id, data)
        : data;
    if (ex == null) {
      return HiveService.writeTrackerEntry(
        id,
        edited(),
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
    // Plan yükü (günlükteki `written`) planlama anındaki bayraklarla kurulur.
    // Hive'a ASIL yazım anında bayraklar güncel kayıttan yeniden hesaplanır
    // (aşağıda `_JournalWriteTracker.write`): commit içindeki await'ler
    // (getJournal/read/seal/putJournal) sırasında `_acknowledgeEntry` ya da
    // başka bir yol localSync* bayraklarını değiştirebilir; bayat bayrak geri
    // yazılmasın. Geri alma etkisi: bayraklar kayarsa şimdiki kayıt ne `prior`
    // ne `written` olur → "interfered" (hiçbir hedefe yazılmaz, satır failed);
    // veri kaybı yok, muhafazakâr yön.
    final stored = storedFor(
      scope,
      id,
      edited(),
      pendingSync: pendingSync,
      locallyCreated: locallyCreated,
    );
    // Doğrudan yol PLANDAKİ kapsama yazar: arada hesap değişse de kayıt
    // yanlış hesaba gitmez (HiveService.writeTrackerEntry kapsamı yeniden okur).
    // Bayraklar yazım anında güncel kayıttan (arada await yok).
    Future<void> direct() => HiveService.putTrackerRecordInScope(
      'tracker_entries',
      scope,
      id,
      storedFor(
        scope,
        id,
        edited(),
        pendingSync: pendingSync,
        locallyCreated: locallyCreated,
      ),
    );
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
      freshStored: () => storedFor(
        scope,
        id,
        edited(),
        pendingSync: pendingSync,
        locallyCreated: locallyCreated,
      ),
    );
  }

  /// Ortak kapı akışı (izci girdisi ve planı paylaşır): planla, commit et,
  /// ham istisna/rejected'ta ya da günlüğe hiç yazılmadan dönen
  /// rolledBack/failed'da [direct]; günlüğe yazıldıysa StateError.
  /// [occurredAt] null ise şimdi. [freshStored] verilirse hedefin İLERİ adımı
  /// Hive'a yazılırken yük o anda yeniden kurulur (güncel localSync*
  /// bayrakları); commit içi geri alma yazımı (prior) olduğu gibi kalır.
  /// [guardDelete] silme adımından hemen önce, kilit içinde bir kez çalışır;
  /// Exception atarsa silinmez.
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
    Map<String, dynamic> Function()? freshStored,
    void Function()? guardForward,
    void Function()? guardDelete,
    WriteSource source = WriteSource.ui,
  }) => commitRecordResult(
    ex,
    box: box,
    kind: kind,
    label: label,
    scope: scope,
    id: id,
    stored: stored,
    op: op,
    occurredAt: occurredAt,
    direct: direct,
    freshStored: freshStored,
    guardForward: guardForward,
    guardDelete: guardDelete,
    source: source,
  );

  /// L2-039 (W1): [commitRecord] with the caller's [idempotencyKey] (null: a
  /// new one) and its result. The same key twice writes once (the second is
  /// `applied` + `duplicate` with the same `journalId`); the `journalId` of an
  /// applied write undoes it (`JournaledWriter.undo`). A key of another
  /// record or owner throws and writes nothing. When the old way wrote
  /// ([direct]) the result is `applied` without a `journalId`: nothing to
  /// undo.
  static Future<WriteResult> commitRecordResult(
    StoreExecutor ex, {
    String? idempotencyKey,
    required String box,
    required String kind,
    required String label,
    required String scope,
    required String id,
    required Map<String, dynamic> stored,
    required WriteOp op,
    required int? occurredAt,
    required Future<void> Function() direct,
    Map<String, dynamic> Function()? freshStored,
    void Function()? guardForward,
    void Function()? guardDelete,
    WriteSource source = WriteSource.ui,
  }) async {
    final target = TrackerHiveExecutor.target(box, scope, id);
    final now = DateTime.now().millisecondsSinceEpoch;
    final res = WriteGate.planHive(
      HiveWriteRequest(
        target: target,
        op: op,
        recordId: id,
        payload: Map<String, Object?>.from(stored),
        kind: kind,
        source: source,
        origin: WriteOrigin.confirmed,
        occurredAt: occurredAt ?? now,
        idempotencyKey: idempotencyKey ?? _uuid.v4(),
      ),
      WriteContext(nowMs: now),
    );
    final plan = res.plan;
    if (plan == null) {
      throw StateError('$label write rejected: ${res.violations}');
    }
    final WriteResult result;
    // Günlük yazımı bayrakla izlenir (günlüğü yeniden OKUMAK geçici bir okuma
    // hatasında kaydı düşürürdü).
    // Yalnız İLERİ adım (plandaki adımın yük nesnesi) yeniden kurulur; commit
    // içi geri alma aynı hedefe `prior` yazar ve o yük olduğu gibi kalmalıdır.
    final forward = [
      for (final s in plan.steps)
        if (s.store == StoreKind.hive && s.target == target) s.payload,
    ];
    bool isForward(StoreKind store, String t, Map<String, Object?> payload) =>
        store == StoreKind.hive &&
        t == target &&
        forward.any((p) => identical(p, payload));
    final tracked = _JournalWriteTracker(
      ex,
      guardDelete: op == WriteOp.delete ? guardDelete : null,
      freshPayloadFor: (store, t, payload) {
        if (!isForward(store, t, payload)) return null;
        // LIFE-099c2b9: kilit içinde, ileri adım yazılırken (await yok) —
        // uçuştaki upsert araya giren silmeyi diriltmesin. Exception atmalı
        // (Error değil): kapı yalnız Exception'ı telafi eder.
        guardForward?.call();
        return freshStored == null
            ? null
            : Map<String, Object?>.from(freshStored());
      },
    );
    try {
      result = await WriteGate.commit(plan, tracked);
    } catch (e) {
      // putJournal çağrıldıysa günlükte satır/adım yazılmış olabilir: doğrudan
      // yol aynı değeri yazsa da Recovery intent satırını geri alıp kaydı
      // sessizce silerdi. O durumda hata görünür kalır (eski commit gibi).
      if (tracked.journalWritten) {
        throw StateError('$label write failed (${e.runtimeType})');
      }
      // Kapının kendisi çöktü (kapalı/yeniden açılmış Drift, JSON'a
      // çevrilemeyen değer, günlük hatası): kullanıcının kaydı düşmez, eski
      // doğrudan yol yazar. Yalnız tür adı; değer yok.
      debugPrint('${box}_gate: kapı hatası ${e.runtimeType}, doğrudan');
      await direct();
      return _wroteDirect;
    }
    // rejected = kapı hiçbir şey yazmadı (ör. ters bilgi anahtarı yok):
    // eski yol (her zaman yazar) korunur.
    if (result.status == WriteStatus.rejected) {
      // A key of another record or owner: the old way would write a second
      // time under the same key.
      // An open step of the record that could not be resolved: the old way
      // would be set back by its later rollback.
      if (result.error == kKeyOfOtherRecord ||
          result.error == kKeyOfOtherOwner ||
          result.error == kOpenStepOfRecord) {
        throw StateError('$label write rejected (${result.error})');
      }
      debugPrint('${box}_gate: kapı reddetti, doğrudan');
      await direct();
      return _wroteDirect;
    }
    if (!result.ok) {
      // putJournal hiç çağrılmadıysa hiçbir şey yazılmamıştır (ör. ön koşul
      // okuması fırlatıp `failed` döndü): kullanıcının kaydı düşmez, doğrudan
      // yol.
      if (!tracked.journalWritten) {
        debugPrint(
          '${box}_gate: ${result.status.name}, günlükte satır yok, doğrudan',
        );
        await direct();
        return _wroteDirect;
      }
      throw StateError('$label write ${result.status.name}');
    }
    return result;
  }

  static const _wroteDirect = WriteResult(status: WriteStatus.applied);

  /// `HiveService.writeTrackerEntry` bayrak kuralının kapı karşılığı: gelen
  /// localSync* alanları atılır; bekleyen/yerel-yaratım bayrakları argümandan,
  /// yoksa HEDEF kapsamdaki mevcut kayıttan gelir.
  static Map<String, dynamic> storedFor(
    String scope,
    String id,
    Map<String, dynamic> data, {
    bool? pendingSync,
    bool? locallyCreated,
  }) {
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

/// Yürütücüyü saran ince sınıf: `putJournal` ÇAĞRILDI mı bilgisini tutar.
/// Bayrak çağrıdan ÖNCE kalkar (çağrı yarıda fırlatsa da satır yazılmış
/// olabilir: muhafazakâr). Tüm çağrılar olduğu gibi devredilir.
/// Sarmalanan yürütücünün ters bilgi şifresi de devredilir (kapı
/// `inverseCipherOf` ile okur; sarmalayıcı onu gizlerse şifre yokmuş gibi
/// davranırdı).
class _JournalWriteTracker implements StoreExecutor, InverseCipherHolder {
  _JournalWriteTracker(this._inner, {this.freshPayloadFor, this.guardDelete});
  final StoreExecutor _inner;

  /// Yalnız ilk silmede (ileri adım) çalışır: commit içi geri alma da aynı
  /// hedefi silebilir ve denetime takılmamalıdır.
  void Function()? guardDelete;

  /// Hedef İLERİ adım yazılırken yük güncel kayıttan yeniden kurulur (null =
  /// olduğu gibi; geri alma yazımı [payload] plandaki nesne olmadığı için
  /// dokunulmaz). Çağrıdan Hive put'a kadar zincirde await yoktur (sarmalayıcı
  /// → Drift yürütücü → TrackerHiveExecutor → put senkron ilerler), yani bayrak
  /// okuma ile yazım arasında kayıt değişemez.
  final Map<String, Object?>? Function(
    StoreKind store,
    String target,
    Map<String, Object?> payload,
  )?
  freshPayloadFor;

  @override
  InverseCipher? get inverseCipher => inverseCipherOf(_inner);

  bool journalWritten = false;

  @override
  Future<void> putJournal(JournalEntry entry) {
    journalWritten = true;
    return _inner.putJournal(entry);
  }

  @override
  Future<JournalEntry?> getJournal(String journalId) =>
      _inner.getJournal(journalId);
  @override
  Future<Map<String, Object?>?> read(StoreKind store, String target) =>
      _inner.read(store, target);
  @override
  Future<void> write(
    StoreKind store,
    String target,
    Map<String, Object?> payload,
  ) => _inner.write(
    store,
    target,
    freshPayloadFor?.call(store, target, payload) ?? payload,
  );
  @override
  Future<void> delete(StoreKind store, String target) async {
    final guard = guardDelete;
    guardDelete = null;
    guard?.call();
    return _inner.delete(store, target);
  }

  @override
  Future<List<JournalEntry>> journalByStatus(JournalStatus status) =>
      _inner.journalByStatus(status);
  @override
  Future<bool> isStepDone(String idempotencyKey, int stepNo) =>
      _inner.isStepDone(idempotencyKey, stepNo);
  @override
  Future<void> markStepDone(String idempotencyKey, int stepNo) =>
      _inner.markStepDone(idempotencyKey, stepNo);
}
