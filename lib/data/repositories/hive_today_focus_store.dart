import 'package:lifeos/core/storage/today_focus_box.dart';
import 'package:lifeos/domain/today/priority/today_focus.dart';

/// [TodayFocusStore]: sahip kapsamlı ŞİFRELİ Hive kutusu (`today_focus`,
/// anahtar = sahip kapsamı; YENİ-10 dilim 5, eskiden düz `app_meta` dilimi).
///
/// Kayıt `HiveService.clearScopeData` ile sahip için silinir (hesap silme
/// akışı); hesap değişince başka sahibin tercihi okunmaz. Veri anahtarı
/// yokken yazma fırlatır (hiçbir şey yazılmaz/silinmez), okuma boş küme
/// döner. Yeni Drift şeması yok; ağ yok.
class HiveTodayFocusStore implements TodayFocusStore {
  const HiveTodayFocusStore();

  /// Eski `app_meta` anahtarı (göç ve sözleşme testleri için).
  static const metaKey = TodayFocusBox.legacyMetaKey;

  @override
  Future<Set<TodayFocusArea>> read() async {
    try {
      return decodeTodayFocusAreas(TodayFocusBox.read());
    } on Object {
      return const {};
    }
  }

  @override
  Future<void> write(Set<TodayFocusArea> areas) async {
    await TodayFocusBox.write(encodeTodayFocusAreas(areas));
    if (decodeTodayFocusAreas(TodayFocusBox.read()).length != areas.length) {
      throw StateError('Today focus areas were not saved');
    }
  }
}
