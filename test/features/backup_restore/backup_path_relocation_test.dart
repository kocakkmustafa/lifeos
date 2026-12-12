import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/backup_restore/presentation/backup_restore_provider.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

// R70: all account records, export files, moved directories, and link targets
// are synthetic and remain below this test's own system-temp fixture.
class _PathGate {
  final entered = Completer<void>();
  final release = Completer<void>();

  void unblock() {
    if (!release.isCompleted) release.complete();
  }
}

class _RelocationPaths extends PathProviderPlatform {
  _RelocationPaths(this.documents);

  String documents;
  int documentCalls = 0;
  _PathGate? _nextGate;
  final _gates = <_PathGate>[];

  _PathGate holdNextLookup() {
    final gate = _PathGate();
    _nextGate = gate;
    _gates.add(gate);
    return gate;
  }

  void releaseAll() {
    for (final gate in _gates) {
      gate.unblock();
    }
  }

  @override
  Future<String?> getApplicationDocumentsPath() async {
    documentCalls++;
    final result = documents;
    final gate = _nextGate;
    _nextGate = null;
    if (gate != null) {
      gate.entered.complete();
      await gate.release.future;
    }
    return result;
  }
}

class _RelocatedExport {
  const _RelocatedExport({
    required this.oldPath,
    required this.currentPath,
    required this.json,
    required this.metadata,
  });

  final String oldPath;
  final String currentPath;
  final String json;
  final Map<String, dynamic> metadata;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late Directory documents;
  late PathProviderPlatform previousPaths;
  late _RelocationPaths paths;
  late ProviderContainer container;
  final cipher = HiveAesCipher(List<int>.generate(32, (i) => i + 1));

  BackupRestoreController controller() =>
      container.read(backupRestoreControllerProvider.notifier);

  BackupRestoreState state() =>
      container.read(backupRestoreControllerProvider).requireValue;

