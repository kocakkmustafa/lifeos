// L2-118: the stored session could not be read at start. "Retry" on the link
// screen calls `prepareEmailLinks()`; that call has to read it again.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/config/supabase_config.dart';
import 'package:lifeos/core/auth/auth_link.dart';
import 'package:lifeos/core/privacy/start_network_gate.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';

const _key = 'supabase.auth.token';

String _session(String id) {
  String part(Map<String, Object?> json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  final exp = DateTime.now().millisecondsSinceEpoch ~/ 1000 + 7200;
  return jsonEncode({
    'access_token':
        '${part({'alg': 'HS256'})}.${part({'sub': id, 'exp': exp})}.x',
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

/// Counts connections; nothing leaves the test.
class _NoNetwork extends HttpOverrides {
  int clients = 0;
  int requests = 0;
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    clients++;
    return _NoClient(() => requests++);
  }
}

class _NoClient extends Fake implements HttpClient {
  _NoClient(this.onRequest);
  final void Function() onRequest;
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async {
    onRequest();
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
    messenger.setMockMethodCallHandler(channel, (call) async {
      final key = (call.arguments as Map?)?['key'] as String?;
      switch (call.method) {
        case 'read':
          if (locked && key == _key) {
            throw PlatformException(code: '-25308', message: 'locked');
          }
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
    expect(network.requests, 0);
  });

  test('nothing stored: nobody is signed in, and that is known', () async {
    expect(await service.prepareEmailLinks(), isFalse);
    secure.clear();
    locked = false;
    expect(await service.prepareEmailLinks(), isTrue);
    expect(service.currentUser, isNull);
  });

  test('a damaged record counts as none, like at start', () async {
    expect(await service.prepareEmailLinks(), isFalse);
    secure[_key] = '{damaged';
    locked = false;
    expect(await service.prepareEmailLinks(), isTrue);
    expect(service.currentUser, isNull);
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

  test(
    'the link request waits for the consent read like every other',
    () async {
      locked = false;
      secure.clear();
      expect(await service.prepareEmailLinks(), isTrue);
      unawaited(
        service
            .openEmailLink(
              const AuthLink(tokenHash: 'fixture', type: 'recovery'),
              replacing: null,
            )
            .then<void>((_) {}, onError: (_) {}),
      );
      await pumpEventQueue();
      expect(network.requests, 0);
    },
  );
}
