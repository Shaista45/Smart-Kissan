import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../core/constants/api_constants.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/location_service.dart';
import '../../core/services/maps_service.dart';
import '../../models/shop_model.dart';
import 'shop_details_screen.dart';

class MapScreen extends StatefulWidget {
  final String? recommendedTreatment;

  const MapScreen({super.key, this.recommendedTreatment});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const List<String> _filters = [
    'All Shops',
    'Fungicides',
    'Fertilizers',
    'Open Now',
  ];

  final LocationService _locationService = LocationService();
  final MapsService _mapsService = MapsService();

  GoogleMapController? _mapController;
  double _userLat = ApiConstants.defaultLat;
  double _userLon = ApiConstants.defaultLon;
  List<AgriShop> _allShops = const [];
  bool _isLoading = true;
  String _selectedFilter = 'All Shops';
  String _searchQuery = '';
  String? _selectedShopId;

  bool get _supportsGoogleMapWidget =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  @override
  void initState() {
    super.initState();
    _loadNearbyShops();
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _loadNearbyShops() async {
    setState(() => _isLoading = true);
    final loc = await _locationService.getCurrentLocation();
    final shops = await _mapsService.fetchNearbyShops(
      latitude: loc.lat,
      longitude: loc.lon,
    );

    if (!mounted) return;

    // Sort prescribed-treatment stores first when navigated from DiagnosisResultScreen
    final rec = widget.recommendedTreatment;
    if (rec != null && rec.isNotEmpty) {
      shops.sort((a, b) {
        final aMatch = a.stocksProduct(rec) ? 0 : 1;
        final bMatch = b.stocksProduct(rec) ? 0 : 1;
        if (aMatch != bMatch) return aMatch.compareTo(bMatch);
        return a.distanceKm.compareTo(b.distanceKm);
      });
    }

    setState(() {
      _userLat = loc.lat;
      _userLon = loc.lon;
      _allShops = shops;
      _isLoading = false;
      if (shops.isNotEmpty) {
        _selectedShopId = shops.first.id;
      }
    });
  }

  List<AgriShop> get _filteredShops {
    return _allShops.where((shop) {
      bool matchesFilter = true;
      if (_selectedFilter == 'Fungicides') {
        matchesFilter = shop.availableProducts.any((p) {
          final lower = p.toLowerCase();
          return lower.contains('mancozeb') ||
              lower.contains('neem') ||
              lower.contains('azoxystrobin') ||
              lower.contains('propiconazole') ||
              lower.contains('bacillus');
        });
      } else if (_selectedFilter == 'Fertilizers') {
        matchesFilter = shop.availableProducts.any((p) {
          final lower = p.toLowerCase();
          return lower.contains('urea') ||
              lower.contains('dap') ||
              lower.contains('npk') ||
              lower.contains('zinc') ||
              lower.contains('fertilizer');
        });
      } else if (_selectedFilter == 'Open Now') {
        matchesFilter = shop.isOpen;
      }

      final query = _searchQuery.trim().toLowerCase();
      final matchesQuery =
          query.isEmpty ||
          shop.name.toLowerCase().contains(query) ||
          shop.address.toLowerCase().contains(query) ||
          shop.availableProducts.any((p) => p.toLowerCase().contains(query));

      return matchesFilter && matchesQuery;
    }).toList();
  }

  Set<Marker> _buildMarkers(List<AgriShop> shops) {
    return shops.map((shop) {
      final isSelected = _selectedShopId == shop.id;
      final isPrescribed =
          widget.recommendedTreatment != null &&
          shop.stocksProduct(widget.recommendedTreatment!);

      return Marker(
        markerId: MarkerId(shop.id),
        position: LatLng(shop.latitude, shop.longitude),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          isSelected || isPrescribed
              ? BitmapDescriptor.hueGreen
              : BitmapDescriptor.hueOrange,
        ),
        infoWindow: InfoWindow(
          title: shop.name,
          snippet: '${shop.formattedDistance} • ${shop.isOpen ? "Open" : "Closed"}',
        ),
        onTap: () => _focusShopOnMap(shop),
      );
    }).toSet();
  }

