import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:lifeos/features/brain/integrations/public_data_gateway.dart';

/// HTTP GET soyutlaması — ağı INJECT edilebilir kılar (ağsız test için).
///
/// Dönüş: başarılı gövde (`String`) veya hata/non-200/exception durumunda
/// `null`. Implementasyon ASLA patlamaz; tüm hatalar `null`'a indirgenir.
typedef HttpGet = Future<String?> Function(Uri uri, {Map<String, String>? headers});

/// Sağlayıcı API anahtarları. Hepsi opsiyonel — anahtar yoksa ilgili sağlayıcı
/// zarifçe `null`/boş döner (GİZLİLİK D5: anahtarsız da çalışır, asla patlamaz).
class PublicDataConfig {
  /// CoinGecko demo anahtarı (varsa `x-cg-demo-api-key` header'ı eklenir).
  final String? coinGeckoKey;

  /// Finnhub anahtarı — hisse/ETF fiyatları için zorunlu (yoksa quote null).
  final String? finnhubKey;

  /// Twelve Data anahtarı (rezerve — gelecekteki fon/ETF genişlemesi için).
  final String? twelveDataKey;

  /// (ARTIK GEREKMEZ) Marketaux anahtarı — haber Finnhub company-news'e taşındı;
  /// alan geriye-uyum için duruyor. Hisse + haber tek `finnhubKey` ile gelir.
  final String? marketauxKey;

  const PublicDataConfig({
    this.coinGeckoKey,
    this.finnhubKey,
    this.twelveDataKey,
    this.marketauxKey,
  });
}

/// `package:http` ile gerçek GET. Non-200 veya exception → `null`.
///
/// 10 sn timeout; ağ/DNS/format hatalarının tümü `null`'a indirgenir, böylece
/// çağıran tek bir "veri yok" yolunu ele alır.
Future<String?> defaultHttpGet(Uri uri, {Map<String, String>? headers}) async {
  try {
    final res = await http
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) return null;
    return res.body;
  } catch (_) {
    return null;
  }
}

/// Gerçek HTTP'li [PublicDataGateway].
///
/// GİZLİLİK (kilitli karar D5): dışarı SADECE minimal, PII'siz sorgu gider —
/// sembol (ör. 'BTC', 'THYAO.IS'), kaba enlem/boylam, döviz çifti. Kişisel
/// hücre/grafik/akıl yürütme ASLA gönderilmez.
///
/// Sağlayıcılar (keysiz olanlar her zaman çalışır):
/// * weather → Open-Meteo (KEYSİZ)
/// * fx      → Frankfurter (KEYSİZ)
/// * quote   → kripto görünüyorsa CoinGecko; aksi halde **Yahoo Finance**
///   (KEYSİZ, ~global borsa — ticker son-ekiyle .IS/.L/.DE/.T/.HK…) → boşsa
///   Finnhub (ABD, `finnhubKey`) yedek
/// * newsFor → Finnhub company-news (`finnhubKey` yoksa boş liste)
///
/// Bir sağlayıcı için anahtar yoksa veya istek başarısızsa → zarif `null`/`[]`.
class HttpPublicDataGateway implements PublicDataGateway {
  final HttpGet _get;
  final PublicDataConfig config;

  HttpPublicDataGateway({
    required HttpGet get,
    this.config = const PublicDataConfig(),
  }) : _get = get;

  /// Gerçek ağ (`defaultHttpGet`) ile hazır fabrika.
  factory HttpPublicDataGateway.network({
    PublicDataConfig config = const PublicDataConfig(),
  }) =>
      HttpPublicDataGateway(get: defaultHttpGet, config: config);