  Future<BackupRestoreState> readyState() async {
    final ready = Completer<BackupRestoreState>();
    final subscription = container.listen<AsyncValue<BackupRestoreState>>(
      backupRestoreControllerProvider,
      (_, next) {
        if (ready.isCompleted) return;
        if (next.hasError) {
          ready.completeError(next.error!, next.stackTrace);
          return;
        }
        final value = next.asData?.value;
        if (value != null && !value.isBusy) ready.complete(value);
      },
      fireImmediately: true,
    );
    try {
      return await ready.future.timeout(const Duration(seconds: 5));
    } finally {
      subscription.close();
    }
  }

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_r70_relocation_');
    documents = await Directory(p.join(fixture.path, 'DocumentsA')).create();
    previousPaths = PathProviderPlatform.instance;
    paths = _RelocationPaths(documents.path);
    PathProviderPlatform.instance = paths;
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting(
      p.join(fixture.path, 'hive'),
      cipher: cipher,
    );
    ScopeService.setCurrentUserId('r70-owner-a');
    HiveService.debugBackupExportDirectory = null;
    HiveService.debugBackupOperatingSystem = 'ios';
    HiveService.debugBackupHomeDirectory = p.join(
      fixture.path,
      'external-home',
    );
    await Directory(HiveService.debugBackupHomeDirectory!).create();
    await HiveService.writeTracker('r70-category', {
      'id': 'r70-category',
      'name': 'R70 synthetic category',
      'unit': 'points',
    });
    await HiveService.writeTrackerEntry('r70-entry', {
      'id': 'r70-entry',
      'trackerId': 'r70-category',
      'value': 51,
    });
    container = ProviderContainer();
    await readyState();
  });

  tearDown(() async {
    paths.releaseAll();
    container.dispose();
    // The public drain barrier keeps fixture cleanup behind any canceled read.
    await BackupLifecycle.wipe(() async {});
    ScopeService.setCurrentUserId(null);
    HiveService.debugBackupExportDirectory = null;
    HiveService.debugBackupOperatingSystem = null;
    HiveService.debugBackupHomeDirectory = null;
    EncryptedBoxOpener.debugCipherProvider = null;
    PathProviderPlatform.instance = previousPaths;
    await Hive.close();
    await fixture.delete(recursive: true);
  });

  // LIFE-142 PR3: the plain-file writer is gone from production. Old files
  // from earlier releases still exist on devices, so the fixture writes the
  // exact managed layout itself and records it as history, as the old export
  // did. `file` overrides the destination (macOS / explicit-user layouts).
  var exportCounter = 0;
  Future<String> writeBackupFixture({File? file}) async {
    exportCounter++;
    final target =
        file ??
        File(
          p.join(
            documents.path,
            'lifeos_backups',
            'export_r70fixture$exportCounter',
            'lifeos_backup_20260908_101112.json',
          ),
        );
    await target.parent.create(recursive: true);
    await target.writeAsString(await HiveService.exportBackupJson());
    await HiveService.updateScopedMeta({
      'lastBackupPath': target.path,
      'lastBackupAtEpochMs': DateTime.utc(
        2026,
        9,
        8,
        10,
        11,
        12,
      ).millisecondsSinceEpoch,
    });
    return target.path;
  }

  Future<_RelocatedExport> relocateExport({String os = 'ios'}) async {
    HiveService.debugBackupOperatingSystem = os;
    final oldPath = await writeBackupFixture();
    final metadata = HiveService.readScopedMeta();
    expect(metadata['lastBackupPath'], oldPath);
    expect(metadata['lastBackupAtEpochMs'], isA<int>());
    expect(
      p.isWithin(p.join(documents.path, 'lifeos_backups'), oldPath),
      isTrue,
    );
    final json = await File(oldPath).readAsString();
    expect(json, contains('r70-entry'));
    final relative = p.relative(oldPath, from: documents.path);
    container.dispose();
    container = ProviderContainer();
    documents = await documents.rename(p.join(fixture.path, 'DocumentsB'));
    paths.documents = documents.path;
    final currentPath = p.join(documents.path, relative);
    expect(await File(oldPath).exists(), isFalse);
    expect(await File(currentPath).readAsString(), json);
    expect(HiveService.readScopedMeta(), metadata);
    return _RelocatedExport(
      oldPath: oldPath,
      currentPath: currentPath,
      json: json,
      metadata: metadata,
    );
  }

  void expectNoCachedBackup({required bool isBusy}) {
    final current = state();
    expect(current.lastExportPath, isNull);
    expect(current.lastExportAtEpochMs, isNull);
    expect(current.importPath, isNull);
    expect(current.importJson, isNull);
    expect(current.preview, isNull);
    expect(current.isBusy, isBusy);
  }

  Future<void> expectLookupStarted(
    _PathGate gate,
    Future<void> previewing,
  ) async {
    final lookupStarted = await Future.any<bool>([
      gate.entered.future.then((_) => true),
      previewing.then((_) => false),
    ]).timeout(const Duration(seconds: 5));
    expect(
      lookupStarted,
      isTrue,
      reason: 'the recorded old path must resolve through current Documents',
    );
  }

  for (final os in ['ios', 'android']) {
    test('$os relocated export displays the current exact file path', () async {
      final exported = await relocateExport(os: os);

      final reopened = await readyState();

      // RED 1: build currently returns the absolute path below DocumentsA.
      expect(reopened.lastExportPath, exported.currentPath);
      expect(
        reopened.lastExportAtEpochMs,
        exported.metadata['lastBackupAtEpochMs'],
      );
      expect(reopened.error, isNull);
      expect(
        await File(reopened.lastExportPath!).readAsString(),
        exported.json,
      );
      expect(HiveService.readScopedMeta(), exported.metadata);
      expect(HiveService.readTrackerEntries().single['value'], 51);
    });

    test('$os relocated export previews the persisted old exact path', () async {
      final exported = await relocateExport(os: os);
      await readyState();

      await controller().loadPreviewFromPath(exported.oldPath);

      // RED 2 is independent of RED 1: the old path is given directly, without
      // asserting or substituting the newly displayed lastExportPath first.
      final previewed = state();
      expect(previewed.error, isNull);
      expect(previewed.preview, isNotNull);
      expect(previewed.importPath, exported.currentPath);
      expect(previewed.importJson, exported.json);
      expect(HiveService.readScopedMeta(), exported.metadata);
      expect(await File(exported.currentPath).readAsString(), exported.json);
      expect(HiveService.readTrackerEntries().single['value'], 51);
    });
  }

  test(
    'an explicit external import remains unchanged after relocation',
    () async {
      final exported = await relocateExport();
      final external = File(p.join(fixture.path, 'explicit-user-copy.json'));
      await external.writeAsString(exported.json);
      await readyState();
      final lookupsBeforeImport = paths.documentCalls;

      await controller().loadPreviewFromPath(external.path);

      expect(state().error, isNull);
      expect(state().preview, isNotNull);
      expect(state().importPath, external.path);
      expect(state().importJson, exported.json);
      expect(paths.documentCalls, lookupsBeforeImport);
      expect(await external.readAsString(), exported.json);
      expect(HiveService.readScopedMeta(), exported.metadata);
    },
  );

  test('macOS history and preview keep their external absolute path', () async {
    HiveService.debugBackupOperatingSystem = 'macos';
    final path = await writeBackupFixture(
      file: File(
        p.join(
          HiveService.debugBackupHomeDirectory!,
          'lifeos_backup_20260908_101112.json',
        ),
      ),
    );
    final json = await File(path).readAsString();
    final metadata = HiveService.readScopedMeta();
    expect(p.isWithin(HiveService.debugBackupHomeDirectory!, path), isTrue);
    container.dispose();
    container = ProviderContainer();
    documents = await documents.rename(p.join(fixture.path, 'DocumentsB'));
    paths.documents = documents.path;

    final reopened = await readyState();
    await controller().loadPreviewFromPath(path);

    expect(reopened.lastExportPath, path);
    expect(state().error, isNull);
    expect(state().importPath, path);
    expect(state().importJson, json);
    expect(paths.documentCalls, 0);
    expect(HiveService.readScopedMeta(), metadata);
    expect(await File(path).readAsString(), json);
  });

  test(
    'missing exact child never recovers another export by basename',
    () async {
      final exported = await relocateExport();
      final kept = await File(
        exported.currentPath,
      ).rename(p.join(fixture.path, 'removed-exact-copy.json'));
      final decoy = File(
        p.join(
          documents.path,
          'lifeos_backups',
          'export_unrelated',
          p.basename(exported.currentPath),
        ),
      );
      await decoy.parent.create();
      await decoy.writeAsString(exported.json);

      final reopened = await readyState();
      await controller().loadPreviewFromPath(exported.oldPath);

      expect(reopened.lastExportPath, exported.oldPath);
      expect(state().error, isNotNull);
      expect(state().preview, isNull);
      expect(state().importJson, isNull);
      expect(HiveService.readScopedMeta(), exported.metadata);
      expect(await kept.readAsString(), exported.json);
      expect(await decoy.readAsString(), exported.json);
    },
  );

  test(
    'an unrelated pasted absolute path never borrows managed history',
    () async {
      final exported = await relocateExport();
      await readyState();
      final unrelated = p.join(
        fixture.path,
        'unrelated-source',
        p.basename(exported.oldPath),
      );
      expect(await File(unrelated).exists(), isFalse);

      await controller().loadPreviewFromPath(unrelated);

      expect(state().error, isNotNull);
      expect(state().preview, isNull);
      expect(state().importJson, isNull);
      expect(await File(exported.currentPath).readAsString(), exported.json);
      expect(HiveService.readScopedMeta(), exported.metadata);
    },
  );

  for (final malformed in [
    'traversal',
    'double slash',
    'extra child',
    'repeated root',
    'filename',
  ]) {
    test(
      '$malformed history is never normalized into a managed export',
      () async {
        final exported = await relocateExport();
        final child = p.basename(p.dirname(exported.oldPath));
        final invalidPath = switch (malformed) {
          'traversal' => exported.oldPath.replaceFirst(
            '/$child/',
            '/$child/../$child/',
          ),
          'double slash' => exported.oldPath.replaceFirst(
            '/lifeos_backups/',
            '//lifeos_backups/',
          ),
          'extra child' => exported.oldPath.replaceFirst(
            '/$child/',
            '/$child/nested/',
          ),
          'repeated root' => exported.oldPath.replaceFirst(
            '/lifeos_backups/',
            '/lifeos_backups/lifeos_backups/',
          ),
          _ => '${exported.oldPath}.extra',
        };
        await HiveService.updateScopedMeta({'lastBackupPath': invalidPath});
        final metadata = HiveService.readScopedMeta();
        final callsBefore = paths.documentCalls;

        final reopened = await readyState();
        await controller().loadPreviewFromPath(invalidPath);

        expect(reopened.lastExportPath, invalidPath);
        expect(state().preview, isNull);
        expect(state().error, isNotNull);
        expect(paths.documentCalls, callsBefore);
        expect(HiveService.readScopedMeta(), metadata);
        expect(await File(exported.currentPath).readAsString(), exported.json);
      },
    );
  }

  test(
    'initial history lookup cannot republish after scope A to B to A',
    () async {
      final exported = await relocateExport();
      final gate = paths.holdNextLookup();
      controller();
      try {
        await gate.entered.future.timeout(const Duration(seconds: 5));
        expect(state().isBusy, isTrue);
        ScopeService.setCurrentUserId('r70-owner-b');
        ScopeService.setCurrentUserId('r70-owner-a');
        expectNoCachedBackup(isBusy: false);
        gate.unblock();
        // The canceled Documents continuation and its finally block are
        // microtasks; drain them before this next event-loop turn.
        await Future<void>.delayed(Duration.zero);
        expectNoCachedBackup(isBusy: false);
        expect(await File(exported.currentPath).readAsString(), exported.json);
        expect(HiveService.readScopedMeta(), exported.metadata);
      } finally {
        gate.unblock();
      }
    },
  );

  test(
    'disposed initial history lookup retains its wipe drain until complete',
    () async {
      final exported = await relocateExport();
      final gate = paths.holdNextLookup();
      controller();
      Future<void>? wiping;
      var physicalActionStarted = false;
      try {
        await gate.entered.future.timeout(const Duration(seconds: 5));
        container.dispose();
        container = ProviderContainer();
        wiping = BackupLifecycle.wipe(() async {
          physicalActionStarted = true;
        });
        await Future<void>.delayed(Duration.zero);
        expect(physicalActionStarted, isFalse);
        gate.unblock();
        await wiping;
        expect(physicalActionStarted, isTrue);
        final reopened = await readyState();
        expect(reopened.lastExportPath, exported.currentPath);
        expect(reopened.importJson, isNull);
        expect(HiveService.readScopedMeta(), exported.metadata);
      } finally {
        gate.unblock();
        if (wiping != null) await wiping;
      }
    },
  );

  test('an unchanged container never previews a linked managed file', () async {
    final path = await writeBackupFixture();
    final json = await File(path).readAsString();
    final external = await File(
      path,
    ).rename(p.join(fixture.path, 'external-link-target.json'));
    await Link(path).create(external.path);

    await controller().loadPreviewFromPath(path);

    expect(state().error, isNotNull);
    expect(state().preview, isNull);
    expect(state().importJson, isNull);
    expect(await external.readAsString(), json);
  });

  for (final linkedPart in ['root', 'child', 'file']) {
    test('relocation never follows a managed $linkedPart symlink', () async {
      final exported = await relocateExport();
      final file = File(exported.currentPath);
      final String linkedPath;
      final String movedPath;
      if (linkedPart == 'file') {
        linkedPath = file.path;
        movedPath = p.join(fixture.path, 'outside-managed-file.json');
        await file.rename(movedPath);
      } else {
        final directory = linkedPart == 'root'
            ? file.parent.parent
            : file.parent;
        linkedPath = directory.path;
        movedPath = p.join(fixture.path, 'outside-managed-$linkedPart');
        await directory.rename(movedPath);
      }
      await Link(linkedPath).create(movedPath);
      final externalFile = File(
        linkedPart == 'file'
            ? movedPath
            : linkedPart == 'root'
            ? p.join(
                movedPath,
                p.basename(file.parent.path),
                p.basename(file.path),
              )
            : p.join(movedPath, p.basename(file.path)),
      );
      expect(await externalFile.readAsString(), exported.json);

      final reopened = await readyState();
      await controller().loadPreviewFromPath(exported.oldPath);

      expect(reopened.lastExportPath, exported.oldPath);
      expect(state().error, isNotNull);
      expect(state().preview, isNull);
      expect(state().importJson, isNull);
      expect(await externalFile.readAsString(), exported.json);
      expect(HiveService.readScopedMeta(), exported.metadata);
    });
  }

  test(
    'a relocating preview cannot publish after a synchronous scope change',
    () async {
      final exported = await relocateExport();
      await readyState();
      final gate = paths.holdNextLookup();
      final previewing = controller().loadPreviewFromPath(exported.oldPath);
      try {
        await expectLookupStarted(gate, previewing);

        ScopeService.setCurrentUserId('r70-owner-b');
        expectNoCachedBackup(isBusy: false);
        gate.unblock();
        await previewing;

        expectNoCachedBackup(isBusy: false);
        expect(HiveService.readScopedMeta(), isEmpty);
        expect(await File(exported.currentPath).readAsString(), exported.json);
      } finally {
        gate.unblock();
        await previewing;
      }
    },
  );

  test(
    'disposing a relocating preview does not release its drain early',
    () async {
      final exported = await relocateExport();
      await readyState();
      final gate = paths.holdNextLookup();
      final previewing = controller().loadPreviewFromPath(exported.oldPath);
      Future<void>? wiping;
      var physicalActionStarted = false;
      try {
        await expectLookupStarted(gate, previewing);

        container.dispose();
        container = ProviderContainer();
        wiping = BackupLifecycle.wipe(() async {
          physicalActionStarted = true;
        });
        await Future<void>.delayed(Duration.zero);
        expect(physicalActionStarted, isFalse);
        gate.unblock();
        await previewing;
        await wiping;

        expect(physicalActionStarted, isTrue);
        final reopened = await readyState();
        expect(reopened.importJson, isNull);
        expect(reopened.preview, isNull);
        expect(await File(exported.currentPath).readAsString(), exported.json);
      } finally {
        gate.unblock();
        await previewing;
        if (wiping != null) await wiping;
      }
    },
  );

  test(
    'wipe drains a relocating preview before deleting managed bytes',
    () async {
      final exported = await relocateExport();
      await readyState();
      final external = File(p.join(fixture.path, 'explicit-copy-kept.json'));
      await external.writeAsString(exported.json);
      final gate = paths.holdNextLookup();
      final previewing = controller().loadPreviewFromPath(exported.oldPath);
      Future<void>? wiping;
      var physicalActionStarted = false;
      try {
        await expectLookupStarted(gate, previewing);

        wiping = BackupLifecycle.wipe(() async {
          physicalActionStarted = true;
          await BackupLifecycle.deleteManagedFiles(documentsDir: documents);
          await HiveService.writeScopedMeta({});
        });
        expectNoCachedBackup(isBusy: true);
        await Future<void>.delayed(Duration.zero);
        expect(physicalActionStarted, isFalse);
        expect(await File(exported.currentPath).exists(), isTrue);
        gate.unblock();
        await previewing;
        await wiping;

        expect(physicalActionStarted, isTrue);
        expectNoCachedBackup(isBusy: false);
        expect(await File(exported.currentPath).exists(), isFalse);
        expect(HiveService.readScopedMeta(), isEmpty);
        expect(await external.readAsString(), exported.json);
      } finally {
        gate.unblock();
        await previewing;
        if (wiping != null) await wiping;
      }
    },
  );
}
