/// LIFE-099c2b3 — `HiveService`in izci kayıtları için kapsamı AÇIKÇA alan ham
/// yöntemleri (yazma kapısının `TrackerHiveExecutor`u kullanır). Ayrı dosyadır
/// çünkü `hive_service.dart` boyut tabanındadır; aynı kitaplığın parçası
/// olduğundan özel kutulara erişir. `HiveService.readTrackerRecordInScope`,
/// `putTrackerRecordInScope`, `deleteTrackerRecordInScope` buraya bağlanır.
///
/// Mantıksal kutu adı: `trackers` | `tracker_entries` | `tracker_plans`;
/// başka ad [ArgumentError]. Oturum kapsamına BAKILMAZ; kapsam çağırandandır.
/// Put haritayı OLDUĞU GİBİ yazar (localSync* alanları dahil, ayıklama yok);
/// kalıcı silinmiş kimlik reddedilir (`writeTracker`/`writeTrackerEntry`/
/// `writeTrackerPlan` ile aynı denetim: izci kutusunda yalnız kimlik; kayıt ve
/// plan kutusunda ayrıca bağlı izci kimliği).
part of 'hive_service.dart';

abstract final class _TrackerScoped {
  static Box<Map> _box(String box) => switch (box) {
    'trackers' => HiveService._categoriesBox,
    'tracker_entries' => HiveService._entriesBox,
    'tracker_plans' => HiveService._plansBox,
    _ => throw ArgumentError.value(box, 'box', 'bilinmeyen izci kutusu'),
  };

  static Map<String, dynamic>? read(String box, String scope, String id) {
    final v = _box(box).get(HiveService._scopedKey(scope, id));
    return v == null ? null : Map<String, dynamic>.from(v);
  }

  static Future<void> put(
    String box,
    String scope,
    String id,
    Map<String, dynamic> stored,
  ) async {
    final b = _box(box);
    HiveService._checkNotErased(
      id,
      trackerId: box == 'trackers'
          ? null
          : stored['trackerId'] ?? stored['categoryId'],
    );
    await b.put(HiveService._scopedKey(scope, id), stored);
    HiveService._notifyDataChanged();
  }

  static Future<void> delete(String box, String scope, String id) async {
    await _box(box).delete(HiveService._scopedKey(scope, id));
    HiveService._notifyDataChanged();
  }
}
