import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Uygulamanın ve eklentilerinin geçici klasörlere yazdığı dosyaların TEK
/// listesi ve temizliği (L2-021).
///
/// İki kök vardır: `getTemporaryDirectory()` (Android `cache`, iOS
/// `Library/Caches`) ve iOS'ta ayrıca uygulama kabının `tmp` klasörü
/// (`NSTemporaryDirectory`). Yeni bir paylaşma/seçme/kayıt çağrısı eklenince
/// yazdığı ad buraya eklenir; `app_temp_files_guard_test.dart` bunu bekçiler.
///
/// - Paylaşım kopyaları ([_isShared]) başka bir uygulama tarafından hâlâ
///   okunuyor olabilir: [shareGrace] dolmadan silinmez.
/// - Seçilen, içe alınan, kaydedilen ve hazırlık dosyaları ([_isScratch])
///   yalnız onları üreten akışta gerekir: akış bitince [deleteAfterUse],
///   en geç sonraki açılışta [sweepAtStart] siler.
/// - Listede olmayan hiçbir ada dokunulmaz.
abstract final class AppTempFiles {
  static const Duration shareGrace = Duration(minutes: 30);

  /// Android'de share_plus ve printing paylaşım kopyalarını buraya yazar.
  static const Set<String> _sharedFolders = {'share_plus', 'share'};

  /// Uygulamanın kendi paylaşım çıktısı klasörleri (`full_export_actions`,
  /// `transfer_runtime`).
  static const Set<String> _ownOutputFolders = {
    'lifeos_okunabilir_cikti',
    'lifeos_tasima_cikti',
  };

  /// iOS'ta printing dosyayı verilen adla doğrudan `tmp` köküne yazar.
  static final RegExp _sharedFile = RegExp(
    r'^lifeos[-_].*\.(pdf|csv|json|zip|lxt)$',
  );

  static const String _uuid =
      r'[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}';

  /// Klasörler: Android seçicileri `<uuid>/<ad>`, iOS belge seçicisi
  /// `<paket>-Inbox/<ad>`, taşıma paketinin çalışma klasörü.
  static final RegExp _scratchFolder = RegExp(
    '^($_uuid|.+-Inbox|lifeos_tasima_hazirlik_.*)\$',
  );

  /// Dosyalar: Z-Rapor sesi; image_picker'ın iOS ve Android adları.
  static final RegExp _scratchFile = RegExp(
    '^(zreport_\\d+\\.m4a|image_picker_.+|scaled_.+|$_uuid-?\\d*\\.(jpg|mp4))\$',
  );

  static bool _isShared(String name, {required bool folder}) => folder
      ? _sharedFolders.contains(name) || _ownOutputFolders.contains(name)
      : _sharedFile.hasMatch(name);

  static bool _isScratch(String name, {required bool folder}) =>
      (folder ? _scratchFolder : _scratchFile).hasMatch(name);

  /// [relativePath] (geçici köke göre) bu listede mi? Bekçi testi kullanır.
  static bool covers(String relativePath) {
    final parts = p.split(relativePath);
    final folder = parts.length > 1;
    return _isShared(parts.first, folder: folder) ||
        _isScratch(parts.first, folder: folder);
  }

  /// iOS kabının `tmp` klasörü, `<kap>/Library/Caches` yolundan türetilir.
  /// Başka platformda ya da beklenmeyen düzende `null`: tahmin edilmez,
  /// çünkü yanlış bir kök başkasının dosyalarını gösterebilir.
  static Directory? iosTmp(Directory cache) {
    if (defaultTargetPlatform != TargetPlatform.iOS) return null;
    final library = cache.parent;
    if (p.basename(cache.path) != 'Caches' ||
        p.basename(library.path) != 'Library') {
      return null;
    }
    return Directory(p.join(library.parent.path, 'tmp'));
  }

  static Future<List<Directory>> _roots() async {
    final cache = await getTemporaryDirectory();
    return [cache, ?iosTmp(cache)];
  }

  /// Açılışta, ekran kullanılabilir olmadan önce çalışır. Önceki oturumun
  /// bitmemiş temizliği de böyle tamamlanır. Hata açılışı durdurmaz.
  static Future<void> sweepAtStart({DateTime? now}) =>
      _sweep(now ?? DateTime.now(), scratch: true);

  /// Uygulama öne gelince: yalnız süresi dolmuş paylaşım kopyaları. Süren bir
  /// seçim ya da kayda dokunmaz.
  static Future<void> sweepShared({DateTime? now}) =>
      _sweep(now ?? DateTime.now(), scratch: false);

