import 'package:hive_ce/hive.dart';

/// LIFE-245: bir kutudaki kaydı bir anahtardan ötekine KAYIPSIZ taşır.
///
/// Sıra: yaz → diske it → geri oku → eşitse eski anahtarı sil. Doğrulama
/// tutmazsa eski anahtara dokunulmaz (sonraki açılışta yeniden denenir).
/// Hedefte zaten kayıt varsa üzerine yazılmaz: hedef eskiyle aynıysa yalnız
/// eski anahtar kaldırılır, farklıysa İKİSİ DE kalır (hesabın kendi verisi
/// kazanır, taşınan kopya okunmadan bekler; silinmez).
class ScopeKeyMove {
  ScopeKeyMove._();

  /// [from] anahtarındaki kaydı [to] anahtarına taşır. Gerçekten taşındıysa
  /// ya da hedefle aynı olduğu için eski anahtar silindiyse true.
  static Future<bool> moveKey(Box<dynamic> box, Object from, String to) async {
    if (!box.containsKey(from)) return false;
    final value = box.get(from);
    if (value == null) return false;
    if (box.containsKey(to)) {
      if (!deepEq(box.get(to), value)) return false;
      await box.delete(from);
      return true;
    }
    await box.put(to, value);
    await box.flush();
    if (!box.containsKey(to) || !deepEq(box.get(to), value)) return false;
    // Changed while the copy was written: the newer version stays and the
    // next start moves it.
    if (!deepEq(box.get(from), value)) {
      await box.delete(to);
      return false;
    }
    await box.delete(from);
    return true;
  }

  /// Kapsamsız (içinde `::` olmayan) tüm anahtarları `<scope>::<anahtar>`a
  /// taşır; [fromScope] verilirse yalnız `<fromScope>::` önekli anahtarları
  /// `<scope>::` önekine taşır. Taşınan kayıt sayısını döner.
  static Future<int> moveAllInto(
    Box<dynamic> box, {
    required String scope,
    String? fromScope,
  }) async {
    var moved = 0;
    final prefix = fromScope == null ? null : '$fromScope::';
    for (final key in box.keys.toList()) {
      final k = key.toString();
      final String id;
      if (prefix == null) {
        if (k.contains('::')) continue;
        id = k;
      } else {
        if (!k.startsWith(prefix)) continue;
        id = k.substring(prefix.length);
      }
      if (await moveKey(box, k, '$scope::$id')) moved++;
    }
    return moved;
  }

  /// Yalnız `<scope>::` önekli anahtarları siler ve sıkıştırır; silinen sayıyı
  /// döner. Hâlâ kalan varsa [StateError] fırlatır (silme eksik sayılır).
  static Future<int> deleteScope(Box<dynamic> box, String scope) async {
    final keys = box.keys.where((k) => k.toString().startsWith('$scope::'));
    final doomed = keys.toList();
    for (final key in doomed) {
      await box.delete(key);
    }
    if (box.keys.any((k) => k.toString().startsWith('$scope::'))) {
      throw StateError('scope keys survived');
    }
    if (doomed.isNotEmpty) await box.compact();
    return doomed.length;
  }

  static bool deepEq(Object? a, Object? b) {
    if (a is Map && b is Map) {
      if (a.length != b.length) return false;
      for (final k in a.keys) {
        if (!b.containsKey(k) || !deepEq(a[k], b[k])) return false;
      }
      return true;
    }
    if (a is List && b is List) {
      if (a.length != b.length) return false;
      for (var i = 0; i < a.length; i++) {
        if (!deepEq(a[i], b[i])) return false;
      }
      return true;
    }
    return a == b;
  }
}
