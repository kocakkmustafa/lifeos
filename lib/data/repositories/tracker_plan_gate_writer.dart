/// LIFE-099c2b6 — izci planı (`tracker_plans`) upsert yazımının yazma kapısı
/// girişi. `TrackerPlanWriter.upsertPlan` buraya devreder; akış
/// [TrackerEntryGateWriter.commitRecord] ile ORTAKTIR (aynı yürütücü
/// `TrackerEntryGateWriter.executor`; kapı yokken eski doğrudan yol
/// `HiveService.writeTrackerPlan`; kapı bağlıyken rejected/ham istisna ya da
/// günlüğe hiç yazılmadan failed → plandaki kapsama doğrudan yazım, günlüğe
/// yazılmış rolledBack/failed → StateError). Değer olduğu gibi yazılır (plan
/// kaydında localSync* bayrağı yoktur); yalnız güncellemenin damgası saklı
/// sürümden sonraya alınır ([TrackerEntryGateWriter.laterThanStored]).
/// Plan silme [delete] ile aynı kapıdan geçer; mezar taşı yazımı kapsam dışıdır
/// (çağıran `deletePlan` yazar).
library;

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_write_lock.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

abstract final class TrackerPlanGateWriter {
  static const String kind = 'tracker_plan';

  // Bu cihazda süren silmeler (kapsam::kimlik -> sayaç). `deletePlan` mezar
  // taşını kilit DIŞINDA yazar; o pencerede gelen güncelleme süren silmeyi bayat
  // mezar taşından ayıramaz. Silme başlamadan eklenir, `finally`'de çıkar.
  static final Map<String, int> _deleting = {};

  /// [body]'yi süren-silme işaretiyle çalıştırır (mezar taşı yazımından ÖNCE
  /// çağrılmalı).
  static Future<T> markDeleting<T>(
    String scope,
    String id,
    Future<T> Function() body,
  ) async {
    final key = '$scope::$id';
    _deleting[key] = (_deleting[key] ?? 0) + 1;
    try {
      return await body();
    } finally {
      final n = (_deleting[key] ?? 1) - 1;
      if (n <= 0) {
        _deleting.remove(key);
      } else {
        _deleting[key] = n;
      }
    }
  }

  /// Plan silme (LIFE-099c2b9). Mezar taşını ÇAĞIRAN (`deletePlan`) önce
  /// yazar; bu yalnız içerik silmesidir. Kapı yokken eski yol
  /// (`HiveService.deleteTrackerPlan`, oturum kapsamı); bağlıyken günlüğe
  /// `tracker_plan`/delete girer, kapsam ÇAĞRI anındaki oturum kapsamıdır ve
  /// ret/çökme/günlüksüz failed'da doğrudan silme AYNI kapsama gider.
  /// `deleteTrackerRecordInScope` eski yol gibi veri-değişti bildirimi yapar.
  /// [scope] verilirse (ör. `deletePlan` başta okur) silme O kapsamda yapılır;
  /// verilmezse çağrı anındaki oturum kapsamı.
  static Future<void> delete(String id, {String? scope}) async {
    final ex = TrackerEntryGateWriter.executor;
    final target = scope ?? HiveService.currentScope();
    if (ex == null) {
      return target == HiveService.currentScope()
          ? HiveService.deleteTrackerPlan(id)
          : HiveService.deleteTrackerRecordInScope('tracker_plans', target, id);
    }
    return TrackerEntryGateWriter.commitRecord(
      ex,
      box: 'tracker_plans',
      kind: kind,
      label: 'tracker plan delete',
      scope: target,
      id: id,
      stored: const {},
      op: WriteOp.delete,
      occurredAt: null,
      direct: () =>
          HiveService.deleteTrackerRecordInScope('tracker_plans', target, id),
    );
  }

  /// Diriltme kapanışı: kimlik için mezar taşı (kalıcı olsun olmasın) varsa
  /// plan yazılmaz. Kapı yolunda kilit içinde ileri adımda ([guardForward]);
  /// doğrudan yolda da uygulanır (ret/çökme sonrası yedek yazım silmeyle
  /// yarışıp planı geri getirmesin). Mezar taşı HEDEF kapsamda okunur
  /// (`readTombstoneInScope`), oturum kapsamında değil. Kapısız eski yol
  /// bilerek değişmedi.
  static void _refuseIfTombstoned(String scope, String id) {
    if (HiveService.readTombstoneInScope(scope, id) != null) {
      throw _PlanTombstoned(id);
    }
  }

