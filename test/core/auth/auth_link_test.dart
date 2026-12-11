// LIFE-239 dilim 1: saf bağlantı ayrıştırıcı tablo testi.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/auth/auth_link.dart';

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
  });

  group('olumsuz → null', () {
    const ok = 'token_hash=abc&type=signup';
    const cases = <String, String>{
      'http': 'http://links.yulalab.com/lifeos/auth/confirm?$ok',
      'özel şema':
          'io.supabase.lifeos://links.yulalab.com/lifeos/auth/confirm?$ok',
      'alt alan': 'https://evil.links.yulalab.com/lifeos/auth/confirm?$ok',
      'sonek host':
          'https://links.yulalab.com.evil.com/lifeos/auth/confirm?$ok',
      'önek host': 'https://xlinks.yulalab.com/lifeos/auth/confirm?$ok',
      'ana alan': 'https://yulalab.com/lifeos/auth/confirm?$ok',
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
}
