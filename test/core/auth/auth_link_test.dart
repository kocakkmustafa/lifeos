// LIFE-239 dilim 1: saf bağlantı ayrıştırıcı tablo testi.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/auth/auth_link.dart';
import 'package:lifeos/core/config/runtime_flags.dart';

void main() {
  group('olumlu', () {
    test('signup', () {
      final l = parseAuthLink(
        Uri.parse(
          'https://links.yulalab.com/lifeos/auth/confirm'
          '?token_hash=abc_DEF-123&type=signup',
        ),
      );
      expect(l, isNotNull);
      expect(l!.tokenHash, 'abc_DEF-123');
      expect(l.type, 'signup');
    });

    test('recovery; toString token_hash taşımaz', () {
      final l = parseAuthLink(
        Uri.parse(
          'https://links.yulalab.com/lifeos/auth/confirm'
          '?type=recovery&token_hash=SECRETtoken',
        ),
      );
      expect(l?.type, 'recovery');
      expect(l.toString(), isNot(contains('SECRETtoken')));
    });

    // Posta şablonunun adresi: uygulama dili eklenebilir, sonda eğik çizgi yok.
    for (final type in ['signup', 'recovery']) {
      test('$type: lang eklenebilir, sondaki eğik çizgi kabul edilmez', () {
        const base = 'https://links.yulalab.com/lifeos/auth/confirm';
        final query = 'token_hash=abc_DEF-123&type=$type&lang=tr';
        final l = parseAuthLink(Uri.parse('$base?$query'));
        expect(l?.tokenHash, 'abc_DEF-123');
        expect(l?.type, type);
        expect(authLinkRedirect(Uri.parse('$base?$query')), kAuthLinkOpenPath);
        expect(parseAuthLink(Uri.parse('$base/?$query')), isNull);
      });
    }

    // Host büyük/küçük harfe duyarsızdır (RFC 3986); Uri.parse küçültür.
    test('büyük harfli host aynı alan adıdır', () {
      final l = parseAuthLink(
        Uri.parse(
          'https://LINKS.YulaLab.COM/lifeos/auth/confirm'
          '?token_hash=abc&type=signup',
        ),
      );
      expect(l?.tokenHash, 'abc');
    });
  });

  group('olumsuz → null', () {
    const ok = 'token_hash=abc&type=signup';
    const cases = <String, String>{
      'http': 'http://links.yulalab.com/lifeos/auth/confirm?$ok',
      'özel şema':
          'io.supabase.lifeos://links.yulalab.com/lifeos/auth/confirm?$ok',
      'yabancı host, doğru yol': 'https://evil.com/lifeos/auth/confirm?$ok',
      'alt alan': 'https://evil.links.yulalab.com/lifeos/auth/confirm?$ok',
      'sonek host':
          'https://links.yulalab.com.evil.com/lifeos/auth/confirm?$ok',
      'büyük harfli sonek host':
          'https://LINKS.YULALAB.COM.EVIL.COM/lifeos/auth/confirm?$ok',
      'önek host': 'https://xlinks.yulalab.com/lifeos/auth/confirm?$ok',
      'ana alan': 'https://yulalab.com/lifeos/auth/confirm?$ok',
      'sonda noktalı host':
          'https://links.yulalab.com./lifeos/auth/confirm?$ok',
      'kullanıcı bilgisi':
          'https://links.yulalab.com@evil.com/lifeos/auth/confirm?$ok',
      'kullanıcı bilgisi 2':
          'https://user@links.yulalab.com/lifeos/auth/confirm?$ok',
      'port': 'https://links.yulalab.com:8443/lifeos/auth/confirm?$ok',
      'farklı yol': 'https://links.yulalab.com/lifeos/auth/other?$ok',
      'yol sonu eğik çizgi':
          'https://links.yulalab.com/lifeos/auth/confirm/?$ok',
      'yol alt öğe': 'https://links.yulalab.com/lifeos/auth/confirm/x?$ok',
      'büyük harfli yol': 'https://links.yulalab.com/LifeOS/auth/confirm?$ok',
      'noktalı yol': 'https://links.yulalab.com/lifeos/auth/../x?$ok',
      'noktalı yol, onay adıyla':
          'https://links.yulalab.com/lifeos/auth/../confirm?$ok',
      'kodlanmış noktalı yol':
          'https://links.yulalab.com/lifeos/auth/%2e%2e/confirm?$ok',
      'kodlanmış eğik çizgi':
          'https://links.yulalab.com/lifeos/auth/..%2Fauth%2Fconfirm?$ok',
      'baştaki çift eğik çizgi':
          'https://links.yulalab.com//lifeos/auth/confirm?$ok',
      'ortadaki çift eğik çizgi':
          'https://links.yulalab.com/lifeos/auth//confirm?$ok',
      'kök yol': 'https://links.yulalab.com/?$ok',
      'parametre yok': 'https://links.yulalab.com/lifeos/auth/confirm',
      'token_hash eksik':
          'https://links.yulalab.com/lifeos/auth/confirm?type=signup',
      'type eksik':
          'https://links.yulalab.com/lifeos/auth/confirm?token_hash=abc',
      'token_hash boş':
          'https://links.yulalab.com/lifeos/auth/confirm?token_hash=&type=signup',
      'çift token_hash':
          'https://links.yulalab.com/lifeos/auth/confirm?token_hash=a&token_hash=b&type=signup',
      'çift type':
          'https://links.yulalab.com/lifeos/auth/confirm?token_hash=a&type=signup&type=recovery',
      'bilinmeyen type':
          'https://links.yulalab.com/lifeos/auth/confirm?token_hash=abc&type=magiclink',
      'type büyük harf':
          'https://links.yulalab.com/lifeos/auth/confirm?token_hash=abc&type=SIGNUP',
      'type boş':
          'https://links.yulalab.com/lifeos/auth/confirm?token_hash=abc&type=',
      'token_hash geçersiz karakter':
          'https://links.yulalab.com/lifeos/auth/confirm?token_hash=a%20b&type=signup',
      'token_hash eğik çizgi':
          'https://links.yulalab.com/lifeos/auth/confirm?token_hash=a%2Fb&type=signup',
      'token_hash nokta':
          'https://links.yulalab.com/lifeos/auth/confirm?token_hash=a.b&type=signup',
      'bozuk UTF-8 (istisna fırlatmaz)':
          'https://links.yulalab.com/lifeos/auth/confirm?token_hash=%FF&type=signup',
      'parça (fragment)': 'https://links.yulalab.com/lifeos/auth/confirm?$ok#x',
    };

    cases.forEach((ad, url) {
      test(ad, () => expect(parseAuthLink(Uri.parse(url)), isNull));
    });

    test('token_hash 513 karakter', () {
      final t = 'a' * (kAuthLinkMaxTokenHashLength + 1);
      expect(
        parseAuthLink(
          Uri.parse(
            'https://links.yulalab.com/lifeos/auth/confirm?token_hash=$t&type=signup',
          ),
        ),
        isNull,
      );
    });

    test('token_hash 512 karakter kabul', () {
      final t = 'a' * kAuthLinkMaxTokenHashLength;
      expect(
        parseAuthLink(
          Uri.parse(
            'https://links.yulalab.com/lifeos/auth/confirm?token_hash=$t&type=signup',
          ),
        ),
        isNotNull,
      );
    });
  });

  test('isAuthLinkPath', () {
    expect(isAuthLinkPath('/lifeos/auth/confirm'), isTrue);
    expect(isAuthLinkPath('/lifeos/auth/'), isTrue);
    expect(isAuthLinkPath('/lifeos/auth'), isTrue);
    expect(isAuthLinkPath('/lifeos/authx'), isFalse);
    expect(isAuthLinkPath('/auth'), isFalse);
  });

  group('authLinkRedirect', () {
    void hepsi(List<String> adresler, Object? beklenen) {
      for (final a in adresler) {
        expect(authLinkRedirect(Uri.parse(a)), beklenen, reason: a);
      }
    }

    test('kendi bağlantımız sorgusuz bağlantı ekranına gider', () {
      hepsi(const [
        '/lifeos/auth/confirm?token_hash=x&type=signup',
        'https://links.yulalab.com/lifeos/auth/confirm?token_hash=x&type=signup',
        'https://LINKS.YULALAB.COM/lifeos/auth/confirm?token_hash=x&type=signup',
        'https://links.yulalab.com/lifeos/auth',
      ], kAuthLinkOpenPath);
    });

    test('bağlantı sayfasının düğmesi de bağlantı ekranını açar', () {
      const uri =
          'io.supabase.lifeos://login-callback?token_hash=x&type=signup';
      hepsi(const [uri], kAuthLinkOpenPath);
      final link = parseAuthLink(Uri.parse(uri))!;
      expect((link.tokenHash, link.type), ('x', 'signup'));
      // SDK bu adresi işlemez: jeton tek yerde harcanır.
      expect(isAuthCallbackLink(Uri.parse(uri)), isFalse);
      // SDK'nın kendi dönüşleri ve başka konaklar bugünkü gibi kalır.
      hepsi(const [
        'io.supabase.lifeos://login-callback?code=x',
        'io.supabase.lifeos://reset-password',
        'io.supabase.lifeos://baska?token_hash=x&type=signup',
      ], null);
      expect(
        parseAuthLink(
          Uri.parse('io.supabase.lifeos://baska?token_hash=x&type=signup'),
        ),
        isNull,
      );
    });

    test('yabancı ya da önek dışı bağlantı reddedilir', () {
      hepsi(const [
        'https://evil.com/lifeos/auth/confirm?token_hash=x&type=signup',
        'https://evil.com/home',
        'https://links.yulalab.com./lifeos/auth/confirm',
        'https://links.yulalab.com.evil.com/lifeos/auth/confirm',
        'https://links.yulalab.com@evil.com/lifeos/auth/confirm',
        'https://user@links.yulalab.com/lifeos/auth/confirm',
        'https://links.yulalab.com:8443/lifeos/auth/confirm',
        'http://links.yulalab.com/lifeos/auth/confirm',
        'io.supabase.lifeos://links.yulalab.com/lifeos/auth/confirm',
        '//evil.com/lifeos/auth/confirm',
        'https://links.yulalab.com//lifeos/auth/confirm',
        'https://links.yulalab.com/lifeos/auth/../x',
        'https://links.yulalab.com/lifeos/auth/../../home',
        'https://links.yulalab.com/lifeos/auth/%2e%2e/%2E%2E/home',
      ], kAuthLinkRefusedPath);
    });

    test('uygulama içi yollar ve özel şema dönüşü değişmez', () {
      hepsi(const [
        '/home',
        '/log/edit?date=2026-12-22',
        '/lifeos/authx',
        kAuthLinkRefusedPath,
        'io.supabase.lifeos://reset-password?code=x',
        'io.supabase.lifeos://login-callback/?code=x',
      ], isNull);
    });
  });

  group('earlier mail links (`code`) and their switch', () {
    // What the SDK takes over today: the answers of the mails sent so far.
    const earlier = [
      'io.supabase.lifeos://login-callback?code=x',
      'io.supabase.lifeos://login-callback/?code=x',
      'io.supabase.lifeos://reset-password?code=x',
      'io.supabase.lifeos://reset-password#error=access_denied&error_code=otp_expired',
      'io.supabase.lifeos://login-callback?error_description=x',
    ];

    test('the switch is off in a build that does not name it', () {
      expect(kOldAuthLinksClosed, isFalse);
    });

    for (final a in earlier) {
      test('off: the SDK opens it, the router leaves it alone: $a', () {
        final uri = Uri.parse(a);
        expect(isAuthCallbackLink(uri), isTrue);
        expect(isAuthCallbackLink(uri, oldLinksClosed: false), isTrue);
        expect(authLinkRedirect(uri), isNull);
        expect(authLinkRedirect(uri, oldLinksClosed: false), isNull);
      });

      test('on: the SDK never sees it, the link screen answers it: $a', () {
        final uri = Uri.parse(a);
        expect(isAuthCallbackLink(uri, oldLinksClosed: true), isFalse);
        expect(authLinkRedirect(uri, oldLinksClosed: true), kAuthLinkOpenPath);
        expect(parseAuthLink(uri), isNull);
      });
    }

    test('on: every other address goes where it went before', () {
      for (final a in const [
        '/home',
        '/home?code=x',
        '/lifeos/auth/confirm?token_hash=x&type=signup',
        'https://links.yulalab.com/lifeos/auth/confirm?token_hash=x&type=signup',
        'https://links.yulalab.com/lifeos/auth/confirm?code=x',
        'https://evil.com/home?code=x',
        'io.supabase.lifeos://login-callback?token_hash=x&type=recovery',
        'io.supabase.lifeos://links.yulalab.com/lifeos/auth/confirm?code=x',
        'io.supabase.lifeos://reset-password',
        'io.supabase.lifeos://login-callback#access_token=x&refresh_token=y',
        'io.supabase.lifeos://login-callback?code=%FF',
        'lifeos://capture?code=x',
      ]) {
        final uri = Uri.parse(a);
        expect(
          authLinkRedirect(uri, oldLinksClosed: true),
          authLinkRedirect(uri, oldLinksClosed: false),
          reason: a,
        );
        expect(isAuthCallbackLink(uri, oldLinksClosed: true), isFalse);
      }
    });
  });
}
