// LIFE-P1-05k-D: senkron yedekleri ekranı (sentetik hesap, geçici şifreli Hive).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/resync_backup_restore.dart';
import 'package:lifeos/core/sync/sync_resync.dart';
import 'package:lifeos/features/settings/sync_backups_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/app_messenger.dart';

const _rawRestoreError = 'RAW_RESTORE_BOOM_7731_internal';

Widget _appWithRestore(
  Future<ResyncRestoreResult> Function(ResyncBackupRun) r,
) => MaterialApp(
  locale: const Locale('tr'),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: SyncBackupsScreen(restore: r),
);

Widget _appWithMessenger(
  Future<ResyncRestoreResult> Function(ResyncBackupRun) r,
) => MaterialApp(
  builder: (_, child) => AppMessenger(child: child!),
  locale: const Locale('tr'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: SyncBackupsScreen(restore: r),
);

Widget _app() => const MaterialApp(
  locale: Locale('tr'),
  localizationsDelegates: [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: SyncBackupsScreen(),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  final cipher = HiveAesCipher(List<int>.generate(32, (i) => i + 1));

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_05kd_ui_');
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting('${fixture.path}/hive', cipher: cipher);
    ScopeService.setCurrentUserId('05kd-ui-account');
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    await fixture.delete(recursive: true);
  });

  testWidgets('yedek yokken boş durum metni', (t) async {
    await t.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(_app());
    await t.pump();
    expect(find.textContaining('Henüz yedek yok'), findsOneWidget);
  });

  testWidgets('yedek varken kayıt etiketi ve geri yükleme düğmesi', (t) async {
    await t.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.runAsync(
      () => HiveService.updateScopedMeta({
        kResyncBackupMetaKey: {
          'run-1': {
            'at': 1700000000000,
            'records': {
              'tr1': {
                'kind': 'tracker',
                'record': {
                  'id': 'tr1',
                  'title': 'Su içme',
                  'valueType': 'number',
                  'createdAtEpochMs': 1,
                  'updatedAtEpochMs': 5,
                },
              },
            },
          },
        },
      }),
    );
    await t.pumpWidget(_app());
    await t.pump();
    expect(find.text('Su içme'), findsOneWidget);
    final button = find.byKey(const Key('syncBackupRestore_run-1'));
    expect(button, findsOneWidget);
  });

  testWidgets(
    'geri yükleme hatası: ana iletide ham metin yok, Ayrıntı\'da var',
    (t) async {
      await t.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.runAsync(
        () => HiveService.updateScopedMeta({
          kResyncBackupMetaKey: {
            'run-1': {
              'at': 1700000000000,
              'records': {
                'tr1': {
                  'kind': 'tracker',
                  'record': {
                    'id': 'tr1',
                    'title': 'Su içme',
                    'valueType': 'number',
                    'createdAtEpochMs': 1,
                    'updatedAtEpochMs': 5,
                  },
                },
              },
            },
          },
        }),
      );
      await t.pumpWidget(
        _appWithRestore((_) async => throw StateError(_rawRestoreError)),
      );
      await t.pump();
      await t.tap(find.byKey(const Key('syncBackupRestore_run-1')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('syncBackupRestoreConfirm')));
      await t.pumpAndSettle();
      expect(find.textContaining(_rawRestoreError), findsNothing);
      expect(find.byType(SnackBar), findsOneWidget);
      await t.tap(find.text('Ayrıntı'));
      await t.pumpAndSettle();
      expect(find.textContaining(_rawRestoreError), findsOneWidget);
    },
  );

  testWidgets('geri yükleme: onay diyaloğu çıkar, iptalde yazılmaz', (t) async {
    await t.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.runAsync(
      () => HiveService.updateScopedMeta({
        kResyncBackupMetaKey: {
          'run-1': {
            'at': 1700000000000,
            'records': {
              'tr1': {
                'kind': 'tracker',
                'record': {
                  'id': 'tr1',
                  'title': 'Su içme',
                  'valueType': 'number',
                  'createdAtEpochMs': 1,
                  'updatedAtEpochMs': 5,
                },
              },
            },
          },
        },
      }),
    );
    await t.pumpWidget(_app());
    await t.pump();
    await t.tap(find.byKey(const Key('syncBackupRestore_run-1')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('syncBackupRestoreConfirm')), findsOneWidget);
    // İptal: hiçbir şey yazılmaz (yazma yolu servis testlerinde kanıtlı).
    await t.tap(find.text('İptal'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('syncBackupRestoreConfirm')), findsNothing);
    expect(HiveService.readTracker('tr1'), isNull);
  });

  for (final secondFails in [false, true]) {
    testWidgets('a restore that failed, then '
        '${secondFails ? 'failed again' : 'done'}: one message, the newest', (
      t,
    ) async {
      await t.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.runAsync(
        () => HiveService.updateScopedMeta({
          kResyncBackupMetaKey: {
            'run-1': {
              'at': 1700000000000,
              'records': {
                'tr1': {
                  'kind': 'tracker',
                  'record': {'id': 'tr1', 'title': 'Su içme'},
                },
              },
            },
          },
        }),
      );
      var calls = 0;
      await t.pumpWidget(
        _appWithMessenger((_) async {
          if (++calls == 1 || secondFails) throw StateError('synthetic');
          return const ResyncRestoreResult(restored: 1, skipped: 0);
        }),
      );
      await t.pump();
      Future<void> restore() async {
        await t.tap(find.byKey(const Key('syncBackupRestore_run-1')));
        await t.pumpAndSettle();
        await t.tap(find.byKey(const Key('syncBackupRestoreConfirm')));
        await t.pumpAndSettle();
      }

      await restore();
      expect(find.byType(SnackBar), findsOneWidget);
      final l = AppLocalizations.of(t.element(find.byType(SnackBar)))!;
      final restored = find.text(l.syncBackupsRestored(1, 0));
      await restore();
      expect(restored, secondFails ? findsNothing : findsOneWidget);
      await t.tap(find.byKey(const Key('stayingSnackBarClose')));
      await t.pumpAndSettle();
      await t.pump(const Duration(seconds: 10));
      await t.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing, reason: 'nothing returns');
    });
  }
}
