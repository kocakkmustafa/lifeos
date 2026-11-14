// Yasal bağlantı sözleşmesi — App Store 3.1.2 / 5.1.1 ret koruması.
//
// Bu test ağa çıkmaz; paywall ve auth için seçilen canlı Yula Lab yollarını
// kilitler. HTTP durumu ve içerik ayrı yayın geri okumasında doğrulanır.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/config/legal_urls.dart';

void main() {
  test('legal URL\'leri yayımlı Yula Lab sayfalarına uyar', () {
    expect(LegalUrls.terms, 'https://yulalab.com/terms');
    expect(LegalUrls.privacy, 'https://yulalab.com/privacy/lifeos');
  });

  test('REGRESYON: LifeOS gizlilik bağlantısı ürüne özel gerçek sayfadır', () {
    final uri = Uri.parse(LegalUrls.privacy);
    expect(uri.path, '/privacy/lifeos');
    expect(uri.fragment, isEmpty);
  });

  test('her iki link de https ve aynı yasal alan adında', () {
    for (final url in [LegalUrls.terms, LegalUrls.privacy]) {
      final uri = Uri.parse(url);
      expect(uri.scheme, 'https');
      expect(uri.host, 'yulalab.com');
    }
  });
}
