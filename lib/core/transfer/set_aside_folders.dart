import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;

/// Taşıma geri yüklemesinin telefonda bıraktığı klasörler (L2-021): yana
/// alınanlar (`lifeos_yana_<tarih>`), hazırlık klasörü ve sürdürme işareti.
///
/// Yana alınan klasör, başarısız bir geri yüklemenin dönüş yoludur.
/// Kendiliğinden yalnız üç koşul BİRLİKTE sağlanınca silinir ([removeProven]):
/// 1. geri yükleme sonuna kadar bitti (klasörde [completedName] kaydı var ve
///    süren bir geri yükleme işareti yok),
/// 2. bitişin üzerinden [keepAfterRestore] geçti,
/// 3. geri yüklenen veriler bu açılışta gerçekten okundu.
/// Kaydı olmayan (bırakılmış ya da eski sürümden kalan) klasör tam silmeye
/// kadar kalır. Kullanıcının istediği silmeler: [eraseAll], [eraseSetAside].
abstract final class SetAsideFolders {
  static const Duration keepAfterRestore = Duration(days: 7);
  static const String completedName = 'geri_yukleme_tamam.json';
  static const String prefix = 'lifeos_yana_';
  static const String restoreMarkerName = 'tasima_geri_yukleme.json';

  static final RegExp folderPattern = RegExp(
    r'^lifeos_yana_\d{4}-\d{2}-\d{2}(_\d{1,3})?$',
  );
  static final RegExp _stagingPattern = RegExp(r'^tasima_hazirlik_\d{1,20}$');

  /// Yerleştirme sırasında kesilmiş kopyalar (`<ad>.tmp`).
  static final RegExp _partialPattern = RegExp(
    r'^(lifeos_encrypted\.sqlite|brain\.sqlite|.+\.hive|tasima_geri_yukleme\.json)\.tmp$',
  );

  /// Geri yükleme bitti: kaydı klasörlerin içine yazar. Yazılamazsa klasör
  /// kendiliğinden silinmez (güvenli taraf).
  static void markCompleted(Iterable<Directory> folders, DateTime now) {
    for (final folder in folders) {
      try {
        final record = File(p.join(folder.path, completedName));
        if (!folder.existsSync() || record.existsSync()) continue;
        record.writeAsStringSync(
          jsonEncode({'completedAt': now.toUtc().toIso8601String()}),
          flush: true,
        );
      } catch (_) {}
    }
  }

  /// Koşulları sağlayan klasörleri siler; kaçının silindiğini döner.
  /// [restoredDataOpened] `false` ya da hata verirse hiçbir şey silinmez.
  static Future<int> removeProven({
    required Directory documentsDir,
    required Directory supportDir,
    required Future<bool> Function() restoredDataOpened,
    DateTime? now,
    FlutterSecureStorage storage = const FlutterSecureStorage(
      aOptions: AndroidOptions(resetOnError: false),
    ),
  }) async {
    final at = now ?? DateTime.now();
    if (File(p.join(supportDir.path, restoreMarkerName)).existsSync()) return 0;
    final roots = [documentsDir, supportDir];
    final due = [
      for (final folder in _folders(roots))
        if (_completedLongAgo(folder, at)) folder,
    ];
    if (due.isEmpty) return 0;
    try {
      if (!await restoredDataOpened()) return 0;
    } catch (_) {
      return 0;
    }
    var removed = 0;
    for (final folder in due) {
      try {
        // Kayıt en son silinir: yarıda kesilirse sonraki açılış sürdürür.
        for (final entity in folder.listSync(followLinks: false)) {
          if (p.basename(entity.path) == completedName) continue;
          entity.deleteSync(recursive: true);
        }
        folder.deleteSync(recursive: true);
        removed++;
      } catch (_) {}
    }
    // Yedek adla saklanan eski anahtarlar yalnız bu dosyaları açardı.
    if (removed > 0 && _folders(roots).isEmpty) {
      try {
        for (final name in (await storage.readAll()).keys) {
          if (name.startsWith(prefix)) await storage.delete(key: name);
        }
      } catch (_) {}
    }
    return removed;
  }

  static List<Directory> _folders(List<Directory> roots) => [
    for (final root in roots)
      if (root.existsSync())
        for (final entity in root.listSync(followLinks: false))
          if (entity is Directory &&
              folderPattern.hasMatch(p.basename(entity.path)))
            entity,
  ];

  static bool _completedLongAgo(Directory folder, DateTime now) {
    try {
      final record = File(p.join(folder.path, completedName));
      final json = jsonDecode(record.readAsStringSync());
      final at = DateTime.parse((json as Map)['completedAt'] as String);
      return now.difference(at) >= keepAfterRestore;
    } catch (_) {
      return false;
    }
  }

  /// Tam silme: işaret, yana alınanlar, hazırlık klasörleri ve kesilmiş
  /// kopyalar. İşaret ÖNCE silinir; yoksa yarıda kesilen bir silmeden sonraki
  /// açılış, silinen veriyi geri yüklemeyi sürdürürdü. Hata atar.
  static Future<void> eraseAll({
    required Directory documentsDir,
    required Directory supportDir,
  }) async {
    final marker = File(p.join(supportDir.path, restoreMarkerName));
    if (await marker.exists()) await marker.delete();
    await _erase(
      [supportDir, documentsDir],
      (name, {required folder}) => folder
          ? folderPattern.hasMatch(name) || _stagingPattern.hasMatch(name)
          : _partialPattern.hasMatch(name),
    );
  }

  /// Hesap silme (öbür hesapların canlı verisi kalır): yalnız yana alınan
  /// klasörler. Geri yükleme sürüyorsa klasör hâlâ dönüş yoludur: dokunulmaz,
  /// hata atılır (silme "tamam" sayılmaz).
  static Future<void> eraseSetAside({
    required Directory documentsDir,
    required Directory supportDir,
  }) async {
    if (await File(p.join(supportDir.path, restoreMarkerName)).exists()) {
      throw StateError('A transfer restore is still pending');
    }
    await _erase([
      supportDir,
      documentsDir,
    ], (name, {required folder}) => folder && folderPattern.hasMatch(name));
  }

  static Future<void> _erase(
    List<Directory> roots,
    bool Function(String name, {required bool folder}) selects,
  ) async {
    for (final root in roots) {
      if (!await root.exists()) continue;
      for (final entity in await root.list(followLinks: false).toList()) {
        if (!selects(p.basename(entity.path), folder: entity is Directory)) {
          continue;
        }
        // Belgeler ve destek klasörü testlerde aynı olabilir.
        if (await entity.exists()) await entity.delete(recursive: true);
      }
    }
  }
}
