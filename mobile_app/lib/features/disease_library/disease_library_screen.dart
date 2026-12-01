import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';

class DiseaseLibraryScreen extends StatefulWidget {
  const DiseaseLibraryScreen({super.key});

  @override
  State<DiseaseLibraryScreen> createState() => _DiseaseLibraryScreenState();
}

class _DiseaseLibraryScreenState extends State<DiseaseLibraryScreen> {
  String _selectedCrop = 'All Crops';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text(
          'Crop Encyclopedia',
          style: TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          TextField(
            decoration: InputDecoration(
              hintText: 'Search diseases or symptoms...',
              prefixIcon: const Icon(Icons.search, color: AppColors.textMuted),
              suffixIcon: const Icon(Icons.tune, color: AppColors.textMuted),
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
              children: [
                _buildCropFilter('All Crops'),
                _buildCropFilter('Maize'),
                _buildCropFilter('Sorghum'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildDiseaseCard(
            'Northern Leaf Blight',
            'Affects Maize crops primarily',
            'FUNGAL',
            'LEAF ISSUES',
          ),
          _buildDiseaseCard(
            'Gray Leaf Spot',
            'Affects Maize and Sorghum',
            'FUNGAL',
            'SPREADING',
          ),
          _buildDiseaseCard(
            'Maize Rust',
            'Common in humid regions',
            'FUNGAL',
            'PUSTULES',
          ),
        ],
      ),
    );
  }

  Widget _buildCropFilter(String crop) {
    final bool isSelected = _selectedCrop == crop;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(crop),
        selected: isSelected,
        selectedColor: AppColors.primaryOlive,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : AppColors.textDark,
        ),
        onSelected: (_) => setState(() => _selectedCrop = crop),
      ),
    );
  }

  Widget _buildDiseaseCard(
    String title,
    String desc,
    String tag1,
    String tag2,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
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
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _buildTag(tag1),
                      const SizedBox(width: 6),
                      _buildTag(tag2),
                    ],
                  ),
                ],
              ),
            ),
          ],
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
