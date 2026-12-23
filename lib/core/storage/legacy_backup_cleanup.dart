import 'dart:io';

import 'package:drift/drift.dart' show GeneratedDatabase;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:lifeos/core/migration/migration_journal.dart';
import 'package:lifeos/core/storage/leftover_source.dart';
import 'package:lifeos/core/storage/backup_exclusion.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';

/// LIFE-142 PR3: eski düz (şifresiz) JSON yedekleri.
///
/// 1.6.1 ve öncesi `Documents/lifeos_backups/` altına günlük, ölçüm vb. verileri
/// DÜZ metin olarak yazıyordu. Bu sürümden itibaren hiçbir düz yedek yazılmaz.
/// Mevcut eski dosyalar BULUNUR ve kullanıcıya sorulur; kullanıcı onaylamadan
/// hiçbir şey silinmez. Bu dosya yalnız iki iş yapar:
///
///  * [scan]: salt okur sayım (silmez, taşımaz, değiştirmez);
///  * [deleteWithConsent]: yalnız [LegacyBackupDeletionConsent] ile silebilir.
///    Onay nesnesi yalnız kullanıcının "Sil" dediği yerde üretilir.
final class LegacyBackupSummary {
  const LegacyBackupSummary({
    required this.fileCount,
    required this.bytes,
    this.unreadable,
    this.keptSource = false,
  });

  static const LegacyBackupSummary none = LegacyBackupSummary(
    fileCount: 0,
    bytes: 0,
  );

  final int fileCount;
  final int bytes;

  /// Klasör sonuna dek listelenemediyse hatanın türü (ileti dosya yolu
  /// taşıyabilir). [fileCount] o zaman en az sayıdır.
  final String? unreadable;

  /// Düz kaynak duruyor ama kayıtlarının hepsinin şifreli veri tabanında
  /// olduğu gösterilemedi: tek kopya olabilir. Kişiye bu söylenmeden silinmez.
  final bool keptSource;

  bool get isEmpty => fileCount == 0;
}

/// Kullanıcının eski düz yedeklerin silinmesini açıkça onayladığının kanıtı.
/// Bir ekranın "Sil" düğmesinden başka yerde üretilmez; silme işlevi bunsuz
/// çağrılamaz.
final class LegacyBackupDeletionConsent {
  const LegacyBackupDeletionConsent.userConfirmed({this.withOnlyCopy = false});

  /// Dosyalardan birinin uygulamada olmayan kayıtlar taşıyabileceği
  /// ([LegacyBackupSummary.keptSource]) söylendi ve kişi yine "Sil" dedi.
  final bool withOnlyCopy;
}

abstract final class LegacyBackupCleanup {
  /// Yönetilen yedek klasöründeki (bağlantı izlenmeden) düz dosyaları ve eski
  /// sürümün düz veri tabanı dosyalarını (L2-026) sayar.
  /// Hiçbir şeyi değiştirmez. Mobil olmayan ortamda ve klasör yoksa boştur.
  /// Listelenemeyen klasör sıfır sayılmaz: içinden dosya sayılamadıysa
  /// kendisi bir sayılır, kişiye yine sorulur.
  ///
  /// [database]: açık ana veri tabanı; yalnız düz kaynak bulunduysa istenir
  /// ([LeftoverSource]).
  static Future<LegacyBackupSummary> scan({
    Directory? documentsDir,
    GeneratedDatabase Function()? database,
  }) async {
    final root = await _root(documentsDir);
    if (root == null) return LegacyBackupSummary.none;
    var count = 0;
    var bytes = 0;
    final copy = BackupLifecycle.openDatabaseCopy(root.parent);
    if (await _isLeftover(copy)) {
      count++;
      try {
        bytes += await copy.length();
      } catch (_) {}
    }
    final source = await _leftoverSource(root.parent);
    final keptSource =
        source.isNotEmpty &&
        !await LeftoverSource.isCopied(root.parent, database: database);
    if (source.isNotEmpty) {
      count++; // ana dosya ve günlüğü tek veri tabanıdır
      for (final file in source) {
        try {
          bytes += await file.length();
        } catch (_) {}
      }
    }
    final type = await FileSystemEntity.type(root.path, followLinks: false);
    if (type != FileSystemEntityType.directory) {
      return LegacyBackupSummary(
        fileCount: count,
        bytes: bytes,
        keptSource: keptSource,
      );
    }
    final outside = count;
    String? unreadable;
    try {
      await for (final entity in root.list(
        recursive: true,
        followLinks: false,
      )) {
        if (entity is File) {
          count++;
          try {
            bytes += await entity.length();
          } catch (_) {}
        }
      }
    } on FileSystemException catch (error) {
      unreadable = '${error.runtimeType}';
      if (count == outside) count++;
    }
    return LegacyBackupSummary(
      fileCount: count,
      bytes: bytes,
      unreadable: unreadable,
      keptSource: keptSource,
    );
  }

