// L2-118: the stored session could not be read at start. "Retry" on the link
// screen calls `prepareEmailLinks()`; that call has to read it again.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import 'package:lifeos/config/supabase_config.dart';
import 'package:lifeos/core/auth/auth_link.dart';
import 'package:lifeos/core/privacy/start_network_gate.dart';
import 'package:lifeos/core/services/auth_failure.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';

const _key = 'supabase.auth.token';

const _link = AuthLink(tokenHash: 'fixture', type: 'recovery');

String _session(String id, {String? sessionId}) {
  String part(Map<String, Object?> json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  final exp = DateTime.now().millisecondsSinceEpoch ~/ 1000 + 7200;
  return jsonEncode({
    'access_token':
        '${part({'alg': 'HS256'})}.${part({'sub': id, 'exp': exp, 'session_id': ?sessionId})}.x',
    'refresh_token': 'r',
    'token_type': 'bearer',
    'expires_in': 7200,
    'user': {
      'id': id,
      'aud': 'authenticated',
      'created_at': '2026-01-01T00:00:00Z',
      'app_metadata': <String, Object?>{},
      'user_metadata': <String, Object?>{},
    },
  });
}

/// Records requests; nothing leaves the test.
class _NoNetwork extends HttpOverrides {
  final requests = <String>[];
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return _NoClient(requests.add);
  }
}

