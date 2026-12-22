import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/database/finance_rollback_point.dart';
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
  // L2-013-R1: beklemekle ya da yer açmakla geçen hatalar sıfırlama ile
  // çözülmez; emin olunamayanlar ve bozuk dosya bu kümeye GİRMEZ.
  final temporary = <String, Object>{
    'storage full': const FileSystemException(
      'write failed',
      '/x',
      OSError('No space left on device', 28),
    ),
    'path access': const PathAccessException('/x', OSError('denied', 13)),
    'rollback copy': const FinanceRollbackPointUnavailable(
      'copy: PathAccessException',
    ),
    'rollback read, storage full': const FinanceRollbackPointUnavailable(
      'read: SqliteException(13)',
    ),
    'rollback open': const FinanceRollbackPointUnavailable(
      'open: SqliteException',
    ),
    'sqlite full': 'SqliteException(13): database or disk is full',
    'sqlite io': 'SqliteException(10): disk I/O error',
    'sqlite extended io': 'SqliteException(266): disk I/O error',
    'sqlite busy': 'SqliteException(5): database is locked',
    'sqlite cannot open': 'SqliteException(14): unable to open database file',
    'wrapped by the migrator':
        'MigrationFailedException at copying: FileSystemException: no space',
  };
  for (final entry in temporary.entries) {
    test('temporary fault: ${entry.key}', () {
      expect(RecoveryOrchestrator.isTemporaryFault(entry.value), isTrue);
      expect(
        RecoveryOrchestrator.getRecommendedOption(entry.value),
        RecoveryOption.retry,
      );
    });
  }
  final notTemporary = <String, Object?>{
    'none': null,
    'not a database': 'SqliteException(26): file is not a database',
    'corrupt': 'SqliteException(11): database disk image is malformed',
    'rollback read, damaged or wrong key':
        const FinanceRollbackPointUnavailable('read: SqliteException(26)'),
    'rollback verification': const FinanceRollbackPointUnavailable(
      'verification',
    ),
    'missing key': const LocalDataKeyMissingException('sqlcipher'),
    'unknown': StateError('boom'),
  };
  for (final entry in notTemporary.entries) {
    test('not a temporary fault: ${entry.key}', () {
      expect(RecoveryOrchestrator.isTemporaryFault(entry.value), isFalse);
    });
  }
  test('a bare platform error from the key store is an access failure', () {
    expect(
      RecoveryOrchestrator.isKeyAccessUnavailable(
        PlatformException(code: '-25308', message: 'locked'),
      ),
      isTrue,
    );
  });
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
  // L2-013: a read that failed right now, inside the checks around a migration.
  for (final failure in [
    'EncryptedMigrationPreflightFailed(quick_check: SqliteException(266))',
    'FinanceRollbackPointUnavailable(verification: SqliteException(10))',
  ]) {
    test('temporary: $failure', () {
      expect(RecoveryOrchestrator.isTemporaryFault(failure), isTrue);
    });
  }
  for (final failure in [
    'EncryptedMigrationPreflightFailed(quick_check)',
    'FinanceRollbackPointUnavailable(verification)',
  ]) {
    test('damage, not temporary: $failure', () {
      expect(RecoveryOrchestrator.isTemporaryFault(failure), isFalse);
    });
  }

  // L2-013: only faults that can be a broken key store or a damaged spot in the
  // storage may ever become "persistent"; waiting or freeing space solves the rest.
  for (final (failure, permanent) in <(Object?, bool)>[
    (PlatformException(code: 'Exception', message: 'BadPadding'), true),
    (EncryptedBoxKeyUnavailableException('box'), true),
    ('SqliteException(10): while selecting, disk I/O error', true),
    ('SqliteException(266): disk I/O error', true),
    ('SqliteException(522): disk I/O error', true),
    (
      const FileSystemException('read', 'x', OSError('Input/output error', 5)),
      true,
    ),
    (PlatformException(code: '-34018', message: 'keychain'), false),
    ('SqliteException(5): database is locked', false),
    ('SqliteException(13): database or disk is full', false),
    ('SqliteException(14): unable to open database file', false),
    ('SqliteException(778): disk I/O error', false),
    (const FileSystemException('w', 'x', OSError('No space left', 28)), false),
    ('SqliteException(26): file is not a database', false),
    (const LocalDataKeyMissingException('sqlcipher'), false),
    (null, false),
  ]) {
    test('may be permanent ($permanent): $failure', () {
      expect(RecoveryOrchestrator.mayBePermanent(failure), permanent);
    });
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
