import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import 'diagnosis_result_screen.dart';

class ImageQualityScreen extends StatelessWidget {
  final File imageFile;
  final String cropType;

  const ImageQualityScreen({
    super.key,
    required this.imageFile,
    required this.cropType,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Image Verification'),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textDark,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.maybePop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Crop Tag Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primaryOlive,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                cropType.toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Captured Image Box
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                width: double.infinity,
                height: 220,
                child: Image.file(imageFile, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: const [
                Icon(
                  Icons.check_circle,
                  color: AppColors.primaryOlive,
                  size: 18,
                ),
                SizedBox(width: 6),
                Text(
                  'Image Ready for Analysis',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // QUALITY CHECK Section
            const Text(
              'QUALITY CHECK',
              style: TextStyle(
                color: AppColors.textMuted,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 12),
            _buildCheckItem(Icons.brightness_6, 'Brightness', true),
            _buildCheckItem(
              Icons.filter_center_focus,
              'Focus & Sharpness',
              true,
            ),
            _buildCheckItem(Icons.visibility, 'Leaf Visibility', true),

            const Spacer(),

            // CTA Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DiagnosisResultScreen(
                        imageFile: imageFile,
                        cropType: cropType,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.textDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Detect Disease',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckItem(IconData icon, String title, bool passed) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: AppColors.textDark),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
            ),
          ),
          Icon(
            passed ? Icons.check_circle : Icons.cancel,
            color: passed ? AppColors.primaryOlive : AppColors.warmOrange,
            size: 20,
          ),
        ],
      ),
    );
  }
}
