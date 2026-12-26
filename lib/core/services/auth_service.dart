import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/auth/auth_link.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/config/supabase_config.dart';
import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/services/auth_call_limit.dart';
import 'package:lifeos/core/services/auth_failure.dart';
import 'package:lifeos/core/services/password_update_transport.dart';
import 'package:lifeos/core/services/supabase_service.dart';

class AuthUser {
  final String id;
  final String email;

  /// An anonymous account has no credentials to re-enter, so it is never
  /// asked to sign in again (LIFE-181; the server exempts it too).
  final bool isAnonymous;

  const AuthUser({
    required this.id,
    required this.email,
    this.isAnonymous = false,
  });
}

/// LIFE-181: the server refused account deletion because the last sign-in is
/// older than its limit (HTTP 403 `reauthentication_required`). Nothing was
/// deleted remotely; the caller may ask the user to sign in again and retry.
final class AccountReauthenticationRequired implements Exception {
  const AccountReauthenticationRequired();

  @override
  String toString() => 'AccountReauthenticationRequired';
}

/// LIFE-181 server contract: HTTP 403 with
/// `{"error":"reauthentication_required","max_auth_age_seconds":600}`.
/// Any other status or body is not this case.
@visibleForTesting
bool isReauthenticationRequired(Object error) {
  if (error is! FunctionException || error.status != 403) return false;
  Object? details = error.details;
  if (details is String) {
    try {
      details = jsonDecode(details);
    } catch (_) {
      return false;
    }
  }
  return details is Map && details['error'] == 'reauthentication_required';
}

/// The `amr` methods that are a sign-in; the same list as `SIGN_IN_METHODS` of
/// the delete-account function, which has the last word.
@visibleForTesting
const signInMethods = {
  'password',
  'otp',
  'magiclink',
  'oauth',
  'email/signup',
  'recovery',
  'sso/saml',
  'web3',
};

/// Seconds since the user last signed in (the newest `amr[].timestamp` of a
/// [signInMethods] entry in the access token), or null when it cannot be read
/// or the session is anonymous. `iat` is NOT used: it moves on every refresh.
@visibleForTesting
int? authAgeSecondsFromAccessToken(String token, int nowSeconds) {
  try {
    final segments = token.split('.');
    if (segments.length != 3) return null;
    final payload = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(segments[1]))),
    );
    if (payload is! Map || payload['is_anonymous'] == true) return null;
    final amr = payload['amr'];
    if (amr is! List) return null;
    int? newest;
    for (final entry in amr) {
      if (entry is! Map || !signInMethods.contains(entry['method'])) continue;
      final ts = entry['timestamp'];
      if (ts is int && (newest == null || ts > newest)) newest = ts;
    }
    if (newest == null) return null;
    final age = nowSeconds - newest;
    return age < 0 ? 0 : age;
  } catch (_) {
    return null;
  }
}

/// Optional capability (LIFE-181): lets the deletion flow ask for a fresh
/// sign-in BEFORE starting, so a stale session usually never reaches the
/// server. The server's 403 stays the final word.
abstract interface class RecentSignInAuthService {
  /// Null when unknown (no session, unreadable token, anonymous).
  int? authAgeSeconds();
}

/// With e-mail confirmation on, GoTrue answers a sign-up for an address that
/// already has an account with a user whose `identities` list is empty and no
/// session (it does not reveal the account through an error). The service
/// still names that case ([AuthFailureKind.emailAlreadyRegistered]); the
/// sign-up form answers it exactly like a new account (L2-117), with a
/// check-email text that also points to sign-in and password reset.
bool isObfuscatedExistingAccount(AuthResponse response) {
  final user = response.user;
  return user != null &&
      response.session == null &&
      (user.identities?.isEmpty ?? false);
}

/// What the server says about an account, asked once and never guessed.
enum RemoteAccountState {
  /// The server answered with this very account.
  exists,

  /// The server answered that the account of the token no longer exists.
  gone,

