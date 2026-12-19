import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import 'disease_model.dart';

class DiseaseDetailsScreen extends StatefulWidget {
  final DiseaseEntry? disease;
  final String title;
  final String subtitle;
  final String cropTag;
  final String categoryTag;
  final String severity;
  final String overview;
  final List<String> symptoms;
  final List<String> treatments;
  final String? nameUr;
  final TreatmentInfo? chemicalTreatment;
  final TreatmentInfo? organicTreatment;
  final List<String> prevention;

  const DiseaseDetailsScreen({
    super.key,
    this.disease,
    required this.title,
    required this.subtitle,
    required this.cropTag,
    required this.categoryTag,
    this.severity = 'MODERATE',
    required this.overview,
    required this.symptoms,
    required this.treatments,
    this.nameUr,
    this.chemicalTreatment,
    this.organicTreatment,
    this.prevention = const [],
  });

  @override
  State<DiseaseDetailsScreen> createState() => _DiseaseDetailsScreenState();
}

class _DiseaseDetailsScreenState extends State<DiseaseDetailsScreen> {
  bool _isBookmarked = false;

  String _localizedCategory(String raw, AppLocalizations l10n) {
    if (raw.toUpperCase() == 'FUNGAL') return l10n.fungal;
    return raw;
  }

  String _localizedCrop(String raw, AppLocalizations l10n) {
    switch (raw.toUpperCase()) {
      case 'MAIZE':
        return l10n.maizeUpper;
      case 'SORGHUM':
        return l10n.sorghumUpper;
      default:
        return raw;
    }
  }

  String _localizedSeverity(String raw, AppLocalizations l10n) {
    switch (raw.toUpperCase()) {
      case 'HIGH':
        return l10n.high;
      case 'MEDIUM':
        return l10n.medium;
      case 'MODERATE':
        return l10n.moderate;
      case 'LOW':
        return l10n.low;
      default:
        return raw;
    }
  }