  /// iOS'ta eski dosyalar silinene dek cihaz yedeğine girmesin diye klasörü
  /// işaretler (PR-G). Silmez. Başarısızlık yutulur.
  static Future<void> keepOutOfDeviceBackup({Directory? documentsDir}) async {
    final documents = documentsDir ?? await _documents();
    if (documents == null) return;
    await BackupExclusion.applyTo(documents);
  }

  /// Yalnız kullanıcı onayıyla. Yönetilen klasörü (ve içindeki her şeyi) ve
  /// sayılan düz veri tabanı dosyalarını siler; "son yedek" kaydını temizler.
  /// Başka hiçbir yere dokunmaz.
  static Future<void> deleteWithConsent(
    LegacyBackupDeletionConsent consent, {
    Directory? documentsDir,
  }) async {
    final root = await _root(documentsDir);
    if (root == null) return;
    try {
      await BackupLifecycle.deleteManagedFiles(
        documentsDir: documentsDir ?? root.parent,
        withDatabaseCopy: await _isLeftover(
          BackupLifecycle.openDatabaseCopy(root.parent),
        ),
      );
    } finally {
      await deleteLeftoverSource(
        documentsDir: root.parent,
        evenOnlyCopy: consent.withOnlyCopy,
      );
    }
    try {
      await HiveService.updateScopedMeta({
        'lastBackupPath': null,
        'lastBackupAtEpochMs': null,
      });
    } catch (_) {
      // Kayıt temizliği dosyaların silinmesini geri almaz.
    }
  }

  /// L2-026: kopya, asıl şifreli veri tabanı yokken ne sayılır ne silinir.
  /// Veri tabanı ilk açılışta yeniden yaratıldıktan sonra bu ayrım yapılamaz;
  /// o zaman tek koruma kullanıcının onayıdır. Bağlantı sayılmaz.
  static Future<bool> _isLeftover(File copy) async =>
      await FileSystemEntity.type(copy.path, followLinks: false) ==
          FileSystemEntityType.file &&
      await File(p.join(copy.parent.path, 'lifeos_encrypted.sqlite')).exists();

  /// Şifreleme, dosya yerine konduktan sonra ve düz kaynak silinmeden kesilip
  /// günlüğü de (geçici klasörde durur) kaybolduysa kaynağı bir daha kimse
  /// silmez. Şifreli veri tabanı yokken ya da günlük dururken dosyalar
  /// şifrelemenindir: ne sayılır ne silinir.
  static Future<List<File>> _leftoverSource(Directory documents) async {
    final found = [
      for (final file in BackupLifecycle.openDatabaseSource(documents))
        if (await _isLeftover(file)) file,
    ];
    if (found.isEmpty || await MigrationJournal.exists()) return const [];
    return found;
  }

  /// Silinecek kayıtlar henüz dururken karşılaştırır; yanıt
  /// [deleteLeftoverSource] için saklanır. Fırlatmaz.
  static Future<void> compareLeftoverSource({
    required GeneratedDatabase Function() database,
    Directory? documentsDir,
  }) async {
    try {
      final documents = documentsDir ?? await _documents();
      if (documents == null || (await _leftoverSource(documents)).isEmpty) {
        return;
      }
      await LeftoverSource.isCopied(documents, database: database);
    } catch (_) {
      // Karşılaştırılamadı: dosya durur.
    }
  }

  /// Onayla silme ve telefonda başka kimsenin verisi yokken hesap silme.
  /// [LeftoverSource.isCopied] daha önce evet demediyse dosya tek kopya
  /// olabilir: yalnız [evenOnlyCopy] ile, yani kişi bunu bilerek onayladıysa
  /// silinir.
  static Future<void> deleteLeftoverSource({
    Directory? documentsDir,
    bool evenOnlyCopy = false,
  }) async {
    final documents = documentsDir ?? await _documents();
    if (documents == null) return;
    final source = await _leftoverSource(documents);
    if (source.isEmpty) return;
    if (!evenOnlyCopy && !await LeftoverSource.isCopied(documents)) return;
    for (final file in source) {
      await file.delete();
    }
  }

  static Future<Directory?> _documents() async {
    if (!Platform.isIOS && !Platform.isAndroid) return null;
    return getApplicationDocumentsDirectory();
  }

  static Future<Directory?> _root(Directory? documentsDir) async {
    final documents = documentsDir ?? await _documents();
    if (documents == null) return null;
    final root = BackupLifecycle.managedDirectory(documents);
    return Directory(p.normalize(root.path));
  }
}