  /// No clear answer (no session, another account, no network, a slow or
  /// any other answer). Never read as [gone].
  unknown,
}

/// Optional capability (L2-141): after a deletion request whose answer was
/// not clear, the app asks whether the account is still there before it
/// erases anything on the device or gives the request up.
abstract interface class RemoteAccountStateAuthService {
  Future<RemoteAccountState> remoteAccountState(String userId);
}

/// Only the server's own "the user of this token does not exist" is [gone]:
/// HTTP 403 with code `user_not_found`. Everything else is [unknown].
RemoteAccountState remoteAccountStateOfError(Object error) =>
    error is AuthException &&
        error.statusCode == '403' &&
        error.code == 'user_not_found'
    ? RemoteAccountState.gone
    : RemoteAccountState.unknown;

abstract class AuthService {
  AuthUser? get currentUser;
  Stream<AuthUser?> get onAuthStateChange;

  /// Emits when the backend reports a PASSWORD_RECOVERY auth event
  /// (user opened the reset e-mail's `io.supabase.lifeos://reset-password`
  /// deep link). UI should navigate to the set-new-password screen.
  Stream<void> get onPasswordRecovery;

  /// [captchaToken] is the single-use Turnstile token (LIFE-238); null keeps
  /// the pre-CAPTCHA request unchanged. Same for [signUp] and
  /// [sendPasswordReset].
  Future<AuthUser?> signInWithPassword({
    required String email,
    required String password,
    String? captchaToken,
  });

  Future<AuthUser?> signUp({
    required String email,
    required String password,
    String? captchaToken,
  });

  /// Re-sends the sign-up confirmation e-mail (LIFE-238). Throws on failure.
  Future<void> resendSignupConfirmation({
    required String email,
    String? captchaToken,
  });

  Future<void> signOut();

  /// Send password reset email. Throws on failure.
  Future<void> sendPasswordReset({required String email, String? captchaToken});

  /// Set a new password for the currently signed-in user (used by the
  /// password-recovery deep-link flow). Throws on failure.
  Future<void> updatePassword({required String newPassword});

  /// Delete the current user's account permanently.
  /// Calls the `delete-account` Edge Function (server-side, uses service_role).
  /// On confirmed remote success, returns to the deletion orchestrator;
  /// that caller signs out after its separate local wipe attempt.
  ///
  /// [idempotencyKey] (LIFEOS-P0-03): when provided, the server records a
  /// receipt keyed on it. A replay is possible only while the caller can
  /// still authenticate; a lost response after auth deletion is unconfirmed
  /// and needs support reconciliation. Optional for older clients.
  Future<void> deleteAccount({String? idempotencyKey});
}

/// A reset form keeps this owner from the recovery event until completion.
/// Capturing again at submit would silently bind an old form to a new login.
final class PasswordUpdateOwner {
  PasswordUpdateOwner._(this._session)
    : userId = _session.user.id,
      _sessionId = _readSessionId(_session.accessToken),
      _scope = ScopeService.currentScope(),
      _revision = BackupLifecycle.revision;

  final String userId;
  final Session _session;
  final String? _sessionId;
  final String _scope;
  final int _revision;

  @override
  String toString() => 'PasswordUpdateOwner(<redacted>)';
}

String? _readSessionId(String token) {
  try {
    final segments = token.split('.');
    if (segments.length != 3) return null;
    final payload = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(segments[1]))),
    );
    final id = payload is Map ? payload['session_id'] : null;
    return id is String && id.isNotEmpty ? id : null;
  } catch (_) {
    return null;
  }
}

abstract interface class PasswordRecoveryAuthService {
  /// Is the present session the one a reset link opened? The password form is
  /// shown for no other one: who is signed in when it is built proves nothing.
  bool get isRecoverySession;

