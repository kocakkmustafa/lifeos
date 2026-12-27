import 'package:flutter/foundation.dart' show mapEquals, visibleForTesting;
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_write_lock.dart';
import 'package:lifeos/core/storage/resync_backup_store.dart';
import 'package:lifeos/core/sync/sync_resync.dart';

/// "Yeniden eşitle" öncesi alınan yedeklere kullanıcı erişimi (LIFE-P1-05k-D).
///
/// Yedek: hesap kapsamlı meta `syncResyncBackup` (son 3 çalıştırma, silinmez).
/// Geri yükleme yedeği SİLMEZ; kayıtları yerele yeniden yazar ve gönderilmemiş
/// değişiklik olarak işaretler (`updatedAtEpochMs` = şimdi, entry için
/// `localSyncPending`), böylece normal gönderim onları sunucuya taşır ve
/// diriltme koruması (eski `updatedAt`) yeniden tutmaz.

/// Yedekteki tek kayıt (ekran satırı).
final class ResyncBackupRecord {
  const ResyncBackupRecord({
    required this.id,
    required this.kind,
    required this.label,
    required this.raw,
  });
  final String id;
  final ResyncKind kind;
  final String label;
  final Map<String, dynamic> raw;
}

/// Tek yedek çalıştırması.
final class ResyncBackupRun {
  const ResyncBackupRun({
    required this.runId,
    required this.at,
    required this.records,
  });
  final String runId;
  final DateTime at;
  final List<ResyncBackupRecord> records;
}

/// Saf ayrıştırma: meta değerinden en yeni önde çalıştırma listesi.
/// [trackerTitle]: entry satırı için ebeveyn tracker adı (yoksa null).
List<ResyncBackupRun> parseResyncBackups(
  Object? meta, {
  String? Function(String trackerId)? trackerTitle,
}) {
  if (meta is! Map) return const [];
  final runs = <ResyncBackupRun>[];
  for (final e in meta.entries) {
    try {
      final run = _parseRun(e.key.toString(), e.value, trackerTitle);
      if (run != null) runs.add(run);
    } catch (_) {
      // Bozuk bir yedek girdisi diğerlerini ve Ayarlar'ı düşürmez.
    }
  }
  runs.sort((a, b) => b.at.compareTo(a.at));
  return runs;
}

ResyncBackupRun? _parseRun(
  String runId,
  Object? v,
  String? Function(String trackerId)? trackerTitle,
) {
  if (v is! Map) return null;
  final at = v['at'];
  final recs = v['records'];
  if (at is! int || recs is! Map) return null;
  final records = <ResyncBackupRecord>[];
  for (final r in recs.entries) {
    final item = r.value;
    if (item is! Map) continue;
    final kind = ResyncKind.values.where((k) => k.name == item['kind']);
    final rec = item['record'];
    if (kind.isEmpty || rec is! Map) continue;
    final raw = Map<String, dynamic>.from(rec);
    final rawTitle = raw['title'];
    final title =
        (rawTitle is String ? rawTitle : null) ??
        trackerTitle?.call(
          (raw['trackerId'] ?? raw['categoryId'] ?? '').toString(),
        ) ??
        '';
    records.add(
      ResyncBackupRecord(
        id: r.key.toString(),
        kind: kind.first,
        label: title,
        raw: raw,
      ),
    );
  }
  if (records.isEmpty) return null;
  return ResyncBackupRun(
    runId: runId,
    at: DateTime.fromMillisecondsSinceEpoch(at),
    records: records,
  );
}

/// Ayarlar satırı için ucuz kontrol (kayıt çözümlemez).
bool hasResyncBackups() {
  final m = ResyncBackupStore.read();
  return m is Map && m.isNotEmpty;
}

/// Geçerli hesabın yedekleri (en yeni önde).
List<ResyncBackupRun> readResyncBackups() => parseResyncBackups(
  ResyncBackupStore.read(),
  trackerTitle: (id) => HiveService.readTracker(id)?['title'] as String?,
);

/// Geri yükleme sonucu.
final class ResyncRestoreResult {
  const ResyncRestoreResult({required this.restored, required this.skipped});
  final int restored;

  /// Kalıcı silinmiş, ebeveyn tracker'ı yerelde olmayan ya da geri yükleme
  /// sürerken yerelde değişen kayıtlar.
  final int skipped;
}