  // ---------------------------------------------------------------------------
  // weather → Open-Meteo (KEYSİZ)
  // https://api.open-meteo.com/v1/forecast
  //   ?latitude=..&longitude=..&current=temperature_2m,weather_code
  // → current.temperature_2m, current.weather_code, current.time
  // ---------------------------------------------------------------------------
  @override
  Future<WeatherNow?> weather(double lat, double lon) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': lat.toString(),
      'longitude': lon.toString(),
      'current': 'temperature_2m,weather_code',
    });

    final body = await _safeGet(uri);
    if (body == null) return null;

    try {
      final json = jsonDecode(body);
      if (json is! Map) return null;
      final current = json['current'];
      if (current is! Map) return null;

      final temp = _asDouble(current['temperature_2m']);
      final code = _asInt(current['weather_code']);
      if (temp == null || code == null) return null;

      return WeatherNow(
        tempC: temp,
        code: code,
        description: wmoDescriptionTr(code),
        asOf: _parseDate(current['time']) ?? DateTime.now(),
      );
    } catch (_) {
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // fx → Frankfurter (KEYSİZ)
  // https://api.frankfurter.dev/v1/latest?base=BASE&symbols=QUOTE
  // → rates[QUOTE], date
  // ---------------------------------------------------------------------------
  @override
  Future<FxRate?> fx(String base, String quote) async {
    final b = base.toUpperCase();
    final q = quote.toUpperCase();

    final uri = Uri.https('api.frankfurter.dev', '/v1/latest', {
      'base': b,
      'symbols': q,
    });

    final body = await _safeGet(uri);
    if (body == null) return null;

    try {
      final json = jsonDecode(body);
      if (json is! Map) return null;
      final rates = json['rates'];
      if (rates is! Map) return null;

      final rate = _asDouble(rates[q]);
      if (rate == null) return null;

      return FxRate(
        base: b,
        quote: q,
        rate: rate,
        asOf: _parseDate(json['date']) ?? DateTime.now(),
      );
    } catch (_) {
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // quote → kripto ise CoinGecko; aksi halde Yahoo (keysiz global) → Finnhub yedek
  // ---------------------------------------------------------------------------
  @override
  Future<Quote?> quote(String symbol) async {
    final coinId = _coinGeckoId(symbol);
    if (coinId != null) return _coinGeckoQuote(symbol, coinId);
    // Global hisse/ETF: önce Yahoo (keysiz, ~tüm borsalar ticker son-ekiyle —
    // .IS/.L/.DE/.T/.HK…); boş dönerse Finnhub'a (ABD, keyli) düş.
    return await _yahooQuote(symbol) ?? await _finnhubQuote(symbol);
  }

  // CoinGecko /api/v3/simple/price
  //   ?ids=ID&vs_currencies=usd&include_24hr_change=true&include_last_updated_at=true
  // → {id: {usd, usd_24h_change, last_updated_at}}
  // Demo key varsa 'x-cg-demo-api-key' header; yoksa keysiz public denenir.
  Future<Quote?> _coinGeckoQuote(String symbol, String coinId) async {
    final uri = Uri.https('api.coingecko.com', '/api/v3/simple/price', {
      'ids': coinId,
      'vs_currencies': 'usd',
      'include_24hr_change': 'true',
      'include_last_updated_at': 'true',
    });

    final headers = <String, String>{'accept': 'application/json'};
    final key = config.coinGeckoKey;
    if (key != null && key.isNotEmpty) {
      headers['x-cg-demo-api-key'] = key;
    }

    final body = await _safeGet(uri, headers: headers);
    if (body == null) return null;

    try {
      final json = jsonDecode(body);
      if (json is! Map) return null;
      final data = json[coinId];
      if (data is! Map) return null;

      final price = _asDouble(data['usd']);
      if (price == null) return null;

      final asOf = _parseUnixSeconds(data['last_updated_at']) ?? DateTime.now();

      return Quote(
        symbol: symbol.toUpperCase(),
        price: price,
        currency: 'USD',
        changePct: _asDouble(data['usd_24h_change']) ?? 0,
        asOf: asOf,
      );
    } catch (_) {
      return null;
    }
  }

  // Finnhub /api/v1/quote?symbol=..&token=KEY
  // → {c: current, d: change, dp: percent, h, l, o, pc: prevClose, t: unixSec}
  // Anahtar yoksa null (zarif). t==0 → veri yok kabul edilir.
  Future<Quote?> _finnhubQuote(String symbol) async {
    final key = config.finnhubKey;
    if (key == null || key.isEmpty) return null;

    final uri = Uri.https('finnhub.io', '/api/v1/quote', {
      'symbol': symbol.toUpperCase(),
      'token': key,
    });

    final body = await _safeGet(uri);
    if (body == null) return null;

    try {
      final json = jsonDecode(body);
      if (json is! Map) return null;

      final price = _asDouble(json['c']);
      // Finnhub bilinmeyen sembol için tüm alanları 0 + t:0 döner.
      if (price == null || price == 0) return null;

      return Quote(
        symbol: symbol.toUpperCase(),
        price: price,
        currency: 'USD',
        changePct: _asDouble(json['dp']) ?? 0,
        asOf: _parseUnixSeconds(json['t']) ?? DateTime.now(),
      );
    } catch (_) {
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // _yahooQuote → Yahoo Finance chart (KEYSİZ, ~GLOBAL)
  //   query1.finance.yahoo.com/v8/finance/chart/SYMBOL?interval=1d&range=1d
  //   → chart.result[0].meta: {regularMarketPrice, previousClose/chartPreviousClose,
  //     currency, regularMarketTime}. Borsa ticker SON-EKİYLE gelir:
  //     BIST=.IS · Londra=.L · XETRA=.DE · Paris=.PA · Tokyo=.T · HK=.HK · Toronto=.TO …
  //   Resmi-DEĞİL: UA header'lı; başarısızlık/boş → null (quote() Finnhub'a düşer).
  // ---------------------------------------------------------------------------
  Future<Quote?> _yahooQuote(String symbol) async {
    final sym = symbol.toUpperCase();
    final uri = Uri.https(
        'query1.finance.yahoo.com', '/v8/finance/chart/$sym', const {
      'interval': '1d',
      'range': '1d',
    });
    final body = await _safeGet(uri,
        headers: const {'User-Agent': 'Mozilla/5.0 (compatible; LifeOS/1.0)'});
    if (body == null) return null;
    try {
      final json = jsonDecode(body);
      if (json is! Map) return null;
      final chart = json['chart'];
      if (chart is! Map) return null;
      final result = chart['result'];
      if (result is! List || result.isEmpty) return null;
      final first = result.first;
      if (first is! Map) return null;
      final meta = first['meta'];
      if (meta is! Map) return null;

      final price = _asDouble(meta['regularMarketPrice']);
      if (price == null || price == 0) return null;
      final prev = _asDouble(meta['previousClose']) ??
          _asDouble(meta['chartPreviousClose']);
      final changePct =
          (prev != null && prev != 0) ? (price - prev) / prev * 100 : 0.0;

      return Quote(
        symbol: sym,
        price: price,
        currency: (meta['currency'] as String?) ?? 'USD',
        changePct: changePct,
        asOf: _parseUnixSeconds(meta['regularMarketTime']) ?? DateTime.now(),
      );
    } catch (_) {
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // newsFor → Finnhub /api/v1/company-news?symbol=..&from=..&to=..&token=KEY
  //   → [{headline, source, url, datetime (unix s), summary, ...}]
  // Hisse fiyatıyla AYNI Finnhub anahtarını kullanır (free tier 60/dk ≫ Marketaux
  // 100/gün) → ek key/rotasyon GEREKMEZ. Anahtar yoksa boş liste (zarif).
  // ---------------------------------------------------------------------------
  @override
  Future<List<NewsItem>> newsFor(List<String> symbols, {int limit = 10}) async {
    final key = config.finnhubKey;
    if (key == null || key.isEmpty) return const [];
    if (symbols.isEmpty) return const [];

    final now = DateTime.now();
    String d(DateTime t) =>
        '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
    final to = d(now);
    final from = d(now.subtract(const Duration(days: 14)));

    final items = <NewsItem>[];
    // Kota dostu: en fazla 3 sembol sorgula, sonuçları birleştir.
    for (final symbol in symbols.take(3)) {
      final uri = Uri.https('finnhub.io', '/api/v1/company-news', {
        'symbol': symbol.toUpperCase(),
        'from': from,
        'to': to,
        'token': key,
      });
      final body = await _safeGet(uri);
      if (body == null) continue;
      try {
        final json = jsonDecode(body);
        if (json is! List) continue;
        for (final raw in json) {
          if (raw is! Map) continue;
          final title = raw['headline'];
          final url = raw['url'];
          if (title is! String || url is! String || title.isEmpty) continue;
          final dt = raw['datetime'];
          items.add(NewsItem(
            title: title,
            source: (raw['source'] as String?) ?? '',
            url: url,
            publishedAt: dt is num
                ? DateTime.fromMillisecondsSinceEpoch(dt.toInt() * 1000)
                : DateTime.now(),
            sentiment: null, // Finnhub free-tier haberi makale-bazlı skor vermez
          ));
        }
      } catch (_) {
        // bu sembolü atla, diğerlerine devam
      }
    }
    items.sort((a, b) => b.publishedAt.compareTo(a.publishedAt)); // en yeni önce
    return items.length > limit ? items.sublist(0, limit) : items;
  }

  // ---------------------------------------------------------------------------
  // Yardımcılar
  // ---------------------------------------------------------------------------

  /// `_get`'i sarmalar; injekte edilen fonksiyon yine de patlasa bile null verir.
  Future<String?> _safeGet(Uri uri, {Map<String, String>? headers}) async {
    try {
      return await _get(uri, headers: headers);
    } catch (_) {
      return null;
    }
  }

  /// Sembol kripto gibi mi görünüyor? Öyleyse CoinGecko coin-id'sini döner.
  /// Hisse sembolleri (nokta içeren ör. 'THYAO.IS' veya bilinmeyen) → null.
  static String? _coinGeckoId(String symbol) {
    final s = symbol.trim().toLowerCase();
    if (s.isEmpty) return null;
    // Borsa sembolü (ör. 'AAPL', 'THYAO.IS') kripto değildir.
    if (s.contains('.')) return null;
    return _cryptoIds[s];
  }

  /// Yaygın kripto sembol/isim → CoinGecko id eşlemesi.
  static const Map<String, String> _cryptoIds = {
    'btc': 'bitcoin',
    'bitcoin': 'bitcoin',
    'xbt': 'bitcoin',
    'eth': 'ethereum',
    'ethereum': 'ethereum',
    'sol': 'solana',
    'solana': 'solana',
    'bnb': 'binancecoin',
    'binancecoin': 'binancecoin',
    'xrp': 'ripple',
    'ripple': 'ripple',
    'ada': 'cardano',
    'cardano': 'cardano',
    'doge': 'dogecoin',
    'dogecoin': 'dogecoin',
    'avax': 'avalanche-2',
    'matic': 'matic-network',
    'dot': 'polkadot',
    'polkadot': 'polkadot',
    'ltc': 'litecoin',
    'litecoin': 'litecoin',
    'usdt': 'tether',
    'tether': 'tether',
    'usdc': 'usd-coin',
    'trx': 'tron',
    'tron': 'tron',
    'link': 'chainlink',
    'chainlink': 'chainlink',
  };

  static double? _asDouble(Object? v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  static int? _asInt(Object? v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v);
    return null;
  }

  /// ISO-8601 (ör. '2026-05-31T20:15' veya '2026-05-29') → DateTime; aksi null.
  static DateTime? _parseDate(Object? v) {
    if (v is! String || v.isEmpty) return null;
    return DateTime.tryParse(v);
  }

  /// Unix saniye (num veya String) → DateTime; 0/negatif/geçersiz → null.
  static DateTime? _parseUnixSeconds(Object? v) {
    final secs = _asInt(v);
    if (secs == null || secs <= 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(secs * 1000);
  }
}

/// WMO hava kodu (Open-Meteo `weather_code`) → kısa Türkçe açıklama.
///
/// Open-Meteo'nun yayınladığı WMO 4677 alt kümesini kapsar; bilinmeyen kod →
/// genel "Bilinmeyen" döner.
String wmoDescriptionTr(int code) {
  switch (code) {
    case 0:
      return 'Açık';
    case 1:
      return 'Çoğunlukla açık';
    case 2:
      return 'Parçalı bulutlu';
    case 3:
      return 'Kapalı';
    case 45:
    case 48:
      return 'Sisli';
    case 51:
      return 'Hafif çisenti';
    case 53:
      return 'Çisenti';
    case 55:
      return 'Yoğun çisenti';
    case 56:
    case 57:
      return 'Dondurucu çisenti';
    case 61:
      return 'Hafif yağmur';
    case 63:
      return 'Yağmur';
    case 65:
      return 'Şiddetli yağmur';
    case 66:
    case 67:
      return 'Dondurucu yağmur';
    case 71:
      return 'Hafif kar';
    case 73:
      return 'Kar';
    case 75:
      return 'Yoğun kar';
    case 77:
      return 'Kar taneleri';
    case 80:
      return 'Hafif sağanak';
    case 81:
      return 'Sağanak';
    case 82:
      return 'Şiddetli sağanak';
    case 85:
      return 'Hafif kar sağanağı';
    case 86:
      return 'Kar sağanağı';
    case 95:
      return 'Gök gürültülü fırtına';
    case 96:
    case 99:
      return 'Dolu ile fırtına';
    default:
      return 'Bilinmeyen';
  }
}
