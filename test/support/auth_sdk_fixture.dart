import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import 'package:lifeos/core/auth/auth_link.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/scope_service.dart';

/// Real locked GoTrue/Supabase session handling, with HTTP as the only double.
/// No provider, account, secure storage, or external network is used.
class AuthSdkFixture {
  static const origin = 'https://lifeos-auth-fixture.invalid';
  static const publishableKey = 'fixture-publishable-key';
  static const password = 'Fixture-Password1!';

  final updateEntered = Completer<void>();
  final releaseUpdate = Completer<void>();
  final requests = <http.Request>[];
  final events = <AuthChangeEvent>[];
  final streamErrors = <Object>[];
  late final MockClient httpClient = MockClient(_respond);
  late final SupabaseClient client;
  late final SupabaseAuthService service;
  StreamSubscription<AuthState>? _eventsSubscription;
  StreamSubscription<AuthUser?>? _scopeSubscription;
  String responseUserId = 'user-a';
  Object? updateFailure;
  Object? logoutFailure;

  /// Answer of `POST /verify` (e-mail link): the account, or a refusal.
  String verifyUserId = 'user-b';
  int verifyStatus = 200;
  Map<String, dynamic> verifyRefusal = const {};
  Future<void> Function()? onVerify;

  /// The server accepts the link but sends no session.
  bool verifyWithoutSession = false;

  /// The session of the link is over already (this phone's clock runs ahead).
  bool verifyExpired = false;
  Future<void> Function()? onRefresh;

  /// Answers database reads (`/rest/v1/...`); none are expected without it.
  Future<http.Response> Function(http.Request request)? onRest;

  /// The server ended the session: it no longer knows the refresh token.
  bool sessionEnded = false;
  bool autoRefresh = false;
  GotrueAsyncStorage? pkceStorage;
  int updateStatus = 200;
  int _sessionSequence = 0;
  final _refreshUsers = <String, String>{};
  final _refreshSessions = <String, String>{};
  int updateCalls = 0;
  Map<String, dynamic>? updateResponse;

  Future<void> initialize() async {
    SharedPreferences.setMockInitialValues({});
    ScopeService.setCurrentUserId(null);
    await Supabase.initialize(
      url: origin,
      publishableKey: publishableKey,
      httpClient: httpClient,
      authOptions: FlutterAuthClientOptions(
        autoRefreshToken: autoRefresh,
        detectSessionInUri: false,
        localStorage: const EmptyLocalStorage(),
        pkceAsyncStorage: pkceStorage,
      ),
      debug: false,
    );
    client = Supabase.instance.client;
    service = SupabaseAuthService(
      linkClient: (app) => GoTrueClient(
        url: '$origin/auth/v1',
        headers: {...app.auth.headers},
        autoRefreshToken: false,
        httpClient: httpClient,
      ),
    );
    _eventsSubscription = client.auth.onAuthStateChange.listen(
      (state) => events.add(state.event),
      onError: (Object error, StackTrace _) => streamErrors.add(error),
    );
    _scopeSubscription = service.onAuthStateChange.listen(
      (user) => ScopeService.setCurrentUserId(user?.id),
      onError: (Object error, StackTrace _) => streamErrors.add(error),
    );
    await authAs('user-a');
    events.clear();
    requests.clear();
  }

  Future<void> authAs(String id) async {
    await service.signInWithPassword(
      email: '$id@example.test',
      password: password,
    );
    // Drain the SDK's asynchronous BehaviorSubject notification.
    await Future<void>.value();
  }

  /// Opens a reset link of [id] in place of whoever is signed in.
  Future<void> recoverAs(String id) async {
    verifyUserId = id;
    await service.openEmailLink(
      const AuthLink(tokenHash: 'fixture-hash', type: 'recovery'),
      replacing: service.currentUser?.id,
    );
    await Future<void>.value();
  }

  Future<Object?> updatePassword() => http.runWithClient(
    () => service
        .updatePassword(newPassword: password)
        .then<Object?>(
          (_) => null,
          onError: (Object error, StackTrace _) => error,
        ),
    () => httpClient,
  );