Map<String, dynamic>? _localRow(ResyncBackupRecord r) => switch (r.kind) {
  ResyncKind.tracker => HiveService.readTracker(r.id),
  ResyncKind.plan => HiveService.readTrackerPlan(r.id),
  ResyncKind.entry => HiveService.readEntry(r.id),
};

/// [run] içindeki kayıtları yerele geri yazar: önce tracker, sonra plan/entry
/// (ebeveyn yoksa atlanır: yetim kayıt yazılmaz). Ardından elle senkron.
Future<ResyncRestoreResult> restoreResyncBackup(
  ResyncBackupRun run, {
  bool syncAfter = true,
  int? nowEpochMs,
  @visibleForTesting void Function(int index)? debugBeforeRecord,
}) async {
  final now = nowEpochMs ?? DateTime.now().millisecondsSinceEpoch;
  // Her yazım kapsamı (hesabı) kendi başına çözer; hesap yarıda değişirse kalan
  // kayıtlar yeni hesaba yazılmasın ve senkron yeni hesaptan gitmesin.
  final initiatingAccount = ScopeService.currentUserId();
  bool sameAccount() => ScopeService.currentUserId() == initiatingAccount;
  final device = await HiveService.getOrCreateDeviceId();
  var restored = 0;
  var skipped = 0;
  Future<bool> put(ResyncBackupRecord r) async {
    // Yalnız karşılaştırma içindir; belirleyici okuma kilit içindedir.
    final before = _localRow(r);
    try {
      // LIFE-099c2f1 (adlı muafiyet "yedekten geri yükleme"): kayıt kilidi +
      // hesap denetimi KİLİT İÇİNDE, yazımdan hemen önce; geri alma verisi yok.
      // LIFE-099c2f2: ebeveyn tracker okuması da kilit İÇİNDE (eskiden kilitten
      // önceydi): kilit beklenirken silinen ebeveynin altına yetim yazılmaz.
      return await RecordWriteLock.run<bool>([r.id], () async {
        if (!sameAccount()) return false;
        // L2-030: kilit beklenirken satır değişti ya da silindiyse yedek onu
        // ezmez ve diriltmez; kullanıcı isterse yeniden geri yükler.
        if (!mapEquals(_localRow(r), before)) {
          return false;
        }
        if (r.kind != ResyncKind.tracker) {
          final parent = (r.raw['trackerId'] ?? r.raw['categoryId'])
              ?.toString();
          if (parent == null || HiveService.readTracker(parent) == null) {
            return false;
          }
        }
        // L2-028: kullanıcı kaydı geri istedi; silme izi kalkar ve kayıt
        // ondan KESİN sonra damgalanır (LWW'de silmeyi yenmesi için).
        final deletedAt = HiveService.readTombstone(r.id)?['deletedAtEpochMs'];
        var at = now;
        // L2-132: later than the version it replaces, whatever the clocks say;
        // else the next sync would put that one back.
        for (final past in [deletedAt, before?['updatedAtEpochMs']]) {
          if (past is int && past >= at) at = past + 1;
        }
        final data = {...r.raw, 'updatedAtEpochMs': at, 'deviceId': device};
        switch (r.kind) {
          case ResyncKind.tracker:
            await HiveService.writeTracker(r.id, data);
          case ResyncKind.plan:
            await HiveService.writeTrackerPlan(r.id, data);
          case ResyncKind.entry:
            await HiveService.writeTrackerEntry(
              r.id,
              data,
              pendingSync: true,
              locallyCreated: true,
            );
        }
        // Önce kayıt, sonra iz: arada kesilirse iz tek başına kaybolmaz.
        if (deletedAt != null && sameAccount()) {
          await HiveService.deleteTombstone(r.id);
        }
        return true;
      });
    } on StateError {
      return false; // kalıcı silinmiş
    }
  }

  final ordered = [
    ...run.records.where((r) => r.kind == ResyncKind.tracker),
    ...run.records.where((r) => r.kind != ResyncKind.tracker),
  ];
  for (var i = 0; i < ordered.length; i++) {
    final r = ordered[i];
    debugBeforeRecord?.call(i);
    if (!sameAccount()) {
      skipped += ordered.length - i;
      break;
    }
    if (await put(r)) {
      restored++;
    } else {
      skipped++;
    }
  }
  if (syncAfter && restored > 0 && sameAccount()) {
    await SyncService.syncNow(manual: true);
  }
  return ResyncRestoreResult(restored: restored, skipped: skipped);
}
