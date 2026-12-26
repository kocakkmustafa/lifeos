/// L2-031 — kalıcı silinen izci/girdi/planın kayıt kutuları dışındaki
/// kopyaları: "yeniden eşitle" yedeği ve eşitleme çakışma kayıtları.
library;

import 'package:flutter/foundation.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/resync_backup_store.dart';

abstract final class ErasedRecordCopies {
  /// Geçerli hesapta kalıcı silinmiş (ya da izcisi kalıcı silinmiş) kayıtların
  /// kopyalarını kaldırır. Eşleşme yoksa hiçbir şey yazmaz; yinelenebilir.
  /// Asla fırlatmaz: kaydın kendi silinmesi bunu beklemez, sonraki temizlik
  /// yeniden dener.
  static Future<void> purge() async {
    for (final step in [_purgeBackups, _purgeAudits]) {
      try {
        await step();
      } catch (e) {
        debugPrint('ErasedRecordCopies: ${e.runtimeType}');
      }
    }
  }

  static bool _erased(Object? id, [Object? record]) {
    final parent = record is Map
        ? record['trackerId'] ?? record['categoryId']
        : null;
    return HiveService.isPermanentlyErased(
      id?.toString() ?? '',
      trackerId: parent is String ? parent : null,
    );
  }

  static Future<void> _purgeBackups() async {
    final runs = ResyncBackupStore.read();
    if (runs is! Map) return;
    final current = {for (final e in runs.entries) e.key.toString(): e.value};
    if (identical(withoutErased(current), current)) return;
    await ResyncBackupStore.update(withoutErased);
  }

  /// [runs] yedek haritasının kalıcı silinmiş kayıtlardan arınmış hâli;
  /// ayıklanacak bir şey yoksa [runs]'ın kendisi. Yedeğe her yazan bunu
  /// uygular: elindeki eski kopya silineni geri getirmez.
  static Map<String, dynamic> withoutErased(Map<String, dynamic> runs) {
    var changed = false;
    final next = <String, dynamic>{};
    for (final MapEntry(:key, :value) in runs.entries) {
      final records = value is Map ? value['records'] : null;
      if (records is! Map) {
        next[key] = value;
        continue;
      }
      final kept = {
        for (final r in records.entries)
          if (!_erased(r.key, r.value is Map ? r.value['record'] : null))
            r.key: r.value,
      };
      if (kept.length == records.length) {
        next[key] = value;
        continue;
      }
      changed = true;
      // Boş kalan çalıştırmanın geri yüklenecek kaydı yoktur.
      if (kept.isNotEmpty) next[key] = {...value as Map, 'records': kept};
    }
    return changed ? next : runs;
  }

  /// Çakışma kaydı kopyalar taşır (yerel, uzak; eski kayıtta birleşik). Only
  /// those of the open account and those without one: a restored backup gives
  /// the same ids to records of another account, which were not erased.
  static Future<void> _purgeAudits() async {
    final scope = HiveService.currentScope();
    await HiveService.conflictAudits?.removeWhere(
      (a) => (a['scope'] == scope || a['scope'] == null) && isCopyOfErased(a),
    );
  }

  /// Whether the conflict record [audit] belongs to an erased record.
  static bool isCopyOfErased(Map<String, dynamic> audit) => const [
    'localSnapshot',
    'remoteSnapshot',
    'mergedSnapshot',
  ].any((s) => _erased(audit['entityId'], audit[s]));
}
