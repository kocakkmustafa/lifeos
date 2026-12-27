/// LIFE-099c2c2 (L2-029) — eşitleme çekişlerinin yazma kapısı girişi: çekilen
/// izci (`trackers`), girdi (`tracker_entries`) ve plan (`tracker_plans`)
/// yazımı ile mezar taşının getirdiği silme. Akış
/// [TrackerEntryGateWriter.commitRecord] ile ORTAKTIR, kaynak
/// [WriteSource.sync]'tir.
///
/// Karar ([apply]/[delete] `decide`) iki kez verilir: işe değip değmediğini
/// görmek için başta ve ASIL yazım anında, kayıt kilidi içinde, o anki yerel
/// satırla (arada await yok). Beklerken yerelde daha yeni bir düzenleme
/// yazıldıysa çekiş onu ezmez; beklerken silinen izci ya da girdi geri
/// gelmez (planda silme izini `decide` kendisi karşılaştırır).
///
/// Hesap denetimi (`verify` + kapsam) aynı iki noktada ve [then] adımından
/// önce yapılır; başlangıçta hesap değişimi bariyerine girilir
/// ([AccountSwitchBarrier.hold]), yani geçiş süren TEK kaydın bitmesini
/// bekler. Hesap değiştiyse [BackupOperationCancelled]: hiçbir hesaba yazılmaz.
///
/// Kapı bağlı değilken ya da kapının kabul etmediği hedefte aynı karar ve
/// denetimle, kayıt kilidi altında doğrudan yazılır.
library;

import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_write_lock.dart';
import 'package:lifeos/core/storage/scope_key_move.dart';
import 'package:lifeos/core/sync/bare_deletion.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_erasure_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_plan_gate_writer.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

abstract final class TrackerSyncGateWriter {
  static const String trackers = 'trackers';
  static const String entries = 'tracker_entries';
  static const String plans = 'tracker_plans';

  /// [decide] yerel satırı (yoksa null) alır; yazılacak satırı ya da yerel
  /// kalacaksa null döner. Eşzamanlı ve yan etkisiz olmalıdır. Satır zaten
  /// aynıysa yazılmaz ve günlüğe girmez, [then] yine çalışır. Dönüş: karar
  /// uygulandı mı.
  ///
  /// [keep] (L2-132) runs after the decision and before anything is written:
  /// it keeps the version that loses. When it throws, nothing is written. When
  /// the local row changed while it ran, the decision and [keep] come again.
  static Future<bool> apply(
    String box,
    String id, {
    required void Function() verify,
    required Map<String, dynamic>? Function(Map<String, dynamic>? local) decide,
    Future<void> Function()? keep,
    Future<void> Function()? then,
  }) => _run(box, id, WriteOp.update, verify, decide, keep, then);

  /// [decide] yerel satır (yoksa null) silinmeli mi der. Satır yoksa yalnız
  /// [then] çalışır (mezar taşı yazımı). Dönüş: silme geçerli sayıldı mı.
  static Future<bool> delete(
    String box,
    String id, {
    required void Function() verify,
    required bool Function(Map<String, dynamic>? local) decide,
    Future<void> Function()? keep,
    Future<void> Function()? then,
  }) => _run(
    box,
    id,
    WriteOp.delete,
    verify,
    (local) => decide(local) ? const {} : null,
    keep,
    then,
  );

  /// L2-131: the server has the version of entry [id] that was sent; its marks
  /// of an unsent change go. Under the lock of the record, without a journal
  /// row: the content stays as it is and there is nothing to undo.
  ///
  /// [isSentVersion] is asked with the row stored now, and the row is put
  /// without an await in between: an edit made while the request was running
  /// keeps its mark, also when its time is the same. [createdRemotely]: the
  /// server now has a row for the id, whatever was edited since.
  static Future<void> acknowledgeEntry(
    String id, {
    required void Function() verify,
    required bool createdRemotely,
    required bool Function(Map<String, dynamic> stored) isSentVersion,
    bool contentHereOnly = false,
  }) {
    final scope = HiveService.currentScope();
    return RecordWriteLock.run<void>([id], () async {
      verify();
      if (HiveService.currentScope() != scope) {
        throw const BackupOperationCancelled();
      }
      final raw = HiveService.readTrackerRecordInScope(entries, scope, id);
      if (raw == null) return;
      final pending = raw['localSyncPending'] == true;
      if (!pending && raw['localSyncCreated'] != true) return;
      final sent = isSentVersion(raw);
      final row = {...raw};
      if (sent) row.remove(BareDeletion.contentHereOnlyKey);
      if (sent && contentHereOnly) row[BareDeletion.contentHereOnlyKey] = true;
      if (!sent && !createdRemotely) return;
      await HiveService.putTrackerRecordInScope(
        entries,
        scope,
        id,
        TrackerEntryGateWriter.storedFor(
          scope,
          id,
          row,
          pendingSync: !sent && pending,
          locallyCreated: false,
        ),
      );
    });
  }

