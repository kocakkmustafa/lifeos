import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/diagnostics/diagnostics_bundle.dart';
import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/features/diagnostics/presentation/diagnostics_provider.dart';

const _marker = 'DIAG_RAW_PROBE_LIFE177F_secret-path-42';

class _RawBoom implements Exception {
  @override
  String toString() => _marker;
}

ProviderContainer _container({
  required Future<DiagnosticsBundle> Function() builder,
  required String? Function() path,
}) {
  final container = ProviderContainer(
    overrides: [
      diagnosticsBundleBuilderProvider.overrideWithValue(builder),
      diagnosticsExportPathProvider.overrideWithValue(path),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  late Directory tmp;

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('diag_state_');
    addTearDown(() => tmp.deleteSync(recursive: true));
  });

  test(
    'success writes to the injected directory and keeps state clean',
    () async {
      final target = '${tmp.path}/bundle.json';
      final container = _container(
        builder: () async => const DiagnosticsBundle({
          'healthLogs': {'count': 1},
          'conflictAudits': {'count': 0},
        }),
        path: () => target,
      );

      final result = await container
          .read(diagnosticsProvider.notifier)
          .exportBundle();

      expect(result, target);
      expect(File(target).existsSync(), isTrue);
      final state = container.read(diagnosticsProvider);
      expect(state.isBusy, isFalse);
      expect(state.lastPath, target);
      expect(state.error, isNull);
    },
  );

  test(
    'builder failure: state carries AppFailure, raw text is not in state',
    () async {
      final boom = _RawBoom();
      final container = _container(
        builder: () async => throw boom,
        path: () => '${tmp.path}/never.json',
      );

      final result = await container
          .read(diagnosticsProvider.notifier)
          .exportBundle();

      expect(result, isNull);
      final state = container.read(diagnosticsProvider);
      expect(state.isBusy, isFalse);
      expect(state.lastPath, isNull);
      final failure = state.error;
      expect(failure, isA<AppFailure>());
      // Raw cause is kept as an object for "details" only; no string copy.
      expect(failure!.cause, same(boom));
      expect(failure.toString(), isNot(contains(_marker)));
      expect(failure.runtimeType.toString(), isNot(contains(_marker)));
      expect(File('${tmp.path}/never.json').existsSync(), isFalse);
    },
  );

  test(
    'unsupported export path: validation failure without raw text',
    () async {
      final container = _container(
        builder: () async => const DiagnosticsBundle({}),
        path: () => null,
      );

      final result = await container
          .read(diagnosticsProvider.notifier)
          .exportBundle();

      expect(result, isNull);
      final state = container.read(diagnosticsProvider);
      expect(state.error, isA<ValidationFailure>());
      expect(state.isBusy, isFalse);
    },
  );

  test('write failure (missing directory) maps to AppFailure', () async {
    final container = _container(
      builder: () async => const DiagnosticsBundle({}),
      path: () => '${tmp.path}/missing_dir/bundle.json',
    );

    await container.read(diagnosticsProvider.notifier).exportBundle();

    final failure = container.read(diagnosticsProvider).error;
    expect(failure, isA<AppFailure>());
    expect(failure.toString(), isNot(contains('missing_dir')));
  });
}
