import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/storage/backup_exclusion.dart';

// LIFE-142: the plain backup folder is flagged "not in the device backup" on
// iOS only, never deleted, never followed through a link, and a refusal never
// throws into the user's export.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late Directory root;
  late Directory documents;
  late List<MethodCall> calls;
  Object? Function(MethodCall call)? handler;

  setUp(() {
    root = Directory.systemTemp.createTempSync('lifeos_excl_');
    documents = Directory('${root.path}/documents')..createSync();
    calls = [];
    handler = (call) => true;
    messenger.setMockMethodCallHandler(BackupExclusion.debugChannel, (
      call,
    ) async {
      calls.add(call);
      return handler!(call);
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(BackupExclusion.debugChannel, null);
    root.deleteSync(recursive: true);
  });

  Directory backups() =>
      Directory('${documents.path}/lifeos_backups')..createSync();

  test('iOS: existing folder gets the flag, files stay untouched', () async {
    final dir = backups();
    final old = File('${dir.path}/old/lifeos_backup_20260101_000000.json')
      ..createSync(recursive: true)
      ..writeAsStringSync('{"plain":true}');
    expect(
      await BackupExclusion.applyTo(documents, operatingSystem: 'ios'),
      isTrue,
    );
    expect(calls, hasLength(1));
    expect(calls.single.method, 'exclude');
    expect(calls.single.arguments, {'path': dir.path});
    // Flag only: the old plain file is neither deleted nor changed.
    expect(old.readAsStringSync(), '{"plain":true}');
  });

  test('iOS: readable database files of older versions get the flag too, the '
      'encrypted one does not, a link is refused', () async {
    for (final name in [
      'lifeos_drift.sqlite',
      'lifeos_drift.sqlite-wal',
      'lifeos_drift.sqlite.backup',
      'lifeos_encrypted.sqlite',
    ]) {
      File('${documents.path}/$name').writeAsStringSync(name);
    }
    expect(
      await BackupExclusion.applyTo(documents, operatingSystem: 'ios'),
      isTrue,
    );
    expect(
      {for (final c in calls) (c.arguments as Map)['path']},
      {
        '${documents.path}/lifeos_drift.sqlite',
        '${documents.path}/lifeos_drift.sqlite-wal',
        '${documents.path}/lifeos_drift.sqlite.backup',
      },
    );
    calls.clear();
    final copy = File('${documents.path}/lifeos_drift.sqlite.backup')
      ..deleteSync();
    Link(copy.path).createSync('${documents.path}/lifeos_encrypted.sqlite');
    expect(
      await BackupExclusion.applyTo(documents, operatingSystem: 'ios'),
      isFalse,
    );
    expect(calls, hasLength(2));
  });

  test('iOS: all app data is marked on every call; a refusal is reported and '
      'never thrown; Android is not asked', () async {
    for (var start = 0; start < 2; start++) {
      expect(
        await BackupExclusion.applyToAppData(operatingSystem: 'ios'),
        isTrue,
      );
    }
    expect(
      [for (final c in calls) c.method],
      ['excludeAppData', 'excludeAppData'],
    );
    handler = (_) => throw PlatformException(code: 'exclude_failed');
    expect(
      await BackupExclusion.applyToAppData(operatingSystem: 'ios'),
      isFalse,
    );
    calls.clear();
    expect(
      await BackupExclusion.applyToAppData(operatingSystem: 'android'),
      isTrue,
    );
    expect(calls, isEmpty);
  });

  test('Android: nothing to do, channel never called', () async {
    backups();
    expect(
      await BackupExclusion.applyTo(documents, operatingSystem: 'android'),
      isTrue,
    );
    expect(calls, isEmpty);
    expect(
      await BackupExclusion.isApplied(documents, operatingSystem: 'android'),
      isNull,
    );
  });

  test('iOS: no folder yet → no call, nothing created', () async {
    expect(
      await BackupExclusion.applyTo(documents, operatingSystem: 'ios'),
      isTrue,
    );
    expect(calls, isEmpty);
    expect(Directory('${documents.path}/lifeos_backups').existsSync(), isFalse);
  });

  test(
    'iOS: a link in place of the folder is never flagged or followed',
    () async {
      final elsewhere = Directory('${root.path}/elsewhere')..createSync();
      Link('${documents.path}/lifeos_backups').createSync(elsewhere.path);
      expect(
        await BackupExclusion.applyTo(documents, operatingSystem: 'ios'),
        isFalse,
      );
      expect(calls, isEmpty);
    },
  );

  test(
    'iOS: a file in place of the folder is refused without a call',
    () async {
      File('${documents.path}/lifeos_backups').writeAsStringSync('x');
      expect(
        await BackupExclusion.applyTo(documents, operatingSystem: 'ios'),
        isFalse,
      );
      expect(calls, isEmpty);
    },
  );

  test(
    'iOS refusal or missing bridge returns false and never throws',
    () async {
      backups();
      handler = (call) =>
          throw PlatformException(code: 'exclude_failed', message: null);
      expect(
        await BackupExclusion.applyTo(documents, operatingSystem: 'ios'),
        isFalse,
      );
      handler = (call) => throw MissingPluginException();
      expect(
        await BackupExclusion.applyTo(documents, operatingSystem: 'ios'),
        isFalse,
      );
      // Any other failure is contained too: the export must never fail on it.
      handler = (call) => throw StateError('unexpected');
      expect(
        await BackupExclusion.applyTo(documents, operatingSystem: 'ios'),
        isFalse,
      );
      handler = (call) => false;
      expect(
        await BackupExclusion.applyTo(documents, operatingSystem: 'ios'),
        isFalse,
      );
    },
  );

  test('iOS read-back asks the bridge about the same folder', () async {
    final dir = backups();
    handler = (call) => true;
    expect(
      await BackupExclusion.isApplied(documents, operatingSystem: 'ios'),
      isTrue,
    );
    expect(calls.single.method, 'isExcluded');
    expect(calls.single.arguments, {'path': dir.path});
  });
}
