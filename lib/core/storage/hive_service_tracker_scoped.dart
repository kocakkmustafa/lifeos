/// LIFE-099c2b3 — `HiveService`in izci kayıtları için kapsamı AÇIKÇA alan ham
/// yöntemleri (yazma kapısının `TrackerHiveExecutor`u kullanır). Ayrı dosyadır
/// çünkü `hive_service.dart` boyut tabanındadır; aynı kitaplığın parçası
/// olduğundan özel kutulara erişir. `HiveService.readTrackerRecordInScope`,
/// `putTrackerRecordInScope`, `deleteTrackerRecordInScope` buraya bağlanır.
///
/// Mantıksal kutu adı: `trackers` | `tracker_entries` | `tracker_plans` |
/// `lifestyle` (LIFE-099c2d; mezar taşı denetimi yok) | `streak_days`
/// (L2-041: seri gün durumu, anahtar = gün; mezar taşı denetimi yok);
/// başka ad [ArgumentError]. Oturum kapsamına BAKILMAZ; kapsam çağırandandır.
/// Put haritayı OLDUĞU GİBİ yazar (localSync* alanları dahil, ayıklama yok);
/// kalıcı silinmiş kimlik reddedilir (`writeTracker`/`writeTrackerEntry`/
/// `writeTrackerPlan` ile aynı kural: izci kutusunda yalnız kimlik; kayıt ve
/// plan kutusunda ayrıca bağlı izci kimliği), ama mezar taşı HEDEF kapsamda
/// okunur.
part of 'hive_service.dart';

/// Kalıcı silinmiş kimliğe izci yazımı reddi. [Exception] uygular (Error
/// DEĞİL): yazma kapısı (`runSteps`/`compensate`/Recovery) yalnız
/// `on Exception` yakalar; Error olsaydı hata WriteResult'a dönmez, günlük
/// satırı `intent`te takılı kalırdı.
final class PermanentlyErasedRecord implements Exception {
  const PermanentlyErasedRecord(this.id);
  final String id;
  @override
  String toString() => 'PermanentlyErasedRecord: $id';
}

abstract final class _TrackerScoped {
  static Box<Map> _box(String box) => switch (box) {
    'trackers' => HiveService._categoriesBox,
    'tracker_entries' => HiveService._entriesBox,
    'tracker_plans' => HiveService._plansBox,
    // LIFE-099c2d: yaşam tarzı kutusu (etkinlik + `lf_<tarih>` faktörü).
    'lifestyle' => HiveService._lifestyleBox,
    // L2-041: seri gün durumu (`<kapsam>::<YYYY-MM-DD>` → {'status': ad}).
    'streak_days' => Hive.box<Map>(HiveService._streakDayStatusesBoxName),
    // L2-080: the deletion marks (a permanent one is never overwritten).
    'tombstones' => HiveService._tombstonesBox,
    _ => throw ArgumentError.value(box, 'box', 'bilinmeyen izci kutusu'),
  };

  static bool _erased(String scope, String id) =>
      HiveService._tombstonesBox.get(
        HiveService._scopedKey(scope, id),
      )?['permanent'] ==
      true;

  static Map<String, dynamic>? read(String box, String scope, String id) {
    final v = _box(box).get(HiveService._scopedKey(scope, id));
    return v == null ? null : Map<String, dynamic>.from(v);
  }

  /// Mezar taşı okuması, kapsam AÇIKÇA verilir (salt okuma).
  static Map<String, dynamic>? readTombstone(String scope, String id) {
    final v = HiveService._tombstonesBox.get(HiveService._scopedKey(scope, id));
    return v == null ? null : Map<String, dynamic>.from(v);
  }

  static Future<void> put(
    String box,
    String scope,
    String id,
    Map<String, dynamic> stored,
  ) async {
    final b = _box(box);
    // Yaşam tarzı ve seri gün kutusu senkron/mezar taşı kapsamı dışı: eski yol
    // da denetlemez.
    final tracked = box != 'lifestyle' && box != 'streak_days';
    final parent = box == 'trackers' || !tracked
        ? null
        : stored['trackerId'] ?? stored['categoryId'];
    // Mezar taşı HEDEF kapsamda okunur (oturum kapsamında değil): hesap
    // değişse de özgün hesabın kalıcı silmesi geri yazımı durdurur.
    if (tracked &&
        (_erased(scope, id) || (parent is String && _erased(scope, parent)))) {
      throw PermanentlyErasedRecord(id);
    }
    await b.put(HiveService._scopedKey(scope, id), stored);
    HiveService._notifyDataChanged();
  }

