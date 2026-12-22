import 'dart:io';

import 'package:path/path.dart' as p;

/// Taşıma geri yüklemesinin telefonda bıraktığı klasörler (L2-021): yana
/// alınanlar (`lifeos_yana_<tarih>`), hazırlık klasörü ve sürdürme işareti.
///
/// Yana alınan klasör, başarısız bir geri yüklemenin dönüş yoludur; burada
/// yalnız kullanıcının istediği SİLME işlemleri vardır.
abstract final class SetAsideFolders {
  static const String restoreMarkerName = 'tasima_geri_yukleme.json';

  static final RegExp folderPattern = RegExp(
    r'^lifeos_yana_\d{4}-\d{2}-\d{2}(_\d{1,3})?$',
  );
  static final RegExp _stagingPattern = RegExp(r'^tasima_hazirlik_\d{1,20}$');

  /// Yerleştirme sırasında kesilmiş kopyalar (`<ad>.tmp`).
  static final RegExp _partialPattern = RegExp(
    r'^(lifeos_encrypted\.sqlite|brain\.sqlite|.+\.hive|tasima_geri_yukleme\.json)\.tmp$',
  );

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
