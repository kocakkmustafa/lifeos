import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
/// kadar kalır. Kullanıcının istediği silmeler: [eraseAll], [eraseForOwner];
/// silinemeyen klasör adıyla hatırlanır, işlem hata ATMAZ.
abstract final class SetAsideFolders {
  static const Duration keepAfterRestore = Duration(days: 7);
  static const String prefix = 'lifeos_yana_';
  static const String restoreMarkerName = 'tasima_geri_yukleme.json';

  /// Sonuna kadar biten geri yüklemenin klasöre yazılan kaydı.
  static const String completedName = 'geri_yukleme_tamam.json';

  /// Silinmesi istenmiş ama silinememiş adlar (içerik değil, tarihli ad).
  static const String _pendingKey = 'lifeos_set_aside_erase_pending';

  static final RegExp folderPattern = RegExp(
    r'^lifeos_yana_\d{4}-\d{2}-\d{2}(_\d{1,3})?$',
  );
  static final RegExp _stagingPattern = RegExp(r'^tasima_hazirlik_\d{1,20}$');

  /// Yerleştirme sırasında kesilmiş kopyalar (`<ad>.tmp`).
  static final RegExp _partialPattern = RegExp(
    r'^(lifeos_encrypted\.sqlite|brain\.sqlite|.+\.hive|tasima_geri_yukleme\.json)\.tmp$',
  );

  static bool _isStaging(String name, {required bool folder}) =>
      (folder ? _stagingPattern : _partialPattern).hasMatch(name);

  /// Süren (işaretli) bir geri yükleme var mı?
  static bool restorePending(Directory supportDir) =>
      File(p.join(supportDir.path, restoreMarkerName)).existsSync();

  /// Geri yükleme bitti: kaydı klasörlerin içine yazar. Yazılamazsa klasör
  /// "kanıtsız" sayılır (güvenli taraf).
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

  /// Tam silmenin ilk adımı: sürdürme işareti kalkar, sonraki açılış yarım
  /// geri yüklemeyi değil silmeyi sürdürür. Hata atmaz; [eraseAll] yine dener.
  static Future<void> dropRestoreMarker({Directory? supportDir}) async {
    try {
      final support = supportDir ?? await getApplicationSupportDirectory();
      final marker = File(p.join(support.path, restoreMarkerName));
      if (marker.existsSync()) marker.deleteSync();
    } catch (_) {}
  }

  /// Tam silmenin son adımı (canlı veri ve anahtarlar silindikten sonra):
  /// işaret, yana alınanlar, hazırlık klasörleri ve kesilmiş kopyalar.
  static Future<void> eraseAll({
    Directory? documentsDir,
    Directory? supportDir,
  }) => _eraseAndRemember(
    documentsDir,
    supportDir,
    (entity, name, {required folder}) =>
        name == restoreMarkerName ||
        (folder && folderPattern.hasMatch(name)) ||
        _isStaging(name, folder: folder),
  );

  /// Bitiş kaydı olmayan (ör. bırakılmış geri yüklemeden kalan) klasör var mı?
  /// İçindekinin kimin olduğu bilinemez. Okunamazsa "var" sayılır.
  static Future<bool> anyUnproven({
    Directory? documentsDir,
    Directory? supportDir,
  }) async {
    try {
      return _entries([
        supportDir ?? await getApplicationSupportDirectory(),
        documentsDir ?? await getApplicationDocumentsDirectory(),
      ]).any(
        (entity) =>
            entity is Directory &&
            folderPattern.hasMatch(p.basename(entity.path)) &&
            !_isProven(entity),
      );
    } catch (_) {
      return true;
    }
  }

  static bool _isProven(FileSystemEntity folder) =>
      File(p.join(folder.path, completedName)).existsSync();

  /// Hesap silme: yalnız bitiş kaydı olan klasörler; kaydı olmayan, bir
  /// hesabın tek kopyası olabilir ve kalır. Çağıran, süren geri yüklemeyi
  /// ([restorePending]) ilk silmeden ÖNCE denetler.
  static Future<void> eraseForOwner({
    Directory? documentsDir,
    Directory? supportDir,
  }) => _eraseAndRemember(
    documentsDir,
    supportDir,
    (entity, name, {required folder}) => folder && folderPattern.hasMatch(name)
        ? _isProven(entity)
        : _isStaging(name, folder: folder),
  );

  /// Açılışta, geri yükleme kapısından ÖNCE: silinmesi istenmiş ama kalmış
  /// adlar yeniden denenir; süren geri yükleme yoksa sahipsiz hazırlık
  /// klasörleri ve kesilmiş kopyalar silinir. Hata açılışı durdurmaz.
  static Future<void> sweepAtStart({
    Directory? documentsDir,
    Directory? supportDir,
  }) async {
    try {
      final support = supportDir ?? await getApplicationSupportDirectory();
      final documents =
          documentsDir ?? await getApplicationDocumentsDirectory();
      final prefs = await SharedPreferences.getInstance();
      final pending = prefs.getStringList(_pendingKey) ?? const [];
      if (pending.isNotEmpty) {
        await _eraseAndRemember(
          documents,
          support,
          (_, name, {required folder}) => pending.contains(name),
        );
      }
      if (restorePending(support)) return;
      for (final entity in _entries([support, documents])) {
        final name = p.basename(entity.path);
        if (_isStaging(name, folder: entity is Directory)) _delete(entity);
      }
    } catch (_) {}
  }

  static Future<void> _eraseAndRemember(
    Directory? documentsDir,
    Directory? supportDir,
    bool Function(FileSystemEntity, String name, {required bool folder})
    selects,
  ) async {
    try {
      final left = <String>{};
      final roots = [
        supportDir ?? await getApplicationSupportDirectory(),
        documentsDir ?? await getApplicationDocumentsDirectory(),
      ];
      final prefs = await SharedPreferences.getInstance();
      final pending = prefs.getStringList(_pendingKey) ?? const [];
      for (final entity in _entries(roots)) {
        final name = p.basename(entity.path);
        if (selects(entity, name, folder: entity is Directory)) {
          if (!_delete(entity)) left.add(name);
        } else if (pending.contains(name)) {
          left.add(name); // önceki bir silmenin borcu unutulmaz
        }
      }
      if (left.isEmpty) {
        await prefs.remove(_pendingKey);
      } else {
        debugPrint('[Wipe] Set-aside entries left: ${left.length}');
        await prefs.setStringList(_pendingKey, left.toList());
      }
    } catch (error) {
      debugPrint('[Wipe] Set-aside clean-up deferred: ${error.runtimeType}');
    }
  }

  static List<FileSystemEntity> _entries(List<Directory> roots) => [
    for (final root in roots)
      if (root.existsSync()) ...root.listSync(followLinks: false),
  ];

  static bool _delete(FileSystemEntity entity) {
    try {
      entity.deleteSync(recursive: true);
      return true;
    } catch (_) {
      return FileSystemEntity.typeSync(entity.path, followLinks: false) ==
          FileSystemEntityType.notFound;
    }
  }
}
