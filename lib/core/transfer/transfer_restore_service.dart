import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as digest;
import 'package:hive_ce/hive.dart';
import 'package:path/path.dart' as p;

import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/transfer/transfer_database.dart';
import 'package:lifeos/core/transfer/transfer_export_service.dart'
    show TransferLiveData;
import 'package:lifeos/core/transfer/transfer_format.dart';
import 'package:lifeos/core/transfer/transfer_keys.dart';

enum TransferRestoreFailure {
  /// Paket reddedildi (yanlış kod / kesik / kurcalanmış / yeni / geçersiz).
  /// Ayrıntı [TransferRestoreException.packageFailure].
  packageRejected,

  /// `keys.json` eksik/bozuk.
  keysInvalid,

  /// Paketteki veri tabanı paket anahtarıyla açılmıyor/bozuk.
  databaseInvalid,

  /// Paketteki Hive kutusu paket anahtarıyla açılmıyor.
  hiveInvalid,

  /// Bu telefonda okunabilir ve DOLU veri var: hiçbir şey değiştirilmedi.
  alreadyHasData,

  /// Yerleştirme tamamlanamadı; işaret ve hazırlık dizini kalır, sürdürülebilir.
  placementFailed,

  /// Yarım kalmış bir geri yükleme var; önce [resumeIfNeeded].
  resumePending,
}

class TransferRestoreException implements Exception {
  const TransferRestoreException(this.failure, {this.packageFailure});
  final TransferRestoreFailure failure;
  final TransferFailure? packageFailure;

  @override
  String toString() =>
      'TransferRestoreException(${failure.name}'
      '${packageFailure == null ? '' : ', ${packageFailure!.name}'})';
}

/// Başarılı geri yükleme sonucu. Uygulama YENİDEN BAŞLATILMALIDIR: bağlantılar
/// ve önbellekler eski veriye aittir.
final class TransferRestoreResult {
  const TransferRestoreResult({
    required this.setAside,
    required this.yanaDocuments,
    required this.yanaSupport,
  });

  /// Silinmeden yana alınan dosya adları (belgeler + destek).
  final List<String> setAside;
  final Directory? yanaDocuments;
  final Directory? yanaSupport;
}

/// Paketteki Hive kutularının paket anahtarıyla açıldığını doğrular. [dir]
/// çağıranın kopyasıdır (açmak dosyayı sıkıştırabilir); kalıcı dosyalara
/// dokunulmaz.
abstract interface class TransferHiveValidator {
  Future<void> validate(Directory dir, List<String> boxNames, Uint8List key);
}

/// Varsayılan: genel [Hive]'ı kopya dizinde açar. Çağıran, uygulamanın kendi
/// Hive kutularını önce kapatmış olmalıdır (`TransferLiveData.close`).
class HiveBoxTransferValidator implements TransferHiveValidator {
  const HiveBoxTransferValidator();

  @override
  Future<void> validate(
    Directory dir,
    List<String> boxNames,
    Uint8List key,
  ) async {
    Hive.init(dir.path);
    try {
      for (final name in boxNames) {
        var opened = false;
        for (final cipher in [HiveAesCipher(key), null]) {
          try {
            final box = await Hive.openBox<dynamic>(
              name,
              encryptionCipher: cipher,
              crashRecovery: false,
            );
            // Kutunun gerçekten okunduğunu göster.
            box.length;
            await box.close();
            opened = true;
            break;
          } catch (_) {
            try {
              await Hive.close();
            } catch (_) {}
            Hive.init(dir.path);
          }
        }
        if (!opened) {
          throw const TransferRestoreException(
            TransferRestoreFailure.hiveInvalid,
          );
        }
      }
    } finally {
      await Hive.close();
    }
  }
}

