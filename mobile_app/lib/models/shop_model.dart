class AgriShop {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final double distanceKm;
  final bool isOpen;
  final double rating;
  final String phoneNumber;
  final List<String> availableProducts;

  const AgriShop({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.distanceKm,
    required this.isOpen,
    required this.rating,
    required this.phoneNumber,
    required this.availableProducts,
  });

  String get formattedDistance => '${distanceKm.toStringAsFixed(1)} km';

  bool stocksProduct(String query) {
    final lower = query.trim().toLowerCase();
    if (lower.isEmpty) return true;
    return availableProducts.any(
      (product) =>
          product.toLowerCase().contains(lower) ||
          lower.contains(product.toLowerCase()),
    );
  }
}
