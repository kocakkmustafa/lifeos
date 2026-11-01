import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/provider_credential_service.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';

import '../../support/auth_sdk_fixture.dart';

ProviderDeletionReceipt _receipt(ProviderId provider, {bool complete = true}) =>
    ProviderDeletionReceipt(
      provider: provider,
      localDenyDurable: true,
      runtimeDenied: true,
      secureBytesRemoved: complete,
      bindingRemoved: complete,
      retryFrom: complete
          ? ProviderDeletionPhase.complete
          : ProviderDeletionPhase.secureRemoval,
    );

class _PkceStorage extends GotrueAsyncStorage {
  Object? removalFailure;
  final values = <String, String>{};
  @override
  Future<String?> getItem({required String key}) async => values[key];
  @override
  Future<void> setItem({required String key, required String value}) async {
    values[key] = value;
  }

  @override
  Future<void> removeItem({required String key}) async {
    if (removalFailure != null) throw removalFailure!;
    values.remove(key);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AuthSdkFixture fixture;
  late List<ProviderId> deleted;
  late ProviderContainer container;
  late _PkceStorage pkceStorage;
  bool complete = true;

  setUp(() async {
    pkceStorage = _PkceStorage();
    fixture = AuthSdkFixture()..pkceStorage = pkceStorage;
    await fixture.initialize();
    deleted = [];
    complete = true;
    container = ProviderContainer(
      overrides: [
        authServiceProvider.overrideWithValue(fixture.service),
        providerSignOutServiceProvider.overrideWith(
          (ref) => ProviderSignOutService(
            ref,
            deleteProviderCredential: (provider) async {
              deleted.add(provider);
              expect(
                fixture.requests.where((r) => r.url.path.endsWith('/logout')),
                isEmpty,
                reason: 'BYOK deletion must finish before auth logout starts.',
              );
              return _receipt(provider, complete: complete);
            },
          ),
        ),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await fixture.dispose();
  });

  test(
    'offline remote revoke still returns a completed local signout receipt',
    () async {
      fixture.logoutFailure = http.ClientException(
        'fixture-sensitive-transport',
      );
      ProviderSignOutReceipt? receipt;
      Object? failure;
      try {
        receipt = await container
            .read(providerSignOutServiceProvider)
            .signOutPreservingLocalData();
      } catch (error) {
        failure = error;
      }

      expect(
        fixture.service.currentUser,
        isNull,
        reason:
            'The real SDK removes the local session before calling /logout.',
      );
      expect(deleted, ProviderId.values);
      expect(
        failure,
        isNull,
        reason:
            'A completed local logout must not be reported as total failure.',
      );
      expect(receipt!.sessionSignedOut, isTrue);
      expect(receipt.remoteRevocationConfirmed, isFalse);
      expect(
        receipt.providerCredentials.every((entry) => entry.complete),
        isTrue,
      );
    },
  );

  test(
    'confirmed server revoke is recorded separately from local signout',
    () async {
      final receipt = await container
          .read(providerSignOutServiceProvider)
          .signOutPreservingLocalData();
      expect(receipt.sessionSignedOut, isTrue);
      expect(receipt.remoteRevocationConfirmed, isTrue);
      expect(fixture.service.currentUser, isNull);
      expect(deleted, ProviderId.values);
    },
  );

  test('incomplete BYOK deletion blocks even an offline auth logout', () async {
    fixture.logoutFailure = http.ClientException('fixture-sensitive-transport');
    complete = false;
    await expectLater(
      container
          .read(providerSignOutServiceProvider)
          .signOutPreservingLocalData(),
      throwsA(isA<ProviderSignOutBlocked>()),
    );
    expect(fixture.service.currentUser!.id, 'user-a');
    expect(
      fixture.requests.where((r) => r.url.path.endsWith('/logout')),
      isEmpty,
    );
  });

  for (final (name, failure) in [
    ('StateError', StateError('fixture-local-storage-failure')),
    (
      'PlatformException',
      PlatformException(
        code: 'storage_unavailable',
        message: 'fixture-sensitive-storage',
      ),
    ),
  ]) {
    test(
      'local storage $name is not reported as a completed offline logout',
      () async {
        pkceStorage.removalFailure = failure;
        await expectLater(
          container
              .read(providerSignOutServiceProvider)
              .signOutPreservingLocalData(),
          throwsA(same(failure)),
        );
        expect(
          fixture.requests.where((r) => r.url.path.endsWith('/logout')),
          isEmpty,
          reason:
              'PKCE storage failed before the SDK attempted remote revocation.',
        );
        pkceStorage.removalFailure = null;
        final retry = await container
            .read(providerSignOutServiceProvider)
            .signOutPreservingLocalData();
        expect(retry.sessionSignedOut, isTrue);
        expect(
          retry.remoteRevocationConfirmed,
          isFalse,
          reason:
              'No access token remained, so the retry could not revoke the old remote session.',
        );
      },
    );
  }
}
