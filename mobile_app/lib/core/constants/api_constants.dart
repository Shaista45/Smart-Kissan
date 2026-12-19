import 'package:flutter/foundation.dart';

class ApiConstants {
  // Android emulator localhost alias.
  // When testing on a physical Android phone, replace with your laptop's LAN IP (e.g., http://192.168.1.X:5000/api).
  static String get backendBaseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5000/api';
    }
    return 'http://127.0.0.1:5000/api';
  }

  static const String openMeteoBaseUrl = 'https://api.open-meteo.com/v1';

  static const String openWeatherBaseUrl =
      'https://api.openweathermap.org/data/2.5';

  // Loaded at compile/run time via:
  // flutter run --dart-define-from-file=secrets.json
  static const String openWeatherApiKey = String.fromEnvironment(
    'OPENWEATHER_API_KEY',
    defaultValue: '',
  );

  // Fallback coordinates for Lahore, Pakistan
  static const double defaultLat = 31.5204;
  static const double defaultLon = 74.3587;
  static const String defaultCity = 'Lahore, Pakistan';

  // Google Maps & Places API constants
  static const String googleMapsApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
    defaultValue: '',
  );
  static const String placesNearbySearchUrl =
      'https://places.googleapis.com/v1/places:searchNearby';
}
