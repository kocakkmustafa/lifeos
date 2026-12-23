/// LIFE-099c2b1 — kalıcı silme kancası. Kayıt kalıcı silinince, kapının günlüğündeki
/// o kayda ait ters bilgi, kayıt kimliği ve olay zamanı da silinir (L2-031). Çekirdek/özellik katmanı
/// günlük deposunu BİLMEZ; kompozisyon kökü (`lib/app/di`) işleyiciyi bağlar.
/// İşleyici yoksa (test, erken açılış) sessiz geçer; hata silmeyi düşürmez.
library;

import 'package:lifeos/core/services/account_switch_barrier.dart';

typedef RecordErasureHandler = Future<void> Function(String recordId);

abstract final class RecordErasureHook {
  /// Kompozisyon kökü tarafından bağlanır; null = kapı henüz açılmadı.
  static RecordErasureHandler? handler;

  /// Kompozisyon kökü atar (`writeGateLock` + `recordEraseLockKey`); null =
  /// kilit yok, gövde doğrudan çalışır. Çekirdek domain'e bağımlı olmaz.
  static Future<T> Function<T>(Iterable<String> ids, Future<T> Function() body)?
  locker;

  /// [erased] bu sarmalın içinde çalışır; Recovery aynı kayıt için araya
  /// girip ters bilgiyi işleyemez. Kayıt silme adımı (LIFE-099c2c1) AYRI bir
  /// kilit tutuşudur (kapı commit'i `erase:<kimlik>` anahtarını kendisi alır);
  /// iki adım arasındaki aralığı kalıcı silme işareti korur (yeniden yazım
  /// reddedilir). İç içe aynı kimlikle çağrılmaz (kilit yeniden girişli değildir).
  ///
  /// YENİ-66a: gövde hesap değişimi bariyerini tutar; bariyere kilitten ÖNCE
  /// girilir. YENİ-66b: kapı commit'i de bariyeri kilitten önce tutar (aynı
  /// sıra; guard gövdesindeki commit bariyerde iç içe sayılır, ama AYNI
  /// kimliğin `erase:` kilidinde takılır: gövde commit çağırmamalı). Recovery
  /// kilidi bariyersiz tutar: gövdesi guard çağırmamalı (çağırırsa geçiş
  /// bariyer süresi kadar gecikir ve silme interrupted döner).
  static Future<T> guard<T>(Iterable<String> ids, Future<T> Function() body) {
    final l = locker;
    return AccountSwitchBarrier.hold<T>(
      () => l == null ? body() : l<T>(ids, body),
    );
  }

  /// Kompozisyon kökü atar: verilen kimliklerden günlükte hâlâ izi (kimliği ya
  /// da ters bilgisi) duranlar. null = süzgeç yok (hepsi sayılır).
  static Future<Set<String>> Function(Iterable<String> ids)? pendingFilter;

  /// [ids] içinde günlük izi hâlâ duran kimlikler. Süzgeç yoksa ya da
  /// fırlatırsa güvenli yön: hepsi (süpürme eskisi gibi tam çalışır).
  static Future<Set<String>> pending(Iterable<String> ids) async {
    final f = pendingFilter;
    if (f == null) return ids.toSet();
    try {
      return await f(ids);
    } catch (_) {
      return ids.toSet();
    }
  }

  /// Kayıt kalıcı silindikten sonra çağrılır. Asla fırlatmaz.
  static Future<void> erased(String recordId) async {
    final h = handler;
    if (h == null) return;
    try {
      await h(recordId);
    } catch (_) {
      // Ters bilgi temizliği silmeyi engellemez; saklama süresi yine boşaltır.
    }
  }
}
