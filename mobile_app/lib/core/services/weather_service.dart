import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/weather_model.dart';
import '../constants/api_constants.dart';

class WeatherService {
  static const String _cacheKey = 'cached_weather_data_v1';

  final Dio _dio;

  WeatherService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: ApiConstants.openWeatherBaseUrl,
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 8),
            ),
          );

  Future<WeatherData> fetchWeather({
    required double lat,
    required double lon,
    String? cityName,
  }) async {
    if (ApiConstants.openWeatherApiKey == 'YOUR_OPENWEATHER_API_KEY' ||
        ApiConstants.openWeatherApiKey.trim().isEmpty) {
      return _mockFallbackWeather(cityName ?? ApiConstants.defaultCity);
    }

    try {
      final queryParams = <String, dynamic>{
        'lat': lat,
        'lon': lon,
        'units': 'metric',
        'appid': ApiConstants.openWeatherApiKey,
      };

      final responses = await Future.wait([
        _dio.get<Map<String, dynamic>>(
          '/weather',
          queryParameters: queryParams,
        ),
        _dio.get<Map<String, dynamic>>(
          '/forecast',
          queryParameters: queryParams,
        ),
      ]);

      final currentJson = responses[0].data ?? <String, dynamic>{};
      final forecastJson = responses[1].data ?? <String, dynamic>{};

      final weatherData = WeatherData.fromOpenWeather(
        currentJson,
        forecastJson,
        overrideCityName: cityName,
      );

      await _saveToCache(weatherData);
      return weatherData;
    } catch (_) {
      final cached = await loadCachedWeather();
      if (cached != null) {
        return cached;
      }
      return _mockFallbackWeather(cityName ?? ApiConstants.defaultCity);
    }
  }

  Future<WeatherData?> loadCachedWeather() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey);
      if (raw == null || raw.isEmpty) return null;
      return WeatherData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveToCache(WeatherData data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cacheKey, jsonEncode(data.toJson()));
    } catch (_) {
      // Ignore cache write errors
    }
  }

  WeatherData _mockFallbackWeather(String cityName) {
    return WeatherData(
      cityName: cityName,
      temperature: 28.0,
      condition: 'PARTLY CLOUDY',
      description: 'Partly Cloudy',
      humidity: 65,
      windSpeedKmh: 12.0,
      rainProbability: 10,
      iconCode: '02d',
      forecast: const [
        DailyForecast(
          day: 'Today',
          condition: 'Partly Cloudy',
          rainProbability: 10,
          tempMax: 28,
          tempMin: 19,
          iconCode: '02d',
        ),
        DailyForecast(
          day: 'Tomorrow',
          condition: 'Clear & Sunny',
          rainProbability: 5,
          tempMax: 30,
          tempMin: 20,
          iconCode: '01d',
        ),
        DailyForecast(
          day: 'Wednesday',
          condition: 'Light Breeze',
          rainProbability: 15,
          tempMax: 29,
          tempMin: 19,
          iconCode: '03d',
        ),
        DailyForecast(
          day: 'Thursday',
          condition: 'Scattered Showers',
          rainProbability: 60,
          tempMax: 25,
          tempMin: 18,
          iconCode: '10d',
        ),
        DailyForecast(
          day: 'Friday',
          condition: 'Sunny Intervals',
          rainProbability: 10,
          tempMax: 27,
          tempMin: 18,
          iconCode: '02d',
        ),
      ],
    );
  }
}
