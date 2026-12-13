import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/api_constants.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../disease_detection/image_capture_screen.dart';
import '../reminders/reminders_screen.dart';
import '../scan_history/scan_history_provider.dart';
import '../scan_history/scan_history_screen.dart';
import '../weather/weather_provider.dart';
import '../weather/weather_screen.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<int>? onSwitchTab;

  const HomeScreen({super.key, this.onSwitchTab});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scanProvider = context.watch<ScanHistoryProvider>();
    final weatherProvider = context.watch<WeatherProvider>();
    final weather = weatherProvider.weatherData;
    final latestScan = scanProvider.latestScan;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.hiFarmer,
              style: const TextStyle(
                color: AppColors.textDark,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Row(
              children: [
                const Icon(
                  Icons.location_on,
                  size: 14,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    weather?.cityName ?? ApiConstants.defaultCity,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.notifications_none,
              color: AppColors.textDark,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RemindersScreen()),
              );
            },
          ),
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => onSwitchTab?.call(3),
            child: const CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.creamWheat,
              child: Icon(Icons.person, color: AppColors.primaryOlive),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Weather Forecast Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.slateSky.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.slateSky.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.cloud_outlined,
                          color: AppColors.primaryOlive,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          l10n.weatherForecast,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (weatherProvider.isLoading)
                          const Padding(
                            padding: EdgeInsets.only(right: 8),
                            child: SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primaryOlive,
                              ),
                            ),
                          ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const WeatherScreen(),
                              ),
                            );
                          },
                          child: Text(
                            l10n.viewForecast,
                            style: const TextStyle(
                              color: AppColors.primaryOlive,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (weatherProvider.isLoading && weather == null)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: LinearProgressIndicator(
                      color: AppColors.primaryOlive,
                    ),
                  )
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            weather != null
                                ? '${weather.temperature.round()}°C'
                                : '--°C',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            weather?.condition ?? 'LOADING...',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            weather != null
                                ? 'Humidity: ${weather.humidity}%'
                                : 'Humidity: --%',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                          Text(
                            weather != null
                                ? 'Wind: ${weather.windSpeedKmh.round()} km/h'
                                : 'Wind: -- km/h',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Crop Diagnosis Action Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primaryOlive,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.cropDiagnosis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.cropDiagnosisSubtitle,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ImageCaptureScreen(),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.camera_alt,
                    color: AppColors.primaryOlive,
                  ),
                  label: Text(
                    l10n.scanYourCrop,
                    style: const TextStyle(
                      color: AppColors.primaryOlive,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Statistics Counter
          Row(
            children: [
              _buildStatCard(
                '${scanProvider.totalScans}',
                l10n.totalScans,
                AppColors.primaryOlive,
              ),
              const SizedBox(width: 10),
              _buildStatCard(
                '${scanProvider.healthyCount}',
                l10n.healthy,
                AppColors.accentLime,
              ),
              const SizedBox(width: 10),
              _buildStatCard(
                '${scanProvider.diseaseCount}',
                l10n.diseases,
                AppColors.warmOrange,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Recent Activity Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.recentActivity,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ScanHistoryScreen(),
                    ),
                  );
                },
                child: Text(
                  l10n.viewHistory,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.primaryOlive,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Recent Activity Item
          if (latestScan != null)
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: ListTile(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ScanHistoryScreen(),
                    ),
                  );
                },
                leading: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: latestScan.isHealthy
                        ? AppColors.accentLime.withValues(alpha: 0.18)
                        : AppColors.creamWheat,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.eco, color: AppColors.primaryOlive),
                ),
                title: Text(
                  _localizedScanTitle(latestScan.title, l10n),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                subtitle: Text(
                  '${latestScan.crop} • ${latestScan.confidence}% Confidence',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
                trailing: const Icon(
                  Icons.chevron_right,
                  color: AppColors.textMuted,
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _localizedScanTitle(String title, AppLocalizations l10n) {
    switch (title) {
      case 'Northern Leaf Blight':
        return l10n.diseaseNorthernLeafBlight;
      case 'Common Rust':
        return l10n.diseaseCommonRust;
      case 'Anthracnose / Red Rot':
        return l10n.diseaseAnthracnoseRedRot;
      case 'Sorghum Rust':
        return l10n.diseaseSorghumRust;
      default:
        return title;
    }
  }

  Widget _buildStatCard(String value, String label, Color accentColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: accentColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
