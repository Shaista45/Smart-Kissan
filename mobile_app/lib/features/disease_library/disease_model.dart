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
  final String overviewUr;
  final List<String> symptoms;
  final List<String> symptomsUr;
  final TreatmentInfo chemicalTreatment;
  final TreatmentInfo? chemicalTreatmentUr;
  final TreatmentInfo organicTreatment;
  final TreatmentInfo? organicTreatmentUr;
  final List<String> prevention;
  final List<String> preventiveMeasuresUr;

  const DiseaseEntry({
    required this.id,
    required this.name,
    required this.nameUr,
    required this.crop,
    required this.category,
    required this.severity,
    required this.overview,
    this.overviewUr = '',
    required this.symptoms,
    this.symptomsUr = const [],
    required this.chemicalTreatment,
    this.chemicalTreatmentUr,
    required this.organicTreatment,
    this.organicTreatmentUr,
    required this.prevention,
    this.preventiveMeasuresUr = const [],
  });

  String displayName(bool isUrdu) =>
      (isUrdu && nameUr.isNotEmpty) ? nameUr : name;

  String displayOverview(bool isUrdu) =>
      (isUrdu && overviewUr.isNotEmpty) ? overviewUr : overview;

  List<String> displaySymptoms(bool isUrdu) =>
      (isUrdu && symptomsUr.isNotEmpty) ? symptomsUr : symptoms;

  TreatmentInfo displayChemicalTreatment(bool isUrdu) =>
      (isUrdu && chemicalTreatmentUr != null)
          ? chemicalTreatmentUr!
          : chemicalTreatment;

  TreatmentInfo displayOrganicTreatment(bool isUrdu) =>
      (isUrdu && organicTreatmentUr != null)
          ? organicTreatmentUr!
          : organicTreatment;

  List<String> displayPrevention(bool isUrdu) =>
      (isUrdu && preventiveMeasuresUr.isNotEmpty)
          ? preventiveMeasuresUr
          : prevention;

  factory DiseaseEntry.fromJson(Map<String, dynamic> json) => DiseaseEntry(
    id: json['id'] as String,
    name: json['name'] as String,
    nameUr: (json['name_ur'] as String?) ?? '',
    crop: json['crop'] as String,
    category: json['category'] as String,
    severity: json['severity'] as String,
    overview: json['overview'] as String,
    overviewUr: (json['overview_ur'] as String?) ?? '',
    symptoms: List<String>.from(json['symptoms'] as List<dynamic>),
    symptomsUr: List<String>.from(
      json['symptoms_ur'] as List<dynamic>? ?? const [],
    ),
    chemicalTreatment: TreatmentInfo.fromJson(
      json['chemical_treatment'] as Map<String, dynamic>,
    ),
    chemicalTreatmentUr: json['chemical_treatment_ur'] is Map<String, dynamic>
        ? TreatmentInfo.fromJson(
            json['chemical_treatment_ur'] as Map<String, dynamic>,
          )
        : null,
    organicTreatment: TreatmentInfo.fromJson(
      json['organic_treatment'] as Map<String, dynamic>,
    ),
    organicTreatmentUr: json['organic_treatment_ur'] is Map<String, dynamic>
        ? TreatmentInfo.fromJson(
            json['organic_treatment_ur'] as Map<String, dynamic>,
          )
        : null,
    prevention: List<String>.from(json['prevention'] as List<dynamic>),
    preventiveMeasuresUr: List<String>.from(
      json['preventive_measures_ur'] as List<dynamic>? ?? const [],
    ),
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
