// lifeos-02 orchestration safety: untrusted targets reject before any effect,
// a trusted target wipes the whole device (LIFE-DEL-02), target
// changes before the first irreversible step cannot retarget, and concurrent
// requests never issue a second remote deletion.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/account_erasure_ui.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';

import '../../helpers/account_deletion_safety_fakes.dart';

const _deviceGlobal = [
  'database-close',
  'database-unlink',
  'database-key-reset',
  'hive-scope-wipe',
  'private-resource-access',
  'provider-store-access',
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AccountSafetyFixture fixture;

  setUp(() async {
    AccountErasureUi.resetForTesting();
    ScopeService.setCurrentUserId('synthetic-safety-A');
    fixture = await AccountSafetyFixture.create();
  });

  tearDown(() async {
    AccountErasureUi.resetForTesting();
    ScopeService.setCurrentUserId(null);
    await fixture.dispose();
  });

  Future<void> expectNoEffect(
    Future<Object?> outcome, {
    required Map<String, List<int>> files,
    required Map<String, String> keys,
    required Map<String, String> records,
    required AccountErasureUiState ui,
  }) async {
    expect(await outcome, isA<AccountOwnerPurgeUnavailable>());
    expect(fixture.calls, isEmpty);
    expect(await fixture.fileBytes(), files);
    expect(fixture.keys, keys);
    expect(fixture.records, records);
    expect(AccountErasureUi.state.value, same(ui));
    expect(AccountErasureUi.state.value.retry, isNull);
  }

  for (final entry in ['remote', 'local-owner', 'local-guest']) {
    test(
      'production default $entry rejects an untrusted target before effects',
      () async {
        // Authenticated user is not the current scope.
        fixture.auth.userId = 'synthetic-safety-B';
        final container = fixture.container(useProductionService: true);
        addTearDown(container.dispose);
        final service = container.read(accountDeletionServiceProvider);
        final lifecycle = (
          BackupLifecycle.revision,
          BackupLifecycle.erasureRevision,
          BackupLifecycle.isWiping,
        );
        await expectNoEffect(
          entry == 'remote'
              ? accountSafetyOutcome(service.deleteAccountAndWipe())
              : accountSafetyOutcome(
                  service.wipeLocalDevice(
                    userId: entry == 'local-owner'
                        ? 'synthetic-safety-A'
                        : null,
                    documentsDir: fixture.directory,
                  ),
                ),
          files: await fixture.fileBytes(),
          keys: Map.of(fixture.keys),
          records: Map.of(fixture.records),
          ui: AccountErasureUi.state.value,
        );
        expect((
          BackupLifecycle.revision,
          BackupLifecycle.erasureRevision,
          BackupLifecycle.isWiping,
        ), lifecycle);
      },
    );
  }

  for (final entry in ['remote', 'local-owner', 'local-guest']) {
    test(
      '$entry arguments and complete test hooks do not grant authority',
      () async {
        fixture.auth.userId = 'synthetic-safety-B';
        final container = fixture.container();
        addTearDown(container.dispose);
        final service = container.read(accountDeletionServiceProvider);
        await expectNoEffect(
          entry == 'remote'
              ? accountSafetyOutcome(
                  service.deleteAccountAndWipe(
                    idempotencyKeyOverride: 'synthetic-confirmed-request',
                    documentsDir: fixture.directory,
                  ),
                )
              : accountSafetyOutcome(
                  service.wipeLocalDevice(
                    userId: entry == 'local-owner'
                        ? 'synthetic-safety-A'
                        : null,
                    documentsDir: fixture.directory,
                  ),
                ),
          files: await fixture.fileBytes(),
          keys: Map.of(fixture.keys),
          records: Map.of(fixture.records),
          ui: AccountErasureUi.state.value,
        );
      },
    );
  }

  test('a trusted target wipes the whole device, then signs out', () async {
    // LIFE-DEL-02 (founder decision "Tümünü sil"): not owner-only any more.
    // Real SecureWipeService runs against the fixture directory.
    final container = fixture.container();
    addTearDown(container.dispose);
    final service = container.read(accountDeletionServiceProvider);
    final database = File('${fixture.directory.path}/lifeos_encrypted.sqlite');
    final wal = File('${fixture.directory.path}/lifeos_encrypted.sqlite-wal');
    final brain = File('${fixture.directory.path}/brain.sqlite');
    for (final file in [database, wal, brain]) {
      await file.writeAsString('synthetic-db-bytes');
    }
    final receipt = await service.deleteAccountAndWipe(
      idempotencyKeyOverride: 'synthetic-request',
      documentsDir: fixture.directory,
    );
    expect(receipt.remoteSucceeded, isTrue);
    expect(receipt.localWipe.databaseFilesDeleted, 3);
    expect(receipt.localWipe.secureKeysCleared, isTrue);
    expect(fixture.calls, [
      'provider-delete',
      'remote-delete',
      'notifications-cancel',
      'widget-clear',
      'sync-key-delete',
      'auth-sign-out',
    ]);
    // The device wipe replaces the owner-targeted ports and every legacy seam.
    for (final call in _deviceGlobal) {
      expect(fixture.calls, isNot(contains(call)));
    }
    expect(
      fixture.calls.where(
        (c) => c.startsWith('finance-purge') || c.startsWith('scope-purge'),
      ),
      isEmpty,
    );
    for (final file in [database, wal, brain]) {
      expect(file.existsSync(), isFalse, reason: file.path);
    }
    expect(AccountErasureUi.state.value.failed, isFalse);
    expect(AccountErasureUi.state.value.busy, isFalse);
  });

  for (final transition in ['A-B', 'A-guest', 'A-B-A']) {
    test('$transition right after the call cannot retarget it', () async {
      final container = fixture.container();
      addTearDown(container.dispose);
      final service = container.read(accountDeletionServiceProvider);
      final records = Map.of(fixture.records);
      final pending = accountSafetyOutcome(service.deleteAccountAndWipe());
      ScopeService.setCurrentUserId(
        transition == 'A-guest' ? null : 'synthetic-safety-B',
      );
      if (transition == 'A-B-A') {
        ScopeService.setCurrentUserId('synthetic-safety-A');
      }
      expect(await pending, isA<AccountOwnerPurgeUnavailable>());
      expect(fixture.calls, isEmpty);
      expect(fixture.records, records);
      expect(AccountErasureUi.state.value.generation, 0);
      expect(AccountErasureUi.state.value.retry, isNull);
    });
  }

  test(
    'existing lifecycle wipe cannot enable either account entry point',
    () async {
      final entered = Completer<void>();
      final release = Completer<void>();
      final wiping = BackupLifecycle.wipe(() async {
        entered.complete();
        await release.future;
      });
      final observed = accountSafetyOutcome(wiping);
      try {
        await entered.future;
        expect(BackupLifecycle.isWiping, isTrue);
        final container = fixture.container();
        addTearDown(container.dispose);
        final service = container.read(accountDeletionServiceProvider);
        expect(
          await accountSafetyOutcome(service.deleteAccountAndWipe()),
          isA<AccountOwnerPurgeUnavailable>(),
        );
        expect(
          await accountSafetyOutcome(
            service.wipeLocalDevice(userId: 'synthetic-safety-A'),
          ),
          isA<AccountOwnerPurgeUnavailable>(),
        );
        expect(fixture.calls, isEmpty);
        expect(AccountErasureUi.state.value.generation, 0);
      } finally {
        if (!release.isCompleted) release.complete();
        expect(await observed, isNull);
      }
    },
  );

  test(
    'a provider rebuild joins the running request: one remote deletion',
    () async {
      final container = fixture.container();
      addTearDown(container.dispose);
      final old = container.read(accountDeletionServiceProvider);
      final first = old.deleteAccountAndWipe(documentsDir: fixture.directory);
      container.invalidate(accountDeletionServiceProvider);
      final next = container.read(accountDeletionServiceProvider);
      expect(identical(old, next), isFalse);
      final second = next.deleteAccountAndWipe(documentsDir: fixture.directory);
      final receipts = await Future.wait([first, second]);
      expect(identical(receipts[0], receipts[1]), isTrue);
      expect(
        fixture.calls.where((call) => call == 'remote-delete'),
        hasLength(1),
      );
      expect(
        fixture.calls.where((call) => call == 'sync-key-delete'),
        hasLength(1),
      );
    },
  );

  test(
    'repeated untrusted attempts leave no hidden erasure hold or retry',
    () async {
      fixture.auth.userId = 'synthetic-safety-B';
      final container = fixture.container();
      addTearDown(container.dispose);
      final service = container.read(accountDeletionServiceProvider);
      for (var i = 0; i < 3; i++) {
        expect(
          await accountSafetyOutcome(service.deleteAccountAndWipe()),
          isA<AccountOwnerPurgeUnavailable>(),
        );
        expect(
          await accountSafetyOutcome(
            service.wipeLocalDevice(userId: 'synthetic-safety-A'),
          ),
          isA<AccountOwnerPurgeUnavailable>(),
        );
      }
      expect(AccountErasureUi.state.value.generation, 0);
      expect(AccountErasureUi.state.value.retry, isNull);
      // hold() is intentionally not public state. A leaked hold would prevent
      // this isolated begin/finish probe from clearing its busy state.
      AccountErasureUi.begin(() async {
        fail('The fixture retry must never be invoked');
      });
      AccountErasureUi.finish(true);
      expect(AccountErasureUi.state.value.busy, isFalse);
      expect(AccountErasureUi.state.value.failed, isFalse);
      expect(AccountErasureUi.state.value.retry, isNull);
      expect(fixture.calls, isEmpty);
    },
  );
}
