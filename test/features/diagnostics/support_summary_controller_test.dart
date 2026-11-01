import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/support_summary_provider.dart';
import 'package:lifeos/core/diagnostics/support_summary.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';

const _marker = 'SYNTHETIC_EMAIL_NOTE_TOKEN_PATH_PRIVATE_67a2';
final _time = DateTime.utc(2026, 10, 20, 9, 30);

class _Source implements SupportSummaryMetadataSource {
  int reads = 0;
  bool fail = false;
  @override
  SupportSummaryFields read() {
    reads++;
    if (fail) throw StateError(_marker);
    return SupportSummaryFields.fromMetadata(
      appMeta: {
        'appVersion': '1.6.1',
        'buildNumber': '27',
        'schemaVersion': 9,
        'note': _marker,
      },
      scopedMeta: {
        'syncEnabled': true,
        'syncStatus': 'success',
        'lastSyncError': _marker,
      },
    );
  }
}

ProviderContainer _container({
  required _Source source,
  required SupportSummaryClipboardWriter copy,
}) => ProviderContainer(
  overrides: [
    supportSummaryMetadataSourceProvider.overrideWithValue(source),
    supportSummaryClockProvider.overrideWithValue(() => _time),
    supportSummaryOsFamilyProvider.overrideWithValue(SupportOsFamily.ios),
    supportSummaryClipboardWriterProvider.overrideWithValue(copy),
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'real production controller has no automatic read/copy; copies exact preview',
    () async {
      final source = _Source();
      final copied = <String>[];
      final container = _container(
        source: source,
        copy: (text) async {
          copied.add(text);
        },
      );
      addTearDown(container.dispose);
      final controller = container.read(supportSummaryProvider.notifier);
      expect(source.reads, 0);
      expect(copied, isEmpty);
      expect(await controller.copyPreview(), isNull);
      expect(source.reads, 0);
      expect(controller.generatePreview(), isTrue);
      expect(source.reads, 1);
      expect(copied, isEmpty);
      final preview = container.read(supportSummaryProvider).preview!.toJson();
      expect(preview, isNot(contains(_marker)));
      expect(await controller.copyPreview(), isTrue);
      expect(copied, [preview]);
      expect(
        source.reads,
        1,
        reason: 'Copy must not rebuild from a different metadata snapshot.',
      );
    },
  );

  test(
    'metadata exception clears stale preview and never reaches clipboard',
    () async {
      final source = _Source();
      final copied = <String>[];
      final container = _container(
        source: source,
        copy: (text) async {
          copied.add(text);
        },
      );
      addTearDown(container.dispose);
      final controller = container.read(supportSummaryProvider.notifier);
      expect(controller.generatePreview(), isTrue);
      source.fail = true;
      expect(controller.generatePreview(), isFalse);
      final state = container.read(supportSummaryProvider);
      expect(state.preview, isNull);
      expect(state.generationFailed, isTrue);
      expect(await controller.copyPreview(), isNull);
      expect(copied, isEmpty);
    },
  );

  test(
    'clipboard failure is a boolean outcome, never a raw exception',
    () async {
      final container = _container(
        source: _Source(),
        copy: (_) async {
          throw StateError(_marker);
        },
      );
      addTearDown(container.dispose);
      final controller = container.read(supportSummaryProvider.notifier);
      expect(controller.generatePreview(), isTrue);
      expect(await controller.copyPreview(), isFalse);
      final state = container.read(supportSummaryProvider);
      expect(state.isCopying, isFalse);
      expect(state.preview!.toJson(), isNot(contains(_marker)));
    },
  );

  test(
    'pending copy prevents duplicate writes and preview replacement',
    () async {
      final completion = Completer<void>();
      var copies = 0;
      final container = _container(
        source: _Source(),
        copy: (_) {
          copies++;
          return completion.future;
        },
      );
      addTearDown(container.dispose);
      final controller = container.read(supportSummaryProvider.notifier);
      controller.generatePreview();
      final pending = controller.copyPreview();
      expect(container.read(supportSummaryProvider).isCopying, isTrue);
      expect(controller.generatePreview(), isFalse);
      expect(await controller.copyPreview(), isNull);
      expect(copies, 1);
      completion.complete();
      expect(await pending, isTrue);
    },
  );

  test('disposing during copy does not write state after disposal', () async {
    final completion = Completer<void>();
    final container = _container(
      source: _Source(),
      copy: (_) => completion.future,
    );
    final controller = container.read(supportSummaryProvider.notifier);
    controller.generatePreview();
    final pending = controller.copyPreview();
    container.dispose();
    completion.complete();
    expect(await pending, isNull);
  });

  test(
    'actual Hive adapter + production provider ignore synthetic sensitive metadata',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'lifeos_support_summary_',
      );
      ProviderContainer? container;
      try {
        ScopeService.setCurrentUserId(null);
        await HiveService.initForTesting(directory.path);
        await HiveService.writeAppMeta({
          'appVersion': '1.6.1',
          'buildNumber': 27,
          'schemaVersion': 9,
          'deviceId': _marker,
          'userProfile': {'email': _marker, 'note': _marker},
          'token': _marker,
          'lastSelfCheckSummary': _marker,
          'path': '/$_marker',
          'scopes': {
            'guest': {
              'syncEnabled': true,
              'syncStatus': 'error',
              'lastSyncError': _marker,
              'lastSyncAtEpochMs': _marker,
              'logs': [_marker],
              'accountId': _marker,
            },
          },
        });
        final copied = <String>[];
        container = ProviderContainer(
          overrides: [
            // Metadata source and controller are the actual production defaults.
            supportSummaryClockProvider.overrideWithValue(() => _time),
            supportSummaryOsFamilyProvider.overrideWithValue(
              SupportOsFamily.android,
            ),
            supportSummaryClipboardWriterProvider.overrideWithValue((
              text,
            ) async {
              copied.add(text);
            }),
          ],
        );
        final controller = container.read(supportSummaryProvider.notifier);
        expect(controller.generatePreview(), isTrue);
        final preview = container
            .read(supportSummaryProvider)
            .preview!
            .toJson();
        expect(copied, isEmpty);
        expect(preview, isNot(contains(_marker)));
        expect(jsonDecode(preview), {
          'app_version': '1.6.1',
          'build_number': '27',
          'os_family': 'android',
          'generated_at_utc': '2026-10-20T09:30:00.000Z',
          'schema_version': 9,
          'sync_status': 'error',
          'sync_error_code': 'sync_error',
        });
        expect(await controller.copyPreview(), isTrue);
        expect(copied, [preview]);
        expect(
          HiveService.readScopedMeta()['lastSyncError'],
          _marker,
          reason: 'Generating/copying must not mutate source metadata.',
        );
      } finally {
        container?.dispose();
        ScopeService.setCurrentUserId(null);
        await Hive.deleteFromDisk();
        if (directory.existsSync()) await directory.delete(recursive: true);
      }
    },
  );
}