  void _toggleBookmark(String displayTitle) {
    setState(() => _isBookmarked = !_isBookmarked);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 1),
        content: Text(
          _isBookmarked
              ? '$displayTitle saved to bookmarks'
              : '$displayTitle removed from bookmarks',
        ),
      ),
    );
  }

  void _showShareSheet({
    required String displayTitle,
    required String cropLabel,
    required String categoryLabel,
    required String severityLabel,
    required TreatmentInfo? chem,
  }) {
    final primaryTreatment = chem != null
        ? '${chem.name} (${chem.dosage}, ${chem.schedule})'
        : (widget.treatments.isNotEmpty
              ? widget.treatments.first
              : 'Consult local agri-extension officer.');

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.backgroundLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                displayTitle,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 10),
              Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$displayTitle ($cropLabel)',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$severityLabel • $categoryLabel',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.warmOrange,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        primaryTreatment,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Shared $displayTitle')),
                    );
                  },
                  icon: const Icon(Icons.share),
                  label: const Text('Share'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bool isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final DiseaseEntry? entry = widget.disease;

    final String primaryTitle = entry != null
        ? entry.displayName(isUrdu)
        : (isUrdu && widget.nameUr != null && widget.nameUr!.isNotEmpty
              ? widget.nameUr!
              : widget.title);

    final String secondaryName = isUrdu
        ? (entry?.name ?? widget.title)
        : (entry?.nameUr ?? widget.nameUr ?? '');

    final String displaySubtitle = isUrdu
        ? (entry?.name ?? widget.title)
        : widget.subtitle;

    final String displayOverview = entry != null
        ? entry.displayOverview(isUrdu)
        : widget.overview;

    final List<String> displaySymptoms = entry != null
        ? entry.displaySymptoms(isUrdu)
        : widget.symptoms;

    final TreatmentInfo? chem = entry != null
        ? entry.displayChemicalTreatment(isUrdu)
        : widget.chemicalTreatment;

    final TreatmentInfo? org = entry != null
        ? entry.displayOrganicTreatment(isUrdu)
        : widget.organicTreatment;

    final List<String> displayPrevention = entry != null
        ? entry.displayPrevention(isUrdu)
        : widget.prevention;

    final String categoryLabel = _localizedCategory(widget.categoryTag, l10n);
    final String cropLabel = _localizedCrop(widget.cropTag, l10n);
    final String severityLabel = _localizedSeverity(widget.severity, l10n);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: AppColors.textDark,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          l10n.diseaseDetailTitle,
          style: TextStyle(
            fontSize: isUrdu ? 15 : 13,
            fontWeight: FontWeight.bold,
            letterSpacing: isUrdu ? 0 : 1,
            color: AppColors.textDark,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
              color: _isBookmarked ? AppColors.primaryOlive : AppColors.textDark,
            ),
            onPressed: () => _toggleBookmark(primaryTitle),
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined, color: AppColors.textDark),
            onPressed: () => _showShareSheet(
              displayTitle: primaryTitle,
              cropLabel: cropLabel,
              categoryLabel: categoryLabel,
              severityLabel: severityLabel,
              chem: chem,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Symptom Banner
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: AppColors.creamWheat.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.eco,
                    size: 54,
                    color: AppColors.primaryOlive,
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      l10n.infectedLeafBanner,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: isUrdu ? 13 : 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: isUrdu ? 0 : 1,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Header & Pills
          Text(
            primaryTitle,
            textAlign: TextAlign.start,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          if (!isUrdu && secondaryName.isNotEmpty) ...[
            const SizedBox(height: 4),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Text(
                secondaryName,
                style: GoogleFonts.notoNastaliqUrdu(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  height: 1.9,
                  color: AppColors.primaryOlive,
                ),
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            displaySubtitle,
            textAlign: TextAlign.start,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildPill(
                categoryLabel,
                backgroundColor: AppColors.primaryOlive,
                textColor: Colors.white,
                isUrdu: isUrdu,
              ),
              _buildPill(
                cropLabel,
                backgroundColor: Colors.grey.shade200,
                textColor: AppColors.textDark,
                isUrdu: isUrdu,
              ),
              _buildPill(
                severityLabel,
                backgroundColor: AppColors.warmOrange.withValues(alpha: 0.18),
                textColor: AppColors.warmOrange,
                isUrdu: isUrdu,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Overview
          _buildSectionHeader(l10n.overview, isUrdu),
          const SizedBox(height: 8),
          Text(
            displayOverview,
            textAlign: TextAlign.start,
            style: TextStyle(
              fontSize: 14,
              height: isUrdu ? 1.95 : 1.5,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 24),

          // Identification & Symptoms
          _buildSectionHeader(l10n.identificationAndSymptoms, isUrdu),
          const SizedBox(height: 10),
          ...displaySymptoms.map((s) => _buildSymptomRow(s, isUrdu)),
          const SizedBox(height: 16),

          // Recommended Management
          _buildSectionHeader(l10n.recommendedManagement, isUrdu),
          const SizedBox(height: 10),
          if (chem != null)
            _buildStructuredTreatmentCard(
              l10n.chemicalTreatment,
              chem,
              Icons.medication,
              AppColors.creamWheat,
              l10n,
              isUrdu,
            ),
          if (org != null)
            _buildStructuredTreatmentCard(
              l10n.organicTreatment,
              org,
              Icons.spa,
              AppColors.accentLime.withValues(alpha: 0.2),
              l10n,
              isUrdu,
            ),
          if (chem == null && org == null)
            ...widget.treatments.map((t) => _buildTreatmentCard(t, isUrdu)),

          if (displayPrevention.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildSectionHeader(l10n.preventionAndHygiene, isUrdu),
            const SizedBox(height: 10),
            ...displayPrevention.map((p) => _buildTreatmentCard(p, isUrdu)),
          ],
        ],
      ),
    );
  }

  Widget _buildPill(
    String label, {
    required Color backgroundColor,
    required Color textColor,
    required bool isUrdu,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 12,
        vertical: isUrdu ? 8 : 6,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: isUrdu ? 12 : 11,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String label, bool isUrdu) {
    return Text(
      label,
      textAlign: TextAlign.start,
      style: TextStyle(
        fontSize: isUrdu ? 13 : 12,
        fontWeight: FontWeight.bold,
        letterSpacing: isUrdu ? 0 : 0.6,
        color: AppColors.textMuted,
      ),
    );
  }

  Widget _buildSymptomRow(String symptom, bool isUrdu) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '•',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryOlive,
              height: isUrdu ? 1.85 : 1.35,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              symptom,
              textAlign: TextAlign.start,
              style: TextStyle(
                fontSize: 14,
                height: isUrdu ? 1.9 : 1.4,
                color: AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStructuredTreatmentCard(
    String badge,
    TreatmentInfo info,
    IconData icon,
    Color iconBg,
    AppLocalizations l10n,
    bool isUrdu,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: AppColors.primaryOlive, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        badge,
                        style: TextStyle(
                          fontSize: isUrdu ? 11 : 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: isUrdu ? 0 : 0.5,
                          color: AppColors.primaryOlive,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        info.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${l10n.dosageLabel}\n${info.dosage}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    '${l10n.scheduleLabel}\n${info.schedule}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '${l10n.precautionLabel}: ${info.precaution}',
              textAlign: TextAlign.start,
              style: TextStyle(
                fontSize: 12,
                height: isUrdu ? 1.85 : 1.4,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTreatmentCard(String treatment, bool isUrdu) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: AppColors.primaryOlive,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                treatment,
                textAlign: TextAlign.start,
                style: TextStyle(
                  fontSize: 13.5,
                  height: isUrdu ? 1.9 : 1.4,
                  color: AppColors.textDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