/// Taşıma paketini bu telefona yerleştirir (LIFE-142, A-küçük, md.3).
///
/// Sıra: her şey hazırlık dizininde doğrulanır (başlık, her parça etiketi,
/// son parça, sha256, veri tabanları ve Hive kutuları PAKET anahtarıyla) →
/// ancak sonra kalıcı yere dokunulur. Yanlış kod / kesik / kurcalanmış /
/// yeni şemalı paket → HİÇBİR ŞEY yazılmaz.
///
/// - Okunabilir ve DOLU mevcut veri → EZİLMEZ ([alreadyHasData]).
/// - Okunamayan ya da okunabilir-ama-boş mevcut dosya → SİLİNMEZ; `lifeos_yana_
///   <tarih>` dizinine YANA ALINIR, otomatik silinmez. Eski/üretilmiş anahtar
///   da silinmez: yedek adla (`lifeos_yana_<tarih>_<ad>`) kalır.
/// - Anahtarlar EN SON, dosyalar yerleştirildikten sonra yazılır.
/// - Kalıcı işaret (`tasima_geri_yukleme.json`) yarıda kesilmede sürdürmeyi
///   sağlar; her adım yeniden çalıştırılabilir (idempotent).
class TransferRestoreService {
  TransferRestoreService({
    required this.documentsDir,
    required this.supportDir,
    required this.keyStore,
    required this.live,
    this.hiveValidator = const HiveBoxTransferValidator(),
    this.appDbSchema = 22,
    this.brainDbSchema = 1,
    DateTime Function()? now,
    void Function()? afterKeysWritten,
  }) : _now = now ?? DateTime.now,
       _afterKeysWritten =
           afterKeysWritten ??
           HiveEncryptionService.forgetCachedCipherAfterErasure;

  static const String markerName = 'tasima_geri_yukleme.json';
  static const String mainDbName = 'lifeos_encrypted.sqlite';
  static const String brainDbName = 'brain.sqlite';
  static const String _manifestName = '_manifest.json';

  final Directory documentsDir;
  final Directory supportDir;
  final TransferKeyStore keyStore;
  final TransferLiveData live;
  final TransferHiveValidator hiveValidator;
  final int appDbSchema;
  final int brainDbSchema;
  final DateTime Function() _now;
  final void Function() _afterKeysWritten;

  File get _marker => File(p.join(supportDir.path, markerName));

  bool get hasPendingResume => _marker.existsSync();

  /// Yarım kalmış bir geri yükleme varsa sürdürür; yoksa `null`.
  Future<TransferRestoreResult?> resumeIfNeeded() async {
    if (!_marker.existsSync()) return null;
    final Map<String, dynamic> marker;
    try {
      marker = jsonDecode(_marker.readAsStringSync()) as Map<String, dynamic>;
    } catch (_) {
      throw const TransferRestoreException(
        TransferRestoreFailure.placementFailed,
      );
    }
    final staging = Directory(marker['staging'] as String);
    final yanaName = marker['yana'] as String;
    await live.close();
    try {
      final staged = _readStagedFromDisk(staging);
      final keys = TransferKeys.parse(
        staged.fileOf(TransferKeys.entryName).readAsBytesSync(),
      );
      return await _place(staged, keys, yanaName, marker);
    } on TransferRestoreException {
      await live.reopen();
      rethrow;
    } catch (_) {
      await live.reopen();
      throw const TransferRestoreException(
        TransferRestoreFailure.placementFailed,
      );
    }
  }

