import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:flutter/services.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_exclusion.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _BackupPaths extends PathProviderPlatform {
  _BackupPaths(this.documents);

  String? documents;
  int documentCalls = 0;
  Object? failure;

  @override
  Future<String?> getApplicationDocumentsPath() async {
    documentCalls++;
    if (failure != null) throw failure!;
    return documents;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late Directory documents;
  late PathProviderPlatform previousPaths;
  late _BackupPaths paths;
  final cipher = HiveAesCipher(List<int>.generate(32, (i) => i + 1));

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_r49_export_');
    documents = await Directory('${fixture.path}/documents').create();
    previousPaths = PathProviderPlatform.instance;
    paths = _BackupPaths(documents.path);
    PathProviderPlatform.instance = paths;
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting('${fixture.path}/hive', cipher: cipher);
    ScopeService.setCurrentUserId('r49-fixture');
    HiveService.debugBackupExportDirectory = null;
    HiveService.debugBackupOperatingSystem = null;
    HiveService.debugBackupHomeDirectory = '${fixture.path}/fake-home';
    await Directory(HiveService.debugBackupHomeDirectory!).create();
    await HiveService.writeTracker('r49-t', {
      'id': 'r49-t',
      'name': 'Şeker 🌙',
      'unit': 'puan',
    });
    await HiveService.writeTrackerEntry('r49-e', {
      'id': 'r49-e',
      'trackerId': 'r49-t',
      'value': 51,
    });
    await HiveService.writeTrackerPlan('r49-p', {
      'id': 'r49-p',
      'trackerId': 'r49-t',
      'target': 120,
    });
    await HiveService.writeBox('journal_entries', [
      {'id': 'r49-j', 'date': '2026-09-08', 'content': 'Günlük 🌙'},
    ]);
    await HiveService.writeTombstoneRaw({
      'id': 'r49-deleted',
      'entityType': 'entry',
      'deletedAtEpochMs': 1788825600000,
      'deviceId': 'fixture-device',
    });
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    HiveService.debugBackupExportDirectory = null;
    HiveService.debugBackupOperatingSystem = null;
    HiveService.debugBackupHomeDirectory = null;
    PathProviderPlatform.instance = previousPaths;
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    await fixture.delete(recursive: true);
  });

  for (final os in ['ios', 'android']) {
    test(
      '$os resolves mobile documents and writes the real partial JSON',
      () async {
        HiveService.debugBackupOperatingSystem = os;
        final before = (await HiveService.exportBackupMap())['data'];
        final path = await HiveService.exportBackupToFile();
        expect(paths.documentCalls, 1);
        expect(
          HiveService.debugBackupExportDirectory,
          isNull,
          reason: 'an output-directory override would bypass the mobile branch',
        );
        expect(path, startsWith('${documents.path}/lifeos_backups/'));
        final file = File(path);
        expect(await file.exists(), isTrue);
        final decoded = jsonDecode(await file.readAsString()) as Map;
        final data = decoded['data'] as Map;
        expect(data.keys.toSet(), {
          'categories',
          'entries',
          'plans',
          'journal',
          'tombstones',
        });
        expect(data, before);
        expect((data['categories'] as List).single['name'], 'Şeker 🌙');
        expect((data['entries'] as List).single['value'], 51);
        expect((data['plans'] as List).single['target'], 120);
        expect((data['journal'] as List).single['content'], 'Günlük 🌙');
        expect(
          (data['tombstones'] as List).single['deletedAtEpochMs'],
          1788825600000,
        );
        expect(
          (await HiveService.exportBackupMap())['data'],
          before,
          reason: 'export must not change the source records',
        );
        expect(await File('$path.partial').exists(), isFalse);
        expect((await file.parent.list().toList()).length, 1);
        // A fresh File handle checks actual disk readback, not a writer return.
        expect(jsonDecode(await File(path).readAsString()), decoded);
      },
    );

    test('$os concurrent exports retain separate readable files', () async {
      HiveService.debugBackupOperatingSystem = os;
      final exported = await Future.wait([
        HiveService.exportBackupToFile(),
        HiveService.exportBackupToFile(),
      ]);
      expect(exported.toSet().length, 2);
      expect(
        File(exported[0]).parent.path,
        isNot(File(exported[1]).parent.path),
      );
      final firstBytes = await File(exported[0]).readAsBytes();
      for (final path in exported) {
        final data =
            (jsonDecode(await File(path).readAsString()) as Map)['data'];
        expect((data as Map)['entries'], hasLength(1));
      }
      await HiveService.exportBackupToFile();
      expect(await File(exported[0]).readAsBytes(), firstBytes);
    });

    test('$os missing directory fails without creating a final file', () async {
      HiveService.debugBackupOperatingSystem = os;
      paths.documents = null;
      await expectLater(
        HiveService.exportBackupToFile(),
        throwsA(isA<MissingPlatformDirectoryException>()),
      );
      expect(paths.documentCalls, 1);
      expect(await documents.list().toList(), isEmpty);
    });

    test('$os path-provider failure propagates without an export', () async {
      HiveService.debugBackupOperatingSystem = os;
      final failure = StateError('fixture-path-failed');
      paths.failure = failure;
      await expectLater(
        HiveService.exportBackupToFile(),
        throwsA(same(failure)),
      );
      expect(paths.documentCalls, 1);
      expect(await documents.list().toList(), isEmpty);
    });

    test('$os blocked destination is preserved and error propagates', () async {
      HiveService.debugBackupOperatingSystem = os;
      final blocker = File('${documents.path}/lifeos_backups');
      await blocker.writeAsString('do-not-replace');
      await expectLater(
        HiveService.exportBackupToFile(),
        throwsA(isA<FileSystemException>()),
      );
      expect(await blocker.readAsString(), 'do-not-replace');
    });
  }

  test(
    'debug directory keeps precedence and direct filename behavior',
    () async {
      HiveService.debugBackupOperatingSystem = 'ios';
      HiveService.debugBackupExportDirectory = documents.path;
      final path = await HiveService.exportBackupToFile();
      expect(File(path).parent.path, documents.path);
      expect(
        path.split('/').last,
        matches(r'^lifeos_backup_\d{8}_\d{6}\.json$'),
      );
      expect(paths.documentCalls, 0);
    },
  );

  for (final target in ['Documents', 'Downloads', 'home']) {
    test('macOS still selects $target inside an isolated home', () async {
      HiveService.debugBackupOperatingSystem = 'macos';
      final home = HiveService.debugBackupHomeDirectory!;
      if (target != 'home') await Directory('$home/$target').create();
      if (target == 'Documents') await Directory('$home/Downloads').create();
      final path = await HiveService.exportBackupToFile();
      expect(File(path).parent.path, target == 'home' ? home : '$home/$target');
      expect(paths.documentCalls, 0);
    });
  }

  test('macOS empty home remains unsupported without mobile lookup', () async {
    HiveService.debugBackupOperatingSystem = 'macos';
    HiveService.debugBackupHomeDirectory = '';
    await expectLater(HiveService.exportBackupToFile(), throwsStateError);
    expect(paths.documentCalls, 0);
  });

  for (final os in ['linux', 'windows']) {
    test('$os remains unsupported without mobile path lookup', () async {
      HiveService.debugBackupOperatingSystem = os;
      await expectLater(HiveService.exportBackupToFile(), throwsStateError);
      expect(paths.documentCalls, 0);
      expect(await documents.list().toList(), isEmpty);
    });
  }

  // LIFE-142: the export flags its folder on iOS only, and a refusing bridge
  // never costs the user their export.
  group('device-backup exclusion (LIFE-142)', () {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    late List<MethodCall> calls;
    late List<int> filesAtCall;
    Object? Function()? answer;

    setUp(() {
      calls = [];
      filesAtCall = [];
      answer = () => true;
      messenger.setMockMethodCallHandler(BackupExclusion.debugChannel, (
        call,
      ) async {
        calls.add(call);
        // Snapshot at call time: is anything already written into the folder?
        final dir = Directory((call.arguments as Map)['path'] as String);
        filesAtCall.add(
          dir.existsSync()
              ? dir.listSync(recursive: true).whereType<File>().length
              : -1,
        );
        return answer!();
      });
    });
    tearDown(() {
      messenger.setMockMethodCallHandler(BackupExclusion.debugChannel, null);
    });

    test('ios export marks lifeos_backups before writing into it', () async {
      HiveService.debugBackupOperatingSystem = 'ios';
      final path = await HiveService.exportBackupToFile();
      expect(calls.map((c) => c.method), ['exclude']);
      expect(calls.single.arguments, {
        'path': '${documents.path}/lifeos_backups',
      });
      // The folder existed and was still EMPTY when it was flagged: the flag
      // comes before any plain file is written into it.
      expect(filesAtCall, [0]);
      expect(File(path).existsSync(), isTrue);
    });

    test('android export does not touch the iOS bridge', () async {
      HiveService.debugBackupOperatingSystem = 'android';
      final path = await HiveService.exportBackupToFile();
      expect(calls, isEmpty);
      expect(File(path).existsSync(), isTrue);
    });

    test('ios: a refusing bridge still lets the export succeed', () async {
      HiveService.debugBackupOperatingSystem = 'ios';
      answer = () => throw PlatformException(code: 'exclude_failed');
      final path = await HiveService.exportBackupToFile();
      expect(File(path).existsSync(), isTrue);
    });
  });
}
