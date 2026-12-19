import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/weather_model.dart';
import '../constants/api_constants.dart';

class WeatherService {
  static const String _cacheKey = 'cached_open_meteo_weather_v2';

  final Dio _dio;

  WeatherService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: ApiConstants.openMeteoBaseUrl,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 10),
            ),
          );

  Future<WeatherData> fetchWeather({
    required double lat,
    required double lon,
    String? cityName,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/forecast',
        queryParameters: <String, dynamic>{
          'latitude': lat,
          'longitude': lon,
          'current':
              'temperature_2m,relative_humidity_2m,wind_speed_10m,weather_code',
          'daily':
              'weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max',
          'forecast_days': 5,
          'timezone': 'auto',
        },
      );

      final payload = response.data;
      if (payload == null || payload.isEmpty) {
        throw const FormatException('Empty response from Open-Meteo');
      }

      final weatherData = WeatherData.fromOpenMeteo(
        payload,
        overrideCityName: cityName,
      );

      await _saveToCache(weatherData);
      return weatherData;
    } catch (e, stackTrace) {
      debugPrint('[WeatherService] Open-Meteo request failed: $e');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }

  Future<WeatherData?> loadCachedWeather() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey);
      if (raw == null || raw.isEmpty) return null;
      return WeatherData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (e) {
      debugPrint('[WeatherService] Failed to read cached weather: $e');
      return null;
    }
  }

  Future<void> _saveToCache(WeatherData data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cacheKey, jsonEncode(data.toJson()));
    } catch (e) {
      debugPrint('[WeatherService] Failed to cache weather: $e');
    }
  }
}