  Future<TransferRestoreResult> restore({
    required File package,
    required List<int> code,
  }) async {
    if (_marker.existsSync()) {
      throw const TransferRestoreException(
        TransferRestoreFailure.resumePending,
      );
    }
    await live.close();
    var success = false;
    Directory? staging;
    try {
      staging = Directory(
        p.join(
          supportDir.path,
          'tasima_hazirlik_${_now().microsecondsSinceEpoch}',
        ),
      )..createSync(recursive: true);

      // 1. Paket: başlık + etiketler + sha256 → hazırlık dizini.
      final StagedTransfer staged;
      try {
        staged = await TransferFormat.stage(
          package: package,
          code: code,
          stagingDir: staging,
          maxDbSchema: appDbSchema,
        );
      } on TransferFormatException catch (e) {
        throw TransferRestoreException(
          TransferRestoreFailure.packageRejected,
          packageFailure: e.failure,
        );
      }

      // 2. İçerik doğrulaması (paket anahtarıyla), kalıcı yere yazmadan.
      final keys = await _validateStaged(staged, staging);

      // 3. Mevcut veri: DOLU ve okunabilirse DUR.
      await _refuseIfLocalDataFull();

      // 4. Kalıcı işaret + yerleştirme.
      final yanaName = _chooseYanaName();
      _writeStagedManifest(staged);
      final marker = <String, dynamic>{
        'state': 'placing',
        'staging': staging.path,
        'yana': yanaName,
        'createdAt': _now().toUtc().toIso8601String(),
      };
      _writeAtomic(_marker, utf8.encode(jsonEncode(marker)));
      final result = await _place(staged, keys, yanaName, marker);
      success = true;
      return result;
    } finally {
      if (!success) {
        // Hiçbir şey yerleşmedi (ya da yerleşme sürdürülebilir işaretle kaldı).
        if (!_marker.existsSync()) {
          _deleteDir(staging);
          await live.reopen();
        }
      }
    }
  }

  // ── doğrulama ────────────────────────────────────────────────────────

  Future<TransferKeys> _validateStaged(
    StagedTransfer staged,
    Directory staging,
  ) async {
    const reject = TransferRestoreException(
      TransferRestoreFailure.packageRejected,
      packageFailure: TransferFailure.manifestInvalid,
    );
    var hasMain = false;
    final boxNames = <String>[];
    for (final e in staged.entries) {
      if (e.name == mainDbName) {
        hasMain = true;
      } else if (e.name == brainDbName || e.name == TransferKeys.entryName) {
        // tanınan
      } else if (e.name.endsWith('.hive') && e.name.length > 5) {
        boxNames.add(e.name.substring(0, e.name.length - 5));
      } else {
        throw reject; // tanınmayan giriş: sessizce yerleştirilmez
      }
    }
    if (!hasMain || !staged.has(TransferKeys.entryName)) {
      throw const TransferRestoreException(TransferRestoreFailure.keysInvalid);
    }
    final TransferKeys keys;
    try {
      keys = TransferKeys.parse(
        staged.fileOf(TransferKeys.entryName).readAsBytesSync(),
      );
    } on TransferKeysException {
      throw const TransferRestoreException(TransferRestoreFailure.keysInvalid);
    }
    try {
      final version = TransferDatabase.inspect(
        staged.fileOf(mainDbName),
        keys.activeDbKey,
      );
      if (version > appDbSchema) {
        throw const TransferRestoreException(
          TransferRestoreFailure.packageRejected,
          packageFailure: TransferFailure.newerFormat,
        );
      }
      if (staged.has(brainDbName)) {
        final brain = TransferDatabase.inspect(
          staged.fileOf(brainDbName),
          keys.activeDbKey,
        );
        if (brain > brainDbSchema) {
          throw const TransferRestoreException(
            TransferRestoreFailure.packageRejected,
            packageFailure: TransferFailure.newerFormat,
          );
        }
      }
    } on TransferDatabaseException {
      throw const TransferRestoreException(
        TransferRestoreFailure.databaseInvalid,
      );
    }
    if (boxNames.isNotEmpty) {
      // Açmak dosyayı sıkıştırabilir: kopyada çalış.
      final check = Directory(p.join(staging.path, '_hive_check'))
        ..createSync();
      for (final name in boxNames) {
        staged.fileOf('$name.hive').copySync(p.join(check.path, '$name.hive'));
      }
      try {
        await hiveValidator.validate(check, boxNames, keys.hiveKeyBytes);
      } on TransferRestoreException {
        rethrow;
      } catch (_) {
        throw const TransferRestoreException(
          TransferRestoreFailure.hiveInvalid,
        );
      } finally {
        _deleteDir(check);
      }
    }
    return keys;
  }