  static Future<void> delete(String box, String scope, String id) async {
    await _box(box).delete(HiveService._scopedKey(scope, id));
    HiveService._notifyDataChanged();
  }
}

/// LIFE-099c2f2 — kilit İÇİ yeniden okuma: `readTrackerRecords` /
/// `readEntryRecords` / `readPlanRecords`'un verdiği TAM depolama anahtarıyla
/// tek satır (salt okuma, O(1); oturum kapsamına BAKILMAZ). Adlı muafiyetler
/// (göç, öz denetim) kilit dışında aldıkları satırı kilit içinde bununla
/// yeniden okur. [box] mantıksal ad: `trackers` | `tracker_entries` |
/// `tracker_plans`.
Map<String, dynamic>? readRecordByStorageKey(String box, String storageKey) {
  final v = _TrackerScoped._box(box).get(storageKey);
  return v == null ? null : Map<String, dynamic>.from(v);
}

/// L2-093 — the trackers (`trackers`), tracker entries (`tracker_entries`),
/// tracker plans (`tracker_plans`) or the lifestyle journal (`lifestyle`,
/// r7) of [scope], read only (the record search). The scope is given, never
/// the session's; a key of another scope is never read.
List<Map<String, dynamic>> readTrackerListInScope(String box, String scope) {
  if (box != 'trackers' &&
      box != 'tracker_entries' &&
      box != 'tracker_plans' &&
      box != 'lifestyle') {
    throw ArgumentError.value(box, 'box', 'not a tracker list');
  }
  return HiveService._scopedValues(_TrackerScoped._box(box), scope);
}

/// L2-093 — the day log of earlier versions (`daily_log_entries`) of [scope],
/// read only (the record search); empty while its box is not open.
List<Map<String, dynamic>> readDayLogInScope(String scope) =>
    Hive.isBoxOpen(HiveService._dailyLogEntriesBoxName)
    ? HiveService._scopedValues(HiveService._dailyLogEntriesBox, scope)
    : const [];

/// L2-093 — takes the first line of [scope]'s day log that [isIt] knows;
/// answers how many went.
Future<int> removeDayLogInScope(
  String scope,
  bool Function(Map<dynamic, dynamic> entry) isIt,
) => _removeScoped(HiveService._dailyLogEntriesBox, scope, isIt, first: true);

/// L2-093 — takes the item kept under [id] in [scope]'s medicine stock
/// ([readSupplementInventoryInScope]) when [isIt] still knows it; answers how
/// many went.
Future<int> removeSupplementInScope(
  String scope,
  String id,
  bool Function(Map<dynamic, dynamic> item) isIt,
) async {
  final box = HiveService._healthInventoryBox;
  final key = HiveService._scopedKey(scope, id);
  final item = box.get(key);
  if (item == null || !isIt(item)) return 0;
  await box.delete(key);
  HiveService._notifyDataChanged();
  return 1;
}

Future<int> _removeScoped(
  Box<Map> box,
  String scope,
  bool Function(Map<dynamic, dynamic> value) isIt, {
  bool first = false,
}) async {
  final found = [
    for (final key in box.keys)
      if ('$key'.startsWith(HiveService._scopedKey(scope, '')))
        if (box.get(key) case final Map value when isIt(value)) key,
  ];
  final going = first ? found.take(1).toList() : found;
  if (going.isEmpty) return 0;
  await box.deleteAll(going);
  HiveService._notifyDataChanged();
  return going.length;
}

/// L2-041 — günlük listesi (ana kutu, `<kapsam>::journal_entries`), kapsam
/// AÇIKÇA verilir (yazma kapısının `TrackerHiveExecutor`u kullanır). Liste
/// tek kayıttır; değer `writeJournalEntries` ile aynı biçimde yazılır.
List<Map<String, dynamic>>? readJournalListInScope(String scope) {
  final raw = Hive.box<dynamic>(HiveService._mainBoxName)
      .get(JournalStore.key(scope));
  if (raw is! List) return null;
  return [
    for (final item in raw)
      if (item is Map) Map<String, dynamic>.from(item),
  ];
}

