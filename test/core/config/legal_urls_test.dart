// Yasal bağlantı sözleşmesi — App Store 3.1.2 / 5.1.1 ret koruması.
//
// 2026-07-24 canlı simülatör turunda paywall'daki "KVKK aydınlatma" linkinin
// **404** döndüğü bulundu: kodda `.../privacy` sabiti vardı ama yasal sitede
// öyle bir sayfa hiç yok — gizlilik metni ana sayfadaki `#privacy` çapasında.
// Ölü/404 legal link store reddi sebebidir (Burun Farkı projesi tam bu
// maddeden reddedilmişti), üstelik paywall Apple denetçisinin ilk tıkladığı
// yerlerden biri.
//
// Bu test AĞA ÇIKMAZ (CI offline yeşil kalmalı) — biçim sözleşmesini kilitler:
// yanlışlıkla `/privacy` benzeri sayfa-yolu formuna geri dönülürse kırılır.
// Canlılık doğrulaması insan işi: URL değiştirilirken `curl -I` ile bakılır.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/config/legal_urls.dart';

void main() {
  test('legal URL\'leri yasal sitenin gerçek yapısına uyar', () {
    // Terms Vercel clean-URL ile terms.html'e çözülüyor (canlı 200).
    expect(LegalUrls.terms, 'https://lifeos-legal.vercel.app/terms');

    // Gizlilik AYRI SAYFA DEĞİL — ana sayfa + bölüm çapası.
    expect(LegalUrls.privacy, 'https://lifeos-legal.vercel.app/#privacy');
  });

  test('REGRESYON: gizlilik linki sayfa-yolu formuna dönmemeli (404 kaynağı)',
      () {
    final uri = Uri.parse(LegalUrls.privacy);
    expect(uri.fragment, 'privacy',
        reason: 'gizlilik metni ana sayfadaki #privacy çapasında yaşıyor');
    expect(uri.path, anyOf('', '/'),
        reason: 'sitede /privacy sayfası YOK — o form 404 döner');
  });

  test('her iki link de https ve aynı yasal alan adında', () {
    for (final url in [LegalUrls.terms, LegalUrls.privacy]) {
      final uri = Uri.parse(url);
      expect(uri.scheme, 'https');
      expect(uri.host, 'lifeos-legal.vercel.app');
    }
  });
}
