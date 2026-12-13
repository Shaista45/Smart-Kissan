import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../chatbot/chatbot_screen.dart';
import '../maps/map_screen.dart';
import 'image_capture_screen.dart';

class DiagnosisResultScreen extends StatefulWidget {
  final File imageFile;
  final String cropType;

  const DiagnosisResultScreen({
    super.key,
    required this.imageFile,
    required this.cropType,
  });

  @override
  State<DiagnosisResultScreen> createState() => _DiagnosisResultScreenState();
}

class _DiagnosisResultScreenState extends State<DiagnosisResultScreen> {
  static const String _diseaseName = 'Northern Leaf Blight';

  bool _isOrganic = false;
  final TextEditingController _chatController = TextEditingController();

  @override
  void dispose() {
    _chatController.dispose();
    super.dispose();
  }

  void _openChatbot([String? query, bool voiceReady = false]) {
    final trimmed = query?.trim();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatbotScreen(
          initialQuery: (trimmed != null && trimmed.isNotEmpty) ? trimmed : null,
          diseaseContext: _diseaseName,
          voiceReady: voiceReady,
        ),
      ),
    );
  }

  void _showConfidenceInfoDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('About AI Diagnosis'),
        content: const Text(
          'Confidence indicates how closely your leaf image matches Northern Leaf Blight symptoms in Smart Kisaan\'s trained crop pathology model.\n\nScores above 85% reflect strong visual match, while field scouting and timely follow-up scans are recommended before applying treatments.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _submitChatQuery() {
    final text = _chatController.text.trim();
    _chatController.clear();
    _openChatbot(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Diagnosis Result'),
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textDark,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.maybePop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline, color: AppColors.textDark),
            onPressed: _showConfidenceInfoDialog,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20.0),
        children: [
          const Text(
            _diseaseName,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.warmOrange.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'MODERATE RISK',
                  style: TextStyle(
                    color: AppColors.warmOrange,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Confidence Meter
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'AI CONFIDENCE',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textMuted,
                ),
              ),
              Text(
                '94%',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryOlive,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: 0.94,
              minHeight: 8,
              backgroundColor: Colors.grey.shade200,
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primaryOlive,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Recommended Treatments Header + Chemical/Organic Toggle
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'RECOMMENDED TREATMENTS',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildTogglePill(
                      label: 'Chemical',
                      isSelected: !_isOrganic,
                      onTap: () => setState(() => _isOrganic = false),
                    ),
                    _buildTogglePill(
                      label: 'Organic',
                      isSelected: _isOrganic,
                      onTap: () => setState(() => _isOrganic = true),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: Colors.grey.shade200),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _isOrganic
                              ? AppColors.accentLime.withValues(alpha: 0.2)
                              : AppColors.creamWheat,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          _isOrganic ? Icons.spa : Icons.medication,
                          color: AppColors.primaryOlive,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _isOrganic
                              ? 'Neem Oil / Bacillus subtilis\nBio-Fungicide'
                              : 'Mancozeb 75% WP\nFungicide Spray',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _isOrganic
                              ? 'DOSAGE\n5ml / Liter Water'
                              : 'DOSAGE\n2g / Liter Water',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          _isOrganic
                              ? 'SCHEDULE\nEvery 7 Days'
                              : 'SCHEDULE\nEvery 10-14 Days',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _isOrganic
                        ? 'SAFETY PRECAUTION: Eco-safe formula; spray early morning or dusk to protect beneficial pollinators.'
                        : 'SAFETY PRECAUTION: Use protective gloves and face mask during application.',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Nearby Shops
          Card(
            color: AppColors.creamWheat.withValues(alpha: 0.4),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: ListTile(
              leading: const Icon(
                Icons.storefront,
                color: AppColors.primaryOlive,
              ),
              title: const Text(
                'WHERE TO BUY NEAR YOU',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
              subtitle: const Text(
                'View nearby registered agri-shops',
                style: TextStyle(fontSize: 11),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MapScreen(
                      recommendedTreatment: _isOrganic
                          ? 'Neem Oil'
                          : 'Mancozeb 75% WP',
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),

          // AI Chat Prompt
          const Text(
            'ASK AI ASSISTANT ABOUT THIS RESULT',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                label: const Text('How do I apply Mancozeb?'),
                onPressed: () => _openChatbot('How do I apply Mancozeb?'),
                backgroundColor: Colors.white,
              ),
              ActionChip(
                label: const Text('Is this dangerous for nearby crops?'),
                onPressed: () =>
                    _openChatbot('Is this dangerous for nearby crops?'),
                backgroundColor: Colors.white,
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Colors.grey.shade200),
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.camera_alt_outlined,
                    color: AppColors.textMuted,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ImageCaptureScreen(),
                      ),
                    );
                  },
                ),
                Expanded(
                  child: TextField(
                    controller: _chatController,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _submitChatQuery(),
                    decoration: InputDecoration(
                      hintText: 'Ask about this disease...',
                      hintStyle: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                      filled: true,
                      fillColor: AppColors.backgroundLight,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: _submitChatQuery,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      color: AppColors.textDark,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_upward,
                      color: Colors.white,
                      size: 19,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.mic_none,
                    color: AppColors.textMuted,
                  ),
                  onPressed: () => _openChatbot(null, true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTogglePill({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryOlive : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}
