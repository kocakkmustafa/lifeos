// L2-118: gelen bağlantı hesabı sessizce değiştiremez. Üretimdeki auth
// seçenekleri + kilitli SDK'nın gerçek bağlantı dinleyicisi; yalnız HTTP ve
// platform kanalı sahtedir.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/auth/auth_link.dart';
import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/core/services/supabase_service.dart';

const _links = EventChannel('com.llfbandit.app_links/events');

/// Uydurma, imzasız jeton. Çalışırken kurulur: kaynakta jeton biçimli dize yok.
String _sahteJeton() {
  String parca(Map<String, Object?> m) =>
      base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
  return '${parca({})}.${parca({'exp': 4102444800})}.x';
}

/// Tam bir örtük (implicit) oturum: SDK bunu PKCE akışında da kabul eder.
final _oturum =
    'access_token=${_sahteJeton()}&refresh_token=saldirgan'
    '&expires_in=3600&token_type=bearer';

class _PkceDeposu extends GotrueAsyncStorage {
  final _degerler = <String, String>{};
  @override
  Future<String?> getItem({required String key}) async => _degerler[key];
  @override
  Future<void> setItem({required String key, required String value}) async =>
      _degerler[key] = value;
  @override
  Future<void> removeItem({required String key}) async => _degerler.remove(key);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockStreamHandlerEventSink platform;
  late List<String> istekler;
  late List<Object> akisHatalari;
  late List<Object> yakalanmayan;

  const kullanici = {
    'id': 'user-x',
    'aud': 'authenticated',
    'created_at': '2026-10-01T00:00:00Z',
    'app_metadata': <String, Object?>{},
    'user_metadata': <String, Object?>{},
  };

  Future<http.Response> yanit(http.Request r) async {
    istekler.add('${r.method} ${r.url.path}');
    final govde = r.url.path.endsWith('/user')
        ? kullanici
        : {
            'access_token': _sahteJeton(),
            'refresh_token': 'r',
            'token_type': 'bearer',
            'expires_in': 3600,
            'user': kullanici,
          };
    return http.Response(
      jsonEncode(govde),
      200,
      headers: {'content-type': 'application/json'},
      request: r,
    );
  }

  /// [adres] işletim sisteminden gelmiş gibi SDK dinleyicisine verilir.
  /// [eskiKapali] boşsa üretimdeki seçenekler olduğu gibi kullanılır.
  Future<Session?> ac(String adres, {bool? eskiKapali}) async {
    istekler = [];
    akisHatalari = [];
    yakalanmayan = [];
    SharedPreferences.setMockInitialValues({});
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockStreamHandler(
      _links,
      MockStreamHandler.inline(onListen: (_, sink) => platform = sink),
    );
    addTearDown(() => messenger.setMockStreamHandler(_links, null));

    Session? oturum;
    await runZonedGuarded(() async {
      await Supabase.initialize(
        url: 'https://lifeos-auth-fixture.invalid',
        publishableKey: 'fixture-publishable-key',
        httpClient: MockClient(yanit),
        authOptions: SupabaseService.authOptions.copyWith(
          autoRefreshToken: false,
          localStorage: const EmptyLocalStorage(),
          pkceAsyncStorage: _PkceDeposu(),
          detectSessionInUriPredicate: eskiKapali == null
              ? null
              : (uri) => isAuthCallbackLink(uri, oldLinksClosed: eskiKapali),
        ),
        debug: false,
      );
      final auth = Supabase.instance.client.auth;
      final sub = auth.onAuthStateChange.listen(
        (_) {},
        onError: (Object e, StackTrace _) => akisHatalari.add(e),
      );
      // Uygulamanın kendi isteği: PKCE doğrulayıcısını cihazda bırakır.
      await auth.resetPasswordForEmail('a@example.test');
      istekler.clear();
      platform.success(adres);
      await Future<void>.delayed(const Duration(milliseconds: 100));
      oturum = auth.currentSession;
      await sub.cancel();
      await Supabase.instance.dispose();
    }, (e, _) => yakalanmayan.add(e));
    return oturum;
  }

  for (final adres in [
    'https://links.yulalab.com/lifeos/auth/x#$_oturum',
    'https://links.yulalab.com/lifeos/auth/confirm?$_oturum&type=recovery',
    'https://links.yulalab.com/lifeos/auth/confirm?code=abc',
    'http://evil.com/lifeos/auth/confirm#$_oturum',
    'io.supabase.lifeos://login-callback#$_oturum',
    'io.supabase.lifeos://login-callback?code=abc#$_oturum',
    'io.supabase.lifeos://login-callback?access%5Ftoken=x&code=abc',
    'io.supabase.lifeos://login-callback?code=abc#refresh_token=x',
    'https://links.yulalab.com/lifeos/auth/confirm?token_hash=%FF',
    'io.supabase.lifeos://login-callback?code=%FF',
    'io.supabase.lifeos://login-callback#code=%FF',
  ]) {
    test('oturum açmaz, ağa çıkmaz, istisna sızdırmaz: $adres', () async {
      expect(await ac(adres), isNull);
      expect(istekler, isEmpty);
      expect(yakalanmayan, isEmpty);
    });
  }

  test('özel şema + PKCE kodu bugünkü gibi oturum açar', () async {
    final oturum = await ac('io.supabase.lifeos://reset-password?code=abc');
    expect(oturum?.user.id, 'user-x');
    expect(istekler, ['POST /auth/v1/token']);
    expect(yakalanmayan, isEmpty);
  });

  test('özel şema + hata bugünkü gibi akışa düşer, oturum açmaz', () async {
    final oturum = await ac(
      'io.supabase.lifeos://reset-password#error=access_denied'
      '&error_code=otp_expired&error_description=expired',
    );
    expect(oturum, isNull);
    expect(istekler, isEmpty);
    expect(akisHatalari.single, isA<AuthException>());
    expect(yakalanmayan, isEmpty);
  });

  for (final adres in const [
    'io.supabase.lifeos://login-callback?code=abc',
    'io.supabase.lifeos://reset-password?code=abc',
    'io.supabase.lifeos://reset-password#error=access_denied'
        '&error_code=otp_expired&error_description=expired',
  ]) {
    test('eski bağlantılar kapalı: SDK dokunmaz: $adres', () async {
      expect(await ac(adres, eskiKapali: true), isNull);
      expect(istekler, isEmpty);
      expect(akisHatalari, isEmpty);
      expect(yakalanmayan, isEmpty);
    });
  }

  test('üretimdeki seçenek derleme anahtarını izler', () {
    final sorgu = SupabaseService.authOptions.detectSessionInUriPredicate!;
    expect(
      sorgu(Uri.parse('io.supabase.lifeos://login-callback?code=abc')),
      !kOldAuthLinksClosed,
    );
  });
}