  Future<String?> _currentLocalDbKey() async {
    try {
      final id = await keyStore.read(TransferKeys.activeIdName);
      if (id == null) return null;
      return await keyStore.read('${TransferKeys.dbKeyPrefix}$id');
    } catch (_) {
      return null;
    }
  }

  Future<void> _refuseIfLocalDataFull() async {
    final key = await _currentLocalDbKey();
    for (final name in [mainDbName, brainDbName]) {
      final state = TransferDatabase.classify(
        File(p.join(documentsDir.path, name)),
        key,
      );
      if (state == TransferDbState.readableFull) {
        throw const TransferRestoreException(
          TransferRestoreFailure.alreadyHasData,
        );
      }
    }
  }

  // ── yerleştirme (yeniden çalıştırılabilir) ───────────────────────────

  Future<TransferRestoreResult> _place(
    StagedTransfer staged,
    TransferKeys keys,
    String yanaName,
    Map<String, dynamic> marker,
  ) async {
    final yanaDocuments = Directory(p.join(documentsDir.path, yanaName));
    final yanaSupport = Directory(p.join(supportDir.path, yanaName));
    final moved = <String>[];

    try {
      // a. Mevcut dosyaları yana al (paketle aynı olanlar zaten yerleşmiş).
      final expected = {for (final e in staged.entries) e.name: e.sha256};
      for (final name in [mainDbName, brainDbName]) {
        for (final suffix in ['', '-wal', '-shm']) {
          _setAside(
            File(p.join(documentsDir.path, '$name$suffix')),
            yanaDocuments,
            keep:
                suffix == '' &&
                _sameSha(File(p.join(documentsDir.path, name)), expected[name]),
            moved: moved,
          );
        }
      }
      for (final entity in supportDir.listSync(followLinks: false)) {
        if (entity is! File) continue;
        final base = p.basename(entity.path);
        final isHive =
            base.endsWith('.hive') ||
            base.endsWith('.hivec') ||
            base.endsWith('.lock');
        if (!isHive) continue;
        _setAside(
          entity,
          yanaSupport,
          keep: base.endsWith('.hive') && _sameSha(entity, expected[base]),
          moved: moved,
        );
      }

      // b. Paket dosyalarını yerleştir: .tmp + atomik yeniden adlandırma.
      for (final entry in staged.entries) {
        if (entry.name == TransferKeys.entryName) continue;
        final destDir = entry.name.endsWith('.hive')
            ? supportDir
            : documentsDir;
        final target = File(p.join(destDir.path, entry.name));
        if (_sameSha(target, entry.sha256)) continue;
        final tmp = File('${target.path}.tmp');
        if (tmp.existsSync()) tmp.deleteSync();
        staged.fileOf(entry.name).copySync(tmp.path);
        if (!_sameSha(tmp, entry.sha256)) {
          tmp.deleteSync();
          throw const TransferRestoreException(
            TransferRestoreFailure.placementFailed,
          );
        }
        tmp.renameSync(target.path);
      }

      // c. Anahtarlar EN SON: önce eski/üretilmiş olanı yedek adla sakla.
      final stamp = yanaName.substring('lifeos_yana_'.length);
      for (final name in keys.values.keys) {
        final old = await keyStore.read(name);
        if (old != null && old != keys.values[name]) {
          final backup = 'lifeos_yana_${stamp}_$name';
          if (await keyStore.read(backup) == null) {
            await keyStore.write(backup, old);
          }
        }
      }
      final ordered = [
        ...keys.values.keys.where(
          (n) => n.startsWith(TransferKeys.dbKeyPrefix),
        ),
        TransferKeys.activeIdName,
        TransferKeys.hiveKeyName,
      ];
      for (final name in ordered) {
        await keyStore.write(name, keys.values[name]!);
      }
      _afterKeysWritten();
    } on TransferRestoreException {
      rethrow;
    } catch (_) {
      // İşaret ve hazırlık dizini KALIR: sürdürülebilir.
      throw const TransferRestoreException(
        TransferRestoreFailure.placementFailed,
      );
    }

    // d. Bitti: işaret ve (düz keys.json içeren) hazırlık dizini silinir.
    _deleteDir(Directory(marker['staging'] as String));
    if (_marker.existsSync()) _marker.deleteSync();
    return TransferRestoreResult(
      setAside: List.unmodifiable(moved),
      yanaDocuments: yanaDocuments.existsSync() ? yanaDocuments : null,
      yanaSupport: yanaSupport.existsSync() ? yanaSupport : null,
    );
  }

