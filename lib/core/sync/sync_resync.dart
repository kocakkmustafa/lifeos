import 'package:lifeos/core/sync/sync_offline_guard.dart';

/// "Yeniden eşitle": diriltme korumasında (bkz. sync_offline_guard.dart) tutulan
/// kayıtlar için kullanıcının açıkça başlattığı çıkış yolu.
///
/// Sıra: (1) gönderilmemiş yerel değişiklikler + tutulan kayıtlar yedeğe alınır
/// (silinmez), (2) sunucudan tam çekim, sunucu otorite: silinmiş dirilmez,
/// sunucuda olmayan tutulan kayıt yerelden kalkar, (3) yedekteki gönderilmemiş
/// değişiklikler yeniden kuyruğa girer; sunucuda tombstone'lu kimliğe ait
/// güncellemeler atılır ve sayısı kullanıcıya gösterilir.
///
/// Bu dosya yalnız saf karar mantığıdır (Hive/ağ yok); testlenebilir.

/// Hesap kapsamlı meta anahtarı: son yeniden eşitleme öncesi yedek.
const String kResyncBackupMetaKey = 'syncResyncBackup';

enum ResyncKind { tracker, entry, plan }

/// Yerel kaydın karar için gereken özeti.
final class ResyncLocal {
  const ResyncLocal({
    required this.id,
    required this.kind,
    required this.updatedAtEpochMs,
    this.pendingLocalChange = false,
    this.parentId,
  });

  /// Entry/plan için tracker kimliği (ebeveyn silinince çocuklar yetim kalmasın).
  final String? parentId;
  final String id;
  final ResyncKind kind;
  final int updatedAtEpochMs;
  final bool pendingLocalChange;
}

/// Çekimden ÖNCE yedeğe girecek kimlikler (çekim yerel kaydı ezebilir).
final class ResyncSelection {
  const ResyncSelection({required this.unsentIds, required this.heldIds});

  /// Son başarılı senkrondan beri yerelde değişmiş/bekleyen kayıtlar.
  final Set<String> unsentIds;

  /// Diriltme korumasının tuttuğu kayıtlar (yerelde hâlâ var olanlar).
  final Set<String> heldIds;

  Set<String> get backupIds => {...unsentIds, ...heldIds};
}

ResyncSelection selectResyncBackup({
  required List<ResyncLocal> local,
  required Set<String> heldIds,
  required int cursorEpochMs,
}) {
  final held = <String>{};
  final unsent = <String>{};
  for (final r in local) {
    if (heldIds.contains(r.id)) {
      held.add(r.id);
    } else if (r.pendingLocalChange || r.updatedAtEpochMs > cursorEpochMs) {
      unsent.add(r.id);
    }
  }
  return ResyncSelection(unsentIds: unsent, heldIds: held);
}

/// Çekimden SONRA uygulanacak plan.
final class ResyncPlan {
  const ResyncPlan({
    required this.removeAbsent,
    required this.discardTombstoned,
    required this.requeue,
  });

  /// Sunucuda olmayan (silinmiş/temizlenmiş) tutulan kayıtlar: yerelden kalkar
  /// (yedekte durur).
  final Set<String> removeAbsent;

  /// Sunucuda tombstone'lu kimliğe ait gönderilmemiş güncellemeler: atılır.
  final Set<String> discardTombstoned;

  /// Yeniden kuyruğa girecek gönderilmemiş değişiklikler.
  final Set<String> requeue;
}

/// [absentUnchanged]: çekimden sonra sunucuda olmayan ve imleçten beri
/// değişmemiş yerel kimlikler (henüz tutulmamış olsalar bile aynı kaderi
/// paylaşır: sunucu otorite).
ResyncPlan planResyncAfterPull({
  required ResyncSelection selection,
  required Set<String> remoteIds,
  required Set<String> remoteTombstoneIds,
  Set<String> absentUnchanged = const <String>{},
}) {
  final removeAbsent = <String>{
    for (final id in selection.heldIds)
      if (!remoteIds.contains(id)) id,
    ...absentUnchanged,
  };
  final discard = <String>{
    for (final id in selection.unsentIds)
      if (remoteTombstoneIds.contains(id)) id,
  };
  final requeue = <String>{
    for (final id in selection.unsentIds)
      if (!discard.contains(id)) id,
  };
  return ResyncPlan(
    removeAbsent: removeAbsent,
    discardTombstoned: discard,
    requeue: requeue,
  );
}

/// Çekimden sonra "sunucuda yok + değişmemiş" kayıtlar (diriltme korumasının
/// tutacağı kümenin aynısı; bkz. [mustNotResurrect]).
Set<String> absentUnchangedAfterPull({
  required List<ResyncLocal> local,
  required Set<String> remoteIds,
  required int cursorEpochMs,
  required int nowEpochMs,
}) {
  final cutoff = resurrectionCutoffEpochMs(
    cursorEpochMs: cursorEpochMs,
    nowEpochMs: nowEpochMs,
  );
  return {
    for (final r in local)
      if (mustNotResurrect(
        remoteIds: remoteIds,
        id: r.id,
        updatedAtEpochMs: r.updatedAtEpochMs,
        cutoffEpochMs: cutoff,
        hasPendingLocalChange: r.pendingLocalChange,
      ))
        r.id,
  };
}

/// Kullanıcıya gösterilen sonuç.
final class ResyncResult {
  const ResyncResult({
    required this.backedUp,
    required this.removedAbsent,
    required this.discardedTombstoned,
    required this.requeued,
  });
  final int backedUp;
  final int removedAbsent;
  final int discardedTombstoned;
  final int requeued;
}

/// [ids] and the trackers of its entries and plans: without its tracker nothing
/// could be brought back from the backup (L2-132).
Set<String> withTheirTrackers(
  Iterable<String> ids,
  Map<String, ResyncLocal> byId,
) => {
  ...ids,
  for (final id in ids)
    if (byId[id]?.parentId case final String parent)
      if (byId.containsKey(parent)) parent,
};
