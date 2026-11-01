// lifeos-02 orchestration safety: untrusted targets reject before any effect,
// a trusted target erases only itself (shared DB/keys never touched), target
// changes before the first irreversible step cannot retarget, and concurrent
// requests never issue a second remote deletion.
import 'dart:async';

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
  'widget-clear',
  'notifications-cancel',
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

  test('a trusted target erases only itself, then signs out', () async {
    final container = fixture.container();
    addTearDown(container.dispose);
    final service = container.read(accountDeletionServiceProvider);
    final files = await fixture.fileBytes();
    final receipt = await service.deleteAccountAndWipe(
      idempotencyKeyOverride: 'synthetic-request',
    );
    expect(receipt.remoteSucceeded, isTrue);
    expect(fixture.calls, [
      'provider-delete',
      'remote-delete',
      'finance-purge:acct:synthetic-safety-A',
      'scope-purge:synthetic-safety-A',
      'sync-key-delete',
      'auth-sign-out',
    ]);
    for (final call in _deviceGlobal) {
      expect(fixture.calls, isNot(contains(call)));
    }
    // Shared files and shared keys survive; only A's records went.
    expect(await fixture.fileBytes(), files);
    expect(fixture.keys.keys, containsAll(['database', 'hive']));
    expect(fixture.keys.containsKey('sync'), isFalse);
    expect(fixture.records.containsKey('A'), isFalse);
    expect(fixture.records.keys, containsAll(['B', 'unclaimed', 'pending']));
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
      final first = old.deleteAccountAndWipe();
      container.invalidate(accountDeletionServiceProvider);
      final next = container.read(accountDeletionServiceProvider);
      expect(identical(old, next), isFalse);
      final second = next.deleteAccountAndWipe();
      final receipts = await Future.wait([first, second]);
      expect(identical(receipts[0], receipts[1]), isTrue);
      expect(
        fixture.calls.where((call) => call == 'remote-delete'),
        hasLength(1),
      );
      expect(
        fixture.calls.where((call) => call.startsWith('finance-purge')),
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
