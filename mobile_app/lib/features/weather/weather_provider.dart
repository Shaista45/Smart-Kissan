import 'package:flutter/foundation.dart';
import '../../core/services/location_service.dart';
import '../../core/services/weather_service.dart';
import '../../models/weather_model.dart';

class WeatherProvider extends ChangeNotifier {
  final LocationService _locationService;
  final WeatherService _weatherService;

  WeatherProvider({
    LocationService? locationService,
    WeatherService? weatherService,
  }) : _locationService = locationService ?? LocationService(),
       _weatherService = weatherService ?? WeatherService();

  bool _isLoading = false;
  String? _errorMessage;
  WeatherData? _weatherData;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  WeatherData? get weatherData => _weatherData;

  Future<void> fetchWeather({bool forceRefresh = false}) async {
    if (!forceRefresh && _weatherData != null) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final location = await _locationService.getCurrentLocation();
      final data = await _weatherService.fetchWeather(
        lat: location.lat,
        lon: location.lon,
        cityName: location.cityName,
      );
      _weatherData = data;
    } catch (e, stackTrace) {
      debugPrint('[WeatherProvider] Unable to fetch live weather: $e');
      debugPrintStack(stackTrace: stackTrace);
      _errorMessage = 'Unable to load live weather forecast.';
      _weatherData ??= await _weatherService.loadCachedWeather();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