  PasswordUpdateOwner capturePasswordUpdateOwner();
  bool isPasswordUpdateOwnerCurrent(PasswordUpdateOwner owner);
  Future<void> updatePasswordForOwner({
    required String newPassword,
    required PasswordUpdateOwner owner,
  });
}

/// Optional capability (L2-118): turns the one-time token of an e-mail link
/// (sign-up confirmation, password reset) into a session.
abstract interface class EmailLinkAuthService {
  /// Waits until the stored session was read. False when there is no backend or
  /// the read failed: "nobody is signed in" is not known then.
  Future<bool> prepareEmailLinks();

  /// Spends [link]. [replacing] is the account the user agreed to leave (null:
  /// nobody is signed in); if another account is current by then, nothing is
  /// sent. Every failure is an [AuthFailure]: SDK errors never leave this call.
  /// A link the server refuses is [AuthFailureKind.recoveryExpired].
  ///
  /// [stillAgreed] is asked when the answer arrives: once the user took the
  /// agreement back, the session of the link is not taken over.
  Future<AuthUser> openEmailLink(
    AuthLink link, {
    required String? replacing,
    bool Function()? stillAgreed,
  });
}

final class AuthSignOutReceipt {
  const AuthSignOutReceipt({required this.remoteRevocationConfirmed});
  final bool remoteRevocationConfirmed;
}

abstract interface class SignOutReceiptAuthService {
  Future<AuthSignOutReceipt> signOutWithReceipt();
}

/// Local guest use remains available when this build has no auth backend.
/// Remote operations cannot produce an account or a confirmed server receipt.
final class UnavailableAuthService
    implements AuthService, SignOutReceiptAuthService {
  const UnavailableAuthService();

  @override
  AuthUser? get currentUser => null;

  @override
  Stream<AuthUser?> get onAuthStateChange => Stream<AuthUser?>.value(null);

  @override
  Stream<void> get onPasswordRecovery => const Stream<void>.empty();

  @override
  Future<AuthUser?> signInWithPassword({
    required String email,
    required String password,
    String? captchaToken,
  }) async => throw const AuthFailure(AuthFailureKind.notInThisVersion);

  @override
  Future<AuthUser?> signUp({
    required String email,
    required String password,
    String? captchaToken,
  }) async => throw const AuthFailure(AuthFailureKind.notInThisVersion);

  @override
  Future<void> resendSignupConfirmation({
    required String email,
    String? captchaToken,
  }) async => throw const AuthFailure(AuthFailureKind.unavailable);

  @override
  Future<void> sendPasswordReset({
    required String email,
    String? captchaToken,
  }) async => throw const AuthFailure(AuthFailureKind.notInThisVersion);

  @override
  Future<void> updatePassword({required String newPassword}) async =>
      throw const AuthFailure(AuthFailureKind.notInThisVersion);

  // Account deletion keeps its own failure kind and message path on purpose.
  @override
  Future<void> deleteAccount({String? idempotencyKey}) async =>
      throw const AuthFailure(AuthFailureKind.unavailable);

  @override
  Future<void> signOut() async {}

  @override
  Future<AuthSignOutReceipt> signOutWithReceipt() async =>
      const AuthSignOutReceipt(remoteRevocationConfirmed: false);
}

final authServiceProvider = Provider<AuthService>((ref) {
  if (kE2E) {
    return FakeAuthService.instance;
  }
  if (!SupabaseConfig.isConfigured) {
    return const UnavailableAuthService();
  }
  return SupabaseAuthService();
});

final authUserProvider = StreamProvider<AuthUser?>((ref) {
  // The app shell shows this one. Here it would only make the provider retry,
  // and each retry replays the same event.
  return ref
      .watch(authServiceProvider)
      .onAuthStateChange
      .handleError(
        (Object _) {},
        test: (error) =>
            error is AuthFailure && error.kind == AuthFailureKind.sessionEnded,
      );
});

