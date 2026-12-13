import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import 'disease_model.dart';

class DiseaseDetailsScreen extends StatefulWidget {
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

  void _toggleBookmark() {
    setState(() => _isBookmarked = !_isBookmarked);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 1),
        content: Text(
          _isBookmarked
              ? '${widget.title} saved to bookmarks'
              : '${widget.title} removed from bookmarks',
        ),
      ),
    );
  }

  void _showShareSheet() {
    final primaryTreatment = widget.chemicalTreatment != null
        ? '${widget.chemicalTreatment!.name} (${widget.chemicalTreatment!.dosage}, ${widget.chemicalTreatment!.schedule})'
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
              const Text(
                'SHARE DISEASE SUMMARY',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.6,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 12),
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
                        '${widget.title} (${widget.cropTag})',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Severity: ${widget.severity} • ${widget.categoryTag}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.warmOrange,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Recommended Treatment:\n$primaryTreatment',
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
                      SnackBar(
                        content: Text('Shared ${widget.title} summary'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.share),
                  label: const Text('Share with Farmer Group'),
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
        title: const Text(
          'DISEASE DETAIL',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
            color: AppColors.textDark,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
              color: _isBookmarked ? AppColors.primaryOlive : AppColors.textDark,
            ),
            onPressed: _toggleBookmark,
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined, color: AppColors.textDark),
            onPressed: _showShareSheet,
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
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.eco,
                    size: 54,
                    color: AppColors.primaryOlive,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'INFECTED LEAF SYMPTOM IMAGE',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Header & Pills
          Text(
            widget.title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          if (widget.nameUr != null && widget.nameUr!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              widget.nameUr!,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryOlive,
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            widget.subtitle,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildPill(
                widget.categoryTag,
                backgroundColor: AppColors.primaryOlive,
                textColor: Colors.white,
              ),
              _buildPill(
                widget.cropTag,
                backgroundColor: Colors.grey.shade200,
                textColor: AppColors.textDark,
              ),
              _buildPill(
                widget.severity,
                backgroundColor: AppColors.warmOrange.withValues(alpha: 0.18),
                textColor: AppColors.warmOrange,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Overview
          _buildSectionHeader('OVERVIEW'),
          const SizedBox(height: 8),
          Text(
            widget.overview,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 24),

          // Identification & Symptoms
          _buildSectionHeader('IDENTIFICATION & SYMPTOMS'),
          const SizedBox(height: 10),
          ...widget.symptoms.map(_buildSymptomRow),
          const SizedBox(height: 16),

          // Recommended Management
          _buildSectionHeader('RECOMMENDED MANAGEMENT'),
          const SizedBox(height: 10),
          if (widget.chemicalTreatment != null)
            _buildStructuredTreatmentCard(
              'CHEMICAL TREATMENT',
              widget.chemicalTreatment!,
              Icons.medication,
              AppColors.creamWheat,
            ),
          if (widget.organicTreatment != null)
            _buildStructuredTreatmentCard(
              'ORGANIC TREATMENT',
              widget.organicTreatment!,
              Icons.spa,
              AppColors.accentLime.withValues(alpha: 0.2),
            ),
          if (widget.chemicalTreatment == null && widget.organicTreatment == null)
            ...widget.treatments.map(_buildTreatmentCard),

          if (widget.prevention.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildSectionHeader('PREVENTION & FIELD HYGIENE'),
            const SizedBox(height: 10),
            ...widget.prevention.map(_buildTreatmentCard),
          ],
        ],
      ),
    );
  }

  Widget _buildPill(
    String label, {
    required Color backgroundColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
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

  Widget _buildSymptomRow(String symptom) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '•',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryOlive,
              height: 1.35,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              symptom,
              style: const TextStyle(
                fontSize: 14,
                height: 1.4,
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
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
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
                    'DOSAGE\n${info.dosage}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'SCHEDULE\n${info.schedule}',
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
              'PRECAUTION: ${info.precaution}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTreatmentCard(String treatment) {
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
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.4,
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
