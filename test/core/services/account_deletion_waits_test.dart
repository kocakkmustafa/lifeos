// Sign-out and account deletion finish across their waits: when their provider
// is rebuilt meanwhile, and when a platform plugin does not answer.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/home_widget_service.dart';
import 'package:lifeos/core/services/provider_credential_service.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/account_erasure_ui.dart';

import '../../helpers/account_deletion_safety_fakes.dart';

ProviderDeletionReceipt _complete(ProviderId provider) =>
    ProviderDeletionReceipt(
      provider: provider,
      localDenyDurable: true,
      runtimeDenied: true,
      secureBytesRemoved: true,
      bindingRemoved: true,
      retryFrom: ProviderDeletionPhase.complete,
    );

class _Notifications extends Fake implements RoutineNotificationService {
  _Notifications(this.calls);
  final List<String> calls;
  @override
  Future<void> cancelAll() async => calls.add('notifications-cancel');
}

class _Widget extends Fake implements HomeWidgetService {
  _Widget(this.calls);
  final List<String> calls;
  @override
  Future<void> clear() async => calls.add('widget-clear');
}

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

  AccountDeletionService deletion(
    Ref ref, {
    CancelNotifications? cancelNotifications,
    ClearWidget? clearWidget,
    Duration clearLimit = const Duration(seconds: 5),
  }) => AccountDeletionService(
    ref,
    deleteProviderCredentials: () async => [
      for (final provider in ProviderId.values) _complete(provider),
    ],
    deleteSyncKeys: (_) async => fixture.calls.add('sync-key-delete'),
    cancelNotifications: cancelNotifications,
    clearWidget: clearWidget,
    clearLimit: clearLimit,
    supportDir: fixture.directory,
    // One account on this phone: the deletion wipes the whole device.
    othersHaveData: () async => false,
  );

  test(
    'sign-out finishes when its provider is rebuilt at every step',
    () async {
      late final ProviderContainer container;
      final removed = <ProviderId>[];
      container = ProviderContainer(
        overrides: [
          authServiceProvider.overrideWithValue(fixture.auth),
          providerSignOutServiceProvider.overrideWith(
            (ref) => ProviderSignOutService(
              ref,
              deleteProviderCredential: (provider) async {
                await Future<void>.value();
                removed.add(provider);
                container.invalidate(providerSignOutServiceProvider);
                container.read(providerSignOutServiceProvider);
                return _complete(provider);
              },
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final receipt = await container
          .read(providerSignOutServiceProvider)
          .signOutPreservingLocalData();

      expect(removed, ProviderId.values);
      expect(receipt.sessionSignedOut, isTrue);
      expect(fixture.calls, ['auth-sign-out']);
    },
  );

  test(
    'a rebuilt provider still clears notifications and the widget',
    () async {
      final container = ProviderContainer(
        overrides: [
          authServiceProvider.overrideWithValue(fixture.auth),
          routineNotificationServiceProvider.overrideWithValue(
            _Notifications(fixture.calls),
          ),
          homeWidgetServiceProvider.overrideWithValue(_Widget(fixture.calls)),
          accountDeletionServiceProvider.overrideWith((ref) => deletion(ref)),
        ],
      );
      addTearDown(container.dispose);

      final running = container
          .read(accountDeletionServiceProvider)
          .deleteAccountAndWipe(documentsDir: fixture.directory);
      container.invalidate(accountDeletionServiceProvider);
      container.read(accountDeletionServiceProvider);
      await running;

      expect(fixture.calls, [
        'remote-delete',
        'notifications-cancel',
        'widget-clear',
        'sync-key-delete',
        'auth-sign-out',
      ]);
    },
  );

  test('a plugin that never answers does not hold the deletion', () async {
    final asked = <String>[];
    Future<void> silent(String name) {
      asked.add(name);
      return Completer<void>().future;
    }

    final container = ProviderContainer(
      overrides: [
        authServiceProvider.overrideWithValue(fixture.auth),
        accountDeletionServiceProvider.overrideWith(
          (ref) => deletion(
            ref,
            cancelNotifications: () => silent('notifications'),
            clearWidget: () => silent('widget'),
            clearLimit: const Duration(milliseconds: 20),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    final receipt = await container
        .read(accountDeletionServiceProvider)
        .deleteAccountAndWipe(documentsDir: fixture.directory)
        .timeout(const Duration(seconds: 20));

    expect(asked, ['notifications', 'widget']);
    expect(receipt.remoteSucceeded, isTrue);
    expect(receipt.localWipe.secureKeysCleared, isTrue);
    expect(fixture.calls, [
      'remote-delete',
      'sync-key-delete',
      'auth-sign-out',
    ]);
    expect(AccountErasureUi.state.value.busy, isFalse);
  });
}
