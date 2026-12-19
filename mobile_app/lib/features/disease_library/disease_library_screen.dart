import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/localization/locale_provider.dart';
import 'disease_details_screen.dart';
import 'disease_model.dart';

class DiseaseLibraryScreen extends StatefulWidget {
  const DiseaseLibraryScreen({super.key});

  @override
  State<DiseaseLibraryScreen> createState() => _DiseaseLibraryScreenState();
}

class _DiseaseLibraryScreenState extends State<DiseaseLibraryScreen> {
  static const List<String> _cropKeys = ['All Crops', 'Maize', 'Sorghum'];

  late final Future<List<DiseaseEntry>> _diseasesFuture;
  String _selectedCrop = 'All Crops';
  String _selectedSeverity = 'All';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _diseasesFuture = DiseaseRepository.loadAll();
  }

  String _cropLabel(String key, AppLocalizations l10n) {
    switch (key) {
      case 'All Crops':
        return l10n.allCrops;
      case 'Maize':
        return l10n.maize;
      case 'Sorghum':
        return l10n.sorghum;
      default:
        return key;
    }
  }

  List<DiseaseEntry> _filterDiseases(List<DiseaseEntry> entries) {
    final query = _searchQuery.trim().toLowerCase();
    return entries.where((entry) {
      final matchesCrop =
          _selectedCrop == 'All Crops' || entry.crop == _selectedCrop;
      final matchesSeverity =
          _selectedSeverity == 'All' || entry.severity == _selectedSeverity;
      final matchesQuery = query.isEmpty ||
          entry.name.toLowerCase().contains(query) ||
          entry.nameUr.toLowerCase().contains(query) ||
          entry.crop.toLowerCase().contains(query) ||
          entry.overview.toLowerCase().contains(query) ||
          entry.symptoms.any((s) => s.toLowerCase().contains(query));
      return matchesCrop && matchesSeverity && matchesQuery;
    }).toList();
  }

  void _showFilterSheet(AppLocalizations l10n) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.backgroundLight,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.filterEncyclopedia,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.6,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.cropLabel,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _cropKeys.map((cropKey) {
                      final selected = _selectedCrop == cropKey;
                      return ChoiceChip(
                        label: Text(_cropLabel(cropKey, l10n)),
                        selected: selected,
                        selectedColor: AppColors.primaryOlive,
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : AppColors.textDark,
                        ),
                        onSelected: (_) {
                          setState(() => _selectedCrop = cropKey);
                          setSheetState(() {});
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.severityLabel,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ['All', 'HIGH', 'MODERATE'].map((sev) {
                      final selected = _selectedSeverity == sev;
                      return ChoiceChip(
                        label: Text(sev),
                        selected: selected,
                        selectedColor: AppColors.textDark,
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : AppColors.textDark,
                        ),
                        onSelected: (_) {
                          setState(() => _selectedSeverity = sev);
                          setSheetState(() {});
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      child: Text(l10n.applyFilters),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isUrdu = context.watch<LocaleProvider>().isUrdu;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: Text(
          l10n.cropEncyclopedia,
          style: const TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: FutureBuilder<List<DiseaseEntry>>(
        future: _diseasesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryOlive),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Failed to load disease knowledge base: ${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textMuted),
                ),
              ),
            );
          }

          final filtered = _filterDiseases(snapshot.data ?? const []);

          return ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              TextField(
                onChanged: (value) => setState(() => _searchQuery = value),
                decoration: InputDecoration(
                  hintText: l10n.searchDiseasesHint,
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.textMuted,
                  ),
                  suffixIcon: IconButton(
                    icon: const Icon(
                      Icons.tune,
                      color: AppColors.textMuted,
                    ),
                    onPressed: () => _showFilterSheet(l10n),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _cropKeys
                      .map((cropKey) => _buildCropFilter(cropKey, l10n))
                      .toList(),
                ),
              ),
              const SizedBox(height: 16),
              if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Text(
                      l10n.noMatchingDiseases,
                      style: const TextStyle(color: AppColors.textMuted),
                    ),
                  ),
                )
              else
                ...filtered.map(
                  (entry) => _buildDiseaseCard(
                    entry,
                    l10n: l10n,
                    isUrdu: isUrdu,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCropFilter(String cropKey, AppLocalizations l10n) {
    final bool isSelected = _selectedCrop == cropKey;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(_cropLabel(cropKey, l10n)),
        selected: isSelected,
        selectedColor: AppColors.primaryOlive,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : AppColors.textDark,
        ),
        onSelected: (_) => setState(() => _selectedCrop = cropKey),
      ),
    );
  }

  String _localizedCategory(String raw, AppLocalizations l10n) {
    if (raw.toUpperCase() == 'FUNGAL') return l10n.fungal;
    return raw;
  }

  String _localizedCropUpper(String raw, AppLocalizations l10n) {
    switch (raw.toUpperCase()) {
      case 'MAIZE':
        return l10n.maizeUpper;
      case 'SORGHUM':
        return l10n.sorghumUpper;
      default:
        return raw.toUpperCase();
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

  Widget _buildDiseaseCard(
    DiseaseEntry entry, {
    required AppLocalizations l10n,
    required bool isUrdu,
  }) {
    final displayTitle = entry.displayName(isUrdu);
    final localizedCrop = entry.crop.toLowerCase() == 'maize'
        ? l10n.maize
        : l10n.sorghum;
    final subtitle = isUrdu
        ? '${entry.name} • $localizedCrop'
        : l10n.affectsCropLabel(localizedCrop);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DiseaseDetailsScreen(
                disease: entry,
                title: entry.name,
                subtitle: subtitle,
                cropTag: entry.crop.toUpperCase(),
                categoryTag: entry.category,
                severity: entry.severity,
                overview: entry.overview,
                symptoms: entry.symptoms,
                treatments: [
                  '${entry.chemicalTreatment.name} (${entry.chemicalTreatment.dosage}, ${entry.chemicalTreatment.schedule})',
                  '${entry.organicTreatment.name} (${entry.organicTreatment.dosage}, ${entry.organicTreatment.schedule})',
                ],
                nameUr: entry.nameUr,
                chemicalTreatment: entry.chemicalTreatment,
                organicTreatment: entry.organicTreatment,
                prevention: entry.prevention,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppColors.creamWheat,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.eco, color: AppColors.primaryOlive),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayTitle,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _buildTag(_localizedCategory(entry.category, l10n)),
                        _buildTag(_localizedCropUpper(entry.crop, l10n)),
                        _buildTag(_localizedSeverity(entry.severity, l10n)),
                      ],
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

  Widget _buildTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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