  Future<void> dispose() async {
    if (!releaseUpdate.isCompleted) releaseUpdate.complete();
    await _scopeSubscription?.cancel();
    await _eventsSubscription?.cancel();
    await Supabase.instance.dispose();
    ScopeService.setCurrentUserId(null);
  }

  Map<String, dynamic> user(String id, {bool updated = false}) => {
    'id': id,
    'email': '$id@example.test',
    'aud': 'authenticated',
    'created_at': '2026-10-01T00:00:00Z',
    'app_metadata': <String, Object?>{},
    'user_metadata': {'fixture_password_response': updated},
  };

  Map<String, dynamic> _session(
    String id, {
    String? sessionId,
    bool expired = false,
  }) {
    String encode(Object value) =>
        base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
    final expiry = DateTime.now().add(Duration(hours: expired ? -1 : 2));
    final sequence = ++_sessionSequence;
    final authSession = sessionId ?? 'fixture-$sequence';
    final refreshToken = 'fixture-refresh-$id-$sequence';
    _refreshUsers[refreshToken] = id;
    _refreshSessions[refreshToken] = authSession;
    final token =
        '${encode({'alg': 'HS256'})}.'
        '${encode({'sub': id, 'session_id': authSession, 'fixture_sequence': sequence, 'exp': expiry.millisecondsSinceEpoch ~/ 1000})}.'
        'fixture-signature';
    return {
      'access_token': token,
      'refresh_token': refreshToken,
      'token_type': 'bearer',
      'expires_in': 7200,
      'user': user(id),
    };
  }

  Future<http.Response> _respond(http.Request request) async {
    if (request.url.host != 'lifeos-auth-fixture.invalid') {
      throw StateError('Unexpected fixture origin');
    }
    requests.add(request);
    final path = request.url.path;
    if (request.method == 'POST' && path == '/auth/v1/token') {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      if (request.url.queryParameters['grant_type'] == 'refresh_token') {
        final token = body['refresh_token'] as String;
        await onRefresh?.call();
        if (sessionEnded) {
          return _reply(request, {
            'code': 400,
            'error_code': 'refresh_token_not_found',
            'msg': 'Invalid Refresh Token: Refresh Token Not Found',
          }, status: 400);
        }
        return _reply(
          request,
          _session(_refreshUsers[token]!, sessionId: _refreshSessions[token]),
        );
      }
      if (request.url.queryParameters['grant_type'] == 'pkce') {
        await onVerify?.call();
        return _reply(request, _session(verifyUserId));
      }
      final id = (body['email'] as String).split('@').first;
      return _reply(request, _session(id));
    }
    if (request.method == 'POST' && path == '/auth/v1/recover') {
      return _reply(request, <String, Object?>{});
    }
    if (request.method == 'POST' && path == '/auth/v1/verify') {
      await onVerify?.call();
      return verifyStatus == 200
          ? _reply(
              request,
              verifyWithoutSession
                  ? user(verifyUserId)
                  : _session(verifyUserId, expired: verifyExpired),
            )
          : _reply(request, verifyRefusal, status: verifyStatus);
    }
    if (request.method == 'PUT' && path == '/auth/v1/user') {
      updateCalls++;
      if (!updateEntered.isCompleted) updateEntered.complete();
      await releaseUpdate.future;
      if (updateFailure != null) throw updateFailure!;
      return _reply(
        request,
        updateResponse ?? user(responseUserId, updated: true),
        status: updateStatus,
      );
    }
    if (request.method == 'POST' && path == '/auth/v1/logout') {
      if (logoutFailure != null) throw logoutFailure!;
      return _reply(request, <String, Object?>{});
    }
    if (path.startsWith('/rest/v1/') && onRest != null) {
      final reply = await onRest!(request);
      // PostgREST reads the originating request while decoding a response.
      return http.Response.bytes(
        reply.bodyBytes,
        reply.statusCode,
        headers: reply.headers,
        request: request,
      );
    }
    throw StateError('Unexpected fixture request: ${request.method} $path');
  }

  http.Response _reply(http.Request request, Object body, {int status = 200}) =>
      http.Response(
        jsonEncode(body),
        status,
        headers: {'content-type': 'application/json'},
        request: request,
      );
}