/// A transport-level 200 is not proof that all remote account data was
/// deleted. Older server versions returned success=true alongside warnings
/// after a table cleanup error; require an explicit warning-free receipt.
@visibleForTesting
void requireConfirmedAccountDeletionResponse(
  Object? data, {
  required String expectedUserId,
  String? idempotencyKey,
}) {
  if (data is! Map || data['success'] != true) {
    throw StateError('Remote account deletion unconfirmed');
  }
  final warnings = data['warnings'];
  if (warnings is! List || warnings.isNotEmpty) {
    throw StateError('Remote account deletion unconfirmed');
  }
  if (data['userId'] != expectedUserId) {
    throw StateError('Remote account deletion unconfirmed');
  }
  if (idempotencyKey != null && data['idempotencyKey'] != idempotencyKey) {
    throw StateError('Remote account deletion unconfirmed');
  }
}

/// Longest wait for one sign-in, sign-up or mail request (L2-117). After it
/// the form stops its spinner with the "try again" text and the request is
/// abandoned: its answer, should it still come, is dropped unread.
const authCallTimeout = Duration(seconds: 20);

class SupabaseAuthService
    implements
        AuthService,
        PasswordRecoveryAuthService,
        SignOutReceiptAuthService,
        RecentSignInAuthService,
        EmailLinkAuthService,
        RemoteAccountStateAuthService {
  SupabaseAuthService({
    SupabaseClient? client,
    Future<bool> Function() sessionReady = SupabaseService.sessionReady,
    GoTrueClient Function(SupabaseClient app) linkClient =
        SupabaseService.linkClient,
    Duration callTimeout = authCallTimeout,
  }) : _clientOverride = client,
       _sessionReady = sessionReady,
       _linkClient = linkClient,
       _callTimeout = callTimeout;

  final Duration _callTimeout;

  /// Gives up after [_callTimeout]. The answer of a request given up on is
  /// dropped unread ([AbandonableAuthHttpClient]), so it cannot save a
  /// session over a newer sign-in.
  Future<T> _limited<T>(Future<T> Function() call) {
    final signal = AuthCallAbandon();
    return runAbandonable(signal, call).timeout(
      _callTimeout,
      onTimeout: () {
        signal.abandon();
        throw const AuthFailure(AuthFailureKind.unavailable);
      },
    );
  }

  final SupabaseClient? _clientOverride;
  final Future<bool> Function() _sessionReady;
  final GoTrueClient Function(SupabaseClient app) _linkClient;
  SupabaseClient get _client => _clientOverride ?? Supabase.instance.client;

  bool get _isReady {
    try {
      _client;
      return true;
    } catch (_) {
      return false;
    }
  }

  AuthUser? _fromUser(User? user) {
    if (user == null) return null;
    return AuthUser(
      id: user.id,
      email: user.email ?? '',
      isAnonymous: user.isAnonymous,
    );
  }

  @override
  int? authAgeSeconds() {
    if (!_isReady) return null;
    final session = _client.auth.currentSession;
    if (session == null) return null;
    return authAgeSecondsFromAccessToken(
      session.accessToken,
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );
  }

  @override
  AuthUser? get currentUser {
    if (!_isReady) return null;
    return _fromUser(_client.auth.currentUser);
  }

  @override
  Stream<AuthUser?> get onAuthStateChange {
    if (!_isReady) return const Stream.empty();
    return _client.auth.onAuthStateChange.transform(
      StreamTransformer.fromHandlers(
        handleData: (event, sink) {
          sink.add(classifyAndMap(event));
          // L2-121: the SDK reports a session the server ended only through
          // this reason. Without it the app would turn into an empty guest
          // view and say nothing. A new object each time: listeners drop a
          // repeated one.
          if (event.event == AuthChangeEvent.signedOut &&
              event.signOutReason == SignOutReason.sessionExpired) {
            // Const would be the same object each time (see above).
            // ignore: prefer_const_constructors
            sink.addError(AuthFailure(AuthFailureKind.sessionEnded));
          }
        },
      ),
    );
  }

  /// Records what KIND of auth event this is, then maps it to our own type.
  ///
  /// LIFEOS-P0-05: only `initialSession` means "a session that was already
  /// established, finishing its restore" — the one case the legacy entitlement
  /// claim may treat as the same person. Everything else is somebody
  /// authenticating, and on a shared device that is usually a different PERSON.
  /// Read off the library's own event rather than inferred from which of our
  /// methods was called; enumerating our own interactive entry points would
  /// silently miss the next one added.
  ///
  /// Extracted from the stream so the chain event → classification → flag can
  /// be exercised for real. Left as an inline closure it was reachable only by
  /// a source-text grep, which passes just as happily on an identifier sitting
  /// in a comment.
  @visibleForTesting
  AuthUser? classifyAndMap(AuthState event) {
    ScopeService.setSessionRestoredOnly(
      ScopeService.isRestoreEvent(event.event),
    );
    return _fromUser(event.session?.user);
  }

  @override
  Future<AuthUser?> signInWithPassword({
    required String email,
    required String password,
    String? captchaToken,
  }) async {
    final response = await _limited(
      () => _client.auth.signInWithPassword(
        email: email,
        password: password,
        captchaToken: captchaToken,
      ),
    );
    return _fromUser(response.user ?? response.session?.user);
  }

  @override
  Future<AuthUser?> signUp({
    required String email,
    required String password,
    String? captchaToken,
  }) async {
    final response = await _limited(
      () => _client.auth.signUp(
        email: email,
        password: password,
        emailRedirectTo: 'io.supabase.lifeos://login-callback',
        captchaToken: captchaToken,
      ),
    );
    if (isObfuscatedExistingAccount(response)) {
      throw const AuthFailure(AuthFailureKind.emailAlreadyRegistered);
    }
    return _fromUser(response.user ?? response.session?.user);
  }

  @override
  Future<void> resendSignupConfirmation({
    required String email,
    String? captchaToken,
  }) async {
    await _limited(
      () => _client.auth.resend(
        type: OtpType.signup,
        email: email,
        emailRedirectTo: 'io.supabase.lifeos://login-callback',
        captchaToken: captchaToken,
      ),
    );
  }

  @override
  Future<void> signOut() async {
    final auth = _client.auth;
    final previousSession = auth.currentSession;
    try {
      await auth.signOut();
      if (auth.currentSession != null) {
        throw const AuthFailure(AuthFailureKind.sessionChanged);
      }
    } on AuthException {
      if (previousSession != null && auth.currentSession == null) {
        throw const AuthRemoteSignOutUnconfirmed();
      }
      rethrow;
    }
  }

  @override
  Future<AuthSignOutReceipt> signOutWithReceipt() async {
    final hadSession = _client.auth.currentSession != null;
    try {
      await signOut();
    } on AuthRemoteSignOutUnconfirmed {
      return const AuthSignOutReceipt(remoteRevocationConfirmed: false);
    }
    // A retry after a local storage failure can begin with no SDK session.
    // GoTrue skips /logout then, so it cannot confirm the old remote revoke.
    return AuthSignOutReceipt(remoteRevocationConfirmed: hadSession);
  }

  @override
  Stream<void> get onPasswordRecovery {
    if (!_isReady) return const Stream.empty();
    return _client.auth.onAuthStateChange
        .where((event) => event.event == AuthChangeEvent.passwordRecovery)
        // Also the links the SDK opens itself (`code`): the event carries the
        // session it was sent for.
        .map((event) => _rememberRecovery(event.session));
  }

  @override
  Future<bool> prepareEmailLinks() => _sessionReady();

  @override
  Future<AuthUser> openEmailLink(
    AuthLink link, {
    required String? replacing,
    bool Function()? stillAgreed,
  }) async {
    if (BackupLifecycle.isWiping) {
      throw const AuthFailure(AuthFailureKind.unavailable);
    }
    if (currentUser?.id != replacing) {
      throw const AuthFailure(AuthFailureKind.sessionChanged);
    }
    // Not `revision`: signing in changes the scope and moves that one too.
    final erasure = BackupLifecycle.erasureRevision;
    bool erased() =>
        BackupLifecycle.isWiping || erasure != BackupLifecycle.erasureRevision;
    final agreed = _client.auth.currentSession;
    // Spent on a client of its own: the app's session, its listeners and the
    // password form see nothing before the answer was accepted.
    final redeemer = _linkClient(_client);
    var adopted = false;
    try {
      final Session? opened;
      try {
        opened = (await redeemer.verifyOTP(
          tokenHash: link.tokenHash,
          type: link.type == 'recovery' ? OtpType.recovery : OtpType.signup,
        )).session;
      } catch (error) {
        throw AuthFailure(_emailLinkFailure(error));
      }
      // From here on the link is spent: every refusal says so.
      const spent = AuthFailure(AuthFailureKind.recoveryExpired);
      final present = _client.auth.currentSession;
      if (opened == null ||
          erased() ||
          stillAgreed?.call() == false ||
          // Somebody signed in while the server answered: that session stays,
          // also when it is the agreed account signing in anew. A renewed token
          // of the agreed session is still that session.
          (present != null &&
              present.user.id != opened.user.id &&
              (agreed == null ||
                  _sessionKey(present) != _sessionKey(agreed)))) {
        throw spent;
      }
      // Saves before it returns; only a session that this phone's clock calls
      // expired is renewed first.
      final taking = _client.auth.recoverSession(jsonEncode(opened.toJson()));
      if (_client.auth.currentSession?.accessToken == opened.accessToken) {
        taking.ignore();
      } else {
        try {
          await taking;
        } catch (_) {
          throw spent;
        }
        final renewed = _client.auth.currentSession;
        if (renewed == null || _sessionKey(renewed) != _sessionKey(opened)) {
          throw spent;
        }
        if (erased()) {
          // This phone was erased meanwhile: keep no session.
          try {
            await _client.auth.signOut(scope: SignOutScope.local);
          } catch (_) {}
          throw spent;
        }
      }
      // No await between the check above and the event: it names this session.
      adopted = true;
      if (link.type == 'recovery') {
        _rememberRecovery(_client.auth.currentSession);
      }
      // The SDK sends this event for its own `verifyOTP`; it also stores the
      // session when the same account was signed in already.
      // ignore: invalid_use_of_internal_member
      _client.auth.notifyAllSubscribers(
        link.type == 'recovery'
            ? AuthChangeEvent.passwordRecovery
            : AuthChangeEvent.signedIn,
      );
      return _fromUser(opened.user)!;
    } finally {
      unawaited(_closeLinkClient(redeemer, revoke: !adopted));
    }
  }

  /// A session nobody uses is ended at the server as well, when it answers.
  Future<void> _closeLinkClient(
    GoTrueClient redeemer, {
    required bool revoke,
  }) async {
    if (revoke) {
      try {
        await redeemer.signOut(scope: SignOutScope.local);
      } catch (_) {}
    }
    redeemer.dispose();
  }

  /// Sessions a reset link opened since the app started.
  final _recoverySessions = <String>{};

  void _rememberRecovery(Session? session) {
    if (session != null) _recoverySessions.add(_sessionKey(session));
  }

  /// Stays the same when the token is renewed, differs for every sign-in.
  static String _sessionKey(Session session) =>
      '${session.user.id} '
      '${_readSessionId(session.accessToken) ?? session.accessToken}';

  @override
  bool get isRecoverySession {
    if (!_isReady) return false;
    final session = _client.auth.currentSession;
    return session != null && _recoverySessions.contains(_sessionKey(session));
  }

  /// The token is all this request carries, so a client error of the server
  /// (other than its rate limit) means: this link does not work any more.
  AuthFailureKind _emailLinkFailure(Object error) {
    final kind = classifyAuthFailure(error, recovery: true);
    if (kind == AuthFailureKind.rateLimited ||
        kind == AuthFailureKind.offline ||
        kind == AuthFailureKind.recoveryExpired) {
      return kind;
    }
    final status = error is AuthException
        ? int.tryParse(error.statusCode ?? '')
        : null;
    // 401 is a refused app key, not a refused link.
    return status != null && status >= 400 && status < 500 && status != 401
        ? AuthFailureKind.recoveryExpired
        : AuthFailureKind.unavailable;
  }

  @override
  Future<void> sendPasswordReset({
    required String email,
    String? captchaToken,
  }) async {
    await _limited(
      () => _client.auth.resetPasswordForEmail(
        email,
        redirectTo: 'io.supabase.lifeos://reset-password',
        captchaToken: captchaToken,
      ),
    );
  }

  @override
  Future<void> updatePassword({required String newPassword}) async {
    await updatePasswordForOwner(
      newPassword: newPassword,
      owner: capturePasswordUpdateOwner(),
    );
  }

  @override
  PasswordUpdateOwner capturePasswordUpdateOwner() {
    final session = _client.auth.currentSession;
    if (session == null) {
      throw const AuthFailure(AuthFailureKind.sessionExpired);
    }
    final owner = PasswordUpdateOwner._(session);
    if (!isPasswordUpdateOwnerCurrent(owner)) {
      throw const AuthFailure(AuthFailureKind.sessionChanged);
    }
    return owner;
  }

  @override
  bool isPasswordUpdateOwnerCurrent(PasswordUpdateOwner owner) {
    final current = _client.auth.currentSession;
    if (current == null ||
        BackupLifecycle.isWiping ||
        owner._revision != BackupLifecycle.revision ||
        owner._scope != ScopeService.currentScope() ||
        current.user.id != owner.userId) {
      return false;
    }
    // A normal SDK token refresh preserves session_id. A fresh login (even
    // for the same user) has a new session; missing claims fail conservatively.
    return owner._sessionId == null
        ? identical(current, owner._session)
        : _readSessionId(current.accessToken) == owner._sessionId;
  }

  @override
  Future<void> updatePasswordForOwner({
    required String newPassword,
    required PasswordUpdateOwner owner,
  }) async {
    void checkOwner() {
      if (!isPasswordUpdateOwnerCurrent(owner)) {
        throw const AuthFailure(AuthFailureKind.sessionChanged);
      }
    }

    checkOwner();
    final accessToken = _client.auth.currentSession!.accessToken;
    final rest = Uri.parse(_client.rest.url);
    final segments = rest.pathSegments;
    if (segments.length < 2 ||
        segments[segments.length - 2] != 'rest' ||
        segments.last != 'v1') {
      throw const AuthFailure(AuthFailureKind.unavailable);
    }
    final endpoint = rest.replace(
      pathSegments: [
        ...segments.take(segments.length - 2),
        'auth',
        'v1',
        'user',
      ],
      query: '',
      fragment: '',
    );
    final key = _client.auth.headers['apikey'];
    if (key == null || key.isEmpty) {
      throw const AuthFailure(AuthFailureKind.unavailable);
    }
    // GoTrue.updateUser copies the response user into whatever session is
    // current after await. This transport cannot reach that shared mutation.
    try {
      await const PasswordUpdateTransport().update(
        endpoint: endpoint,
        publishableKey: key,
        accessToken: accessToken,
        expectedUserId: owner.userId,
        password: newPassword,
      );
    } catch (_) {
      checkOwner();
      rethrow;
    }
    checkOwner();
  }

  /// One read of the account behind the current token, without a refresh:
  /// a refresh that fails says nothing about the account.
  @override
  Future<RemoteAccountState> remoteAccountState(String userId) async {
    final client = _client;
    final token = client.auth.currentSession?.accessToken;
    if (token == null || client.auth.currentUser?.id != userId) {
      return RemoteAccountState.unknown;
    }
    try {
      final response = await client.auth.getUser(token).timeout(_callTimeout);
      return response.user?.id == userId
          ? RemoteAccountState.exists
          : RemoteAccountState.unknown;
    } catch (error) {
      return remoteAccountStateOfError(error);
    }
  }

  @override
  Future<void> deleteAccount({String? idempotencyKey}) async {
    // Server-side delete via Edge Function (uses service_role).
    // The function should:
    //   1. Verify the caller's JWT
    //   2. (if idempotencyKey given) check/record the deletion receipt
    //   3. Delete all user_data rows (cascade via FK)
    //   4. Call auth.admin.deleteUser()
    final client = _client;
    final expectedUserId = client.auth.currentUser?.id;
    if (expectedUserId == null) {
      throw StateError('Remote account deletion unconfirmed');
    }
    final FunctionResponse response;
    try {
      response = await client.functions.invoke(
        'delete-account',
        body: idempotencyKey == null
            ? null
            : {'idempotencyKey': idempotencyKey},
      );
    } on FunctionException catch (error) {
      // LIFE-181: a stale sign-in is the one refusal the user can fix.
      if (isReauthenticationRequired(error)) {
        throw const AccountReauthenticationRequired();
      }
      rethrow;
    }
    requireConfirmedAccountDeletionResponse(
      response.data,
      expectedUserId: expectedUserId,
      idempotencyKey: idempotencyKey,
    );
  }
}

