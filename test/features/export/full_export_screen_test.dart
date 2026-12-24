import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/export/records_pdf_service.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/export/full_export_actions.dart';
import 'package:lifeos/features/export/presentation/full_export_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class _FakeActions implements FullExportActions {
  _FakeActions(this.inner);
  final RealFullExportActions inner;
  int created = 0;
  int shared = 0;
  int cleanedUp = 0;
  String? readme;

  Completer<void>? gate;

  @override
  Future<File> create({required String readme}) async {
    created++;
    this.readme = readme;
    await gate?.future;
    return inner.create(readme: readme);
  }

  @override
  Future<File> createPdf({required RecordsPdfLabels labels}) =>
      inner.createPdf(labels: labels);

  @override
  Future<void> shareAndCleanup(File file, {Rect? origin}) async {
    shared++;
    await inner.shareAndCleanup(file, origin: origin);
    cleanedUp++;
  }

  @override
  Future<void> discard() => inner.discard();
}

void main() {
  late Directory tmp;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('full_export_screen');
  });

  tearDown(() async {
    if (await tmp.exists()) await tmp.delete(recursive: true);
  });

  Future<bool> outputExists() =>
      Directory('${tmp.path}/${RealFullExportActions.outputDirName}').exists();

  RealFullExportActions real({
    required Future<void> Function(File, Rect?) share,
  }) => RealFullExportActions(
    buildZip: (readme) async => Uint8List.fromList([1, 2, 3]),
    tempDir: () async => tmp,
    shareFile: share,
    clock: () => DateTime(2026, 12, 11),
  );

  Widget host(FullExportActions actions) => ProviderScope(
    overrides: [
      fullExportActionsProvider.overrideWithValue(actions),
      // Pro kapısı YOK: sağlayıcı okunursa test patlar.
      premiumServiceProvider.overrideWith(
        (ref) => throw StateError('Pro kapısı okunmamalı'),
      ),
    ],
    child: const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: FullExportScreen(),
    ),
  );

  testWidgets('ekran açılır, uyarı görünür; düğme kilitsiz (Pro değil)', (
    tester,
  ) async {
    await tester.pumpWidget(host(_FakeActions(real(share: (_, _) async {}))));
    final l10n = AppLocalizations.of(
      tester.element(find.byType(FullExportScreen)),
    )!;
    expect(find.text(l10n.fullExportWarning), findsOneWidget);
    expect(find.byKey(const ValueKey('full-export-warning')), findsOneWidget);
    expect(find.text(l10n.fullExportButton), findsOneWidget);
    expect(find.byIcon(Icons.lock), findsNothing);
    expect(find.byIcon(Icons.lock_outline), findsNothing);
    final button = tester.widget<ButtonStyleButton>(
      find.byKey(const ValueKey('full-export-button')),
    );
    expect(button.onPressed, isNotNull);
  });

  testWidgets('paylaşımdan sonra geçici dosya yok; README kullanıcı dilinde', (
    tester,
  ) async {
    Rect? sharedOrigin;
    var existedDuringShare = false;
    final fake = _FakeActions(
      real(
        share: (file, origin) async {
          existedDuringShare = await file.exists();
          sharedOrigin = origin;
        },
      ),
    );
    await tester.pumpWidget(host(fake));
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const ValueKey('full-export-button')));
      // Sabit bekleme yerine gerçek G/Ç bitene dek (yavaş CI koşucusu).
      for (var i = 0; i < 400 && fake.cleanedUp == 0; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 25));
      }
    });
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(
      tester.element(find.byType(FullExportScreen)),
    )!;
    expect(fake.created, 1);
    expect(fake.shared, 1);
    expect(existedDuringShare, isTrue);
    expect(sharedOrigin, isNotNull);
    expect(fake.readme, l10n.fullExportReadme);
    expect(await tester.runAsync(outputExists), isFalse);
  });

  testWidgets('iki hızlı dokunma tek dışa aktarım başlatır', (tester) async {
    final fake = _FakeActions(real(share: (_, _) async {}))
      ..gate = Completer<void>();
    await tester.pumpWidget(host(fake));
    final button = find.byKey(const ValueKey('full-export-button'));
    await tester.runAsync(() async {
      await tester.tap(button);
      await tester.tap(button);
    });
    await tester.pump();
    expect(fake.created, 1);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    await tester.runAsync(() async {
      fake.gate!.complete();
      for (var i = 0; i < 400 && fake.cleanedUp == 0; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 25));
      }
    });
    await tester.pump();
    expect(fake.created, 1);
    expect(fake.shared, 1);
  });

  test('paylaşım iptal/hata: geçici dosya yine silinir', () async {
    final failing = real(share: (_, _) async => throw StateError('iptal'));
    final file = await failing.create(readme: 'r');
    expect(await file.exists(), isTrue);
    expect(file.path, endsWith('lifeos-veri-2026-12-11.zip'));
    await expectLater(failing.shareAndCleanup(file), throwsStateError);
    expect(await outputExists(), isFalse);

    // Kullanıcı sayfayı kapatır (iptal): paylaşım normal döner.
    final dismissed = real(share: (_, _) async {});
    final f2 = await dismissed.create(readme: 'r');
    await dismissed.shareAndCleanup(f2);
    expect(await f2.exists(), isFalse);
    expect(await outputExists(), isFalse);
  });

  test('üretim hatasında dosya/dizin kalmaz', () async {
    final broken = RealFullExportActions(
      buildZip: (_) async => throw const FormatException('x'),
      tempDir: () async => tmp,
      shareFile: (_, _) async {},
    );
    await expectLater(
      broken.create(readme: 'r'),
      throwsA(isA<FormatException>()),
    );
    expect(await outputExists(), isFalse);
  });

  testWidgets(
    'LIFE-248: hesap değişimiyle iptal genel hata iletisi göstermez',
    (tester) async {
      final cancelled = RealFullExportActions(
        buildZip: (_) async => throw const BackupOperationCancelled(),
        tempDir: () async => tmp,
        shareFile: (_, _) async {},
      );
      await tester.pumpWidget(host(_FakeActions(cancelled)));
      final l10n = AppLocalizations.of(
        tester.element(find.byType(FullExportScreen)),
      )!;
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const ValueKey('full-export-button')));
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('full-export-error')), findsNothing);
      expect(find.text(l10n.fullExportError), findsNothing);
      expect(find.byKey(const ValueKey('full-export-button')), findsOneWidget);
    },
  );

  testWidgets('ekrandan çıkınca geçici dosya silinir', (tester) async {
    final actions = real(share: (_, _) async {});
    await tester.runAsync(() => actions.create(readme: 'r'));
    expect(await tester.runAsync(outputExists), isTrue);
    await tester.pumpWidget(host(_FakeActions(actions)));
    await tester.pumpWidget(const SizedBox());
    for (var i = 0; i < 100; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
      if (await tester.runAsync(outputExists) == false) break;
    }
    expect(await tester.runAsync(outputExists), isFalse);
  });
}
