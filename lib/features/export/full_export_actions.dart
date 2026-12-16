import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/transfer/transfer_runtime.dart';
import 'package:lifeos/features/brain/data/brain_export_filter.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/finance/data/finance_export_owner_scope.dart';

/// YENİ-59 dilim 2 · Okunabilir tam dışa aktarımın ekran yüzeyi (testte sahte).
///
/// Dosya yalnız GEÇİCİ dizine yazılır ve kalıcı tutulmaz: paylaşım bitince
/// (başarı, iptal ya da hata) ya da ekran kapanınca silinir.
abstract interface class FullExportActions {
  /// ZIP'i üretir, geçici dizine yazar. [readme] kullanıcı dilindeki metindir.
  Future<File> create({required String readme});

  /// Sistem paylaşım sayfasını açar; dönüşte (başarı/iptal/hata) dosyayı siler.
  Future<void> shareAndCleanup(File file, {Rect? origin});

  /// Geçici çıktıyı siler (ekran kapanırken).
  Future<void> discard();
}

class RealFullExportActions implements FullExportActions {
  RealFullExportActions({
    required this.buildZip,
    Future<Directory> Function()? tempDir,
    Future<void> Function(File file, Rect? origin)? shareFile,
    DateTime Function()? clock,
  }) : _tempDir = tempDir ?? getTemporaryDirectory,
       _shareFile = shareFile ?? _systemShare,
       _clock = clock ?? DateTime.now;

  /// Üretimde `FullExportService.buildZip`; [readme] ile çağrılır.
  final Future<Uint8List> Function(String readme) buildZip;
  final Future<Directory> Function() _tempDir;
  final Future<void> Function(File file, Rect? origin) _shareFile;
  final DateTime Function() _clock;

  static const String outputDirName = 'lifeos_okunabilir_cikti';

  static Future<void> _systemShare(File file, Rect? origin) async {
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)], sharePositionOrigin: origin),
    );
  }

  Future<Directory> _outputDir() async =>
      Directory(p.join((await _tempDir()).path, outputDirName));

  @override
  Future<File> create({required String readme}) async {
    await discard();
    final dir = await _outputDir();
    await dir.create(recursive: true);
    try {
      final bytes = await buildZip(readme);
      final d = _clock();
      final stamp =
          '${d.year.toString().padLeft(4, '0')}-'
          '${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}';
      final file = File(p.join(dir.path, 'lifeos-veri-$stamp.zip'));
      await file.writeAsBytes(bytes, flush: true);
      return file;
    } catch (_) {
      await discard();
      rethrow;
    }
  }

  @override
  Future<void> shareAndCleanup(File file, {Rect? origin}) async {
    try {
      await _shareFile(file, origin);
    } finally {
      await discard();
    }
  }

  @override
  Future<void> discard() async {
    try {
      final dir = await _outputDir();
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (_) {
      // Geçici dizin; bir sonraki dışa aktarımda yeniden denenir.
    }
  }
}

final fullExportActionsProvider = Provider<FullExportActions>((ref) {
  final container = ref.container;
  return RealFullExportActions(
    buildZip: (readme) async {
      final brain = container.read(brainPersistenceOwnerProvider)?.database;
      final appVersion = await TransferRuntime.resolveAppVersion();
      return FullExportService(
        databases: {
          'app_database': container.read(appDatabaseProvider),
          'brain_database': ?brain,
        },
        appVersion: appVersion,
        readmeText: readme,
        financeScope: FinanceExportOwnerScope.capture,
        brainCellIds: visibleBrainCellIds,
      ).buildZip();
    },
  );
});
