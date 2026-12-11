import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/core/error/app_failure_from.dart';
import 'package:lifeos/core/storage/backup_models.dart';
import 'package:lifeos/features/backup_restore/backup_restore_screen.dart';
import 'package:lifeos/features/backup_restore/presentation/backup_restore_provider.dart';
import 'package:lifeos/features/health/data/models/routine_model.dart';
import 'package:lifeos/features/health/data/repositories/routine_management_repository.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/health/presentation/widgets/health_detail_parts.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/features/health/widgets/health_connect_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';

// LIFE-177d: provider states carry the mapper failure, never the raw text.
const _raw = 'RAW_BOOM_4417_internal_path';

class _ThrowingHealth extends HealthPlatformServiceStub {
  @override
  Future<bool> isAvailable() async => throw StateError(_raw);
}

class _ThrowingRoutineRepo extends RoutineManagementRepository {
  @override
  List<RoutineModel> load() => throw StateError(_raw);
}

class _FailedBackup extends BackupRestoreController {
  @override
  BackupRestoreState build() => const BackupRestoreState(
    isBusy: false,
    mode: RestoreMode.replace,
    preview: null,
    importPath: null,
    importJson: null,
    lastExportPath: null,
    lastExportAtEpochMs: null,
    error: UnknownFailure(cause: _raw),
  );
}

Widget _app(Widget child, {List<Override> overrides = const []}) =>
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: child),
      ),
    );

AppLocalizations get _en => lookupAppLocalizations(const Locale('en'));

Future<void> _detailsShowRaw(WidgetTester tester) async {
  expect(find.textContaining(_raw), findsNothing);
  expect(find.textContaining(_en.appFailureUnknownWhat), findsOneWidget);
  await tester.tap(find.text(_en.appFailureDetailsLabel));
  await tester.pump();
  expect(find.textContaining(_raw), findsOneWidget);
}

void main() {
  test(
    'health sync: exception -> failure in state, no raw string in error',
    () async {
      final n = HealthSyncNotifier(
        _ThrowingHealth(),
        healthConsented: () => true,
      );
      expect(await n.connect(), isFalse);
      expect(n.state.error, isNot(contains(_raw)));
      expect(n.state.failure, isNotNull);
      expect(n.state.failure!.detail, contains(_raw));
    },
  );

  test('routine management: exception -> failure in state, no raw', () {
    final n = RoutineManagementNotifier(_ThrowingRoutineRepo());
    expect(n.state.error, isA<AppFailure>());
    expect(n.state.error.toString(), isNot(contains(_raw)));
    expect(n.state.error!.detail, contains(_raw));
  });

  test('appFailureFrom keeps raw only in cause', () {
    final f = appFailureFrom(StateError(_raw));
    expect(f.toString(), isNot(contains(_raw)));
    expect(f.detail, contains(_raw));
  });

  testWidgets('backup restore screen: mapped text, raw behind Details', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        const BackupRestoreScreen(),
        overrides: [
          backupRestoreControllerProvider.overrideWith(_FailedBackup.new),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();
    await _detailsShowRaw(tester);
  });

  testWidgets('health sync card: failed connect shows mapped text + Details', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const HealthConnectCard(),
        overrides: [
          healthSyncProvider.overrideWith(
            (ref) => HealthSyncNotifier(
              _ThrowingHealth(),
              healthConsented: () => true,
            ),
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    await tester.pump();
    await _detailsShowRaw(tester);
  });

  testWidgets('health program scaffold: failure -> Details shows raw', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const HealthProgramScaffold(
          title: 't',
          currentRoute: '/health/routines/manage',
          isLoading: false,
          error: UnknownFailure(cause: _raw),
          emptyMessage: 'empty',
          rows: [],
        ),
      ),
    );
    await tester.pump();
    await _detailsShowRaw(tester);
  });
}
