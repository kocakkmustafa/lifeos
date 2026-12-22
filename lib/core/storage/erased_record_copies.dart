/// L2-031 — kalıcı silinen izci/girdi/planın kayıt kutuları dışındaki
/// kopyaları: "yeniden eşitle" yedeği ve eşitleme çakışma kayıtları.
library;

import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/resync_backup_store.dart';

abstract final class ErasedRecordCopies {
  static const String _auditsBox = 'conflict_audits';
  static const String _auditsKey = 'audits';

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
    var changed = false;
    final next = <String, dynamic>{};
    for (final run in runs.entries) {
      final value = run.value;
      final records = value is Map ? value['records'] : null;
      if (records is! Map) {
        next[run.key.toString()] = value;
        continue;
      }
      final kept = {
        for (final r in records.entries)
          if (!_erased(r.key, r.value is Map ? r.value['record'] : null))
            r.key: r.value,
      };
      if (kept.length == records.length) {
        next[run.key.toString()] = value;
        continue;
      }
      changed = true;
      // Boş kalan çalıştırmanın geri yüklenecek kaydı yoktur.
      if (kept.isNotEmpty) {
        next[run.key.toString()] = {...value as Map, 'records': kept};
      }
    }
    if (changed) await ResyncBackupStore.write(next);
  }

  /// Çakışma kaydı üç kopya taşır (yerel, uzak, birleşik).
  static Future<void> _purgeAudits() async {
    if (!Hive.isBoxOpen(_auditsBox)) return;
    final box = Hive.box<dynamic>(_auditsBox);
    final audits = box.get(_auditsKey);
    if (audits is! List) return;
    final kept = [
      for (final a in audits)
        if (a is! Map ||
            !const [
              'localSnapshot',
              'remoteSnapshot',
              'mergedSnapshot',
            ].any((s) => _erased(a['entityId'], a[s])))
          a,
    ];
    if (kept.length == audits.length) return;
    await box.put(_auditsKey, kept);
    await box.flush();
  }
}