class FakeAuthService implements AuthService {
  FakeAuthService._() {
    _restore();
  }

  static final FakeAuthService instance = FakeAuthService._();

  final StreamController<AuthUser?> _controller =
      StreamController<AuthUser?>.broadcast();
  AuthUser? _current;

  @override
  AuthUser? get currentUser => _current;

  @override
  Stream<AuthUser?> get onAuthStateChange => _controller.stream;

  @override
  Future<AuthUser?> signInWithPassword({
    required String email,
    required String password,
    String? captchaToken,
  }) async {
    _current = AuthUser(id: _idForEmail(email), email: email);
    await _persist();
    _controller.add(_current);
    return _current;
  }

  @override
  Future<AuthUser?> signUp({
    required String email,
    required String password,
    String? captchaToken,
  }) async {
    _current = AuthUser(id: _idForEmail(email), email: email);
    await _persist();
    _controller.add(_current);
    return _current;
  }

  @override
  Future<void> resendSignupConfirmation({
    required String email,
    String? captchaToken,
  }) async {
    // Fake mode — no mail is sent.
  }

  @override
  Future<void> signOut() async {
    _current = null;
    await _persist();
    _controller.add(null);
  }

  @override
  Stream<void> get onPasswordRecovery => const Stream.empty();

  @override
  Future<void> sendPasswordReset({
    required String email,
    String? captchaToken,
  }) async {
    // Fake mode — no-op, sadece UI flow için.
  }

  @override
  Future<void> updatePassword({required String newPassword}) async {
    // Fake mode — no-op, sadece UI flow için.
  }

  @override
  Future<void> deleteAccount({String? idempotencyKey}) async {
    _current = null;
    await _persist();
    _controller.add(null);
  }

  Future<void> _restore() async {
    final meta = HiveService.readAppMeta() ?? {};
    final raw = meta['e2eAuthUser'];
    if (raw is Map) {
      final id = raw['id']?.toString();
      final email = raw['email']?.toString();
      if (id != null && email != null) {
        _current = AuthUser(id: id, email: email);
      }
    }
  }

  Future<void> _persist() async {
    final meta = HiveService.readAppMeta() ?? {};
    final value = _current == null
        ? null
        : {'id': _current!.id, 'email': _current!.email};
    await HiveService.writeAppMeta({...meta, 'e2eAuthUser': value});
  }

  String _idForEmail(String email) => 'e2e_${email.hashCode}';
}
