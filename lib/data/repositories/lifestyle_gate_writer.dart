/// LIFE-099c2d — yaşam tarzı kutusunun (`lifeos_lifestyle`: etkinlikler ve
/// `lf_<tarih>` faktörleri) yazımlarının tek yazma kapısı girişi. Akış
/// [TrackerEntryGateWriter.commitRecord] ile ORTAKTIR (aynı yürütücü
/// `TrackerEntryGateWriter.executor`, mantıksal kutu `lifestyle`): kapı yokken
/// eski doğrudan yol (`HiveService.writeLifestyleActivity` /
/// `deleteLifestyleActivity`); kapı bağlıyken rejected/ham istisna ya da
/// günlüğe yazılmadan failed → plandaki kapsama doğrudan yazım, günlüğe
/// yazılmış rolledBack/failed → StateError.
///
/// Silme: var olmayan kayıt günlükte delete satırı olur, Hive silmesi sessiz
/// no-op'tur (eski davranış). Bu kutu senkron edilmez, mezar taşı yoktur.
library;

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

abstract final class LifestyleGateWriter {
  static const String kind = 'lifestyle';
  static const String _box = 'lifestyle';

  /// Etkinlik ya da `lf_<tarih>` faktörü yazar; var olan kimlik update, yoksa
  /// create.
  static Future<void> write(String id, Map<String, dynamic> data) async {
    final ex = TrackerEntryGateWriter.executor;
    if (ex == null) return HiveService.writeLifestyleActivity(id, data);
    final scope = HiveService.currentScope();
    final exists =
        HiveService.readTrackerRecordInScope(_box, scope, id) != null;
    return _commit(
      scope,
      id,
      exists ? WriteOp.update : WriteOp.create,
      data,
      () => HiveService.putTrackerRecordInScope(_box, scope, id, data),
    );
  }

  static Future<void> delete(String id) async {
    final ex = TrackerEntryGateWriter.executor;
    if (ex == null) return HiveService.deleteLifestyleActivity(id);
    final scope = HiveService.currentScope();
    return _commit(
      scope,
      id,
      WriteOp.delete,
      const {},
      () => HiveService.deleteTrackerRecordInScope(_box, scope, id),
    );
  }

  static Future<void> _commit(
    String scope,
    String id,
    WriteOp op,
    Map<String, dynamic> data,
    Future<void> Function() direct,
  ) {
    // Doğrudan yol PLANDAKİ kapsama yazar (oturum kapsamı yeniden okunmaz).
    return TrackerEntryGateWriter.commitRecord(
      TrackerEntryGateWriter.executor!,
      box: _box,
      kind: kind,
      label: 'lifestyle',
      scope: scope,
      id: id,
      stored: data,
      op: op,
      occurredAt: null,
      direct: direct,
    );
  }
}
