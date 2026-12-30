// L2-024: GERÇEK açılış (`main()`), en alttaki HTTP katmanı kayıt altında.
//
// İzin kayıtları ve hata günlüğü ayarı okunmadan hiçbir bağlantı kurulmaz:
// sağlam depoda okuma bitene kadar, kilitli ya da bozuk depoda hiç. Cihazda
// süresi dolmuş bir oturum vardır; istemci onu ilk fırsatta ağdan yenilemek
// ister, yani kapı olmasa istek görünür.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
// Comes with in_app_purchase; only this test names it.
// ignore: depend_on_referenced_packages
import 'package:in_app_purchase_platform_interface/in_app_purchase_platform_interface.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/config/supabase_config.dart';
import 'package:lifeos/core/database/db_instance_guard.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/privacy/start_network_gate.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/system/recovery/recovery_screen.dart';
import 'package:lifeos/main.dart' as app;

import '../helpers/delete_when_quiet.dart';

const _hiveKeyName = 'lifeos_hive_encryption_key';

class _Paths extends PathProviderPlatform {
  _Paths(this.root);
  final Directory root;
  Future<String> _dir(String name) async =>
      (Directory('${root.path}/$name')..createSync()).path;
  @override
  Future<String?> getApplicationDocumentsPath() => _dir('documents');
  @override
  Future<String?> getTemporaryPath() => _dir('cache');
  @override
  Future<String?> getApplicationSupportPath() => _dir('support');
}

/// Bir bağlantı olayı ve o anda izin kutusunun açık olup olmadığı.
typedef _Event = ({String what, bool consentReadable});

class _RecordingOverrides extends HttpOverrides {
  _RecordingOverrides(this.record);
  final void Function(String) record;
  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      _RecordingClient(record);
}

/// `dart:io` istemcisinin yerine geçer: isteği yazar, ağa çıkmaz.
class _RecordingClient implements HttpClient {
  _RecordingClient(this.record);
  final void Function(String) record;

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async {
    record('$method ${url.host}${url.path}');
    throw const SocketException('offline test');
  }

  @override
  void close({bool force = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.isSetter) return null;
    record('${invocation.memberName}');
    throw const SocketException('offline test');
  }
}

/// The store plugin keeps one connection for the whole process, so only the
/// first case would see it being made. This stands in until a case asks for the
/// store and then connects anew, as a fresh process does.
class _FreshStore extends InAppPurchasePlatform {
  @override
  Future<bool> isAvailable() {
    InAppPurchaseAndroidPlatform.registerPlatform();
    return InAppPurchasePlatform.instance.isAvailable();
  }
}

