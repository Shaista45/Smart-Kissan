import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../disease_library/disease_details_screen.dart';
import '../disease_library/disease_model.dart';
import 'scan_history_provider.dart';

class ScanHistoryScreen extends StatefulWidget {
  const ScanHistoryScreen({super.key});

  @override
  State<ScanHistoryScreen> createState() => _ScanHistoryScreenState();
}

class _ScanHistoryScreenState extends State<ScanHistoryScreen> {
  static const List<String> _filterKeys = ['All Scans', 'Maize', 'Sorghum'];

  String _selectedFilter = 'All Scans';
  bool _isSearching = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _filterLabel(String key, AppLocalizations l10n) {
    switch (key) {
      case 'All Scans':
        return l10n.allScans;
      case 'Maize':
        return l10n.maize;
      case 'Sorghum':
        return l10n.sorghum;
      default:
        return key;
    }
  }

  Future<void> _onScanCardTap(ScanRecord scan) async {
    if (scan.isHealthy) {
      _showHealthySummarySheet(scan);
      return;
    }

    DiseaseEntry? matched;
    try {
      final entries = await DiseaseRepository.loadAll();
      for (final entry in entries) {
        if (entry.name.toLowerCase() == scan.title.toLowerCase()) {
          matched = entry;
          break;
        }
      }
    } catch (_) {
      matched = null;
    }

    if (!mounted) return;

    if (matched != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DiseaseDetailsScreen(
            disease: matched,
            title: matched!.name,
            subtitle:
                '${matched.crop} • Scanned on ${scan.date} (${scan.confidence}% confidence)',
            cropTag: matched.crop.toUpperCase(),
            categoryTag: matched.category,
            severity: matched.severity,
            overview: matched.overview,
            symptoms: matched.symptoms,
            treatments: [
              '${matched.chemicalTreatment.name} (${matched.chemicalTreatment.dosage}, ${matched.chemicalTreatment.schedule})',
              '${matched.organicTreatment.name} (${matched.organicTreatment.dosage}, ${matched.organicTreatment.schedule})',
            ],
            nameUr: matched.nameUr,
            chemicalTreatment: matched.chemicalTreatment,
            organicTreatment: matched.organicTreatment,
            prevention: matched.prevention,
          ),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DiseaseDetailsScreen(
          title: scan.title,
          subtitle:
              '${scan.crop} • Scanned on ${scan.date} (${scan.confidence}% confidence)',
          cropTag: scan.crop.toUpperCase(),
          categoryTag: 'FUNGAL',
          severity: 'MODERATE',
          overview:
              '${scan.title} detected in ${scan.crop} foliage during field scanning. Early management prevents rapid lesion spread during humid weather.',
          symptoms: const [
            'Distinct necrotic or chlorotic lesions along leaf blades.',
            'Progressive spread from lower canopy leaves upward.',
          ],
          treatments: const [
            'Apply Mancozeb 75% WP (2g / Liter Water) every 10–14 days.',
            'Rotate crops with non-host legumes in the next growing season.',
          ],
        ),
      ),
    );
  }

  void _showHealthySummarySheet(ScanRecord scan) {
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
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.accentLime.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.verified_outlined,
                      color: AppColors.primaryOlive,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          scan.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        Text(
                          '${scan.crop} • ${scan.date}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Confidence Score: ${scan.confidence}% — No disease symptoms detected. Continue weekly scouting and balanced irrigation.',
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(sheetContext),
                  child: const Text('Close'),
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
    final scanProvider = context.watch<ScanHistoryProvider>();
    final scans = scanProvider.filterScans(_selectedFilter, _searchQuery);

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
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(
                  color: AppColors.textDark,
                  fontSize: 16,
                ),
                decoration: const InputDecoration(
                  hintText: 'Search scan history...',
                  hintStyle: TextStyle(color: AppColors.textMuted),
                  border: InputBorder.none,
                ),
                onChanged: (value) => setState(() => _searchQuery = value),
              )
            : Text(
                l10n.scanHistoryTitle,
                style: const TextStyle(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.bold,
                ),
              ),
        actions: [
          IconButton(
            icon: Icon(
              _isSearching ? Icons.close : Icons.search,
              color: AppColors.textDark,
            ),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _isSearching = false;
                  _searchQuery = '';
                  _searchController.clear();
                } else {
                  _isSearching = true;
                }
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              scrollDirection: Axis.horizontal,
              itemCount: _filterKeys.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filterKey = _filterKeys[index];
                final isSelected = _selectedFilter == filterKey;
                return ChoiceChip(
                  label: Text(_filterLabel(filterKey, l10n)),
                  selected: isSelected,
                  showCheckmark: false,
                  selectedColor: AppColors.textDark,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: isSelected
                        ? AppColors.textDark
                        : Colors.grey.shade300,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textDark,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.w500,
                    fontSize: 13,
                  ),
                  onSelected: (_) =>
                      setState(() => _selectedFilter = filterKey),
                );
              },
            ),
          ),
          Expanded(
            child: scans.isEmpty
                ? const Center(
                    child: Text(
                      'No matching scans found.',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 14,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: scans.length,
                    itemBuilder: (context, index) => _buildScanCard(scans[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildScanCard(ScanRecord scan) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _onScanCardTap(scan),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: scan.isHealthy
                      ? AppColors.accentLime.withValues(alpha: 0.18)
                      : AppColors.creamWheat,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.eco,
                  size: 30,
                  color: AppColors.primaryOlive,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            scan.title,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          scan.date,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text.rich(
                      TextSpan(
                        text: 'Confidence Score: ',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                        children: [
                          TextSpan(
                            text: '${scan.confidence}%',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: scan.tags.map(_buildPillTag).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPillTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}