  /// Dosyayı SİLMEDEN [yana] dizinine taşır. [keep] doğruysa dokunmaz.
  void _setAside(
    File file,
    Directory yana, {
    required bool keep,
    required List<String> moved,
  }) {
    if (keep || !file.existsSync()) return;
    yana.createSync(recursive: true);
    var target = File(p.join(yana.path, p.basename(file.path)));
    var n = 1;
    while (target.existsSync()) {
      target = File('${p.join(yana.path, p.basename(file.path))}.${n++}');
    }
    file.renameSync(target.path);
    moved.add(p.basename(file.path));
  }

  String _chooseYanaName() {
    final d = _now().toUtc();
    final date =
        '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
    var name = 'lifeos_yana_$date';
    var n = 2;
    while (Directory(p.join(documentsDir.path, name)).existsSync() ||
        Directory(p.join(supportDir.path, name)).existsSync()) {
      name = 'lifeos_yana_${date}_${n++}';
    }
    return name;
  }

  // ── hazırlık dizini (sürdürme için) ─────────────────────────────────

  void _writeStagedManifest(StagedTransfer staged) {
    final json = jsonEncode({
      'header': utf8.decode(staged.header.toBytes()),
      'files': staged.entries.map((e) => e.toJson()).toList(),
    });
    _writeAtomic(
      File(p.join(staged.stagingDir.path, _manifestName)),
      utf8.encode(json),
    );
  }

  StagedTransfer _readStagedFromDisk(Directory staging) {
    final file = File(p.join(staging.path, _manifestName));
    if (!staging.existsSync() || !file.existsSync()) {
      throw const TransferRestoreException(
        TransferRestoreFailure.placementFailed,
      );
    }
    final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final header = TransferHeader.parse(
      Uint8List.fromList(utf8.encode(json['header'] as String)),
    );
    final entries = <TransferEntryInfo>[
      for (final raw in json['files'] as List)
        TransferEntryInfo(
          name: (raw as Map<String, dynamic>)['name'] as String,
          size: raw['size'] as int,
          sha256: raw['sha256'] as String,
        ),
    ];
    final staged = StagedTransfer(
      header: header,
      entries: entries,
      stagingDir: staging,
    );
    for (final e in entries) {
      if (!TransferFormat.isSafeName(e.name) ||
          !_sameSha(staged.fileOf(e.name), e.sha256)) {
        throw const TransferRestoreException(
          TransferRestoreFailure.placementFailed,
        );
      }
    }
    return staged;
  }

  // ── yardımcılar ──────────────────────────────────────────────────────

  static bool _sameSha(File file, String? sha) {
    if (sha == null || !file.existsSync()) return false;
    final out = _Collect();
    final input = digest.sha256.startChunkedConversion(out);
    final raf = file.openSync();
    try {
      while (true) {
        final block = raf.readSync(64 * 1024);
        if (block.isEmpty) break;
        input.add(block);
      }
    } finally {
      raf.closeSync();
    }
    input.close();
    return out.value.toString() == sha;
  }

  static void _writeAtomic(File target, List<int> bytes) {
    final tmp = File('${target.path}.tmp');
    tmp.writeAsBytesSync(bytes, flush: true);
    tmp.renameSync(target.path);
  }

  static void _deleteDir(Directory? dir) {
    try {
      if (dir != null && dir.existsSync()) dir.deleteSync(recursive: true);
    } catch (_) {}
  }
}

final class _Collect implements Sink<digest.Digest> {
  late digest.Digest value;
  @override
  void add(digest.Digest data) => value = data;
  @override
  void close() {}
}
