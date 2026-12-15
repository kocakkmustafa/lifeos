import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Dış **public** veri (fiyat/haber/hava/döviz) için TEK kapı (gateway).
///
/// GİZLİLİK (kilitli karar D5): kişisel beyin %100 cihazda kalır. Buradan dışarı
/// SADECE minimal, PII'siz sorgu gider — sahip olunan semboller (ör. 'THYAO.IS'),
/// kaba enlem/boylam. Kişisel hücre/grafik/akıl yürütme ASLA gitmez. Sonuçlar
/// yerelde cache'lenir. Gerçek impl Faz 6'da: PublicDataGateway üstüne
/// dio + cache + circuit-breaker + ETag/429-backoff; sağlayıcılar CoinGecko/
/// Finnhub/Twelve Data/Yahoo.IS/yeni-TEFAS/Frankfurter/Open-Meteo/Marketaux.
abstract class PublicDataGateway {
  /// Tek sembolün güncel fiyatı (hisse/fon/ETF/kripto). Bulunamazsa null.
  Future<Quote?> quote(String symbol);

  /// SADECE [symbols] (kullanıcının sahip olduğu varlıklar) için haber özeti —
  /// diğer hisse/fonlar DEĞİL.
  Future<List<NewsItem>> newsFor(List<String> symbols, {int limit = 10});

  /// Verilen kaba konumun anlık havası.
  Future<WeatherNow?> weather(double lat, double lon);

  /// Döviz kuru (ör. base 'USD', quote 'TRY').
  Future<FxRate?> fx(String base, String quote);
}

class Quote {
  final String symbol;
  final double price;
  final String currency;
  final double changePct;
  final DateTime asOf;
  const Quote({
    required this.symbol,
    required this.price,
    required this.currency,
    required this.changePct,
    required this.asOf,
  });
}

class NewsItem {
  final String title;
  final String source;
  final String url;
  final DateTime publishedAt;

  /// -1..1 duygu skoru (varsa); null = bilinmiyor.
  final double? sentiment;
  const NewsItem({
    required this.title,
    required this.source,
    required this.url,
    required this.publishedAt,
    this.sentiment,
  });
}

class WeatherNow {
  final double tempC;
  final int code; // sağlayıcı hava kodu (Open-Meteo WMO)
  final String description;
  final DateTime asOf;
  const WeatherNow({
    required this.tempC,
    required this.code,
    required this.description,
    required this.asOf,
  });
}

class FxRate {
  final String base;
  final String quote;
  final double rate;
  final DateTime asOf;
  const FxRate({
    required this.base,
    required this.quote,
    required this.rate,
    required this.asOf,
  });
}

/// Ağ/anahtar yokken güvenli no-op — uygulama dış-veri olmadan da derlenir/
/// çalışır. Faz 6'da gerçek impl DI'da override eder.
class PublicDataGatewayStub implements PublicDataGateway {
  const PublicDataGatewayStub();

  @override
  Future<Quote?> quote(String symbol) async => null;

  @override
  Future<List<NewsItem>> newsFor(
    List<String> symbols, {
    int limit = 10,
  }) async => const [];

  @override
  Future<WeatherNow?> weather(double lat, double lon) async => null;

  @override
  Future<FxRate?> fx(String base, String quote) async => null;
}

final publicDataGatewayProvider = Provider<PublicDataGateway>(
  (ref) => const PublicDataGatewayStub(),
);