  void _focusShopOnMap(AgriShop shop) {
    setState(() => _selectedShopId = shop.id);
    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(LatLng(shop.latitude, shop.longitude), 15.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shops = _filteredShops;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textDark,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'Nearby Agri-Shops',
          style: TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.textDark),
            onPressed: _loadNearbyShops,
          ),
        ],
      ),
      body: Column(
        children: [
          if (widget.recommendedTreatment != null &&
              widget.recommendedTreatment!.isNotEmpty)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.creamWheat,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.medication_outlined,
                    size: 16,
                    color: AppColors.primaryOlive,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Highlighting stores stocking ${widget.recommendedTreatment}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryOlive,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Live GoogleMap Widget (with desktop fallback)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                height: 220,
                width: double.infinity,
                child: _supportsGoogleMapWidget
                    ? GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: LatLng(_userLat, _userLon),
                          zoom: 13.5,
                        ),
                        myLocationEnabled: true,
                        myLocationButtonEnabled: true,
                        markers: _buildMarkers(shops),
                        onMapCreated: (controller) {
                          _mapController = controller;
                        },
                      )
                    : Container(
                        decoration: BoxDecoration(
                          color: AppColors.slateSky.withValues(alpha: 0.2),
                          border: Border.all(
                            color: AppColors.slateSky.withValues(alpha: 0.35),
                          ),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.map_outlined,
                                size: 42,
                                color: AppColors.primaryOlive,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Google Map Ready (${shops.length} Agri-Shops)',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Interactive map renders on Android, iOS & Web',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Search & Filter Controls
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search pesticides, fertilizers, shops...',
                hintStyle: const TextStyle(color: AppColors.textMuted),
                prefixIcon: const Icon(
                  Icons.search,
                  color: AppColors.textMuted,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.primaryOlive,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final isSelected = _selectedFilter == filter;
                return ChoiceChip(
                  label: Text(filter),
                  selected: isSelected,
                  showCheckmark: false,
                  selectedColor: AppColors.textDark,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: isSelected
                        ? AppColors.textDark
                        : Colors.grey.shade300,
                  ),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textDark,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                  onSelected: (_) => setState(() => _selectedFilter = filter),
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          // Store List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryOlive,
                    ),
                  )
                : shops.isEmpty
                ? const Center(
                    child: Text(
                      'No matching agri-shops found nearby.',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: shops.length,
                    itemBuilder: (context, index) =>
                        _buildShopCard(shops[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildShopCard(AgriShop shop) {
    final isSelected = _selectedShopId == shop.id;
    final stocksPrescribed =
        widget.recommendedTreatment != null &&
        shop.stocksProduct(widget.recommendedTreatment!);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isSelected ? AppColors.primaryOlive : Colors.grey.shade200,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          _focusShopOnMap(shop);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ShopDetailsScreen(
                shop: shop,
                recommendedTreatment: widget.recommendedTreatment,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      shop.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  if (stocksPrescribed)
                    Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryOlive,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'IN STOCK',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: shop.isOpen
                          ? AppColors.accentLime.withValues(alpha: 0.18)
                          : Colors.red.shade50,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      shop.isOpen ? 'OPEN' : 'CLOSED',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: shop.isOpen
                            ? AppColors.primaryOlive
                            : Colors.red.shade700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${shop.address} • ${shop.formattedDistance}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: shop.availableProducts
                    .map(
                      (tag) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.creamWheat,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          tag,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryOlive,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    try {
                      await _mapsService.launchDirections(
                        shop.latitude,
                        shop.longitude,
                        shop.name,
                      );
                    } catch (_) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Could not launch directions for ${shop.name}',
                            ),
                          ),
                        );
                      }
                    }
                  },
                  icon: const Icon(
                    Icons.directions_outlined,
                    size: 18,
                    color: AppColors.primaryOlive,
                  ),
                  label: const Text(
                    'Directions',
                    style: TextStyle(
                      color: AppColors.primaryOlive,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.primaryOlive),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
