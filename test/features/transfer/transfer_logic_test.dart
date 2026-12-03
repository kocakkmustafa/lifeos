import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/transfer/transfer_export_service.dart';
import 'package:lifeos/core/transfer/transfer_runtime.dart';
import 'package:lifeos/core/transfer/transfer_format.dart';
import 'package:lifeos/core/transfer/transfer_restore_service.dart';
import 'package:lifeos/features/transfer/presentation/transfer_boot_screens.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';
import 'package:lifeos/features/transfer/transfer_problem.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class _FakeService implements TransferRestoreService {
  _FakeService({this.pending = false, this.resumeError});

  final bool pending;
  final Object? resumeError;
  int resumed = 0;
  int abandoned = 0;

  @override
  bool get hasPendingResume => pending;

  @override
  Future<TransferRestoreResult?> resumeIfNeeded() async {
    resumed++;
    final error = resumeError;
    if (error != null) throw error;
    return const TransferRestoreResult(
      setAside: [],
      yanaDocuments: null,
      yanaSupport: null,
    );
  }

  @override
  Future<void> abandonPending() async => abandoned++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('açılış kapısı', () {
    test('yarım taşıma yok → normal açılış, sürdürme çağrılmaz', () async {
      final service = _FakeService();
      final outcome = await TransferBootGate.run(factory: () async => service);
      expect(outcome, TransferGateOutcome.proceed);
      expect(service.resumed, 0);
    });

    test(
      'yarım taşıma sürdürüldü → yeniden başlatma, normal açılış YOK',
      () async {
        final service = _FakeService(pending: true);
        final outcome = await TransferBootGate.run(
          factory: () async => service,
        );
        expect(outcome, TransferGateOutcome.restartRequired);
        expect(service.resumed, 1);
      },
    );

    test('başarısız sürdürme → normal açılış YOK (failed)', () async {
      final service = _FakeService(
        pending: true,
        resumeError: const TransferRestoreException(
          TransferRestoreFailure.placementFailed,
        ),
      );
      final outcome = await TransferBootGate.run(factory: () async => service);
      expect(outcome, TransferGateOutcome.failed);
      expect(outcome, isNot(TransferGateOutcome.proceed));
    });

    test('beklenmedik hata da güvenli taraf: normal açılış YOK', () async {
      final service = _FakeService(pending: true, resumeError: StateError('x'));
      expect(
        await TransferBootGate.run(factory: () async => service),
        TransferGateOutcome.failed,
      );
      expect(
        await TransferBootGate.run(factory: () async => throw StateError('y')),
        TransferGateOutcome.failed,
      );
    });

    test('abandon yalnız abandonPending çağırır (dosya silmez)', () async {
      final service = _FakeService(pending: true);
      var reopened = 0;
      await TransferBootGate.abandon(
        factory: () async => service,
        reopenResources: () async => reopened++,
      );
      expect(service.abandoned, 1);
      expect(service.resumed, 0);
      // Kapatılmış kaynaklar normal açılıştan ÖNCE yeniden açılır.
      expect(reopened, 1);
    });

    testWidgets('başarısız ekran: Yeniden dene ve Bırak ayrı düğmeler', (
      tester,
    ) async {
      var retried = 0;
      var abandoned = 0;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('tr'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: TransferResumeFailedScreen(
            onRetry: () => retried++,
            onAbandon: () => abandoned++,
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('transfer-resume-retry')));
      await tester.tap(find.byKey(const ValueKey('transfer-resume-abandon')));
      expect(retried, 1);
      expect(abandoned, 1);
      expect(find.text('Taşıma yarıda kaldı'), findsOneWidget);
    });

    testWidgets('yeniden başlatma ekranı geri/ilerle işlemi sunmaz', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: TransferRestartScreen(),
        ),
      );
      expect(find.byKey(const ValueKey('transfer-done')), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
      expect(find.byType(TextButton), findsNothing);
    });
  });

  group('hata sınıfları', () {
    test('her dışa aktarma hatası ayrı sınıfa düşer, bilinmeyen → other', () {
      final seen = <TransferExportProblem>{};
      for (final failure in TransferExportFailure.values) {
        seen.add(TransferExportProblem.from(TransferExportException(failure)));
      }
      expect(seen.length, TransferExportFailure.values.length);
      expect(
        TransferExportProblem.from(StateError('x')),
        TransferExportProblem.other,
      );
      expect(TransferExportProblem.unsupportedFile.offersSupport, isTrue);
    });

    test('her geri yükleme hatası bir sınıfa düşer', () {
      for (final failure in TransferRestoreFailure.values) {
        for (final package in [null, ...TransferFailure.values]) {
          final problem = TransferRestoreProblem.from(
            TransferRestoreException(failure, packageFailure: package),
          );
          expect(problem, isNotNull);
        }
      }
      expect(
        TransferRestoreProblem.from(StateError('x')),
        TransferRestoreProblem.other,
      );
      expect(
        TransferRestoreProblem.from(
          const TransferRestoreException(
            TransferRestoreFailure.packageRejected,
            packageFailure: TransferFailure.wrongCodeOrCorrupted,
          ),
        ),
        TransferRestoreProblem.wrongCodeOrFile,
      );
    });

    // Bütün diller: dürüst metin destek adresini taşır, ham sözcük içermez.
    for (final locale in AppLocalizations.supportedLocales) {
      test(
        '$locale · iletiler dolu, yer tutucular çözülmüş, ham hata yok',
        () async {
          final l10n = await AppLocalizations.delegate.load(locale);
          final messages = <String>[
            for (final p in TransferExportProblem.values) p.message(l10n),
            for (final p in TransferRestoreProblem.values) p.message(l10n),
            l10n.xferResumeFailedBody,
            l10n.xferLegacyBody(4),
            l10n.xferLegacyHint(l10n.xferFeatureName),
            l10n.xferBackupNotice(l10n.xferFeatureName),
            l10n.xferRestoreFileChosen('a.lxt'),
          ];
          for (final text in messages) {
            expect(text.trim(), isNotEmpty);
            expect(text, isNot(contains('{')));
            expect(text, isNot(contains('Exception')));
          }
          expect(
            TransferExportProblem.unsupportedFile.message(l10n),
            contains(kTransferSupportEmail),
          );
          expect(l10n.xferFeatureName.trim(), isNotEmpty);
          expect(l10n.xferNewPhoneEntry.trim(), isNotEmpty);
          expect(l10n.xferLegacyBody(4), contains('4'));
          // Özellik adı, uyarı/kılavuz metinlerinde aynen geçer.
          expect(
            l10n.xferBackupNotice(l10n.xferFeatureName),
            contains(l10n.xferFeatureName),
          );
        },
      );
    }
  });

  test('proje: taşıma kodu ve anahtar metni günlüğe/diske yazan satır yok', () {
    // Kod yalnız bellekte: ekran/eylem dosyalarında diske yazma ya da günlük yok.
    for (final path in [
      'lib/features/transfer/transfer_actions.dart',
      'lib/features/transfer/presentation/transfer_export_screen.dart',
      'lib/features/transfer/presentation/transfer_restore_view.dart',
    ]) {
      final source = File(path).readAsStringSync();
      expect(source, isNot(contains('appendLog')), reason: path);
      expect(source, isNot(contains('debugPrint')), reason: path);
      expect(source, isNot(contains('writeAsString')), reason: path);
      expect(source, isNot(contains('Clipboard')), reason: path);
    }
  });
  group('canlı veri bağlantısı', () {
    test(
      'yeniden açma sonrası tercih yeniden yükleme kancası çağrılır',
      () async {
        TestWidgetsFlutterBinding.ensureInitialized();
        var hydrated = 0;
        final live = AppTransferLiveData(afterReopen: () => hydrated++);
        // Depo kapalıyken (kurtarma/ilk açılış) açma hatası yutulur; kanca yine
        // de çalışır ve önbellekler geçersiz kılınır.
        await live.close();
        await live.reopen();
        expect(hydrated, 1);
      },
    );

    test('kanca hata verirse asıl sonuç bozulmaz', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final live = AppTransferLiveData(
        afterReopen: () => throw StateError('x'),
      );
      await live.close();
      await live.reopen();
    });
  });
}