/// [scope]'un günlük listesini yazar (eski `writeJournalEntries` ile aynı).
Future<void> putJournalListInScope(
  String scope,
  List<Map<String, dynamic>> entries,
) async {
  if (!HiveService._initialized) {
    throw StateError('HiveService not initialised: journal not written');
  }
  await Hive.box<dynamic>(HiveService._mainBoxName)
      .put(JournalStore.key(scope), entries);
  HiveService._notifyDataChanged();
}

/// [scope]'un günlük listesini siler (yalnız yazma kapısının geri alması:
/// liste önceden yoktu).
Future<void> deleteJournalListInScope(String scope) async {
  await Hive.box<dynamic>(HiveService._mainBoxName)
      .delete(JournalStore.key(scope));
  HiveService._notifyDataChanged();
}

/// L2-041 — seri "şimdiki durum" türevini [scope]'a yazar
/// (`writeCurrentUserStatus` ile aynı değer; kapsam çağırandan, bir kez).
Future<void> putStreakCurrentInScope(String scope, String status) async {
  await Hive.box<Map>(HiveService._streakUserStatusBoxName)
      .put(HiveService._scopedKey(scope, 'current'), {'status': status});
  HiveService._notifyDataChanged();
}

/// L2-093 r7 — the medicine stock of [scope], read only (the record
/// search), each item by the id it is kept under (its key without the scope;
/// for an item added on the stock screen its name). A bare item of an earlier
/// version (no owner in the key) is not read. Empty while the box is not open.
Map<String, Map<String, dynamic>> readSupplementInventoryInScope(String scope) {
  if (!Hive.isBoxOpen(HiveService._healthInventoryBoxName)) return const {};
  final box = HiveService._healthInventoryBox;
  final prefix = HiveService._scopedKey(scope, '');
  return {
    for (final key in box.keys)
      if ('$key'.startsWith(prefix))
        if (box.get(key) case final Map item)
          '$key'.substring(prefix.length): Map<String, dynamic>.from(item),
  };
}

/// L2-093 r7 — the main box for a read-only reader (the record search reads
/// the people cards through `PeopleCardKeys.read`); null while it is not
/// open.
Box<dynamic>? mainBoxIfOpen() => Hive.isBoxOpen(HiveService._mainBoxName)
    ? Hive.box<dynamic>(HiveService._mainBoxName)
    : null;

/// L2-093 r7 — the rows of the finance day box that carry [ownerRef]'s
/// owner envelope, read only (the record search). A row without an owner
/// (the unclaimed archive of earlier versions) or of another owner is never
/// returned. Empty while the box is not open.
List<Map<String, dynamic>> readFinanceDayRowsOf(String ownerRef) {
  if (ownerRef.isEmpty ||
      !Hive.isBoxOpen(HiveService._financeDailyEntriesBoxName)) {
    return const [];
  }
  return [
    for (final v in Hive.box<Map>(
      HiveService._financeDailyEntriesBoxName,
    ).values)
      if (FinanceOwnerEnvelope.owns(v, ownerRef)) Map<String, dynamic>.from(v),
  ];
}

/// L2-132: which of the restored rows the server had is not known; until a sync
/// is complete, one that loses counts as an edit that was not sent
/// (`SyncConflicts.restoredMark`). It goes into the slice of [scope], the owner
/// of the restored rows, whoever is signed in by now, and only when that owner
/// has synced: before the first run every row counts as not sent anyway. Then
/// the restore is over.
Future<void> _endRestore(Box<Map> intents, String scope) async {
  final meta = HiveService.readAppMeta() ?? {};
  final scopes = Map<String, dynamic>.from((meta['scopes'] as Map?) ?? {});
  final slice = Map<String, dynamic>.from((scopes[scope] as Map?) ?? {});
  final synced = slice['lastSyncAtEpochMs'];
  if ((synced is int && synced > 0) || slice['syncSentVersions'] is Map) {
    scopes[scope] = {
      ...slice,
      'syncSentVersions': <String, int>{'restored': 0},
    };
    await HiveService.writeAppMeta({...meta, 'scopes': scopes});
  }
  await intents.delete(scope);
  await intents.flush();
}
