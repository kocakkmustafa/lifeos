/// L2-041 — seri gün durumunun (`streak_day_statuses`: gün → dinlenme,
/// hastalık, sakatlık) tek yazma kapısı girişi. Akış
/// [TrackerEntryGateWriter.commitRecord] ile ORTAKTIR (aynı yürütücü,
/// mantıksal kutu `streak_days`, kimlik `YYYY-MM-DD`).
///
/// Kapsam yazımın başında BİR KEZ alınır; hedef `streak_days/<kapsam>/<gün>`
/// olduğundan günlük satırının sahibi (`owner_ref`) o kapsamdır ve arada hesap
/// değişse de yazım özgün hesaba gider. Kapı yokken eski yol
/// (`HiveService.writeStreakDayStatus` / `removeStreakDayStatus`).
///
/// Gün durumunun kaldırılması (gün yeniden "etkin") kişinin olağan
/// değişikliğidir, kalıcı silme değildir: günlüğe `delete` olarak girer ve geri
/// alınabilir. Kutu senkron edilmez, mezar taşı yoktur.
library;

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/repositories/gate_writes.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

abstract final class StreakGateWriter {
  static const String kind = 'streak_day';
  static const String _box = 'streak_days';

  /// [dateKey] gününün durumunu [status] (ör. `resting`) yapar.
  static Future<void> setDay(String dateKey, String status) async {
    final ex = TrackerEntryGateWriter.executor;
    if (ex == null) return HiveService.writeStreakDayStatus(dateKey, status);
    final scope = HiveService.currentScope();
    final stored = <String, dynamic>{'status': status};
    final exists =
        HiveService.readTrackerRecordInScope(_box, scope, dateKey) != null;
    return GateWrites.hive(
      ex,
      box: _box,
      kind: kind,
      label: 'streak day',
      scope: scope,
      id: dateKey,
      stored: stored,
      op: exists ? WriteOp.update : WriteOp.create,
      occurredAt: null,
      direct: () =>
          HiveService.putTrackerRecordInScope(_box, scope, dateKey, stored),
    );
  }

  /// [dateKey] gününün durumunu kaldırır; kayıt yoksa no-op.
  static Future<void> clearDay(String dateKey) async {
    final ex = TrackerEntryGateWriter.executor;
    if (ex == null) return HiveService.removeStreakDayStatus(dateKey);
    final scope = HiveService.currentScope();
    final current = HiveService.readTrackerRecordInScope(_box, scope, dateKey);
    if (current == null) return;
    return GateWrites.hive(
      ex,
      box: _box,
      kind: kind,
      label: 'streak day',
      scope: scope,
      id: dateKey,
      stored: const {},
      op: WriteOp.delete,
      occurredAt: null,
      direct: () =>
          HiveService.deleteTrackerRecordInScope(_box, scope, dateKey),
    );
  }
}