String _expiredSession() {
  String part(Map<String, Object?> json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  final past = DateTime.now().millisecondsSinceEpoch ~/ 1000 - 86400;
  final token = [
    part({'alg': 'HS256', 'typ': 'JWT'}),
    part({'sub': 'start-user', 'exp': past}),
    'x',
  ].join('.');
  return jsonEncode({
    'access_token': token,
    'refresh_token': 'r',
    'token_type': 'bearer',
    'expires_in': 3600,
    'user': {
      'id': 'start-user',
      'aud': 'authenticated',
      'created_at': '2026-01-01T00:00:00Z',
      'app_metadata': <String, Object?>{},
      'user_metadata': <String, Object?>{},
    },
  });
}

void main() {
  final binding = LiveTestWidgetsFlutterBinding.ensureInitialized();
  // Uygulama kendi karelerini çizer (gerçek zaman).
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  final messenger = binding.defaultBinaryMessenger;
  const secureChannel = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  late Directory root;
  late PathProviderPlatform previousPaths;
  late Map<String, String> secure;
  late List<_Event> events;

  /// Hive anahtarının okunması: sağlam (null), bekletilen ya da hata veren.
  Future<void> Function()? onHiveKeyRead;
  late int hiveKeyReads;

  void record(String what) => events.add((
    what: what,
    consentReadable: HiveService.isSecureSettingsOpen,
  ));

  List<String> beforeRead() => [
    for (final e in events)
      if (!e.consentReadable) e.what,
  ];
  // Her testin kendi sunucu adı var: önceki testten kalan istek sayılmaz.
  var run = 0;
  bool refreshed() =>
      events.any((e) => e.what.contains('start$run.invalid/auth/v1/token'));
  bool store() => events.any((e) => e.what.startsWith('store '));

  Future<void> until(bool Function() done, String what) async {
    final clock = Stopwatch()..start();
    while (!done()) {
      if (clock.elapsed > const Duration(seconds: 90)) {
        fail('beklenen: $what; olaylar: $events');
      }
      binding.scheduleFrame();
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  }

  Future<void> settle() => Future<void>.delayed(const Duration(seconds: 3));

  /// Gerçek açılışı koşar; sonunda ekranı ve süreç durumunu bırakır.
  void startTest(String name, Future<void> Function(WidgetTester) body) {
    testWidgets(name, timeout: const Timeout(Duration(minutes: 5)), (
      tester,
    ) async {
      final flutterError = FlutterError.onError;
      final platformError = PlatformDispatcher.instance.onError;
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      HttpOverrides.global = _RecordingOverrides(record);
      try {
        await app.main();
        await body(tester);
      } finally {
        await tester.pumpWidget(const SizedBox());
        SyncService.stopBackground();
        await SupabaseService.debugReset();
        FlutterError.onError = flutterError;
        PlatformDispatcher.instance.onError = platformError;
        debugDefaultTargetPlatformOverride = null;
      }
    });
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    EncryptionKeyManager.disableDevFallbackForTesting = true;
    HiveEncryptionService.disableDevFallbackForTesting = true;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    HiveService.debugResetInitializedForTesting();
    BackupLifecycle.debugResetForTesting();
    DbInstanceGuard.reset();
    StartNetworkGate.debugReset();
    InAppPurchasePlatform.instance = _FreshStore();
    // As on a phone: the start asks the store whether it is there.
    SubscriptionService.debugStoreSupportedOverride = true;
    SupabaseConfig.debugOverride = (
      url: 'https://start${++run}.invalid',
      key: 'publishable',
    );
    root = Directory.systemTemp.createTempSync('lifeos_start_net_');
    previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(root);
    events = [];
    hiveKeyReads = 0;
    onHiveKeyRead = null;
    secure = {'supabase.auth.token': _expiredSession()};
    messenger.setMockMethodCallHandler(secureChannel, (call) async {
      final args = (call.arguments as Map?) ?? const {};
      final key = args['key'] as String?;
      switch (call.method) {
        case 'read':
          if (key == _hiveKeyName) {
            hiveKeyReads++;
            await onHiveKeyRead?.call();
          }
          return secure[key];
        case 'write':
          secure[key!] = args['value'] as String;
        case 'delete':
          secure.remove(key);
        case 'readAll':
          return Map.of(secure);
        case 'containsKey':
          return secure.containsKey(key);
      }
      return null;
    });
    // Mağaza ve çökme raporu yerel taraftan bağlanır: kanal mesajı olaydır.
    messenger.allMessagesHandler = (channel, handler, message) {
      if (channel.contains('in_app_purchase')) record('store $channel');
      if (channel.contains('sentry')) record('sentry $channel');
      return handler == null
          ? messenger.delegate.send(channel, message)
          : handler(message);
    };
  });

  tearDown(() async {
    messenger.allMessagesHandler = null;
    messenger.setMockMethodCallHandler(secureChannel, null);
    HttpOverrides.global = null;
    SupabaseConfig.debugOverride = null;
    PathProviderPlatform.instance = previousPaths;
    await closeHiveWhenQuiet();
    EncryptionKeyManager.disableDevFallbackForTesting = false;
    HiveEncryptionService.disableDevFallbackForTesting = false;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    HiveService.debugResetInitializedForTesting();
    StartNetworkGate.debugReset();
    SubscriptionService.debugStoreSupportedOverride = null;
    // Gerçek açılışın yazıcıları kapanırken bir dosya daha bırakabilir.
    await deleteWhenQuiet(root);
  });

  startTest('sağlam depo: önce izin okunur, sonra oturum yenilenir ve mağaza '
      'bağlanır', (tester) async {
    await until(refreshed, 'oturum yenileme');
    await until(store, 'mağaza bağlantısı');
    expect(beforeRead(), isEmpty);
  });

  group('okuma sürerken', () {
    late Completer<void> hold;
    setUp(() {
      hold = Completer<void>();
      onHiveKeyRead = () => hold.future;
    });

    startTest('hiçbir olay yok; okuma bitince başlar', (tester) async {
      await until(() => hiveKeyReads > 0, 'depo açılışı');
      await settle();
      expect(events, isEmpty);
      hold.complete();
      await until(refreshed, 'oturum yenileme');
      expect(beforeRead(), isEmpty);
    });
  });

  group('kilitli depo', () {
    late bool locked;
    setUp(() {
      locked = true;
      onHiveKeyRead = () async {
        if (locked) throw PlatformException(code: '-25308', message: 'locked');
      };
    });

    startTest('hiçbir olay yok; «Tekrar dene» başarılı olunca başlar', (
      tester,
    ) async {
      final recovery = find.byType(RecoveryScreen);
      await until(() => recovery.evaluate().isNotEmpty, 'kurtarma ekranı');
      await settle();
      expect(events, isEmpty);
      locked = false;
      tester.widget<RecoveryScreen>(recovery).onRetry();
      await until(refreshed, 'oturum yenileme');
      expect(beforeRead(), isEmpty);
    });
  });

  group('bozuk depo', () {
    startTest('kutu açılamıyor: hiçbir olay yok', (tester) async {
      final recovery = find.byType(RecoveryScreen);
      await until(() => recovery.evaluate().isNotEmpty, 'kurtarma ekranı');
      await settle();
      expect(events, isEmpty);
    });

    setUp(() {
      // Kutunun yerinde bir klasör var: dosya açılamaz.
      Directory(
        '${root.path}/support/secure_settings.hive',
      ).createSync(recursive: true);
    });
  });

  group('kutunun içi bozuk', () {
    setUp(() {
      File('${root.path}/support/secure_settings.hive')
        ..createSync(recursive: true)
        ..writeAsBytesSync(List.filled(512, 0x5a));
    });

    startTest('okuma denenmeden olay yok', (tester) async {
      await until(
        () => refreshed() || find.byType(RecoveryScreen).evaluate().isNotEmpty,
        'açılışın sonucu',
      );
      await settle();
      expect(beforeRead(), isEmpty);
    });
  });
}
