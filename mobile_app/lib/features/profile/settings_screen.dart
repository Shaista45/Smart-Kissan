import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _emailNotifications = true;
  bool _pushNotifications = true;
  bool _darkMode = false;
  bool _locationServices = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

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
        title: Text(
          l10n.settingsTitle,
          style: const TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader(l10n.accountSection),
          const SizedBox(height: 8),
          _buildSwitchCard(
            title: l10n.emailNotifications,
            subtitle: 'Weekly crop health summaries and tips',
            value: _emailNotifications,
            onChanged: (val) => setState(() => _emailNotifications = val),
          ),
          _buildSwitchCard(
            title: l10n.pushNotifications,
            subtitle: 'Alerts for reminders and disease warnings',
            value: _pushNotifications,
            onChanged: (val) => setState(() => _pushNotifications = val),
          ),
          const SizedBox(height: 20),
          _buildSectionHeader(l10n.preferencesSection),
          const SizedBox(height: 8),
          _buildSwitchCard(
            title: l10n.darkMode,
            subtitle: 'Reduce glare during evening fieldwork',
            value: _darkMode,
            onChanged: (val) => setState(() => _darkMode = val),
          ),
          _buildSwitchCard(
            title: l10n.locationServices,
            subtitle: 'Local weather and nearby agri-shops',
            value: _locationServices,
            onChanged: (val) => setState(() => _locationServices = val),
          ),
          const SizedBox(height: 20),
          _buildSectionHeader(l10n.supportLegalSection),
          const SizedBox(height: 8),
          _buildNavCard(
            Icons.help_outline,
            l10n.helpCenter,
            'Need field or app assistance?\n\n• Support Helpline: +92 42 111 547 226\n• Email: support@smartkisaan.pk\n• Hours: Mon–Sat, 08:00 AM – 06:00 PM PKT\n\nTip: Capture crop leaves in bright natural daylight for the highest AI diagnosis confidence.',
          ),
          _buildNavCard(
            Icons.privacy_tip_outlined,
            l10n.privacyPolicy,
            'Smart Kisaan stores your farm logs, scan history, reminders, and language preferences securely on your device.\n\nLeaf images submitted for AI diagnosis are processed solely to detect Maize and Sorghum diseases and provide localized agronomic guidance. We never sell or share farmer location or crop data with third-party advertisers.',
          ),
          _buildNavCard(
            Icons.description_outlined,
            l10n.termsOfService,
            'Smart Kisaan provides AI-assisted crop disease identification, weather advisories, and agri-input guidance as decision-support tools.\n\nAlways verify recommended fungicide dosages (such as Mancozeb 75% WP) on product labels and follow local agricultural safety guidelines before field spraying.',
          ),
          const SizedBox(height: 28),
          const Center(
            child: Text(
              'VERSION 1.2.0 (STABLE)',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
                color: AppColors.textMuted,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.6,
        color: AppColors.textMuted,
      ),
    );
  }

  Widget _buildSwitchCard({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: SwitchListTile(
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: AppColors.textDark,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
        value: value,
        activeThumbColor: AppColors.primaryOlive,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildNavCard(IconData icon, String title, String details) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppColors.primaryOlive),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 14,
            color: AppColors.textDark,
          ),
        ),
        trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted),
        onTap: () {
          showModalBottomSheet<void>(
            context: context,
            backgroundColor: AppColors.backgroundLight,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            builder: (sheetContext) => Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icon, color: AppColors.primaryOlive),
                      const SizedBox(width: 10),
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    details,
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.5,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      child: const Text('Close'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
