import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ScanRecord {
  final String id;
  final String title;
  final String crop;
  final String date;
  final int confidence;
  final bool isHealthy;
  final List<String> tags;

  const ScanRecord({
    required this.id,
    required this.title,
    required this.crop,
    required this.date,
    required this.confidence,
    required this.isHealthy,
    required this.tags,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'crop': crop,
    'date': date,
    'confidence': confidence,
    'isHealthy': isHealthy,
    'tags': tags,
  };

  factory ScanRecord.fromJson(Map<String, dynamic> json) => ScanRecord(
    id: json['id'] as String,
    title: json['title'] as String,
    crop: json['crop'] as String,
    date: json['date'] as String,
    confidence: json['confidence'] as int,
    isHealthy: json['isHealthy'] as bool,
    tags: List<String>.from(json['tags'] as List<dynamic>? ?? const []),
  );
}

class ScanHistoryProvider extends ChangeNotifier {
  static const String _storageKey = 'scan_history_v1';

  static const List<ScanRecord> _defaultScans = [
    ScanRecord(
      id: 'scan_1',
      title: 'Northern Leaf Blight',
      crop: 'Maize',
      date: 'May 24, 2026',
      confidence: 94,
      isHealthy: false,
      tags: ['MAIZE', 'FUNGAL'],
    ),
    ScanRecord(
      id: 'scan_2',
      title: 'Healthy Leaf',
      crop: 'Maize',
      date: 'May 21, 2026',
      confidence: 98,
      isHealthy: true,
      tags: ['MAIZE', 'NO DISEASE'],
    ),
    ScanRecord(
      id: 'scan_3',
      title: 'Anthracnose / Red Rot',
      crop: 'Sorghum',
      date: 'May 18, 2026',
      confidence: 89,
      isHealthy: false,
      tags: ['SORGHUM', 'FUNGAL'],
    ),
    ScanRecord(
      id: 'scan_4',
      title: 'Common Rust',
      crop: 'Maize',
      date: 'May 14, 2026',
      confidence: 92,
      isHealthy: false,
      tags: ['MAIZE', 'FUNGAL'],
    ),
    ScanRecord(
      id: 'scan_5',
      title: 'Healthy Leaf',
      crop: 'Sorghum',
      date: 'May 10, 2026',
      confidence: 97,
      isHealthy: true,
      tags: ['SORGHUM', 'NO DISEASE'],
    ),
    ScanRecord(
      id: 'scan_6',
      title: 'Sorghum Rust',
      crop: 'Sorghum',
      date: 'May 05, 2026',
      confidence: 87,
      isHealthy: false,
      tags: ['SORGHUM', 'FUNGAL'],
    ),
  ];

  final List<ScanRecord> _scans = List<ScanRecord>.from(_defaultScans);

  List<ScanRecord> get scans => List.unmodifiable(_scans);

  int get totalScans => _scans.length;

  int get healthyCount => _scans.where((s) => s.isHealthy).length;

  int get diseaseCount => _scans.where((s) => !s.isHealthy).length;

  ScanRecord? get latestScan => _scans.isEmpty ? null : _scans.first;

  Future<void> loadScans() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as List<dynamic>;
      _scans
        ..clear()
        ..addAll(
          decoded.map(
            (item) => ScanRecord.fromJson(item as Map<String, dynamic>),
          ),
        );
      notifyListeners();
    }
  }

  List<ScanRecord> filterScans(String cropFilter, String query) {
    final trimmed = query.trim().toLowerCase();
    return _scans.where((scan) {
      final matchesCrop = cropFilter == 'All Scans' || scan.crop == cropFilter;
      final matchesQuery = trimmed.isEmpty ||
          scan.title.toLowerCase().contains(trimmed) ||
          scan.crop.toLowerCase().contains(trimmed) ||
          scan.tags.any((tag) => tag.toLowerCase().contains(trimmed));
      return matchesCrop && matchesQuery;
    }).toList();
  }

  Future<void> addScan({
    required String title,
    required String crop,
    required int confidence,
    required bool isHealthy,
    List<String>? tags,
  }) async {
    final now = DateTime.now();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final date = '${months[now.month - 1]} ${now.day}, ${now.year}';
    final record = ScanRecord(
      id: 'scan_${now.microsecondsSinceEpoch}',
      title: title,
      crop: crop,
      date: date,
      confidence: confidence,
      isHealthy: isHealthy,
      tags: tags ??
          [
            crop.toUpperCase(),
            isHealthy ? 'NO DISEASE' : 'FUNGAL',
          ],
    );
    _scans.insert(0, record);
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(_scans.map((s) => s.toJson()).toList()),
    );
  }
}
