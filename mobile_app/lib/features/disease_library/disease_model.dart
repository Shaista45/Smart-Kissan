import 'dart:convert';
import 'package:flutter/services.dart';

class TreatmentInfo {
  final String name;
  final String dosage;
  final String schedule;
  final String precaution;

  const TreatmentInfo({
    required this.name,
    required this.dosage,
    required this.schedule,
    required this.precaution,
  });

  factory TreatmentInfo.fromJson(Map<String, dynamic> json) => TreatmentInfo(
    name: json['name'] as String,
    dosage: json['dosage'] as String,
    schedule: json['schedule'] as String,
    precaution: json['precaution'] as String,
  );
}

class DiseaseEntry {
  final String id;
  final String name;
  final String nameUr;
  final String crop;
  final String category;
  final String severity;
  final String overview;
  final List<String> symptoms;
  final TreatmentInfo chemicalTreatment;
  final TreatmentInfo organicTreatment;
  final List<String> prevention;

  const DiseaseEntry({
    required this.id,
    required this.name,
    required this.nameUr,
    required this.crop,
    required this.category,
    required this.severity,
    required this.overview,
    required this.symptoms,
    required this.chemicalTreatment,
    required this.organicTreatment,
    required this.prevention,
  });

  factory DiseaseEntry.fromJson(Map<String, dynamic> json) => DiseaseEntry(
    id: json['id'] as String,
    name: json['name'] as String,
    nameUr: json['name_ur'] as String,
    crop: json['crop'] as String,
    category: json['category'] as String,
    severity: json['severity'] as String,
    overview: json['overview'] as String,
    symptoms: List<String>.from(json['symptoms'] as List<dynamic>),
    chemicalTreatment: TreatmentInfo.fromJson(
      json['chemical_treatment'] as Map<String, dynamic>,
    ),
    organicTreatment: TreatmentInfo.fromJson(
      json['organic_treatment'] as Map<String, dynamic>,
    ),
    prevention: List<String>.from(json['prevention'] as List<dynamic>),
  );
}

class DiseaseRepository {
  static const List<String> _assetPaths = [
    'assets/diseases/maize/northern_leaf_blight.json',
    'assets/diseases/maize/common_rust.json',
    'assets/diseases/sorghum/anthracnose_red_rot.json',
    'assets/diseases/sorghum/rust.json',
  ];

  static Future<List<DiseaseEntry>> loadAll() async {
    final entries = await Future.wait(
      _assetPaths.map((path) async {
        final jsonStr = await rootBundle.loadString(path);
        final data = jsonDecode(jsonStr) as Map<String, dynamic>;
        return DiseaseEntry.fromJson(data);
      }),
    );
    return entries;
  }
}
