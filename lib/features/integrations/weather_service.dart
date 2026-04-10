import 'dart:convert';
import 'package:http/http.dart' as http;

/// OpenWeatherMap integration.
/// Requires MANUAL API key setup (V2-012).
class WeatherService {
  WeatherService._();
  static final instance = WeatherService._();

  String? _apiKey;

  void setApiKey(String key) => _apiKey = key;

  bool get isConfigured => _apiKey != null && _apiKey!.isNotEmpty;

  /// Get current weather for coordinates.
  /// Returns null if API key not set or request fails.
  Future<WeatherData?> getCurrentWeather(double lat, double lng) async {
    if (!isConfigured) return null;

    try {
      final uri = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather'
        '?lat=$lat&lon=$lng&appid=$_apiKey&units=metric&lang=tr',
      );
      final response = await http.get(uri);
      if (response.statusCode != 200) return null;

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final main = json['main'] as Map<String, dynamic>;
      final weather = (json['weather'] as List).first as Map<String, dynamic>;

      return WeatherData(
        temp: (main['temp'] as num).toDouble(),
        feelsLike: (main['feels_like'] as num).toDouble(),
        humidity: (main['humidity'] as num).toInt(),
        description: weather['description'] as String,
        icon: weather['icon'] as String,
      );
    } catch (_) {
      return null;
    }
  }
}

class WeatherData {
  final double temp;
  final double feelsLike;
  final int humidity;
  final String description;
  final String icon;

  const WeatherData({
    required this.temp,
    required this.feelsLike,
    required this.humidity,
    required this.description,
    required this.icon,
  });
}