  static Future<void> _sweep(DateTime at, {required bool scratch}) async {
    final List<Directory> roots;
    try {
      roots = await _roots();
    } catch (_) {
      return; // Yol sağlayıcı yok; sonraki açılışta yeniden denenir.
    }
    for (final root in roots) {
      for (final entity in _children(root)) {
        final name = p.basename(entity.path);
        final folder = entity is Directory;
        if (_isShared(name, folder: folder)) {
          // Klasör yerinde kalır: eklenti o sırada içine yazıyor olabilir.
          final files = folder ? _children(entity) : [entity];
          for (final file in files) {
            if (_expired(file, at)) _delete(file);
          }
        } else if (scratch && _isScratch(name, folder: folder)) {
          _delete(entity);
        }
      }
    }
  }

  /// Akışı biten seçilmiş/kaydedilmiş dosyayı siler. Dosya geçici köklerin
  /// altında ve listede değilse (ör. masaüstünde kullanıcının kendi dosyası)
  /// DOKUNULMAZ. Hata atmaz.
  static Future<void> deleteAfterUse(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final roots = await _roots();
      final file = File(path);
      if (!file.existsSync()) return;
      final real = file.resolveSymbolicLinksSync();
      for (final root in roots) {
        if (!root.existsSync()) continue;
        final base = root.resolveSymbolicLinksSync();
        if (!p.isWithin(base, real)) continue;
        final parts = p.split(p.relative(real, from: base));
        if (_isScratch(parts.first, folder: parts.length > 1)) {
          File(real).deleteSync();
        }
        return;
      }
    } catch (_) {
      // Sonraki açılışta silinir.
    }
  }

  /// Tam silme: geçici köklerin içindeki HER ŞEY silinir, klasörlerin kendisi
  /// kalır (çalışan uygulama kullanmayı sürdürür). Silinemeyen varsa öbürleri
  /// yine denenir, sonra hata atılır: silme "tamam" sayılmaz.
  static Future<void> eraseAll({Directory? cacheDir}) =>
      _erase(cacheDir, (_, {required folder}) => true);

  /// Hesap silme (öbür hesapların verisi kalır): yalnız listedeki dosyalar,
  /// süre beklenmeden. Bir geçici dosyanın hangi hesaba ait olduğu bilinmez;
  /// kayıtlı veri değil, yeniden üretilebilir kopyalardır. Hata kuralı aynı.
  static Future<void> eraseListed({Directory? cacheDir}) => _erase(
    cacheDir,
    (name, {required folder}) =>
        _isShared(name, folder: folder) || _isScratch(name, folder: folder),
  );

  static Future<void> _erase(
    Directory? cacheDir,
    bool Function(String name, {required bool folder}) selects,
  ) async {
    final cache = cacheDir ?? await getTemporaryDirectory();
    final tmp = iosTmp(cache);
    if (Platform.isIOS && tmp == null) {
      throw StateError('Temporary folder could not be located');
    }
    Object? failure;
    for (final root in [cache, ?tmp]) {
      if (!await root.exists()) continue;
      for (final entity in await root.list(followLinks: false).toList()) {
        if (!selects(p.basename(entity.path), folder: entity is Directory)) {
          continue;
        }
        try {
          await entity.delete(recursive: true);
        } on FileSystemException catch (error) {
          // Sistem aynı anda silmiş olabilir: ölçü, dosyanın hâlâ durması.
          if (FileSystemEntity.typeSync(entity.path, followLinks: false) !=
              FileSystemEntityType.notFound) {
            failure ??= error;
          }
        }
      }
    }
    if (failure != null) throw failure;
  }

  static List<FileSystemEntity> _children(Directory dir) {
    try {
      return dir.existsSync() ? dir.listSync(followLinks: false) : const [];
    } catch (_) {
      return const [];
    }
  }

  /// İleri kalmış saat de "eski" sayılır; yoksa dosya hiç silinmezdi.
  static bool _expired(FileSystemEntity entity, DateTime now) {
    try {
      return now.difference(entity.statSync().modified).abs() >= shareGrace;
    } catch (_) {
      return false;
    }
  }

  static void _delete(FileSystemEntity entity) {
    try {
      entity.deleteSync(recursive: true);
    } catch (_) {
      // Sonraki açılışta yeniden denenir.
    }
  }
}
