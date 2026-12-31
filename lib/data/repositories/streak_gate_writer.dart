/// L2-041 — seri gün durumunun (`streak_day_statuses`: gün → dinlenme,
/// hastalık, sakatlık) tek yazma kapısı girişi. Akış
/// [TrackerEntryGateWriter.commitRecord] ile ORTAKTIR (aynı yürütücü,
/// mantıksal kutu `streak_days`, kimlik `YYYY-MM-DD`).
///
/// Kapsam çağıranda yazımın başında BİR KEZ alınır ve buraya verilir; hedef
/// `streak_days/<kapsam>/<gün>` olduğundan günlük satırının sahibi
/// (`owner_ref`) o kapsamdır ve arada hesap değişse de yazım özgün hesaba
/// gider. Kapı yokken eski yol: aynı değer aynı kapsama, hata eskisi gibi
/// yutulur (`HiveService.writeStreakDayStatus` da yutuyordu).
///
/// Gün durumunun kaldırılması (gün yeniden "etkin") kişinin olağan
/// değişikliğidir, kalıcı silme değildir: günlüğe `delete` olarak girer ve geri
/// alınabilir. Kutu senkron edilmez, mezar taşı yoktur. "Şimdiki durum"
/// ([setCurrent]) gün durumlarından türeyen ayardır (kural kapsamı dışı,
/// `writeCurrentUserStatus` sınıfı); yalnız aynı kapsama yazılır.
library;

import 'package:flutter/foundation.dart';

import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/repositories/gate_writes.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

abstract final class StreakGateWriter {
  static const String kind = 'streak_day';
  static const String _box = 'streak_days';

  static Future<void> _oldWay(Future<void> Function() write) async {
    try {
      await write();
    } catch (e) {
      debugPrint('streak_gate: eski yol yazamadı (${e.runtimeType})');
    }
  }

  /// L2-173: "sick" and "injured" say something about the person's health; a
  /// planned rest does not.
  static bool _isHealth(String status) =>
      const {'sick', 'injured'}.contains(status);

  /// [scope]'ta [dateKey] gününün durumunu [status] (ör. `resting`) yapar.
  /// A health status asks for the consent; without it nothing is written (the
  /// person was told).
  static Future<void> setDay(String scope, String dateKey, String status) =>
      _isHealth(status)
      ? HealthValueConsent.orElse(
          null,
          () => HealthValueConsent.guard(
            () => _setDay(scope, dateKey, status),
            scope,
          ),
        )
      : _setDay(scope, dateKey, status);

  static Future<void> _setDay(String scope, String dateKey, String status) {
    final stored = <String, dynamic>{'status': status};
    Future<void> direct() =>
        HiveService.putTrackerRecordInScope(_box, scope, dateKey, stored);
    final ex = TrackerEntryGateWriter.executor;
    if (ex == null) return _oldWay(direct);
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
      direct: direct,
    );
  }

  /// [scope]'ta [dateKey] gününün durumunu kaldırır; kayıt yoksa no-op.
  static Future<void> clearDay(String scope, String dateKey) async {
    Future<void> direct() =>
        HiveService.deleteTrackerRecordInScope(_box, scope, dateKey);
    final ex = TrackerEntryGateWriter.executor;
    if (ex == null) return _oldWay(direct);
    if (HiveService.readTrackerRecordInScope(_box, scope, dateKey) == null) {
      return;
    }
    await GateWrites.hive(
      ex,
      box: _box,
      kind: kind,
      label: 'streak day',
      scope: scope,
      id: dateKey,
      stored: const {},
      op: WriteOp.delete,
      occurredAt: null,
      direct: direct,
    );
  }

  /// "Şimdiki durum" türevini [scope]'a yazar (hata eskisi gibi yutulur).
  static Future<void> setCurrent(String scope, String status) async {
    // [setDay] has asked already.
    if (_isHealth(status) && HealthValueConsent.blocks(scope)) return;
    await _oldWay(() => putStreakCurrentInScope(scope, status));
  }
}
