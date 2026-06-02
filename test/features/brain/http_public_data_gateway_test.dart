import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/integrations/http_public_data_gateway.dart';

/// Ağsız test — gerçek HTTP yerine [HttpGet] inject edilir. Sahte fonksiyon
/// Uri'ye (host) göre CANNED JSON döndürür; hiçbir test ağa ÇIKMAZ.

// ---- Canned gövdeler (gerçek API şemalarıyla birebir) -----------------------

const _openMeteoBody = '''
{
  "latitude": 41.0,
  "longitude": 29.0,
  "current_units": {"time": "iso8601", "temperature_2m": "°C", "weather_code": "wmo code"},
  "current": {"time": "2026-05-31T20:15", "interval": 900, "temperature_2m": 19.2, "weather_code": 2}
}
''';

const _frankfurterBody = '''
{"amount": 1.0, "base": "USD", "date": "2026-05-29", "rates": {"TRY": 45.886}}
''';

const _finnhubBody = '''
{"c": 201.5, "d": 1.5, "dp": 0.75, "h": 203.0, "l": 199.0, "o": 200.0, "pc": 200.0, "t": 1780258939}
''';

const _coinGeckoBody = '''
{"bitcoin": {"usd": 73635.0, "usd_24h_change": -0.3036, "last_updated_at": 1780258939}}
''';

const _marketauxBody = '''
{
  "meta": {"found": 3, "returned": 3, "limit": 3, "page": 1},
  "data": [
    {
      "uuid": "a1",
      "title": "Apple yeni ürün tanıttı",
      "description": "d1",
      "url": "https://news.example/a1",
      "published_at": "2026-05-31T10:00:00.000000Z",
      "source": "example.com",
      "entities": [{"symbol": "AAPL", "name": "Apple", "sentiment_score": 0.5681}]
    },
    {
      "uuid": "a2",
      "title": "Piyasa analizi",
      "description": "d2",
      "url": "https://news.example/a2",
      "published_at": "2026-05-31T09:00:00.000000Z",
      "source": "finans.example",
      "entities": [{"symbol": "AAPL", "name": "Apple", "sentiment_score": -0.2}]
    },
    {
      "uuid": "a3",
      "title": "Üçüncü haber",
      "description": "d3",
      "url": "https://news.example/a3",
      "published_at": "2026-05-31T08:00:00.000000Z",
      "source": "haber.example",
      "entities": []
    }
  ]
}
''';

/// Finnhub company-news canned gövde (array; datetime unix saniye, en yeni önce).
const _finnhubNewsBody = '''
[
  {"headline": "Apple yeni ürün tanıttı", "source": "example.com", "url": "https://news.example/a1", "datetime": 1780000000, "summary": "x"},
  {"headline": "İkinci haber", "source": "biz.example", "url": "https://news.example/a2", "datetime": 1779900000, "summary": "y"},
  {"headline": "Üçüncü haber", "source": "fin.example", "url": "https://news.example/a3", "datetime": 1779800000, "summary": "z"}
]
''';

/// Host'a göre canned gövde döndüren sahte HttpGet üretir.
/// [captured] verilirse her çağrılan Uri kaydedilir (PII/parametre denetimi).
HttpGet _cannedGet({List<Uri>? captured}) {
  return (Uri uri, {Map<String, String>? headers}) async {
    captured?.add(uri);
    switch (uri.host) {
      case 'api.open-meteo.com':
        return _openMeteoBody;
      case 'api.frankfurter.dev':
        return _frankfurterBody;
      case 'finnhub.io':
        return uri.path.contains('company-news')
            ? _finnhubNewsBody
            : _finnhubBody;
      case 'api.coingecko.com':
        return _coinGeckoBody;
      case 'api.marketaux.com':
        return _marketauxBody;
      default:
        return null;
    }
  };
}

/// Her zaman null (ağ hatası simülasyonu).
Future<String?> _nullGet(Uri uri, {Map<String, String>? headers}) async => null;

