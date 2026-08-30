import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';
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

const _coinGeckoBody = '''
{"bitcoin": {"usd": 73635.0, "usd_24h_change": -0.3036, "last_updated_at": 1780258939}}
''';

/// Yahoo Finance search canned gövde (news array; providerPublishTime unix s, en yeni önce).
const _yahooNewsBody = '''
{
  "news": [
    {"title": "Apple yeni ürün tanıttı", "publisher": "example.com", "link": "https://news.example/a1", "providerPublishTime": 1780000000},
    {"title": "İkinci haber", "publisher": "biz.example", "link": "https://news.example/a2", "providerPublishTime": 1779900000},
    {"title": "Üçüncü haber", "publisher": "fin.example", "link": "https://news.example/a3", "providerPublishTime": 1779800000}
  ]
}
''';

/// Finnhub quote canned gövde (ABD/USD — Yahoo boşken yedek için).
const _finnhubBody = '''
{"c": 201.5, "d": 1.5, "dp": 0.75, "h": 203.0, "l": 199.0, "o": 200.0, "pc": 200.0, "t": 1780258939}
''';

/// Finnhub company-news canned gövde. a1 url'si Yahoo ile ÇAKIŞIR (tekilleşme testi);
/// f1 YENİ + en yeni zaman (birleşme + sıralama testi).
const _finnhubNewsBody = '''
[
  {"headline": "Finnhub özel haberi", "source": "fin.us", "url": "https://news.example/f1", "datetime": 1780050000, "summary": "x"},
  {"headline": "Apple yeni ürün tanıttı", "source": "example.com", "url": "https://news.example/a1", "datetime": 1780000000, "summary": "dup"}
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
      case 'query1.finance.yahoo.com':
        return uri.path.contains('/finance/search')
            ? _yahooNewsBody
            : _yahooBody;
      case 'finnhub.io':
        return uri.path.contains('company-news')
            ? _finnhubNewsBody
            : _finnhubBody;
      case 'api.coingecko.com':
        return _coinGeckoBody;
      default:
        return null;
    }
  };
}

/// Her zaman null (ağ hatası simülasyonu).
Future<String?> _nullGet(Uri uri, {Map<String, String>? headers}) async => null;

Future<ProviderSecret> _coinGeckoCredential(ProviderId provider) async =>
    ProviderSecret.parse(provider, 'cg_value_123456');

/// Yahoo boş döner ama finnhub.io dolu — quote fallback testi.
HttpGet _yahooNullFinnhubOk = (Uri uri, {Map<String, String>? headers}) async {
  if (uri.host == 'finnhub.io') return _finnhubBody;
  return null; // Yahoo dahil diğer her şey null
};

/// Yahoo Finance chart canned gövde (BIST örneği — TRY para birimi, son-ekli sembol).
const _yahooBody = '''
{
  "chart": {
    "result": [
      {
        "meta": {
          "currency": "TRY",
          "symbol": "THYAO.IS",
          "regularMarketPrice": 250.0,
          "previousClose": 245.0,
          "regularMarketTime": 1780258939
        }
      }
    ],
    "error": null
  }
}
''';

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

  group('HttpPublicDataGateway — quote (Yahoo global → Finnhub yedek)', () {
    test('hisse sembolü → Yahoo (KEYSİZ, global borsa) parse', () async {
      final gw = HttpPublicDataGateway(get: _cannedGet()); // key gerekmez
      final q = await gw.quote('THYAO.IS');

      expect(q, isNotNull);
      expect(q!.symbol, 'THYAO.IS');
      expect(q.price, 250.0);
      expect(q.currency, 'TRY'); // ABD-dışı borsa para birimi
      expect(q.changePct, closeTo((250.0 - 245.0) / 245.0 * 100, 1e-6));
      expect(q.asOf, DateTime.fromMillisecondsSinceEpoch(1780258939 * 1000));
    });

    test('Yahoo boş → Finnhub doğrulanmış header yokken kapalı', () async {
      final gw = HttpPublicDataGateway(get: _yahooNullFinnhubOk);
      final q = await gw.quote('AAPL');
      expect(q, isNull);
    });

    test('Yahoo boş + Finnhub key YOK → null (zarif)', () async {
      final gw = HttpPublicDataGateway(get: _nullGet);
      expect(await gw.quote('AAPL'), isNull);
    });
  });

  group('HttpPublicDataGateway — quote (CoinGecko kripto)', () {
    test('kripto sembol → CoinGecko BYOK ile parse', () async {
      final gw = HttpPublicDataGateway(
        get: _cannedGet(),
        credentialResolver: _coinGeckoCredential,
      );
      final q = await gw.quote('BTC');

      expect(q, isNotNull);
      expect(q!.symbol, 'BTC');
      expect(q.price, 73635.0);
      expect(q.changePct, closeTo(-0.3036, 1e-9));
      expect(q.currency, 'USD');
    });

    test('CoinGecko isteği coingecko host\'una gider', () async {
      final captured = <Uri>[];
      final gw = HttpPublicDataGateway(
        get: _cannedGet(captured: captured),
        credentialResolver: _coinGeckoCredential,
      );
      await gw.quote('bitcoin');
      expect(captured.single.host, 'api.coingecko.com');
    });
  });

  group('HttpPublicDataGateway — newsFor (Yahoo + Finnhub birleşik)', () {
    test('Finnhub anahtarsız → yalnız Yahoo (keysiz, 3 haber)', () async {
      final gw = HttpPublicDataGateway(get: _cannedGet()); // key yok
      final news = await gw.newsFor(const ['AAPL']);

      expect(news, hasLength(3)); // sadece Yahoo
      expect(news.first.title, 'Apple yeni ürün tanıttı');
      expect(news.first.url, 'https://news.example/a1');
      expect(news.first.sentiment, isNull);
    });

    test('Finnhub kapalıyken Yahoo tek başına kalır', () async {
      final gw = HttpPublicDataGateway(get: _cannedGet());
      final news = await gw.newsFor(const ['AAPL']);
      expect(news, hasLength(3));
      expect(
        news.map((n) => n.url),
        isNot(contains('https://news.example/f1')),
      );
    });

    test('limit birleşik sonuca uygulanır', () async {
      final gw = HttpPublicDataGateway(get: _cannedGet());
      final news = await gw.newsFor(const ['AAPL'], limit: 2);
      expect(news, hasLength(2)); // 4 tekil → ilk 2
    });

    test('boş sembol listesi → istek atılmaz, boş liste', () async {
      final captured = <Uri>[];
      final gw = HttpPublicDataGateway(get: _cannedGet(captured: captured));
      final news = await gw.newsFor(const []);

      expect(news, isEmpty);
      expect(captured, isEmpty); // sembol yokken hiç istek atılmamalı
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

    test('quote (Yahoo hisse) → null', () async {
      final gw = HttpPublicDataGateway(get: _nullGet);
      expect(await gw.quote('AAPL'), isNull);
    });

    test('newsFor → boş liste', () async {
      final gw = HttpPublicDataGateway(get: _nullGet);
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

    test('Yahoo boş result → quote null', () async {
      final gw = HttpPublicDataGateway(
        get: badBody('{"chart":{"result":[],"error":null}}'),
      );
      expect(await gw.quote('NOPE'), isNull);
    });

    test('news alanı yoksa → newsFor boş', () async {
      final gw = HttpPublicDataGateway(get: badBody('{"meta":{}}'));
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

  test('BYOK-RED-14 CoinGecko BYOK is header-only', () async {
    Uri? seenUri;
    Map<String, String>? seenHeaders;
    final gateway = HttpPublicDataGateway(
      get: (uri, {headers}) async {
        seenUri = uri;
        seenHeaders = headers;
        return '{"bitcoin":{"usd":1,"usd_24h_change":0,"last_updated_at":1}}';
      },
      credentialResolver: (provider) async {
        expect(provider, ProviderId.coinGecko);
        return ProviderSecret.parse(provider, 'cg_value_123456');
      },
    );
    await gateway.quote('BTC');
    expect(seenUri.toString(), isNot(contains('cg_value_123456')));
    expect(seenHeaders?['x-cg-demo-api-key'], 'cg_value_123456');
  });

  test(
    'Finnhub stays disabled without verified header authentication',
    () async {
      var resolverCalls = 0;
      final gateway = HttpPublicDataGateway(
        get: (_, {headers}) async => fail('Finnhub request must not run'),
        credentialResolver: (_) async {
          resolverCalls++;
          return ProviderSecret.parse(ProviderId.finnhub, 'fh_value_123456');
        },
        finnhubHeaderAuthenticationVerified: false,
      );
      expect(await gateway.newsFor(['AAPL']), isEmpty);
      expect(resolverCalls, 0);
    },
  );
}