  /// L2-133: gives a copy of an older app the time of its version ([at]; null
  /// leaves it). Under the lock of the record, without a journal row: the
  /// content stays as it is and there is nothing to undo.
  static Future<void> retime(
    String box,
    String id, {
    required void Function() verify,
    required int? Function(Map<String, dynamic> stored) at,
  }) {
    final scope = HiveService.currentScope();
    return RecordWriteLock.run<void>([id], () async {
      verify();
      if (HiveService.currentScope() != scope) {
        throw const BackupOperationCancelled();
      }
      final raw = HiveService.readTrackerRecordInScope(box, scope, id);
      final time = raw == null ? null : at(raw);
      if (raw == null || time == null || time == raw['updatedAtEpochMs']) {
        return;
      }
      await HiveService.putTrackerRecordInScope(box, scope, id, {
        ...raw,
        'updatedAtEpochMs': time,
      });
    });
  }

  static Future<bool> _run(
    String box,
    String id,
    WriteOp op,
    void Function() verify,
    Map<String, dynamic>? Function(Map<String, dynamic>? local) decide,
    Future<void> Function()? keep,
    Future<void> Function()? then,
  ) {
    final scope = HiveService.currentScope();
    void check() {
      verify();
      if (HiveService.currentScope() != scope) {
        throw const BackupOperationCancelled();
      }
    }

    Map<String, dynamic>? local() =>
        HiveService.readTrackerRecordInScope(box, scope, id);

    var existed = false;
    Map<String, dynamic>? decideNow() {
      check();
      final current = local();
      if (current != null) {
        existed = true;
      } else if (existed && op != WriteOp.delete && box != plans) {
        return null;
      }
      final next = decide(current);
      if (next == null || op == WriteOp.delete) return next;
      final parent = box == trackers
          ? null
          : next['trackerId'] ?? next['categoryId'];
      if (HiveService.isPermanentlyErased(
        id,
        trackerId: parent is String ? parent : null,
      )) {
        return null;
      }
      return box == entries
          ? TrackerEntryGateWriter.storedFor(scope, id, next)
          : next;
    }

    return AccountSwitchBarrier.hold<bool>(() async {
      for (var attempt = 0; ; attempt++) {
        final current = local();
        final stored = decideNow();
        bool moved() => keep != null && !_unchanged(current, local());
        if (keep != null) {
          await keep();
          check();
        }
        var again = moved();
        if (!again) {
          if (stored == null) return false;
          final needed = op == WriteOp.delete
              ? current != null
              : !_same(current, stored);
          if (!needed) break;
          // Only over the version that [keep] has seen.
          final written = await _write(box, scope, id, op, stored, () {
            check();
            return (again = moved()) ? null : decideNow();
          });
          if (written) break;
          if (!again) return false;
        }
        if (attempt == 4) throw StateError('Local record keeps changing');
      }
      if (then != null) {
        check();
        await then();
      }
      return true;
    });
  }

  static bool _unchanged(Map<String, dynamic>? a, Map<String, dynamic>? b) =>
      a == null || b == null ? identical(a, b) : ScopeKeyMove.deepEq(a, b);

  /// `lastSyncedAtEpochMs` her çekişte değişir ve hiçbir karar onu okumaz.
  static bool _same(Map<String, dynamic>? a, Map<String, dynamic> b) {
    Map<String, dynamic> content(Map<String, dynamic> m) =>
        {...m}..remove('lastSyncedAtEpochMs');
    return a != null && ScopeKeyMove.deepEq(content(a), content(b));
  }

  /// false = yazım anında karar değişti, yerel satır kaldı.
  static Future<bool> _write(
    String box,
    String scope,
    String id,
    WriteOp op,
    Map<String, dynamic> stored,
    Map<String, dynamic>? Function() decideNow,
  ) async {
    var kept = false;
    var cancelled = false;
    Map<String, dynamic> fresh() {
      try {
        final next = decideNow();
        if (next != null) return next;
      } on BackupOperationCancelled {
        cancelled = true;
        rethrow;
      }
      kept = true;
      throw const _LocalKept();
    }

    Future<void> direct() => RecordWriteLock.run<void>([id], () async {
      final next = decideNow();
      if (next == null) {
        kept = true;
      } else if (op == WriteOp.delete) {
        await HiveService.deleteTrackerRecordInScope(box, scope, id);
      } else {
        await HiveService.putTrackerRecordInScope(box, scope, id, next);
      }
    });

    final ex = TrackerEntryGateWriter.executor;
    if (ex == null || !TrackerErasureGateWriter.gateable(scope, id)) {
      await direct();
      return !kept;
    }
    final at = stored['updatedAtEpochMs'];
    try {
      await TrackerEntryGateWriter.commitRecord(
        ex,
        box: box,
        kind: switch (box) {
          trackers => TrackerGateWriter.kind,
          entries => TrackerEntryGateWriter.kind,
          _ => TrackerPlanGateWriter.kind,
        },
        label: 'tracker sync',
        scope: scope,
        id: id,
        stored: stored,
        op: op,
        source: WriteSource.sync,
        occurredAt: at is int ? at : null,
        direct: direct,
        freshStored: op == WriteOp.delete ? null : fresh,
        guardDelete: op == WriteOp.delete ? fresh : null,
      );
    } on StateError {
      // Kapı, yazım anındaki kararı "geri alındı" olarak bildirir.
      if (cancelled) throw const BackupOperationCancelled();
      if (!kept) rethrow;
    }
    return !kept;
  }
}

/// Yazım anında yerel satır kaldı. Exception: kapı yalnız onu telafi eder.
final class _LocalKept implements Exception {
  const _LocalKept();
  @override
  String toString() => 'Local record kept';
}
