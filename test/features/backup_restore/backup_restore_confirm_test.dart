import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/core/error/app_failure_message.dart';
import 'package:lifeos/core/storage/backup_models.dart';
import 'package:lifeos/core/storage/legacy_backup_cleanup.dart';
import 'package:lifeos/features/backup_restore/backup_restore_screen.dart';
import 'package:lifeos/features/backup_restore/presentation/backup_restore_provider.dart';
import 'package:lifeos/features/transfer/presentation/legacy_backup_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

// What the person sees after pressing "Restore backup": the confirm dialog,
// and then either the success note or a failure note with no raw cause.
// The controller is a fake that only records the call; no file or box is used.
const _raw = 'RAW_RESTORE_BOOM_5521';

class _NoLegacyFiles implements LegacyBackupGateway {
  const _NoLegacyFiles();
  @override
  Future<LegacyBackupSummary> scan() async => LegacyBackupSummary.none;
  @override
  Future<void> deleteWithConsent(LegacyBackupDeletionConsent consent) async {}
}

class _FakeController extends BackupRestoreController {
  _FakeController(this.failWith);
  final AppFailure? failWith;
  int restores = 0;

  @override
  BackupRestoreState build() => const BackupRestoreState(
    isBusy: false,
    mode: RestoreMode.replace,
    preview: BackupPreview(
      schemaVersion: 4,
      exportedAt: '2026-12-01T10:00:00Z',
      appVersion: null,
      platform: null,
      deviceId: null,
      categoriesCount: 1,
      entriesCount: 2,
      plansCount: 0,
      journalCount: 0,
      invalidCount: 0,
    ),
    importPath: null,
    importJson: null,
    lastExportPath: null,
    lastExportAtEpochMs: null,
    error: null,
  );

  @override
  Future<void> restore() async {
    restores++;
    state = AsyncValue.data(state.requireValue.copyWith(error: failWith));
  }
}

void main() {
  Future<_FakeController> open(
    WidgetTester tester,
    AppFailure? failWith,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final fake = _FakeController(failWith);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          legacyBackupGatewayProvider.overrideWithValue(const _NoLegacyFiles()),
          backupRestoreControllerProvider.overrideWith(() => fake),
        ],
        child: MaterialApp(
          theme: buildAppTheme(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const BackupRestoreScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return fake;
  }

  Future<AppLocalizations> press(WidgetTester tester) async {
    final l10n = AppLocalizations.of(
      tester.element(find.byType(BackupRestoreScreen)),
    )!;
    final button = find.widgetWithText(FilledButton, l10n.backupRestoreButton);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    return l10n;
  }

  testWidgets('cancel in the dialog restores nothing and shows no note', (
    tester,
  ) async {
    final fake = await open(tester, null);
    final l10n = await press(tester);
    expect(find.text(l10n.backupRestoreDialogTitle), findsOneWidget);

    await tester.tap(find.text(l10n.backupCancel));
    await tester.pumpAndSettle();

    expect(fake.restores, 0);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a restore that works says so', (tester) async {
    final fake = await open(tester, null);
    final l10n = await press(tester);

    await tester.tap(find.text(l10n.backupRestoreConfirm));
    await tester.pumpAndSettle();

    expect(fake.restores, 1);
    expect(find.text(l10n.backupRestoreCompleted), findsOneWidget);
  });

  testWidgets('a restore that fails shows a failure note, never the raw cause '
      'and never "completed"', (tester) async {
    final fake = await open(tester, const StorageFailure(cause: _raw));
    final l10n = await press(tester);

    await tester.tap(find.text(l10n.backupRestoreConfirm));
    await tester.pumpAndSettle();

    expect(fake.restores, 1);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.text(
          appFailureMessage(l10n, const StorageFailure(cause: _raw)).toString(),
        ),
      ),
      findsOneWidget,
    );
    expect(find.text(l10n.backupRestoreCompleted), findsNothing);
    expect(find.textContaining(_raw), findsNothing);
  });
}
