import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/shop_model.dart';
import '../constants/api_constants.dart';

class MapsService {
  final Dio _dio;

  MapsService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 8),
            ),
          );

  Future<List<AgriShop>> fetchNearbyShops({
    required double latitude,
    required double longitude,
  }) async {
    if (ApiConstants.googleMapsApiKey == 'YOUR_GOOGLE_MAPS_API_KEY' ||
        ApiConstants.googleMapsApiKey.trim().isEmpty) {
      return _fallbackLahoreShops(latitude, longitude);
    }

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiConstants.placesNearbySearchUrl,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'X-Goog-Api-Key': ApiConstants.googleMapsApiKey,
            'X-Goog-FieldMask':
                'places.id,places.displayName,places.formattedAddress,places.location,places.rating,places.currentOpeningHours,places.nationalPhoneNumber',
          },
        ),
        data: {
          'includedTypes': ['hardware_store', 'home_improvement_store', 'store'],
          'maxResultCount': 10,
          'locationRestriction': {
            'circle': {
              'center': {'latitude': latitude, 'longitude': longitude},
              'radius': 10000.0,
            },
          },
        },
      );

      final places = response.data?['places'] as List<dynamic>? ?? const [];
      if (places.isEmpty) {
        return _fallbackLahoreShops(latitude, longitude);
      }

      final List<AgriShop> shops = [];
      for (final raw in places) {
        final place = raw as Map<String, dynamic>;
        final loc = place['location'] as Map<String, dynamic>? ?? const {};
        final shopLat = (loc['latitude'] as num?)?.toDouble();
        final shopLng = (loc['longitude'] as num?)?.toDouble();
        if (shopLat == null || shopLng == null) continue;

        final displayName =
            (place['displayName'] as Map<String, dynamic>?)?['text']
                as String? ??
            'Agricultural Supply Store';
        final address =
            place['formattedAddress'] as String? ?? 'Lahore, Punjab';
        final openingHours =
            place['currentOpeningHours'] as Map<String, dynamic>?;
        final isOpen = openingHours?['openNow'] as bool? ?? true;
        final rating = (place['rating'] as num?)?.toDouble() ?? 4.4;
        final phone =
            place['nationalPhoneNumber'] as String? ?? '+92 300 4128910';

        final distanceMeters = Geolocator.distanceBetween(
          latitude,
          longitude,
          shopLat,
          shopLng,
        );

        shops.add(
          AgriShop(
            id: place['id'] as String? ?? displayName,
            name: displayName,
            address: address,
            latitude: shopLat,
            longitude: shopLng,
            distanceKm: distanceMeters / 1000.0,
            isOpen: isOpen,
            rating: rating,
            phoneNumber: phone,
            availableProducts: const [
              'Mancozeb 75% WP',
              'Urea Fertilizer',
              'Hybrid Seeds',
            ],
          ),
        );
      }

      if (shops.isEmpty) {
        return _fallbackLahoreShops(latitude, longitude);
      }
      shops.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      return shops;
    } catch (_) {
      return _fallbackLahoreShops(latitude, longitude);
    }
  }

  Future<void> launchDirections(
    double destLat,
    double destLng,
    String label,
  ) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$destLat,$destLng',
    );
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched) {
      await launchUrl(uri, mode: LaunchMode.platformDefault);
    }
  }

  Future<void> launchPhoneCall(String phoneNumber) async {
    final sanitized = phoneNumber.replaceAll(RegExp(r'[^+\d]'), '');
    final uri = Uri(scheme: 'tel', path: sanitized);
    await launchUrl(uri);
  }

  List<AgriShop> _fallbackLahoreShops(double userLat, double userLon) {
    final seeds = [
      (
        id: 'shop_1',
        name: 'Punjab Kissan Agri Center',
        address: 'Model Town Link Road, Lahore, Punjab',
        lat: 31.4826,
        lng: 74.3168,
        isOpen: true,
        rating: 4.8,
        phone: '+92 300 4128910',
        products: const [
          'Mancozeb 75% WP',
          'Neem Oil',
          'Urea Fertilizer',
          'Hybrid Seeds',
        ],
      ),
      (
        id: 'shop_2',
        name: 'GreenField Pesticides & Seeds',
        address: 'Raiwind Road, Near Thokar, Lahore',
        lat: 31.4665,
        lng: 74.2498,
        isOpen: true,
        rating: 4.6,
        phone: '+92 321 4892031',
        products: const [
          'Mancozeb 75% WP',
          'Azoxystrobin Spray',
          'DAP Fertilizer',
          'Sorghum Seeds',
        ],
      ),
      (
        id: 'shop_3',
        name: 'Ravi Zarai Markaz',
        address: 'GT Road, Shahdara Town, Lahore',
        lat: 31.6177,
        lng: 74.2943,
        isOpen: false,
        rating: 4.4,
        phone: '+92 333 4501122',
        products: const [
          'Bacillus subtilis',
          'Neem Oil',
          'NPK 20-20-20',
          'Knapsack Sprayers',
        ],
      ),
      (
        id: 'shop_4',
        name: 'Al-Falah Agro Traders',
        address: 'Multan Road, Chung, Lahore',
        lat: 31.4254,
        lng: 74.1872,
        isOpen: true,
        rating: 4.7,
        phone: '+92 301 7764320',
        products: const [
          'Mancozeb 75% WP',
          'Propiconazole 25% EC',
          'Urea Fertilizer',
          'Zinc Sulfate',
        ],
      ),
    ];

    final shops = seeds.map((s) {
      final meters = Geolocator.distanceBetween(userLat, userLon, s.lat, s.lng);
      return AgriShop(
        id: s.id,
        name: s.name,
        address: s.address,
        latitude: s.lat,
        longitude: s.lng,
        distanceKm: meters / 1000.0,
        isOpen: s.isOpen,
        rating: s.rating,
        phoneNumber: s.phone,
        availableProducts: s.products,
      );
    }).toList();

    shops.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return shops;
  }
}
