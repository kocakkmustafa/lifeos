import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// L2-024 · bekçi: bağlantı açabilen her istemci bu listede ve gerekçesi yazılı.
//
// Kırmızıysa: yeni istemci açılışta (ilk ekran kullanılmadan) çalışabiliyor mu?
// Çalışıyorsa `StartNetworkGate` arkasına al ([_start]). Yalnız kullanıcı
// eylemiyle ya da ilk ekrandan sonra çalışıyorsa [_later]a gerekçesiyle ekle.

/// Bağlantı açan çağrılar.
final _clients = RegExp(
  r'\bhttp\s*\.\s*(Client\(|get\(|post\(|put\(|patch\(|delete\(|head\(|read\(|readBytes\()'
  r'|\b(IOClient|HttpClient|WebSocketChannel|WebViewController|Dio|NetworkImage|NetworkAssetBundle)\('
  r'|\b(WebSocket|RawSocket|Socket|SecureSocket|RawDatagramSocket)\s*\.\s*\w+\('
  r'|\bInternetAddress\.lookup\(|\bImage\.network\(|\bGoogleFonts\.'
  r'|\bGoTrueClient\(|\bSupabaseClient\('
  r'|\bSupabase\.initialize\(|\bSentryFlutter\.init\b|\bInAppPurchase\.instance\b'
  r'|\bInAppReview\.instance\b|\.realtime\b|\bRealtimeChannel\b'
  r'|\bStartGatedHttpClient(\.failing)?\(|\bHttpClient\.new\b|\.send\(\)'
  r'|\.channel\(|\.stream\(\s*primaryKey|\bPdfGoogleFonts\.|\bFileDownloader\('
  // Takma adsız `package:http` çağrıları yukarıdaki kalıba uymaz.
  r"|package:http/[\w/]+\.dart'(?! as http;)",
);

/// Açılışta bağlanan istemciler → izin okumasını beklediğini gösteren satır:
/// (dosya, aranan ifade).
const _start = <String, (String, String)>{
  // Oturum yenileme, eşitleme, yetki okuma: hepsi bu istemciden geçer.
  'lib/core/services/supabase_service.dart': (
    'lib/core/services/supabase_service.dart',
    // Uygulamanın istemcisi ve bağlantı harcayan istemci: ikisi de.
    // L2-117: the app client may be wrapped by the abandon wrapper only.
    r'\bSupabase\.initialize\([\s\S]*?httpClient:\s*'
        r'(?:AbandonableAuthHttpClient\()?StartGatedHttpClient\(\)'
        r'[\s\S]*\bGoTrueClient\([^;]*?httpClient:\s*StartGatedHttpClient\(\)',
  ),
  // Mağaza: sağlayıcı ilk okunduğunda bağlanır; açılışta okuyan tek yer.
  'lib/core/services/subscription_service.dart': (
    'lib/app/app.dart',
    r'await StartNetworkGate\.opened;\s*if \(!mounted\) return;\s*'
        r'await ref\.read\(subscriptionServiceProvider\)\.initialize\(\);',
  ),
  // Çökme raporu: izin kaydı okunduktan sonra ve yalnız izin varsa başlar.
  'lib/core/services/crash_reporting_runtime.dart': (
    'lib/features/system/recovery/boot_preparation.dart',
    r'HiveService\.init\(\)[\s\S]*'
        r'CrashReportingRuntime\.apply\(crashReportingAllowed\(\)\)',
  ),
  // İzin eşitlemesi hesap belli olunca başlar.
  'lib/app/di/ai_gateway_providers.dart': (
    'lib/app/di/ai_gateway_providers.dart',
    r'client = StartGatedHttpClient\.failing\(\)',
  ),
  // Kapının kendisi (sardığı istemci).
  'lib/core/privacy/start_network_gate.dart': (
    'lib/core/privacy/start_network_gate.dart',
    r'await StartNetworkGate\.opened',
  ),
};

/// Açılışta çalışmayan istemciler: hangi eylem başlatır.
const _later = <String, String>{
  'lib/core/services/password_update_transport.dart': 'parola değiştirme',
  'lib/app/di/provider_credential_providers.dart':
      'anahtar denemesi ve kullanıcının istediği açık veri',
  'lib/features/brain/integrations/http_public_data_gateway.dart':
      'ilk ekrandan sonra açık veri (kur, hava)',
  'lib/core/services/review_prompt_service.dart': 'tamamlanan rutin',
  'lib/features/auth/turnstile_widget.dart': 'giriş ekranı doğrulaması',
};

/// Kendi başına bağlanan paket aileleri: eklenirse açılış sırası yeniden
/// düşünülmeli.
final _packages = RegExp(
  r'^  (\w*(firebase|analytics|remote_config|crashlytics|telemetry|posthog|'
  r'amplitude|mixpanel|segment|onesignal|appsflyer|adjust|facebook|datadog|'
  r'bugsnag|instabug|launchdarkly|statsig|admob|google_mobile_ads|'
  r'cronet|cupertino_http|web_socket|grpc)\w*|dio):',
  multiLine: true,
);

String _code(File file) => file
    .readAsLinesSync()
    .where((line) => !line.trimLeft().startsWith('//'))
    .join('\n');

/// Android'e doğrudan eklenen yerel kitaplıklar (metin tanıma cihazda koşar).
///
/// L2-165: play-services-wearable talks to a paired watch through Google Play
/// services. `WearIntentBridge` asks for a client only after Dart's `owner`
/// call (kWatchIntents), and `WearLaterService` is woken by a message of the
/// watch, never by the start of the app.
const _nativeDependencies = {
  'cz.adaptech.tesseract4android:tesseract4android',
  'com.google.android.gms:play-services-wearable',
};

void main() {
  final found = {
    for (final file
        in Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart')))
      if (_clients.hasMatch(_code(file))) file.path.replaceAll(r'\', '/'),
  };

  test('bağlantı açabilen her istemci listede', () {
    expect(found, {..._start.keys, ..._later.keys});
  });

  test('açılışta bağlananlar izin okumasını bekler', () {
    for (final MapEntry(key: client, value: (file, wait)) in _start.entries) {
      expect(
        RegExp(wait).hasMatch(_code(File(file))),
        isTrue,
        reason: '$client: $file içinde bekleme yok',
      );
    }
  });

  test('kapıyı yalnız izin okuması açar', () {
    final openers = {
      for (final file
          in Directory('lib')
              .listSync(recursive: true)
              .whereType<File>()
              .where((f) => f.path.endsWith('.dart')))
        if (_code(file).contains('StartNetworkGate.openAfterRead('))
          file.path.replaceAll(r'\', '/'),
    };
    expect(openers, {'lib/core/privacy/consent_store.dart'});
  });

  test('yeni yerel Android kitaplığı: açılışta bağlanıyor mu bakılır', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    expect({
      for (final m in RegExp(
        r'^\s*(?:implementation|api|runtimeOnly)\("([^":]+:[^":]+)',
        multiLine: true,
      ).allMatches(gradle))
        m[1],
    }, _nativeDependencies);
  });

  test('kendi başına bağlanan ölçüm / uzak ayar paketi yok', () {
    expect(
      _packages
          .allMatches(File('pubspec.yaml').readAsStringSync())
          .map((m) => m[1]),
      isEmpty,
    );
  });
}
