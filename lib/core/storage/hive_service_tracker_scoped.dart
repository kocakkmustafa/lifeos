/// LIFE-099c2b3 — `HiveService`in izci kayıtları için kapsamı AÇIKÇA alan ham
/// yöntemleri (yazma kapısının `TrackerHiveExecutor`u kullanır). Ayrı dosyadır
/// çünkü `hive_service.dart` boyut tabanındadır; aynı kitaplığın parçası
/// olduğundan özel kutulara erişir. `HiveService.readTrackerRecordInScope`,
/// `putTrackerRecordInScope`, `deleteTrackerRecordInScope` buraya bağlanır.
///
/// Mantıksal kutu adı: `trackers` | `tracker_entries` | `tracker_plans` |
/// `lifestyle` (LIFE-099c2d; mezar taşı denetimi yok);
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
    // Yaşam tarzı kutusu senkron/mezar taşı kapsamı dışı: eski yol da denetlemez.
    final tracked = box != 'lifestyle';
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
