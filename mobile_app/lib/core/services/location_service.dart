import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import '../constants/api_constants.dart';

class LocationResult {
  final double lat;
  final double lon;
  final String? cityName;

  const LocationResult({
    required this.lat,
    required this.lon,
    this.cityName,
  });
}

class LocationService {
  Future<LocationResult> getCurrentLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const LocationResult(
          lat: ApiConstants.defaultLat,
          lon: ApiConstants.defaultLon,
          cityName: ApiConstants.defaultCity,
        );
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const LocationResult(
          lat: ApiConstants.defaultLat,
          lon: ApiConstants.defaultLon,
          cityName: ApiConstants.defaultCity,
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
        ),
      ).timeout(const Duration(seconds: 6));

      String? cityName;
      try {
        final placemarks = await Geocoding()
            .placemarkFromCoordinates(
              position.latitude,
              position.longitude,
            )
            .timeout(const Duration(seconds: 4));

        if (placemarks.isNotEmpty) {
          final place = placemarks.first;
          final locality = place.locality ?? place.subAdministrativeArea ?? '';
          final country = place.country ?? '';
          if (locality.isNotEmpty && country.isNotEmpty) {
            cityName = '$locality, $country';
          } else if (locality.isNotEmpty) {
            cityName = locality;
          }
        }
      } catch (_) {
        // Reverse geocoding may be unsupported on desktop/web; OpenWeather city name will be used.
      }

      return LocationResult(
        lat: position.latitude,
        lon: position.longitude,
        cityName: cityName,
      );
    } catch (_) {
      return const LocationResult(
        lat: ApiConstants.defaultLat,
        lon: ApiConstants.defaultLon,
        cityName: ApiConstants.defaultCity,
      );
    }
  }
}
