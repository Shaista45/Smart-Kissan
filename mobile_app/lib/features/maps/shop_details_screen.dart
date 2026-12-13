import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/maps_service.dart';
import '../../models/shop_model.dart';

class ShopDetailsScreen extends StatelessWidget {
  final AgriShop shop;
  final String? recommendedTreatment;

  const ShopDetailsScreen({
    super.key,
    required this.shop,
    this.recommendedTreatment,
  });

  @override
  Widget build(BuildContext context) {
    final mapsService = MapsService();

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
          'Shop Details',
          style: TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.creamWheat,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.storefront,
                        color: AppColors.primaryOlive,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            shop.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.star,
                                size: 15,
                                color: AppColors.goldenYellow,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${shop.rating.toStringAsFixed(1)} • ${shop.formattedDistance}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: shop.isOpen
                        ? AppColors.accentLime.withValues(alpha: 0.18)
                        : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    shop.isOpen ? 'OPEN NOW' : 'CLOSED',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: shop.isOpen
                          ? AppColors.primaryOlive
                          : Colors.red.shade700,
                    ),
                  ),
                ),
                const Divider(height: 24),
                _buildInfoRow(Icons.location_on_outlined, shop.address),
                const SizedBox(height: 10),
                _buildInfoRow(Icons.phone_outlined, shop.phoneNumber),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const Text(
            'STOCKED TREATMENTS & INPUTS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.6,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: shop.availableProducts.map((product) {
              final rec = recommendedTreatment?.trim().toLowerCase();
              final isPrescribed =
                  rec != null &&
                  rec.isNotEmpty &&
                  (product.toLowerCase().contains(rec) ||
                      rec.contains(product.toLowerCase()));

              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isPrescribed
                      ? AppColors.primaryOlive
                      : AppColors.creamWheat,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isPrescribed) ...[
                      const Icon(
                        Icons.check_circle,
                        size: 14,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 5),
                    ],
                    Text(
                      product,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isPrescribed
                            ? Colors.white
                            : AppColors.primaryOlive,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),

          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      try {
                        await mapsService.launchPhoneCall(shop.phoneNumber);
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Call ${shop.phoneNumber}'),
                            ),
                          );
                        }
                      }
                    },
                    icon: const Icon(
                      Icons.call_outlined,
                      color: AppColors.primaryOlive,
                    ),
                    label: const Text(
                      'Call Store',
                      style: TextStyle(
                        color: AppColors.primaryOlive,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primaryOlive),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      try {
                        await mapsService.launchDirections(
                          shop.latitude,
                          shop.longitude,
                          shop.name,
                        );
                      } catch (_) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Could not open maps for ${shop.name}',
                              ),
                            ),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.directions, color: Colors.white),
                    label: const Text(
                      'Get Directions',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.textDark,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.primaryOlive),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13.5,
              color: AppColors.textDark,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}
