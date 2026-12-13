class ApiConstants {
  static const String openWeatherBaseUrl =
      'https://api.openweathermap.org/data/2.5';

  // Paste your OpenWeatherMap API key here before enabling live requests.
  static const String openWeatherApiKey = String.fromEnvironment('OPENWEATHER_API_KEY', defaultValue: '');

  // Fallback coordinates for Lahore, Pakistan
  static const double defaultLat = 31.5204;
  static const double defaultLon = 74.3587;
  static const String defaultCity = 'Lahore, Pakistan';

  // Google Maps & Places API constants
  // Paste your Google Maps / Places API key here before enabling live requests.
  static const String googleMapsApiKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY', defaultValue: '');
  static const String placesNearbySearchUrl =
      'https://places.googleapis.com/v1/places:searchNearby';
}