void main() {
  group('HttpPublicDataGateway — weather (Open-Meteo, keysiz)', () {
    test('canned → doğru tempC/code/description parse', () async {
      final gw = HttpPublicDataGateway(get: _cannedGet());
      final w = await gw.weather(41.0, 29.0);

      expect(w, isNotNull);
      expect(w!.tempC, 19.2);
      expect(w.code, 2);
      expect(w.description, 'Parçalı bulutlu'); // WMO 2
      expect(w.asOf, DateTime.parse('2026-05-31T20:15'));
    });

    test('PII göndermez — yalnız lat/lon/current parametreleri', () async {
      final captured = <Uri>[];
      final gw = HttpPublicDataGateway(get: _cannedGet(captured: captured));
      await gw.weather(41.0, 29.0);

      expect(captured, hasLength(1));
      final qp = captured.single.queryParameters;
      expect(qp.keys.toSet(), {'latitude', 'longitude', 'current'});
      expect(qp['latitude'], '41.0');
      expect(qp['longitude'], '29.0');
    });
  });

  group('HttpPublicDataGateway — fx (Frankfurter, keysiz)', () {
    test('canned → doğru rate parse', () async {
      final gw = HttpPublicDataGateway(get: _cannedGet());
      final fx = await gw.fx('USD', 'TRY');

      expect(fx, isNotNull);
      expect(fx!.base, 'USD');
      expect(fx.quote, 'TRY');
      expect(fx.rate, 45.886);
      expect(fx.asOf, DateTime.parse('2026-05-29'));
    });

    test('küçük harf girdi → büyük harfe normalize + parse', () async {
      final gw = HttpPublicDataGateway(get: _cannedGet());
      final fx = await gw.fx('usd', 'try');
      expect(fx, isNotNull);
      expect(fx!.rate, 45.886);
    });
  });

  group('HttpPublicDataGateway — quote (Finnhub hisse)', () {
    test('key VERİLİ + canned → quote parse', () async {
      final gw = HttpPublicDataGateway(
        get: _cannedGet(),
        config: const PublicDataConfig(finnhubKey: 'demo'),
      );
      final q = await gw.quote('AAPL');

      expect(q, isNotNull);
      expect(q!.symbol, 'AAPL');
      expect(q.price, 201.5);
      expect(q.changePct, 0.75);
      expect(q.currency, 'USD');
      expect(q.asOf,
          DateTime.fromMillisecondsSinceEpoch(1780258939 * 1000));
    });

    test('key YOK → null (graceful, ağa çıkmaz)', () async {
      final captured = <Uri>[];
      final gw = HttpPublicDataGateway(get: _cannedGet(captured: captured));
      final q = await gw.quote('AAPL');

      expect(q, isNull);
      expect(captured, isEmpty); // key yokken hiç istek atılmamalı
    });
  });

  group('HttpPublicDataGateway — quote (CoinGecko kripto)', () {
    test('kripto sembol → CoinGecko, keysiz dahi parse', () async {
      final gw = HttpPublicDataGateway(get: _cannedGet());
      final q = await gw.quote('BTC');

      expect(q, isNotNull);
      expect(q!.symbol, 'BTC');
      expect(q.price, 73635.0);
      expect(q.changePct, closeTo(-0.3036, 1e-9));
      expect(q.currency, 'USD');
    });

    test('CoinGecko isteği coingecko host\'una gider', () async {
      final captured = <Uri>[];
      final gw = HttpPublicDataGateway(get: _cannedGet(captured: captured));
      await gw.quote('bitcoin');
      expect(captured.single.host, 'api.coingecko.com');
    });
  });

  group('HttpPublicDataGateway — newsFor (Finnhub company-news)', () {
    test('key VERİLİ + canned → haber parse (en yeni önce)', () async {
      final gw = HttpPublicDataGateway(
        get: _cannedGet(),
        config: const PublicDataConfig(finnhubKey: 'demo'),
      );
      final news = await gw.newsFor(const ['AAPL']);

      expect(news, hasLength(3));
      expect(news.first.title, 'Apple yeni ürün tanıttı');
      expect(news.first.source, 'example.com');
      expect(news.first.url, 'https://news.example/a1');
      expect(news.first.sentiment, isNull); // Finnhub free-tier sentiment vermez
    });

    test('limit uygulanır', () async {
      final gw = HttpPublicDataGateway(
        get: _cannedGet(),
        config: const PublicDataConfig(finnhubKey: 'demo'),
      );
      final news = await gw.newsFor(const ['AAPL'], limit: 2);
      expect(news, hasLength(2));
    });

    test('key YOK → boş liste (graceful)', () async {
      final captured = <Uri>[];
      final gw = HttpPublicDataGateway(get: _cannedGet(captured: captured));
      final news = await gw.newsFor(const ['AAPL']);

      expect(news, isEmpty);
      expect(captured, isEmpty); // key yokken hiç istek atılmamalı
    });
  });

  group('HttpPublicDataGateway — ağ hatası (HttpGet null döner)', () {
    test('weather → null', () async {
      final gw = HttpPublicDataGateway(get: _nullGet);
      expect(await gw.weather(41.0, 29.0), isNull);
    });

    test('fx → null', () async {
      final gw = HttpPublicDataGateway(get: _nullGet);
      expect(await gw.fx('USD', 'TRY'), isNull);
    });

    test('quote (kripto) → null', () async {
      final gw = HttpPublicDataGateway(get: _nullGet);
      expect(await gw.quote('BTC'), isNull);
    });

    test('quote (Finnhub, key verili) → null', () async {
      final gw = HttpPublicDataGateway(
        get: _nullGet,
        config: const PublicDataConfig(finnhubKey: 'demo'),
      );
      expect(await gw.quote('AAPL'), isNull);
    });

    test('newsFor (key verili) → boş liste', () async {
      final gw = HttpPublicDataGateway(
        get: _nullGet,
        config: const PublicDataConfig(marketauxKey: 'demo'),
      );
      expect(await gw.newsFor(const ['AAPL']), isEmpty);
    });
  });

  group('HttpPublicDataGateway — bozuk/eksik gövde dayanıklılığı', () {
    HttpGet badBody(String body) =>
        (Uri uri, {Map<String, String>? headers}) async => body;

    test('geçersiz JSON → weather null', () async {
      final gw = HttpPublicDataGateway(get: badBody('not json {'));
      expect(await gw.weather(41.0, 29.0), isNull);
    });

    test('eksik rates → fx null', () async {
      final gw = HttpPublicDataGateway(get: badBody('{"base":"USD"}'));
      expect(await gw.fx('USD', 'TRY'), isNull);
    });

    test('Finnhub bilinmeyen sembol (c==0) → null', () async {
      final gw = HttpPublicDataGateway(
        get: badBody('{"c":0,"d":0,"dp":0,"pc":0,"t":0}'),
        config: const PublicDataConfig(finnhubKey: 'demo'),
      );
      expect(await gw.quote('NOPE'), isNull);
    });

    test('data dizisi yoksa → newsFor boş', () async {
      final gw = HttpPublicDataGateway(
        get: badBody('{"meta":{}}'),
        config: const PublicDataConfig(marketauxKey: 'demo'),
      );
      expect(await gw.newsFor(const ['AAPL']), isEmpty);
    });
  });

  group('wmoDescriptionTr — kod → metin', () {
    test('bilinen kodlar', () {
      expect(wmoDescriptionTr(0), 'Açık');
      expect(wmoDescriptionTr(3), 'Kapalı');
      expect(wmoDescriptionTr(45), 'Sisli');
      expect(wmoDescriptionTr(65), 'Şiddetli yağmur');
      expect(wmoDescriptionTr(95), 'Gök gürültülü fırtına');
    });

    test('bilinmeyen kod → Bilinmeyen', () {
      expect(wmoDescriptionTr(1234), 'Bilinmeyen');
    });
  });
}
