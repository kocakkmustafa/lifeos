// PREPARED / UNRUN. Rejection/call-trace tests, not a successful purge fixture.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/account_erasure_ui.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';

import '../../helpers/account_deletion_safety_fakes.dart';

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

  for (final entry in ['remote', 'local-owner', 'local-guest']) {
    test(
      'production default $entry rejects before auth or resource access',
      () async {
        final container = fixture.container(useProductionService: true);
        addTearDown(container.dispose);
        final service = container.read(accountDeletionServiceProvider);
        final before = AccountErasureUi.state.value;
        final lifecycle = (
          BackupLifecycle.revision,
          BackupLifecycle.erasureRevision,
          BackupLifecycle.isWiping,
        );
        final files = await fixture.fileBytes();
        final keys = Map<String, String>.from(fixture.keys);
        final records = Map<String, String>.from(fixture.records);
        final result = entry == 'remote'
            ? accountSafetyOutcome(service.deleteAccountAndWipe())
            : accountSafetyOutcome(
                service.wipeLocalDevice(
                  userId: entry == 'local-owner' ? 'synthetic-safety-A' : null,
                  documentsDir: fixture.directory,
                ),
              );
        expect(await result, isA<AccountOwnerPurgeUnavailable>());
        expect(fixture.calls, isEmpty);
        expect(fixture.auth.currentUserReads, 0);
        expect(await fixture.fileBytes(), files);
        expect(fixture.keys, keys);
        expect(fixture.records, records);
        expect(AccountErasureUi.state.value, same(before));
        expect(AccountErasureUi.state.value.retry, isNull);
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
        final container = fixture.container();
        addTearDown(container.dispose);
        final service = container.read(accountDeletionServiceProvider);
        final files = await fixture.fileBytes();
        final keys = Map<String, String>.from(fixture.keys);
        final records = Map<String, String>.from(fixture.records);
        final before = AccountErasureUi.state.value;
        final pending = entry == 'remote'
            ? accountSafetyOutcome(
                service.deleteAccountAndWipe(
                  idempotencyKeyOverride: 'synthetic-confirmed-request',
                  documentsDir: fixture.directory,
                ),
              )
            : accountSafetyOutcome(
                service.wipeLocalDevice(
                  userId: entry == 'local-owner' ? 'synthetic-safety-A' : null,
                  documentsDir: fixture.directory,
                ),
              );
        expect(await pending, isA<AccountOwnerPurgeUnavailable>());
        expect(fixture.calls, isEmpty);
        expect(await fixture.fileBytes(), files);
        expect(fixture.keys, keys);
        expect(fixture.records, records);
        expect(AccountErasureUi.state.value, same(before));
      },
    );
  }

  for (final transition in ['A-B', 'A-guest', 'A-B-A']) {
    test('$transition cannot retarget a blocked request', () async {
      final container = fixture.container();
      addTearDown(container.dispose);
      final service = container.read(accountDeletionServiceProvider);
      final pending = accountSafetyOutcome(service.deleteAccountAndWipe());
      ScopeService.setCurrentUserId(
        transition == 'A-guest' ? null : 'synthetic-safety-B',
      );
      if (transition == 'A-B-A') {
        ScopeService.setCurrentUserId('synthetic-safety-A');
      }
      expect(await pending, isA<AccountOwnerPurgeUnavailable>());
      expect(fixture.calls, isEmpty);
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
    'provider rebuild cannot manufacture an owner-purge capability',
    () async {
      final container = fixture.container();
      addTearDown(container.dispose);
      final old = container.read(accountDeletionServiceProvider);
      final first = accountSafetyOutcome(old.deleteAccountAndWipe());
      container.invalidate(accountDeletionServiceProvider);
      final next = container.read(accountDeletionServiceProvider);
      expect(identical(old, next), isFalse);
      final second = accountSafetyOutcome(next.deleteAccountAndWipe());
      expect(await first, isA<AccountOwnerPurgeUnavailable>());
      expect(await second, isA<AccountOwnerPurgeUnavailable>());
      expect(fixture.calls, isEmpty);
      expect(AccountErasureUi.state.value.retry, isNull);
    },
  );

  test(
    'blocked retry leaves no hidden erasure hold or retry closure',
    () async {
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
