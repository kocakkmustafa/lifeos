import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/integrations/public_data_gateway.dart';

void main() {
  group('PublicDataGatewayStub — güvenli no-op (ağ/anahtar yokken)', () {
    const gw = PublicDataGatewayStub();

    test('quote → null', () async {
      expect(await gw.quote('THYAO.IS'), isNull);
    });
    test('newsFor → boş liste', () async {
      expect(await gw.newsFor(const ['THYAO.IS', 'BTC']), isEmpty);
    });
    test('weather → null', () async {
      expect(await gw.weather(41.0, 29.0), isNull);
    });
    test('fx → null', () async {
      expect(await gw.fx('USD', 'TRY'), isNull);
    });
  });

  group('DTO sözleşmesi (alanlar erişilebilir)', () {
    final t = DateTime(2026, 5, 31);

    test('Quote', () {
      final q = Quote(
        symbol: 'AAPL',
        price: 200,
        currency: 'USD',
        changePct: 1.2,
        asOf: t,
      );
      expect(q.symbol, 'AAPL');
      expect(q.changePct, 1.2);
    });
    test('NewsItem (sentiment opsiyonel)', () {
      final n = NewsItem(
        title: 't',
        source: 's',
        url: 'u',
        publishedAt: t,
        sentiment: 0.5,
      );
      expect(n.sentiment, 0.5);
      final n2 = NewsItem(title: 't', source: 's', url: 'u', publishedAt: t);
      expect(n2.sentiment, isNull);
    });
    test('WeatherNow', () {
      final w = WeatherNow(tempC: 20, code: 1, description: 'açık', asOf: t);
      expect(w.tempC, 20);
    });
    test('FxRate', () {
      final fx = FxRate(base: 'USD', quote: 'TRY', rate: 32.5, asOf: t);
      expect(fx.rate, 32.5);
    });
  });
}
