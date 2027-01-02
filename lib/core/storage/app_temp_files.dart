import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  /// Bir silme işleminden artan listedeki dosyalar için o anın zamanı. Bundan
  /// eski paylaşım kopyaları açılışta süre beklenmeden yeniden denenir.
  static const String _eraseBeforeKey = 'lifeos_temp_erase_before_ms';

  /// L2-056: kept chat photos an erase still has to look at. There: the files
  /// no draft names go as soon as the drafts can be read, the files named
  /// here in any case (random names, nothing about a person).
  static const String _photosLeftKey = 'lifeos_temp_photos_left';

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

  /// L2-056: a photo chosen in the chat is kept here until the chat let it
  /// go, so a cut of the app does not lose it. Not swept at start (the next
  /// start shows it once more). A full wipe empties it; the erase of one
  /// person takes their own photos only (`KeptChatPhotos`).
  static const String chatDraftFolder = 'lifeos_sohbet_taslak';

  static bool _isHeld(String name, {required bool folder}) =>
      folder && name == chatDraftFolder;

  /// The folder of [chatDraftFolder] in the temporary root, made when absent.
  static Future<Directory> chatDraftDir() async {
    final dir = Directory(
      p.join((await getTemporaryDirectory()).path, chatDraftFolder),
    );
    await dir.create(recursive: true);
    return dir;
  }

  /// [relativePath] (geçici köke göre) bu listede mi? Bekçi testi kullanır.
  static bool covers(String relativePath) {
    final parts = p.split(relativePath);
    final folder = parts.length > 1;
    return _isShared(parts.first, folder: folder) ||
        _isScratch(parts.first, folder: folder) ||
        _isHeld(parts.first, folder: folder);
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

  /// Açılışta, ekran kullanılabilir olmadan önce çalışır. Önceki oturumun ya
  /// da silmenin bitmemiş temizliği de böyle sürer. Hata açılışı durdurmaz.
  static Future<void> sweepAtStart({DateTime? now}) =>
      _sweep(now ?? DateTime.now(), scratch: true);

  /// Açık ekranın hâlâ sunduğu paket: ekran kapanırken kendisi siler, çökmeden
  /// kalanı açılış temizler. Öne gelişteki temizlik dokunmaz.
  static const String _heldByScreen = 'lifeos_tasima_cikti';

  /// Uygulama öne gelince: yalnız paylaşım kopyaları (süre kuralı aynı). Süren
  /// bir seçime, kayda ve [_heldByScreen] klasörüne dokunmaz.
  static Future<void> sweepShared({DateTime? now}) =>
      _sweep(now ?? DateTime.now(), scratch: false);

  static Future<void> _sweep(DateTime at, {required bool scratch}) async {
    final List<Directory> roots;
    DateTime? eraseBefore;
    try {
      roots = await _roots();
    } catch (_) {
      return; // Yol sağlayıcı yok; sonraki açılışta yeniden denenir.
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final ms = prefs.getInt(_eraseBeforeKey);
      if (ms != null) eraseBefore = DateTime.fromMillisecondsSinceEpoch(ms);
    } catch (_) {}
    var clean = true;
    // An erase that did not finish: the kept chat photos wait until the
    // drafts that name them can be read (`KeptChatPhotos.finishAtStart`).
    if (scratch && eraseBefore != null) {
      clean = await rememberChatPhotos(await chatPhotosLeft() ?? const {});
    }
    for (final root in roots) {
      for (final entity in _children(root)) {
        final name = p.basename(entity.path);
        final folder = entity is Directory;
        if (!scratch && name == _heldByScreen) continue;
        if (_isShared(name, folder: folder)) {
          // Klasör yerinde kalır: eklenti o sırada içine yazıyor olabilir.
          final files = folder ? _children(entity) : [entity];
          for (final file in files) {
            if (_expired(file, at, eraseBefore)) clean &= _delete(file);
          }
        } else if (scratch && _isScratch(name, folder: folder)) {
          clean &= _delete(entity);
        }
      }
    }
    if (scratch && eraseBefore != null && clean) await _rememberErase(null);
  }

  /// Akışı biten seçilmiş/kaydedilmiş dosyayı siler. Dosya geçici köklerin
  /// altında ve listede değilse (ör. masaüstünde kullanıcının kendi dosyası)
  /// DOKUNULMAZ. Hata atmaz.
  static Future<void> deleteAfterUse(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final real = await _ownCopy(path);
      if (real != null) File(real).deleteSync();
    } catch (_) {
      // Sonraki açılışta silinir.
    }
  }

  /// L2-056: true when [path] is a copy the app made in a listed place of
  /// its temporary roots (it may be moved or deleted). A file of the person
  /// (on macOS the picker gives the original) is false: never moved.
  static Future<bool> isOwnCopy(String path) async {
    try {
      return await _ownCopy(path) != null;
    } catch (_) {
      return false;
    }
  }

  static Future<String?> _ownCopy(String path) async {
    if (path.isEmpty) return null;
    final roots = await _roots();
    final file = File(path);
    if (!file.existsSync()) return null;
    final real = file.resolveSymbolicLinksSync();
    for (final root in roots) {
      if (!root.existsSync()) continue;
      final base = root.resolveSymbolicLinksSync();
      if (!p.isWithin(base, real)) continue;
      final parts = p.split(p.relative(real, from: base));
      final folder = parts.length > 1;
      return _isScratch(parts.first, folder: folder) ||
              _isHeld(parts.first, folder: folder)
          ? real
          : null;
    }
    return null;
  }

  /// Tam silme: geçici köklerin içindeki HER ŞEY denenir, klasörlerin kendisi
  /// kalır (çalışan uygulama kullanmayı sürdürür). Hata ATMAZ: geçici bir
  /// dosya, kayıtlı verisi silinmiş uygulamayı kilitlememeli. Listedeki
  /// artıklar açılışta yeniden denenir; yabancı girdiler sistemindir.
  static Future<void> eraseAll({Directory? cacheDir}) =>
      _erase(cacheDir, (_, {required folder}) => true);

  /// Hesap silme: yalnız listedeki dosyalar, süre beklenmeden. Dosyanın hangi
  /// hesaba ait olduğu bilinmez; hiçbiri uygulamanın kayıtlı verisi değildir
  /// (fotoğraf ve ses kopyası yalnız onu üreten ekranda kullanılır).
  ///
  /// [chatPhotos] false: the kept chat photos are left to `KeptChatPhotos`,
  /// which knows whose they are.
  static Future<void> eraseListed({
    Directory? cacheDir,
    bool chatPhotos = true,
  }) => _erase(
    cacheDir,
    (name, {required folder}) =>
        _isShared(name, folder: folder) ||
        _isScratch(name, folder: folder) ||
        (chatPhotos && _isHeld(name, folder: folder)),
  );

  /// Deletes the kept chat photos whose file name [goes] selects. Returns the
  /// names it selected that are still there, null when the folder could not
  /// be read.
  static Future<Set<String>?> deleteChatPhotos(
    bool Function(String name) goes, {
    Directory? cacheDir,
  }) async {
    final stays = <String>{};
    try {
      final cache = cacheDir ?? await getTemporaryDirectory();
      for (final root in [cache, ?iosTmp(cache)]) {
        final dir = Directory(p.join(root.path, chatDraftFolder));
        if (!dir.existsSync()) continue;
        for (final entity in dir.listSync(followLinks: false)) {
          final name = p.basename(entity.path);
          if (goes(name) && !_delete(entity)) stays.add(name);
        }
      }
    } catch (_) {
      return null;
    }
    if (stays.isNotEmpty) {
      debugPrint('[Wipe] Kept chat photos left: ${stays.length}');
    }
    return stays;
  }

  /// See [_photosLeftKey]; null when no erase left anything to look at.
  static Future<Set<String>?> chatPhotosLeft() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList(_photosLeftKey)?.toSet();
    } catch (_) {
      return null;
    }
  }

  /// Remembers [names] for the next start, null forgets; true when stored.
  static Future<bool> rememberChatPhotos(Set<String>? names) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return names == null
          ? await prefs.remove(_photosLeftKey)
          : await prefs.setStringList(_photosLeftKey, [...names]);
    } catch (_) {
      return false;
    }
  }

  static Future<void> _erase(
    Directory? cacheDir,
    bool Function(String name, {required bool folder}) selects,
  ) async {
    var listedLeft = 0;
    var foreignLeft = 0;
    try {
      final cache = cacheDir ?? await getTemporaryDirectory();
      for (final root in [cache, ?iosTmp(cache)]) {
        for (final entity in _children(root)) {
          final name = p.basename(entity.path);
          final folder = entity is Directory;
          if (!selects(name, folder: folder) || _delete(entity)) continue;
          if (_isShared(name, folder: folder) ||
              _isScratch(name, folder: folder) ||
              _isHeld(name, folder: folder)) {
            listedLeft++;
          } else {
            foreignLeft++;
          }
        }
      }
    } catch (_) {
      listedLeft++; // Kök okunamadı: açılışta yeniden bakılır.
    }
    if (listedLeft + foreignLeft == 0) return;
    debugPrint('[Wipe] Temporary entries left: $listedLeft + $foreignLeft');
    if (listedLeft > 0) await _rememberErase(DateTime.now());
  }

  static Future<void> _rememberErase(DateTime? before) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (before == null) {
        await prefs.remove(_eraseBeforeKey);
      } else {
        await prefs.setInt(_eraseBeforeKey, before.millisecondsSinceEpoch);
      }
    } catch (_) {
      // Süre dolunca olağan açılış temizliği yine siler.
    }
  }

  static List<FileSystemEntity> _children(Directory dir) {
    try {
      return dir.existsSync() ? dir.listSync(followLinks: false) : const [];
    } catch (_) {
      return const [];
    }
  }

  /// Saat geri alınmışsa dosya "gelecekte" görünür: küçük kayma taze sayılır,
  /// bir günden uzağı eski sayılır.
  static bool _expired(
    FileSystemEntity entity,
    DateTime now,
    DateTime? eraseBefore,
  ) {
    try {
      final modified = entity.statSync().modified;
      if (eraseBefore != null && !modified.isAfter(eraseBefore)) return true;
      final age = now.difference(modified);
      return age >= shareGrace || age <= const Duration(days: -1);
    } catch (_) {
      return false;
    }
  }

  /// Silindi mi (ya da zaten yok mu)?
  static bool _delete(FileSystemEntity entity) {
    try {
      entity.deleteSync(recursive: true);
      return true;
    } catch (_) {
      // Sistem aynı anda silmiş olabilir: ölçü, girdinin hâlâ durması.
      return FileSystemEntity.typeSync(entity.path, followLinks: false) ==
          FileSystemEntityType.notFound;
    }
  }
}
