import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/storage/legacy_backup_cleanup.dart';
import 'package:lifeos/core/transfer/transfer_export_service.dart';
import 'package:lifeos/core/transfer/transfer_format.dart';
import 'package:lifeos/core/transfer/transfer_restore_service.dart';
import 'package:lifeos/features/transfer/presentation/legacy_backup_card.dart';
import 'package:lifeos/features/transfer/presentation/transfer_export_screen.dart';
import 'package:lifeos/features/transfer/presentation/transfer_restore_view.dart';
import 'package:lifeos/features/transfer/transfer_actions.dart';
import 'package:lifeos/features/transfer/transfer_problem.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'transfer_test_support.dart';

class _NoLegacy implements LegacyBackupGateway {
  @override
  Future<LegacyBackupSummary> scan() async => LegacyBackupSummary.none;
  @override
  Future<void> deleteWithConsent(LegacyBackupDeletionConsent consent) async {}
}

final _noLegacy = legacyBackupGatewayProvider.overrideWithValue(_NoLegacy());

class _CachePath extends PathProviderPlatform {
  _CachePath(this.cache);
  final Directory cache;
  @override
  Future<String?> getTemporaryPath() async => cache.path;
}

void main() {
  const code = 'TC1-ABCD-EFGH-JKMN-PQRS-TVWX-YZ01-2345-6789';
  final package = TransferPackage(
    file: File('/tmp/lifeos-tasima-test.lxt'),
    code: code,
  );

  group('Telefon değiştiriyorum · dışa aktarma ekranı', () {
    testWidgets('başarı: kod ve paylaş düğmesi; paylaşım dosyayı verir', (
      tester,
    ) async {
      final actions = FakeTransferActions(package: package);
      await tester.pumpWidget(
        transferHost(
          const TransferExportScreen(),
          actions: actions,
          overrides: [_noLegacy],
        ),
      );
      final l10n = AppLocalizations.of(
        tester.element(find.byType(TransferExportScreen)),
      )!;
      // Ekranda ve Ayarlar'da aynı ad.
      expect(find.text(l10n.xferFeatureName), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('transfer-create')));
      await tester.pumpAndSettle();
      expect(actions.created, 1);
      expect(find.byKey(const ValueKey('transfer-code')), findsOneWidget);
      expect(find.text(code), findsOneWidget);
      expect(find.text(l10n.xferExportCodeNote), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('transfer-share')));
      await tester.pumpAndSettle();
      expect(actions.shared, 1);
    });

    testWidgets('ekrandan çıkınca paylaşım için yazılan geçici dosya silinir', (
      tester,
    ) async {
      final actions = FakeTransferActions(package: package);
      await tester.pumpWidget(
        transferHost(
          const TransferExportScreen(),
          actions: actions,
          overrides: [_noLegacy],
        ),
      );
      await tester.tap(find.byKey(const ValueKey('transfer-create')));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox());
      expect(actions.discarded, 1);
    });

    testWidgets(
      'unsupportedFile: dürüst metin + destek yolu; ham hata ekranda yok',
      (tester) async {
        final actions = FakeTransferActions(
          createError: const TransferExportException(
            TransferExportFailure.unsupportedFile,
          ),
        );
        await tester.pumpWidget(
          transferHost(
            const TransferExportScreen(),
            actions: actions,
            overrides: [_noLegacy],
          ),
        );
        final l10n = AppLocalizations.of(
          tester.element(find.byType(TransferExportScreen)),
        )!;
        await tester.tap(find.byKey(const ValueKey('transfer-create')));
        await tester.pumpAndSettle();
        expect(
          find.text(l10n.xferExportErrUnsupported(kTransferSupportEmail)),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('transfer-contact-support')),
          findsOneWidget,
        );
        expect(find.textContaining('TransferExportException'), findsNothing);
        expect(find.textContaining('unsupportedFile'), findsNothing);
        // Kod ve paylaş yok: eksik paket üretilmedi.
        expect(find.byKey(const ValueKey('transfer-code')), findsNothing);
        expect(find.byKey(const ValueKey('transfer-share')), findsNothing);
        // Yeniden denenebilir.
        expect(find.byKey(const ValueKey('transfer-create')), findsOneWidget);
      },
    );

    testWidgets('bilinmeyen hata: ham metin sızmaz, genel dürüst ileti', (
      tester,
    ) async {
      final actions = FakeTransferActions(
        createError: StateError('secret /var/mobile/Containers/path'),
      );
      await tester.pumpWidget(
        transferHost(
          const TransferExportScreen(),
          actions: actions,
          overrides: [_noLegacy],
        ),
      );
      final l10n = AppLocalizations.of(
        tester.element(find.byType(TransferExportScreen)),
      )!;
      await tester.tap(find.byKey(const ValueKey('transfer-create')));
      await tester.pumpAndSettle();
      expect(find.textContaining('secret'), findsNothing);
      expect(find.textContaining('StateError'), findsNothing);
      expect(
        find.text(l10n.xferExportErrOther(kTransferSupportEmail)),
        findsOneWidget,
      );
    });

    testWidgets('paylaşım hatası ham metin göstermez', (tester) async {
      final actions = FakeTransferActions(
        package: package,
        shareError: StateError('share boom /private/var'),
      );
      await tester.pumpWidget(
        transferHost(
          const TransferExportScreen(),
          actions: actions,
          overrides: [_noLegacy],
        ),
      );
      await tester.tap(find.byKey(const ValueKey('transfer-create')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('transfer-share')));
      await tester.pumpAndSettle();
      expect(find.textContaining('boom'), findsNothing);
      expect(find.byKey(const ValueKey('transfer-message')), findsOneWidget);
    });
  });

  group('Eski telefonumdan yedeğim var · geri yükleme görünümü', () {
    TransferRestoreResult ok({List<String> aside = const []}) =>
        TransferRestoreResult(
          setAside: aside,
          yanaDocuments: null,
          yanaSupport: null,
        );

    Future<void> fill(WidgetTester tester, String text) async {
      await tester.tap(find.byKey(const ValueKey('transfer-pick')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('transfer-code-input')),
        text,
      );
      await tester.pump();
    }

    group('L2-021: seçicinin kopyası', () {
      late Directory root;
      late PathProviderPlatform previous;

      setUp(() {
        previous = PathProviderPlatform.instance;
        root = Directory.systemTemp.createTempSync('lifeos_restore_view_');
        PathProviderPlatform.instance = _CachePath(
          Directory('${root.path}/cache')..createSync(),
        );
      });
      tearDown(() {
        PathProviderPlatform.instance = previous;
        root.deleteSync(recursive: true);
      });

      File copy(int n) =>
          File('${root.path}/cache/1b4e28ba-2fa1-31d2-883f-0016d3cca42$n/y.lxt')
            ..createSync(recursive: true)
            ..writeAsStringSync('x');

      Future<void> open(WidgetTester tester, FakeTransferActions actions) =>
          tester.pumpWidget(
            transferHost(const TransferRestoreScreen(), actions: actions),
          );
      Future<void> settle(WidgetTester tester) =>
          tester.pump(const Duration(milliseconds: 50));
      Future<void> start(WidgetTester tester) async {
        await tester.tap(find.byKey(const ValueKey('transfer-restore-start')));
        await settle(tester);
      }

      testWidgets('taşıma bitince silinir', (tester) async {
        final file = copy(1);
        await open(
          tester,
          FakeTransferActions(picked: file, restoreResult: ok()),
        );
        await fill(tester, code);
        expect(file.existsSync(), isTrue);
        await start(tester);
        expect(find.byKey(const ValueKey('transfer-done')), findsOneWidget);
        expect(file.existsSync(), isFalse);
      });

      testWidgets('yanlış kodda kalır (yeniden denenir), ekran kapanınca '
          'silinir', (tester) async {
        final file = copy(1);
        final actions = FakeTransferActions(
          picked: file,
          restoreError: const TransferRestoreException(
            TransferRestoreFailure.packageRejected,
            packageFailure: TransferFailure.wrongCodeOrCorrupted,
          ),
        );
        await open(tester, actions);
        await fill(tester, code);
        await start(tester);
        expect(file.existsSync(), isTrue);
        await start(tester);
        expect(actions.restoreCalls, hasLength(2));
        await tester.pumpWidget(const SizedBox());
        await settle(tester);
        expect(file.existsSync(), isFalse);
      });

      testWidgets('başka dosya seçilince eskisi silinir, aynısı kalır', (
        tester,
      ) async {
        final first = copy(1);
        final second = copy(2);
        final actions = FakeTransferActions(picked: first);
        await open(tester, actions);
        await fill(tester, code);
        await fill(tester, code);
        expect(first.existsSync(), isTrue);
        actions.picked = second;
        await fill(tester, code);
        await settle(tester);
        expect(first.existsSync(), isFalse);
        expect(second.existsSync(), isTrue);
      });

      testWidgets('ekran seçici açıkken kapanırsa silinir', (tester) async {
        final file = copy(1);
        final actions = FakeTransferActions()..pickGate = Completer<File?>();
        await open(tester, actions);
        await tester.tap(find.byKey(const ValueKey('transfer-pick')));
        await tester.pump();
        await tester.pumpWidget(const SizedBox());
        actions.pickGate!.complete(file);
        await settle(tester);
        expect(file.existsSync(), isFalse);
      });

      testWidgets('ekran taşıma sürerken kapanırsa dosya iş bitene dek kalır', (
        tester,
      ) async {
        final file = copy(1);
        final actions = FakeTransferActions(picked: file, restoreResult: ok())
          ..restoreGate = Completer<void>();
        await open(tester, actions);
        await fill(tester, code);
        await start(tester);
        await tester.pumpWidget(const SizedBox());
        await settle(tester);
        expect(file.existsSync(), isTrue);
        actions.restoreGate!.complete();
        await settle(tester);
        expect(file.existsSync(), isFalse);
      });

      for (final (name, error, pending) in [
        (
          'yerleştirme yarıda',
          const TransferRestoreException(
            TransferRestoreFailure.placementFailed,
          ),
          false,
        ),
        ('bilinmeyen hata, işaret kalmış', StateError('x'), true),
      ]) {
        testWidgets('yalnız yeniden açılış kaldıysa silinir: $name', (
          tester,
        ) async {
          final file = copy(1);
          await open(
            tester,
            FakeTransferActions(
              picked: file,
              restoreError: error,
              pendingResume: pending,
            ),
          );
          await fill(tester, code);
          await start(tester);
          expect(
            find.byKey(const ValueKey('transfer-restore-start')),
            findsNothing,
          );
          expect(file.existsSync(), isFalse);
        });
      }

      testWidgets('kullanıcının kendi dosyasına dokunulmaz', (tester) async {
        final own = File('${root.path}/yedek.lxt')..writeAsStringSync('x');
        await open(
          tester,
          FakeTransferActions(picked: own, restoreResult: ok()),
        );
        await fill(tester, code);
        await start(tester);
        await tester.pumpWidget(const SizedBox());
        await settle(tester);
        expect(own.existsSync(), isTrue);
      });
    });

    testWidgets('dosya seçilmeden taşıma düğmesi kapalı', (tester) async {
      final actions = FakeTransferActions();
      await tester.pumpWidget(
        transferHost(const TransferRestoreScreen(), actions: actions),
      );
      final start = tester.widget<FilledButton>(
        find.byKey(const ValueKey('transfer-restore-start')),
      );
      expect(start.onPressed, isNull);
    });

    testWidgets('başarı: yeniden başlatma isteği, başka işlem sunulmaz', (
      tester,
    ) async {
      final actions = FakeTransferActions(
        picked: File('/tmp/yedek.lxt'),
        restoreResult: ok(aside: const ['lifeos_encrypted.sqlite']),
      );
      await tester.pumpWidget(
        transferHost(const TransferRestoreScreen(), actions: actions),
      );
      await fill(tester, code);
      await tester.tap(find.byKey(const ValueKey('transfer-restore-start')));
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(TransferRestoreScreen)),
      )!;
      expect(actions.restoreCalls.single, ('/tmp/yedek.lxt', code));
      expect(find.byKey(const ValueKey('transfer-done')), findsOneWidget);
      expect(find.text(l10n.xferRestoreDoneBody), findsOneWidget);
      // Yana alınan dosya notu (silinmedi).
      expect(find.text(l10n.xferRestoreAsideNote), findsOneWidget);
      expect(
        find.byKey(const ValueKey('transfer-restore-start')),
        findsNothing,
      );
    });

    testWidgets('kod biçimi geçersiz: dürüst ileti, hiçbir şey taşınmaz', (
      tester,
    ) async {
      final actions = FakeTransferActions(
        picked: File('/tmp/yedek.lxt'),
        restoreResult: null, // eylem geçersiz kodda null döner
      );
      await tester.pumpWidget(
        transferHost(const TransferRestoreScreen(), actions: actions),
      );
      await fill(tester, 'abc');
      await tester.tap(find.byKey(const ValueKey('transfer-restore-start')));
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(TransferRestoreScreen)),
      )!;
      expect(find.text(l10n.xferRestoreErrCodeFormat), findsOneWidget);
      expect(find.byKey(const ValueKey('transfer-done')), findsNothing);
    });

    for (final entry in <String, (Object, TransferRestoreProblem)>{
      'yanlış kod': (
        const TransferRestoreException(
          TransferRestoreFailure.packageRejected,
          packageFailure: TransferFailure.wrongCodeOrCorrupted,
        ),
        TransferRestoreProblem.wrongCodeOrFile,
      ),
      'bu telefonda veri var': (
        const TransferRestoreException(TransferRestoreFailure.alreadyHasData),
        TransferRestoreProblem.alreadyHasData,
      ),
      'yeni sürüm': (
        const TransferRestoreException(
          TransferRestoreFailure.packageRejected,
          packageFailure: TransferFailure.newerFormat,
        ),
        TransferRestoreProblem.newerVersion,
      ),
      'bilinmeyen hata': (
        StateError('secret /var/mobile/x'),
        TransferRestoreProblem.other,
      ),
    }.entries) {
      testWidgets('${entry.key}: sınıflı ileti, ham metin yok', (tester) async {
        final actions = FakeTransferActions(
          picked: File('/tmp/yedek.lxt'),
          restoreError: entry.value.$1,
        );
        await tester.pumpWidget(
          transferHost(const TransferRestoreScreen(), actions: actions),
        );
        await fill(tester, code);
        await tester.tap(find.byKey(const ValueKey('transfer-restore-start')));
        await tester.pumpAndSettle();
        final l10n = AppLocalizations.of(
          tester.element(find.byType(TransferRestoreScreen)),
        )!;
        expect(find.text(entry.value.$2.message(l10n)), findsOneWidget);
        expect(find.textContaining('secret'), findsNothing);
        expect(find.textContaining('Exception'), findsNothing);
        expect(find.byKey(const ValueKey('transfer-done')), findsNothing);
      });
    }

    testWidgets('yerleştirme yarıda: yeniden başlat yolu, düğme yok', (
      tester,
    ) async {
      final actions = FakeTransferActions(
        picked: File('/tmp/yedek.lxt'),
        restoreError: const TransferRestoreException(
          TransferRestoreFailure.placementFailed,
        ),
      );
      await tester.pumpWidget(
        transferHost(const TransferRestoreScreen(), actions: actions),
      );
      await fill(tester, code);
      await tester.tap(find.byKey(const ValueKey('transfer-restore-start')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('transfer-restore-start')),
        findsNothing,
      );
    });

    testWidgets('bilinmeyen hata + işaret kalmış: form kilitli, geri yok', (
      tester,
    ) async {
      final actions = FakeTransferActions(
        picked: File('/tmp/yedek.lxt'),
        restoreError: const FileSystemException('disk dolu'),
        pendingResume: true,
      );
      await tester.pumpWidget(
        transferHost(const TransferRestoreScreen(), actions: actions),
      );
      await fill(tester, code);
      await tester.tap(find.byKey(const ValueKey('transfer-restore-start')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('transfer-restore-start')),
        findsNothing,
      );
      expect(find.textContaining('disk dolu'), findsNothing);
    });

    testWidgets(
      'bilinmeyen hata + işaret yok: form açık kalır (yeniden dene)',
      (tester) async {
        final actions = FakeTransferActions(
          picked: File('/tmp/yedek.lxt'),
          restoreError: const FileSystemException('disk dolu'),
        );
        await tester.pumpWidget(
          transferHost(const TransferRestoreScreen(), actions: actions),
        );
        await fill(tester, code);
        await tester.tap(find.byKey(const ValueKey('transfer-restore-start')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('transfer-restore-start')),
          findsOneWidget,
        );
      },
    );
  });

  group('eski düz yedekler · yalnız onayla silinir', () {
    testWidgets('dosya yoksa kart görünmez', (tester) async {
      final actions = FakeTransferActions();
      await tester.pumpWidget(
        transferHost(
          const TransferExportScreen(),
          actions: actions,
          overrides: [_noLegacy],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('legacy-backup-card')), findsNothing);
    });

    Future<_CountingGateway> open(WidgetTester tester) async {
      final gateway = _CountingGateway(
        const LegacyBackupSummary(fileCount: 3, bytes: 1200),
      );
      await tester.pumpWidget(
        transferHost(
          const Scaffold(body: LegacyBackupCard()),
          actions: FakeTransferActions(),
          overrides: [legacyBackupGatewayProvider.overrideWithValue(gateway)],
        ),
      );
      await tester.pumpAndSettle();
      return gateway;
    }

    testWidgets('kart sayıyı ve şifresizliği söyler; kendiliğinden silmez', (
      tester,
    ) async {
      final gateway = await open(tester);
      final l10n = AppLocalizations.of(
        tester.element(find.byType(LegacyBackupCard)),
      )!;
      expect(find.text(l10n.xferLegacyBody(3)), findsOneWidget);
      expect(gateway.deletes, 0);
    });

    testWidgets('"Şimdilik kalsın": silme yok', (tester) async {
      final gateway = await open(tester);
      await tester.tap(find.byKey(const ValueKey('legacy-keep')));
      await tester.pumpAndSettle();
      expect(gateway.deletes, 0);
      expect(find.byKey(const ValueKey('legacy-backup-card')), findsNothing);
    });

    testWidgets('"Sil" → onay penceresi → Vazgeç: silme yok', (tester) async {
      final gateway = await open(tester);
      await tester.tap(find.byKey(const ValueKey('legacy-delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('legacy-confirm-cancel')));
      await tester.pumpAndSettle();
      expect(gateway.deletes, 0);
      expect(find.byKey(const ValueKey('legacy-backup-card')), findsOneWidget);
    });

    testWidgets('"Sil" → onay → tam bir kez silinir', (tester) async {
      final gateway = await open(tester);
      await tester.tap(find.byKey(const ValueKey('legacy-delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('legacy-confirm-delete')));
      await tester.pumpAndSettle();
      expect(gateway.deletes, 1);
      expect(find.byKey(const ValueKey('legacy-backup-card')), findsNothing);
    });
  });
}

class _CountingGateway implements LegacyBackupGateway {
  _CountingGateway(this.summary);
  final LegacyBackupSummary summary;
  int deletes = 0;

  @override
  Future<LegacyBackupSummary> scan() async => summary;

  @override
  Future<void> deleteWithConsent(LegacyBackupDeletionConsent consent) async {
    deletes++;
  }
}
