// LIFE-181: account deletion asks for at most ONE fresh sign-in, retries once
// with a new request, never continues for another account and never asks an
// anonymous (or signed-out) user to sign in.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/features/settings/account_deletion_flow.dart';

class _Auth extends Fake implements AuthService, RecentSignInAuthService {
  _Auth(this.user, {this.age});

  AuthUser? user;
  int? age;

  @override
  AuthUser? get currentUser => user;

  @override
  int? authAgeSeconds() => age;
}

/// Same AuthService without the optional age capability.
class _PlainAuth extends Fake implements AuthService {
  _PlainAuth(this.user);

  final AuthUser? user;

  @override
  AuthUser? get currentUser => user;
}

const _receipt = AccountDeletionReceipt(
  idempotencyKey: 'synthetic',
  remoteSucceeded: true,
  localWipe: LocalWipeReceipt(
    databaseFilesDeleted: 0,
    secureKeysCleared: true,
    providerCredentials: [],
  ),
);

/// Scripted deletion: each call takes the next result (an exception to throw
/// or a receipt). Each call stands for a NEW request (the service makes a new
/// idempotency key per call).
class _Delete {
  _Delete(this.results);

  final List<Object> results;
  int calls = 0;

  /// YENI-73: the flag each request carried.
  final List<bool> afterFreshSignIn = [];

  Future<AccountDeletionReceipt> call({required bool afterFreshSignIn}) async {
    this.afterFreshSignIn.add(afterFreshSignIn);
    final result = results[calls++];
    if (result is AccountDeletionReceipt) return result;
    throw result;
  }
}

const _userA = AuthUser(id: 'user-a', email: 'a@example.test');