  /// LIFE-099c2b9 takip: plan HEM canlı HEM bizim cihazın mezar taşlı kalabilir
  /// (silme hesap değişiminde düştü; mezar taşı yazıldıktan sonra süreç öldü;
  /// yedekten geri yükleme ikisini birlikte yazdı). Kullanıcı planı DÜZENLİYOR:
  /// son açık niyeti düzenlemedir; plan canlı görünür ve hiçbir veri
  /// kaybedilmez, bu yüzden mezar taşı düşer ve plan yeniden düzenlenebilir olur.
  /// "Bizim" ([_isOwnTombstone]): bu kurulum ya da yedeği buraya taşınan önceki
  /// kurulum (L2-028).
  /// Silinmiş (canlı satırı olmayan), kalıcı, başka cihazın ya da başka türün
  /// mezar taşına DOKUNULMAZ (yazım eskisi gibi reddedilir). Kayıt kilidi
  /// altında, hesap denetimi ve canlı satır/mezar taşı yeniden okuması kilit
  /// İÇİNDE; hesap değiştiyse atlanır (yazım yine eskisi gibi reddedilir).
  static Future<int?> _dropStaleOwnTombstone(String scope, String id) async {
    final deviceId = await HiveService.getOrCreateDeviceId();
    return RecordWriteLock.run<int?>([id], () async {
      if (HiveService.currentScope() != scope) return null;
      // Süren silme (mezar taşı yazıldı, kapı silmesi henüz değil) bayat
      // sayılmaz: mezar taşı kalır, yazım eskisi gibi reddedilir.
      if (_deleting.containsKey('$scope::$id')) return null;
      final tomb = HiveService.readTombstoneInScope(scope, id);
      if (tomb == null || tomb['permanent'] == true) return null;
      final live = HiveService.readTrackerRecordInScope(
        'tracker_plans',
        scope,
        id,
      );
      if (live == null) return null;
      if (tomb['entityType'] != kind ||
          !_isOwnTombstone(tomb, live: live, deviceId: deviceId)) {
        return null;
      }
      await HiveService.deleteTombstone(id);
      final at = tomb['deletedAtEpochMs'];
      return at is int ? at : null;
    });
  }

  /// Mezar taşını yazan cihaz bu kurulum mu, yoksa önceki kurulumumuz mu?
  /// Yeni kurulumda cihaz kimliği değişir, geri yüklenen mezar taşı eskisini
  /// taşır. Eski kimlik iki yerden tanınır: taşınan `app_meta` ya da planı ve
  /// mezar taşını aynı cihazın yazmış olması (senkron böyle bir çifti canlı
  /// satırla birlikte bırakmaz: önce satırı siler). Yazanı bilinmeyen mezar
  /// taşı bizim sayılmaz.
  static bool _isOwnTombstone(
    Map<String, dynamic> tomb, {
    required Map<String, dynamic> live,
    required String deviceId,
  }) {
    final author = tomb['deviceId'];
    return author is String &&
        author.isNotEmpty &&
        (author == deviceId ||
            author == live['deviceId'] ||
            author == HiveService.readAppMeta()?['deviceId']);
  }

  /// [data] = `TrackerPlan.toMap()`. Kalıcı silinmiş kimlik/izci: StateError.
  static Future<void> write(
    String id,
    Map<String, dynamic> data, {
    required WriteOp op,
  }) async {
    final ex = TrackerEntryGateWriter.executor;
    final scope = HiveService.currentScope();
    Map<String, dynamic> edited() => op == WriteOp.update
        ? TrackerEntryGateWriter.laterThanStored(
            'tracker_plans',
            scope,
            id,
            data,
          )
        : data;
    if (ex == null) return HiveService.writeTrackerPlan(id, edited());
    // Doğrudan yol PLANDAKİ kapsama yazar (girdi yazıcısıyla aynı): arada
    // hesap değişse de plan yanlış hesaba gitmez.
    Future<void> direct() {
      if (HiveService.readTombstoneInScope(scope, id) != null) {
        throw StateError('Plan was deleted (tombstone present)');
      }
      return HiveService.putTrackerRecordInScope(
        'tracker_plans',
        scope,
        id,
        edited(),
      );
    }

    final trackerId = data['trackerId'] ?? data['categoryId'];
    if (HiveService.isPermanentlyErased(
      id,
      trackerId: trackerId is String ? trackerId : null,
    )) {
      throw StateError('Record was permanently erased');
    }
    if (op == WriteOp.update) {
      final droppedAt = await _dropStaleOwnTombstone(scope, id);
      // Düşen mezar taşının bir kopyası zaten itilmiş olabilir: düzenleme ondan
      // KESİN sonra damgalanır (LWW'de silmeyi yenmesi için).
      final cur = data['updatedAtEpochMs'];
      if (droppedAt != null && (cur is! int || cur <= droppedAt)) {
        data = {...data, 'updatedAtEpochMs': droppedAt + 1};
      }
    }
    // Giriş denetimi: günlük satırı açılmadan açık hata (kilit içi denetim de
    // ayrıca durur; bu yalnız erken ve temiz ret).
    if (HiveService.readTombstoneInScope(scope, id) != null) {
      throw StateError('Plan was deleted (tombstone present)');
    }
    final stored = edited();
    final updatedAt = stored['updatedAtEpochMs'];
    return TrackerEntryGateWriter.commitRecord(
      ex,
      box: 'tracker_plans',
      kind: kind,
      label: 'tracker plan',
      scope: scope,
      id: id,
      stored: stored,
      op: op,
      occurredAt: updatedAt is int ? updatedAt : null,
      direct: direct,
      freshStored: edited,
      guardForward: () => _refuseIfTombstoned(scope, id),
    );
  }
}

/// Silinmiş (mezar taşlı) plana yazım reddi. Exception: kapı telafi eder
/// (rolledBack → çağıranda StateError); direct yolda olduğu gibi yayılır.
final class _PlanTombstoned implements Exception {
  const _PlanTombstoned(this.id);
  final String id;
  @override
  String toString() => 'Plan was deleted (tombstone present)';
}
