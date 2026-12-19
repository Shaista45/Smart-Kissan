import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/api_constants.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/localization/locale_provider.dart';
import '../../core/utils/urdu_display_helper.dart';
import '../authentication/auth_provider.dart';
import '../disease_detection/image_capture_screen.dart';
import '../reminders/reminders_screen.dart';
import '../scan_history/scan_history_provider.dart';
import '../scan_history/scan_history_screen.dart';
import '../weather/weather_provider.dart';
import '../weather/weather_screen.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<int>? onSwitchTab;

  const HomeScreen({super.key, this.onSwitchTab});

  String _localizedWeatherCondition(String rawCondition, bool isUrdu) {
    if (!isUrdu) return rawCondition;
    final upper = rawCondition.trim().toUpperCase();
    if (upper.contains('PARTLY CLOUDY') ||
        upper.contains('FEW CLOUDS') ||
        upper.contains('SCATTERED CLOUDS')) {
      return 'جزوی ابر آلود';
    }
    if (upper.contains('THUNDER')) {
      return 'گرج چمک کے ساتھ بارش';
    }
    if (upper.contains('DRIZZLE')) {
      return 'ہلکی بوندا باندی';
    }
    if (upper.contains('RAIN') || upper.contains('SHOWER')) {
      return 'بارش';
    }
    if (upper.contains('SUNNY')) {
      return 'دھوپ';
    }
    if (upper.contains('CLEAR')) {
      return 'صاف موسم';
    }
    if (upper.contains('CLOUD') || upper.contains('OVERCAST')) {
      return 'ابر آلود';
    }
    if (upper.contains('MIST') ||
        upper.contains('FOG') ||
        upper.contains('HAZE') ||
        upper.contains('SMOKE')) {
      return 'دھند';
    }
    return rawCondition;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isUrdu = context.watch<LocaleProvider>().isUrdu;
    final scanProvider = context.watch<ScanHistoryProvider>();
    final weatherProvider = context.watch<WeatherProvider>();
    final authProvider = context.watch<AuthProvider>();
    final weather = weatherProvider.weatherData;
    final latestScan = scanProvider.latestScan;

    final displayName = UrduDisplayHelper.localizeName(
      authProvider.fullName,
      isUrdu,
      nameUr: authProvider.fullNameUr,
    );
    final rawLocation =
        weather?.cityName ??
        (authProvider.location.isNotEmpty
            ? authProvider.location
            : ApiConstants.defaultCity);
    final displayLocation = UrduDisplayHelper.localizeLocation(
      rawLocation,
      isUrdu,
      locationUr: weather == null ? authProvider.locationUr : null,
    );

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: isUrdu ? 96 : kToolbarHeight,
        title: Padding(
          padding: EdgeInsets.only(bottom: isUrdu ? 6 : 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.welcomeUser(displayName),
                softWrap: true,
                style: TextStyle(
                  color: AppColors.textDark,
                  fontSize: isUrdu ? 19 : 20,
                  fontWeight: FontWeight.bold,
                  height: isUrdu ? 1.95 : null,
                  leadingDistribution: TextLeadingDistribution.even,
                ),
              ),
              SizedBox(height: isUrdu ? 6 : 2),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.location_on,
                    size: 14,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      displayLocation,
                      softWrap: true,
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                        height: isUrdu ? 1.95 : null,
                        leadingDistribution: TextLeadingDistribution.even,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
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
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: isUrdu ? 14 : 8),
            child: const SizedBox.shrink(),
          ),

          // Weather Forecast Card
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.cloud_outlined,
                            color: AppColors.primaryOlive,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              l10n.weatherForecast,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                height: isUrdu ? 1.8 : null,
                                leadingDistribution:
                                    TextLeadingDistribution.even,
                              ),
                            ),
                          ),
                        ],
                      ),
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
                            style: TextStyle(
                              color: AppColors.primaryOlive,
                              fontSize: 12,
                              height: isUrdu ? 1.8 : null,
                              leadingDistribution: TextLeadingDistribution.even,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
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
                      Flexible(
                        child: Column(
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
                              weather != null
                                  ? _localizedWeatherCondition(
                                      weather.condition,
                                      isUrdu,
                                    )
                                  : (weatherProvider.errorMessage ??
                                        l10n.loadingLabel),
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                                height: isUrdu ? 1.85 : null,
                                leadingDistribution:
                                    TextLeadingDistribution.even,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            weather != null
                                ? l10n.humidityLabel(weather.humidity)
                                : l10n.humidityLabel(0),
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                              height: isUrdu ? 1.85 : null,
                              leadingDistribution: TextLeadingDistribution.even,
                            ),
                          ),
                          Text(
                            weather != null
                                ? l10n.windLabel(weather.windSpeedKmh.round())
                                : l10n.windLabel(0),
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                              height: isUrdu ? 1.85 : null,
                              leadingDistribution: TextLeadingDistribution.even,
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
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    height: isUrdu ? 1.9 : null,
                    leadingDistribution: TextLeadingDistribution.even,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.cropDiagnosisSubtitle,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    height: isUrdu ? 1.9 : null,
                    leadingDistribution: TextLeadingDistribution.even,
                  ),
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
                    style: TextStyle(
                      color: AppColors.primaryOlive,
                      fontWeight: FontWeight.bold,
                      height: isUrdu ? 1.9 : null,
                      leadingDistribution: TextLeadingDistribution.even,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    minimumSize: Size.zero,
                    padding: EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: isUrdu ? 12 : 10,
                    ),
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
                isUrdu,
              ),
              const SizedBox(width: 10),
              _buildStatCard(
                '${scanProvider.healthyCount}',
                l10n.healthy,
                AppColors.accentLime,
                isUrdu,
              ),
              const SizedBox(width: 10),
              _buildStatCard(
                '${scanProvider.diseaseCount}',
                l10n.diseases,
                AppColors.warmOrange,
                isUrdu,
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
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: AppColors.textMuted,
                  height: isUrdu ? 1.85 : null,
                  leadingDistribution: TextLeadingDistribution.even,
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
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.primaryOlive,
                    fontWeight: FontWeight.w600,
                    height: isUrdu ? 1.85 : null,
                    leadingDistribution: TextLeadingDistribution.even,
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
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: isUrdu ? 8 : 4,
                ),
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
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    height: isUrdu ? 1.9 : null,
                    leadingDistribution: TextLeadingDistribution.even,
                  ),
                ),
                subtitle: Text(
                  '${_localizedCropName(latestScan.crop, l10n)} • ${l10n.confidencePercent(latestScan.confidence)}',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                    height: isUrdu ? 1.85 : null,
                    leadingDistribution: TextLeadingDistribution.even,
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

  String _localizedCropName(String crop, AppLocalizations l10n) {
    switch (crop.toLowerCase()) {
      case 'maize':
        return l10n.maize;
      case 'sorghum':
        return l10n.sorghum;
      default:
        return crop;
    }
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

  Widget _buildStatCard(
    String value,
    String label,
    Color accentColor,
    bool isUrdu,
  ) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 6,
          vertical: isUrdu ? 16 : 14,
        ),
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
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: isUrdu ? 11 : 10,
                fontWeight: FontWeight.bold,
                color: AppColors.textMuted,
                height: isUrdu ? 1.85 : null,
                leadingDistribution: TextLeadingDistribution.even,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
