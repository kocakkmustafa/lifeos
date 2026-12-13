import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/integrity/recovery_orchestrator.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/security/local_data_key_missing.dart';
import 'package:lifeos/features/system/recovery/recovery_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  final accessFailures = <String>[
    const HiveKeyUnavailableException(
      'secure storage read failed — refusing to mint a new key: -34018',
    ).toString(),
    const HiveKeyUnavailableException(
      'failed to persist a freshly generated key: -34018',
    ).toString(),
    PlatformException(
      code: '-34018',
      message:
          'Client has neither application-identifier nor keychain-access-groups entitlements',
    ).toString(),
  ];
  for (var i = 0; i < accessFailures.length; i++) {
    test(
      'unavailable secure key case $i recommends retry without invalid-key diagnosis',
      () {
        final error = accessFailures[i];
        expect(
          RecoveryOrchestrator.getRecommendedOption(error),
          RecoveryOption.retry,
        );
        final message = RecoveryOrchestrator.getInstruction(
          error,
        ).toLowerCase();
        expect(message, contains('cannot access'));
        expect(message, isNot(contains('is invalid')));
        expect(message, isNot(contains('factory reset')));
      },
    );
  }
  group('LIFE-234: box opener refused to open without its key', () {
    test('generic cause or no cause: retry, never reset or diagnostics', () {
      for (final error in [
        EncryptedBoxKeyUnavailableException(
          'Encryption key unavailable; refusing plaintext open.',
          cause: Exception('unexpected'),
        ),
        EncryptedBoxKeyUnavailableException(
          'Encryption key unavailable; refusing plaintext open.',
        ),
        EncryptedBoxKeyUnavailableException(
          'Encrypted box key unreadable; refusing plaintext: x',
          cause: const HiveKeyUnavailableException('secure storage locked'),
        ),
      ]) {
        expect(RecoveryOrchestrator.isLocalDataKeyMissing(error), isFalse);
        expect(RecoveryOrchestrator.isKeyAccessUnavailable(error), isTrue);
        expect(
          RecoveryOrchestrator.getRecommendedOption(error),
          RecoveryOption.retry,
        );
        final message = RecoveryOrchestrator.getInstruction(
          error,
        ).toLowerCase();
        expect(message, contains('cannot access'));
        expect(message, isNot(contains('factory reset')));
        expect(message, isNot(contains('unknown error')));
      }
    });

    test('key never recorded: same guidance as LocalDataKeyMissing', () {
      final error = EncryptedBoxKeyUnavailableException(
        'Encrypted box key is missing; refusing plaintext: hive',
        cause: const LocalDataKeyMissingException('hive'),
      );
      expect(RecoveryOrchestrator.isLocalDataKeyMissing(error), isTrue);
      expect(RecoveryOrchestrator.isKeyAccessUnavailable(error), isFalse);
      expect(
        RecoveryOrchestrator.getRecommendedOption(error),
        RecoveryOption.support,
      );
    });
  });
  test(
    'an unrelated API key error is not proof of invalid encryption material',
    () {
      expect(
        RecoveryOrchestrator.getRecommendedOption('API key not configured'),
        RecoveryOption.retry,
      );
      expect(
        RecoveryOrchestrator.getInstruction('API key not configured'),
        isNot(contains('factory reset')),
      );
    },
  );
  test(
    'positive invalid material and cipher mismatch keep their distinct recovery path',
    () {
      for (final error in [
        'HiveKeyUnavailableException: stored key has invalid length (16)',
        'Cipher Mismatch',
      ]) {
        expect(
          RecoveryOrchestrator.getRecommendedOption(error),
          RecoveryOption.wipe,
        );
        expect(
          RecoveryOrchestrator.getInstruction(error),
          contains('is invalid'),
        );
      }
    },
  );
  for (final locale in ['en', 'tr']) {
    testWidgets(
      '$locale access-denied recovery offers retry without a destructive reset',
      (tester) async {
        var retries = 0;
        await tester.pumpWidget(
          MaterialApp(
            locale: Locale(locale),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: RecoveryScreen(
              status: DbBootStatus.failedStorageInit,
              error: const HiveKeyUnavailableException(
                'secure storage read failed: -34018',
              ),
              onRetry: () => retries++,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final l10n = AppLocalizations.of(
          tester.element(find.byType(RecoveryScreen)),
        )!;
        expect(
          find.textContaining(
            locale == 'tr' ? 'güvenlik anahtarına erişemiyor' : 'cannot access',
          ),
          findsOneWidget,
        );
        expect(find.text(l10n.sysRecoveryResetLocalDestructive), findsNothing);
        expect(find.byType(OutlinedButton), findsNothing);
        await tester.ensureVisible(find.text(l10n.sysRecoveryRetry));
        await tester.tap(find.text(l10n.sysRecoveryRetry));
        await tester.pump();
        expect(retries, 1);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets(
    'confirmed cipher mismatch retains the explicit confirmation reset flow',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: RecoveryScreen(
            status: DbBootStatus.failedCipherMismatch,
            error: 'Cipher Mismatch',
            onRetry: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(RecoveryScreen)),
      )!;
      expect(find.text(l10n.sysRecoveryResetLocalDestructive), findsOneWidget);
      await tester.ensureVisible(
        find.text(l10n.sysRecoveryResetLocalDestructive),
      );
      await tester.tap(find.text(l10n.sysRecoveryResetLocalDestructive));
      await tester.pumpAndSettle();
      expect(find.text(l10n.sysRecoveryResetIrreversible), findsOneWidget);
      await tester.tap(find.text(l10n.sysRecoveryCancel));
      await tester.pumpAndSettle();
      expect(find.text(l10n.sysRecoveryResetIrreversible), findsNothing);
    },
  );
}