class _NoClient extends Fake implements HttpClient {
  _NoClient(this.onRequest);
  final void Function(String) onRequest;
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async {
    onRequest('$method $url');
    throw const SocketException('offline test');
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  late Map<String, String> secure;
  late bool locked;
  Future<void> Function()? onRead;
  late _NoNetwork network;
  late SupabaseAuthService service;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    BackupLifecycle.debugResetForTesting();
    StartNetworkGate.debugReset();
    SupabaseConfig.debugOverride = (
      url: 'https://retry.invalid',
      key: 'publishable',
    );
    HttpOverrides.global = network = _NoNetwork();
    secure = {_key: _session('stored-user')};
    locked = true;
    onRead = null;
    messenger.setMockMethodCallHandler(channel, (call) async {
      final key = (call.arguments as Map?)?['key'] as String?;
      switch (call.method) {
        case 'read':
          if (locked && key == _key) {
            throw PlatformException(code: '-25308', message: 'locked');
          }
          if (key == _key) await onRead?.call();
          return secure[key];
        case 'write':
          secure[key!] = (call.arguments as Map)['value'] as String;
        case 'delete':
          secure.remove(key);
      }
      return null;
    });
    service = SupabaseAuthService();
  });

  tearDown(() async {
    await SupabaseService.initialize().then<void>((_) {}, onError: (_) {});
    await SupabaseService.debugReset();
    messenger.setMockMethodCallHandler(channel, null);
    HttpOverrides.global = null;
    SupabaseConfig.debugOverride = null;
  });

  test('retry reads the session again and keeps the client', () async {
    expect(await service.prepareEmailLinks(), isFalse);
    expect(await service.prepareEmailLinks(), isFalse, reason: 'still locked');
    final client = SupabaseService.client;
    final seen = <String?>[];
    final sub = service.onAuthStateChange.listen((u) => seen.add(u?.id));

    locked = false;
    expect(await service.prepareEmailLinks(), isTrue);
    expect(service.currentUser!.id, 'stored-user');
    await pumpEventQueue();
    await sub.cancel();
    expect(seen, contains('stored-user'), reason: 'listeners stay connected');
    expect(identical(SupabaseService.client, client), isTrue);
    expect(network.requests, isEmpty);
  });

  test('sync that was switched on starts after a good retry', () async {
    final dir = await Directory.systemTemp.createTemp('lifeos_sync_retry_');
    SyncService.debugCloudSyncAvailableOverride = true;
    ScopeService.setCurrentUserId('stored-user');
    addTearDown(() async {
      SyncService.stopBackground();
      SyncService.debugCloudSyncAvailableOverride = null;
      ScopeService.setCurrentUserId(null);
      await Hive.deleteFromDisk();
      await dir.delete(recursive: true);
    });
    await HiveService.initForTesting(dir.path);
    await SyncService.setEnabled(true);
    String? status() => HiveService.readScopedMeta()['syncStatus'] as String?;
    final before = status();

    await SyncService.startBackground(); // The app starts, the record is locked.
    await pumpEventQueue();
    expect(service.currentUser, isNull);
    expect(status(), before);

    locked = false;
    expect(await service.prepareEmailLinks(), isTrue);
    await pumpEventQueue();
    expect(SyncService.isEnabled, isTrue);
    expect(status(), isNot(before));
  });

  test('nothing stored: nobody is signed in, and that is known', () async {
    expect(await service.prepareEmailLinks(), isFalse);
    secure.clear();
    locked = false;
    final seen = <AuthUser?>[];
    final sub = service.onAuthStateChange.listen(seen.add);
    expect(await service.prepareEmailLinks(), isTrue);
    expect(service.currentUser, isNull);
    await pumpEventQueue();
    await sub.cancel();
    expect(seen, [null], reason: 'the first event of a start');
  });

  test('a damaged record counts as none, like at start', () async {
    expect(await service.prepareEmailLinks(), isFalse);
    secure[_key] = '{damaged';
    locked = false;
    expect(await service.prepareEmailLinks(), isTrue);
    expect(service.currentUser, isNull);
  });

  test('an account that signs in while a damaged record is cleared', () async {
    expect(await service.prepareEmailLinks(), isFalse);
    secure[_key] = '{}'; // Readable, but no session in it.
    locked = false;
    final auth = SupabaseService.client.auth;
    final restored = <String?>[];
    // The synchronous stream is SDK-internal; it shows the events in their order.
    // ignore: invalid_use_of_internal_member
    final sub = auth.onAuthStateChangeSync.listen((state) {
      if (state.event == AuthChangeEvent.signedOut) {
        auth.recoverSession(_session('newer-user')).ignore();
      } else if (state.event == AuthChangeEvent.initialSession) {
        restored.add(state.session?.user.id);
      }
    }, onError: (Object _) {});
    expect(await service.prepareEmailLinks(), isTrue);
    await pumpEventQueue();
    await sub.cancel();
    expect(service.currentUser!.id, 'newer-user');
    expect(restored, isEmpty, reason: 'a new sign-in is not a restored one');
  });

  test('an account that signed in meanwhile is not replaced', () async {
    expect(await service.prepareEmailLinks(), isFalse);
    await SupabaseService.client.auth.recoverSession(_session('newer-user'));
    await pumpEventQueue();
    secure[_key] = _session('stored-user');
    locked = false;
    expect(await service.prepareEmailLinks(), isTrue);
    expect(service.currentUser!.id, 'newer-user');
  });

  test('an account that signs in while the record is read stays', () async {
    expect(await service.prepareEmailLinks(), isFalse);
    locked = false;
    onRead = () =>
        SupabaseService.client.auth.recoverSession(_session('newer-user'));
    expect(await service.prepareEmailLinks(), isTrue);
    expect(service.currentUser!.id, 'newer-user');
  });

  test('the session of a link is stored, also for the same account', () async {
    locked = false;
    final linked = _session('stored-user', sessionId: 'from-link');
    final service = SupabaseAuthService(
      linkClient: (app) => GoTrueClient(
        url: 'https://retry.invalid/auth/v1',
        autoRefreshToken: false,
        httpClient: MockClient(
          (request) async => http.Response(
            linked,
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          ),
        ),
      ),
    );
    expect(await service.prepareEmailLinks(), isTrue);
    await service.openEmailLink(_link, replacing: 'stored-user');
    await pumpEventQueue();
    final stored = jsonDecode(secure[_key]!) as Map<String, dynamic>;
    expect(
      stored['access_token'],
      (jsonDecode(linked) as Map<String, dynamic>)['access_token'],
    );
  });

  test(
    'the link request waits for the consent read like every other',
    () async {
      final dir = await Directory.systemTemp.createTemp('lifeos_link_gate_');
      addTearDown(() async {
        await Hive.deleteFromDisk();
        await dir.delete(recursive: true);
      });
      await HiveService.initForTesting(dir.path);
      locked = false;
      secure.clear();
      expect(await service.prepareEmailLinks(), isTrue);
      final answer = expectLater(
        service.openEmailLink(_link, replacing: null),
        throwsA(isA<AuthFailure>()),
      );
      await pumpEventQueue();
      expect(network.requests, isEmpty);

      expect(StartNetworkGate.openAfterRead(), isTrue);
      await answer;
      expect(network.requests, ['POST https://retry.invalid/auth/v1/verify?']);
    },
  );
}