void main() {
  test(
    'stale sign-in on the server: one sign-in, then exactly one retry',
    () async {
      final auth = _Auth(_userA);
      final delete = _Delete([
        const AccountReauthenticationRequired(),
        _receipt,
      ]);
      var signIns = 0;
      final outcome = await runAccountDeletionFlow(
        auth: auth,
        delete: delete.call,
        reauthenticate: () async {
          signIns++;
          return true;
        },
      );
      expect(outcome, AccountDeletionFlowOutcome.deleted);
      expect(signIns, 1);
      expect(delete.calls, 2);
      // YENI-73: only the retry after the sign-in carries the flag.
      expect(delete.afterFreshSignIn, [false, true]);
    },
  );

  test('a second refusal after a sign-in does not loop', () async {
    final delete = _Delete([
      const AccountReauthenticationRequired(),
      const AccountReauthenticationRequired(),
      _receipt,
    ]);
    var signIns = 0;
    final outcome = await runAccountDeletionFlow(
      auth: _Auth(_userA),
      delete: delete.call,
      reauthenticate: () async {
        signIns++;
        return true;
      },
    );
    expect(outcome, AccountDeletionFlowOutcome.reauthenticationStillRequired);
    expect(signIns, 1);
    expect(delete.calls, 2);
  });

  test(
    'a sign-in with ANOTHER account stops before any new deletion',
    () async {
      final auth = _Auth(_userA);
      final delete = _Delete([
        const AccountReauthenticationRequired(),
        _receipt,
      ]);
      final outcome = await runAccountDeletionFlow(
        auth: auth,
        delete: delete.call,
        reauthenticate: () async {
          auth.user = const AuthUser(id: 'user-b', email: 'b@example.test');
          return true;
        },
      );
      expect(outcome, AccountDeletionFlowOutcome.reauthenticatedAsOtherAccount);
      expect(delete.calls, 1);
    },
  );

  test('a cancelled sign-in stops; nothing is retried', () async {
    final delete = _Delete([const AccountReauthenticationRequired(), _receipt]);
    final outcome = await runAccountDeletionFlow(
      auth: _Auth(_userA),
      delete: delete.call,
      reauthenticate: () async => false,
    );
    expect(outcome, AccountDeletionFlowOutcome.reauthenticationCancelled);
    expect(delete.calls, 1);
    expect(delete.afterFreshSignIn, [false]);
  });

  test('an anonymous user is never asked to sign in again', () async {
    for (final auth in <AuthService>[
      _Auth(
        const AuthUser(id: 'anon', email: '', isAnonymous: true),
        age: 5000,
      ),
      _Auth(null, age: 5000),
    ]) {
      final delete = _Delete([const AccountReauthenticationRequired()]);
      var signIns = 0;
      final outcome = await runAccountDeletionFlow(
        auth: auth,
        delete: delete.call,
        reauthenticate: () async {
          signIns++;
          return true;
        },
      );
      expect(outcome, AccountDeletionFlowOutcome.failed);
      expect(signIns, 0);
      expect(delete.calls, 1);
    }
  });

  test('a session known to be stale signs in BEFORE the first request; a '
      'refusal after that does not ask again', () async {
    final order = <String>[];
    final delete = _Delete([const AccountReauthenticationRequired()]);
    final outcome = await runAccountDeletionFlow(
      auth: _Auth(_userA, age: accountDeletionPrecheckAgeSeconds + 1),
      delete: ({required afterFreshSignIn}) {
        order.add('delete');
        return delete.call(afterFreshSignIn: afterFreshSignIn);
      },
      reauthenticate: () async {
        order.add('sign-in');
        return true;
      },
    );
    expect(order, ['sign-in', 'delete']);
    expect(outcome, AccountDeletionFlowOutcome.reauthenticationStillRequired);
    // YENI-73: the request right after the pre-check sign-in says so.
    expect(delete.afterFreshSignIn, [true]);
  });

  test('a sign-in screen that throws counts as cancelled', () async {
    final delete = _Delete([const AccountReauthenticationRequired(), _receipt]);
    final outcome = await runAccountDeletionFlow(
      auth: _Auth(_userA),
      delete: delete.call,
      reauthenticate: () async => throw StateError('synthetic-route-error'),
    );
    expect(outcome, AccountDeletionFlowOutcome.reauthenticationCancelled);
    expect(delete.calls, 1);
  });

  test('a cancelled pre-check sign-in sends no request at all', () async {
    final delete = _Delete([_receipt]);
    final outcome = await runAccountDeletionFlow(
      auth: _Auth(_userA, age: 5000),
      delete: delete.call,
      reauthenticate: () async => false,
    );
    expect(outcome, AccountDeletionFlowOutcome.reauthenticationCancelled);
    expect(delete.calls, 0);
  });

  test('fresh or unknown age goes straight to the request', () async {
    for (final auth in <AuthService>[
      _Auth(_userA, age: accountDeletionPrecheckAgeSeconds),
      _Auth(_userA),
      _PlainAuth(_userA),
    ]) {
      final delete = _Delete([_receipt]);
      var signIns = 0;
      final outcome = await runAccountDeletionFlow(
        auth: auth,
        delete: delete.call,
        reauthenticate: () async {
          signIns++;
          return true;
        },
      );
      expect(outcome, AccountDeletionFlowOutcome.deleted);
      expect(signIns, 0);
    }
  });

  test('other outcomes keep their previous meaning', () async {
    Future<AccountDeletionFlowOutcome> run(Object result) =>
        runAccountDeletionFlow(
          auth: _Auth(_userA),
          delete: _Delete([result]).call,
          reauthenticate: () async => fail('no sign-in expected'),
        );
    expect(
      await run(const AccountOwnerPurgeUnavailable()),
      AccountDeletionFlowOutcome.ownerUnavailable,
    );
    // A typed server failure has its own outcome: the failure screen says
    // what is still there; any other error promises nothing.
    expect(
      await run(const AccountRemoteDeletionFailed()),
      AccountDeletionFlowOutcome.remoteFailed,
    );
    expect(
      await run(StateError('synthetic')),
      AccountDeletionFlowOutcome.failed,
    );
    // A marker that stays may wipe the device at the next start: never the
    // screen that says nothing was erased, nor the generic "could not
    // delete" (the account may be gone).
    expect(
      await run(const AccountWipeMarkerStuck()),
      AccountDeletionFlowOutcome.unconfirmed,
    );
    // An unclear answer is never shown as deleted nor as not deleted.
    expect(
      await run(const AccountRemoteDeletionUnclear()),
      AccountDeletionFlowOutcome.unconfirmed,
    );
    expect(
      await run(
        const AccountDeletionReceipt(
          idempotencyKey: 'x',
          remoteSucceeded: false,
          localWipe: LocalWipeReceipt(
            databaseFilesDeleted: 0,
            secureKeysCleared: false,
            providerCredentials: [],
          ),
        ),
      ),
      AccountDeletionFlowOutcome.failed,
    );
  });
}
