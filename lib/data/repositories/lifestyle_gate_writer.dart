/// LIFE-099c2d — yaşam tarzı kutusunun (`lifeos_lifestyle`: etkinlikler ve
/// `lf_<tarih>` faktörleri) yazımlarının tek yazma kapısı girişi. Akış
/// [TrackerEntryGateWriter.commitRecord] ile ORTAKTIR (aynı yürütücü
/// `TrackerEntryGateWriter.executor`, mantıksal kutu `lifestyle`): kapı yokken
/// eski doğrudan yol (`HiveService.writeLifestyleActivity`); kapı bağlıyken
/// rejected/ham istisna ya da günlüğe yazılmadan failed → plandaki kapsama
/// doğrudan yazım, günlüğe yazılmış rolledBack/failed → StateError.
///
/// Silme BU kapıdan GEÇMEZ (sert silme): kapıdaki delete satırı silinen
/// değeri günlüğün geri alma verisinde bırakırdı. [erase] (L2-041: çağıranlar
/// `LifestyleWriter.deleteActivity` ve günlük faktör `delete` buraya devreder)
/// kaydı çağrı anındaki kapsamda `RecordErasureHook.guard([id], ...)` içinde
/// siler ve `RecordErasureHook.erased(id)` çağırır: kayıt kilidi altında
/// silinir, kaydın bütün günlük satırlarının ters bilgisi boşaltılır. Bu kutu
/// senkron edilmez, mezar taşı yoktur.
library;

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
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

  /// Sert silme (kalıcı): kayıt kilidi ve hesap bariyeri altında silinir,
  /// sonra kaydın günlük ters bilgisi ve kimliği boşaltılır. Olmayan kimlik
  /// sessiz no-op. Kapsam çağrı anında BİR KEZ alınır (L2-041): bariyerde
  /// beklerken hesap değişse de yalnız o hesabın kaydı silinir.
  static Future<void> erase(String id) {
    final scope = HiveService.currentScope();
    return RecordErasureHook.guard<void>([id], () async {
      await RecordErasureHook.erasing([id]);
      await HiveService.deleteTrackerRecordInScope(_box, scope, id);
      await RecordErasureHook.erased(id);
    });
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
