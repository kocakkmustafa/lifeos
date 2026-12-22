import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/security/local_data_key_missing.dart';
import 'package:lifeos/features/system/recovery/recovery_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

// LIFE-142: "data is here, key did not come over" gets honest, localized
// guidance; reset stays reachable but never as the primary action; the raw
// exception text is never shown.
void main() {
  Widget host(
    Locale locale,
    Object? error, {
    TargetPlatform platform = TargetPlatform.android,
  }) => MaterialApp(
    theme: ThemeData(platform: platform),
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: RecoveryScreen(
      status: DbBootStatus.failedStorageInit,
      error: error,
      onRetry: () {},
    ),
  );

  final failures = <String, Object>{
    'S1/S4 data present, key never recorded':
        const LocalDataKeyMissingException('sqlcipher'),
    'S2 key id recorded, key body missing':
        const EncryptionKeyUnavailableException(
          'active key id "v1" is recorded but its key material is missing',
        ),
  };

  // iOS keeps the "encrypted computer backup" sentence; Android must not be
  // promised that way (its keystore key does not travel in a computer backup).
  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    for (final entry in failures.entries) {
      for (final locale in AppLocalizations.supportedLocales) {
        testWidgets('${platform.name} · ${entry.key} · $locale', (
          tester,
        ) async {
          final l10n = await AppLocalizations.delegate.load(locale);
          final feature = l10n.xferFeatureName;
          final body = platform == TargetPlatform.iOS
              ? l10n.sysRecoveryKeyMissingBody(feature)
              : l10n.sysRecoveryKeyMissingBodyAndroid(feature);
          tester.view.physicalSize = const Size(900, 2400);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            host(locale, entry.value, platform: platform),
          );
          await tester.pump();

          // Honest three-part guidance, not the generic English fallback.
          expect(find.text(body), findsOneWidget);
          expect(body.split('\n\n'), hasLength(3));
          // PR3 kabul 1+2: özellik adı kurtarma metninde ekrandaki adla
          // BİREBİR aynıdır (2. paragraf, iki platform, her dil).
          expect(body.split('\n\n')[1], contains(feature));
          if (platform == TargetPlatform.android) {
            // Same 1st and 3rd paragraph; only the 2nd (iOS-only clause) differs.
            final ios = l10n.sysRecoveryKeyMissingBody(feature).split('\n\n');
            final android = body.split('\n\n');
            expect(android[0], ios[0]);
            expect(android[2], ios[2]);
            expect(android[1].length, lessThan(ios[1].length));
          }
          expect(
            find.text(l10n.sysRecoveryKeyMissingResetNote),
            findsOneWidget,
          );
          // Raw exception text never reaches the user.
          expect(find.textContaining('Exception'), findsNothing);
          expect(find.textContaining('unknown error'), findsNothing);

          // Retry is the primary (filled) action; reset is a quiet text button
          // BELOW the explanation, not an outlined peer of retry.
          expect(find.byType(FilledButton), findsOneWidget);
          // The only outlined button is the new-phone entry (PR3), not reset.
          expect(find.byType(OutlinedButton), findsOneWidget);
          expect(
            find.byKey(const ValueKey('recovery-transfer-entry')),
            findsOneWidget,
          );
          expect(find.text(l10n.xferNewPhoneEntry), findsOneWidget);
          final reset = find.widgetWithText(
            TextButton,
            l10n.sysRecoveryResetLocalDestructive,
          );
          expect(reset, findsOneWidget);
          expect(
            tester.getTopLeft(reset).dy,
            greaterThan(tester.getBottomLeft(find.text(body)).dy),
          );
        });
      }
    }
  }

  testWidgets('en / tr texts are the reviewed copy', (tester) async {
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    final tr = await AppLocalizations.delegate.load(const Locale('tr'));
    expect(en.xferFeatureName, 'I\'m changing phones');
    expect(tr.xferFeatureName, 'Telefon değiştiriyorum');
    expect(
      en.sysRecoveryKeyMissingBody(en.xferFeatureName),
      'Your data is still on this phone, but its security key did not come over with it when the phone was backed up or switched.\n\n'
      // Device-test-bound sentence (H1 5b): "Or set this phone up again from
      // an encrypted computer backup." — dropped if 5b is not verified.
      'On your old phone, update the app and create a transfer file with “I\'m changing phones” in Settings. Or set this phone up again from an encrypted computer backup.\n\n'
      'If you no longer have the old phone, this data cannot be opened. You can reset and start fresh.',
    );
    expect(
      tr.sysRecoveryKeyMissingBody(tr.xferFeatureName),
      'Verileriniz hâlâ bu telefonda, ancak güvenlik anahtarı telefon yedeklenirken ya da değiştirilirken birlikte aktarılmadı.\n\n'
      'Eski telefonunuzda uygulamayı güncelleyin ve Ayarlar\'daki “Telefon değiştiriyorum” ile taşıma dosyası oluşturun. Ya da bu telefonu şifreli bir bilgisayar yedeğinden yeniden kurun.\n\n'
      'Eski telefonunuz artık elinizde değilse bu veriler açılamaz. Sıfırlayıp yeniden başlayabilirsiniz.',
    );
  });

  testWidgets('Android en / tr text drops the computer-backup clause', (
    tester,
  ) async {
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    final tr = await AppLocalizations.delegate.load(const Locale('tr'));
    final enBody = en.sysRecoveryKeyMissingBodyAndroid(en.xferFeatureName);
    final trBody = tr.sysRecoveryKeyMissingBodyAndroid(tr.xferFeatureName);
    expect(
      enBody,
      'Your data is still on this phone, but its security key did not come over with it when the phone was backed up or switched.\n\n'
      'On your old phone, update the app and create a transfer file with “I\'m changing phones” in Settings.\n\n'
      'If you no longer have the old phone, this data cannot be opened. You can reset and start fresh.',
    );
    expect(
      trBody,
      contains(
        'Eski telefonunuzda uygulamayı güncelleyin ve Ayarlar\'daki “Telefon değiştiriyorum” ile taşıma dosyası oluşturun.\n\n',
      ),
    );
    expect(trBody, isNot(contains('bilgisayar')));
    expect(enBody, isNot(contains('computer')));
  });

  // L2-013-R1: her durum kendi (doğru) metnini söyler, 14 dilde.
  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('durum metinleri · $locale', (tester) async {
      final l10n = await AppLocalizations.delegate.load(locale);
      Future<void> show({
        Object? error,
        bool? resetPending = false,
        bool dataErased = false,
      }) => tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: RecoveryScreen(
            key: UniqueKey(),
            status: DbBootStatus.failedUnknown,
            error: error,
            resetPending: resetPending,
            dataErased: dataErased,
            onRetry: () {},
          ),
        ),
      );
      final title = find.text(l10n.sysRecoverySecurityWarning);
      final retry = find.widgetWithText(FilledButton, l10n.sysRecoveryRetry);
      final reset = find.text(l10n.sysRecoveryResetLocalDestructive);
      final transfer = find.byKey(const ValueKey('recovery-transfer-entry'));
      const full = FileSystemException('write failed');

      await show(error: full);
      expect(find.text(l10n.sysRecoveryTemporaryFault), findsOneWidget);
      expect(title, findsNothing);
      expect(retry, findsOneWidget);
      expect(reset, findsNothing);

      // Silme çalıştıysa «veriler hâlâ bu telefonda» denmez.
      await show(error: full, dataErased: true);
      expect(find.text(l10n.sysRecoveryTemporaryFault), findsNothing);
      expect(find.text(l10n.genericError), findsOneWidget);

      await show(error: full, resetPending: true);
      expect(find.text(l10n.sysRecoveryResetUnfinished), findsOneWidget);
      expect(title, findsNothing);
      expect(retry, findsNothing);
      expect(
        find.widgetWithText(FilledButton, l10n.sysRecoveryResetEverything),
        findsOneWidget,
      );

      // İşaret okunamadı: geri yükleme kapalı, ama sıfırlama iddiası yok.
      await show(
        error: const LocalDataKeyMissingException('sqlcipher'),
        resetPending: null,
      );
      expect(find.text(l10n.genericError), findsOneWidget);
      expect(find.text(l10n.sysRecoveryResetUnfinished), findsNothing);
      expect(find.text(l10n.sysRecoveryResetEverything), findsNothing);
      expect(title, findsNothing);
      expect(retry, findsOneWidget);
      expect(reset, findsNothing);
      expect(transfer, findsNothing);

      // Güvenlik nedeni olan durumda başlık durur.
      await show(error: const LocalDataKeyMissingException('sqlcipher'));
      expect(title, findsOneWidget);
      expect(transfer, findsOneWidget);
    });
  }

  testWidgets('other failures keep their existing screen unchanged', (
    tester,
  ) async {
    // Unknown error: generic text + the existing outlined reset button.
    await tester.pumpWidget(host(const Locale('en'), StateError('boom')));
    await tester.pump();
    expect(find.byType(OutlinedButton), findsOneWidget);
    expect(find.textContaining('unknown error'), findsOneWidget);

    // Access denied: still no reset at all.
    await tester.pumpWidget(
      host(
        const Locale('en'),
        const HiveKeyUnavailableException('secure storage read failed: -34018'),
      ),
    );
    await tester.pump();
    expect(find.byType(OutlinedButton), findsNothing);
    expect(find.byType(TextButton), findsNothing);
  });
}
