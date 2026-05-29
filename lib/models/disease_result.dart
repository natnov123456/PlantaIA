import 'package:flutter/material.dart';

class DiseaseAnalysis {
  final String id;
  final String plantName;
  final String plantEmoji;
  final String plantScientificName;
  final double plantProbability;
  final String overallHealthStatus;
  final double healthProbability;
  final List<PlantDisease> diseases;
  final String imageBase64;
  final DateTime analyzedAt;

  DiseaseAnalysis({
    required this.id,
    required this.plantName,
    required this.plantEmoji,
    required this.plantScientificName,
    required this.plantProbability,
    required this.overallHealthStatus,
    required this.healthProbability,
    required this.diseases,
    required this.imageBase64,
    required this.analyzedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'plantName': plantName,
        'plantEmoji': plantEmoji,
        'plantScientificName': plantScientificName,
        'plantProbability': plantProbability,
        'overallHealthStatus': overallHealthStatus,
        'healthProbability': healthProbability,
        'diseases': diseases.map((d) => d.toJson()).toList(),
        'imageBase64': imageBase64,
        'analyzedAt': analyzedAt.toIso8601String(),
      };

  factory DiseaseAnalysis.fromJson(Map<String, dynamic> json) =>
      DiseaseAnalysis(
        id: json['id'] ?? '',
        plantName: json['plantName'] ?? 'Planta desconocida',
        plantEmoji: json['plantEmoji'] ?? '🌿',
        plantScientificName: json['plantScientificName'] ?? '',
        plantProbability: (json['plantProbability'] ?? 0.0).toDouble(),
        overallHealthStatus: json['overallHealthStatus'] ?? 'Desconocido',
        healthProbability: (json['healthProbability'] ?? 0.0).toDouble(),
        diseases: (json['diseases'] as List? ?? [])
            .map((d) => PlantDisease.fromJson(d))
            .toList(),
        imageBase64: json['imageBase64'] ?? '',
        analyzedAt: json['analyzedAt'] != null
            ? DateTime.parse(json['analyzedAt'])
            : DateTime.now(),
      );
}

class PlantDisease {
  final String name;
  final String commonName;
  final double probability;
  final String description;
  final String cause;
  final List<String> symptoms;
  final List<String> treatments;
  final List<String> prevention;
  final String severity;

  PlantDisease({
    required this.name,
    required this.commonName,
    required this.probability,
    required this.description,
    required this.cause,
    required this.symptoms,
    required this.treatments,
    required this.prevention,
    required this.severity,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'commonName': commonName,
        'probability': probability,
        'description': description,
        'cause': cause,
        'symptoms': symptoms,
        'treatments': treatments,
        'prevention': prevention,
        'severity': severity,
      };

  factory PlantDisease.fromJson(Map<String, dynamic> json) => PlantDisease(
        name: json['name'] ?? '',
        commonName: json['commonName'] ?? '',
        probability: (json['probability'] ?? 0.0).toDouble(),
        description: json['description'] ?? '',
        cause: json['cause'] ?? '',
        symptoms: List<String>.from(json['symptoms'] ?? []),
        treatments: List<String>.from(json['treatments'] ?? []),
        prevention: List<String>.from(json['prevention'] ?? []),
        severity: json['severity'] ?? 'Desconocida',
      );
}

class PlantCare {
  final String id;
  final String plantName;
  final String plantEmoji;
  final String scientificName;
  final String description;
  final String family;
  final String difficulty;
  final WaterInfo waterInfo;
  final List<CareCategory> careCategories;
  final List<String> funFacts;
  final String imageBase64;
  final DateTime analyzedAt;

  PlantCare({
    required this.id,
    required this.plantName,
    required this.plantEmoji,
    required this.scientificName,
    required this.description,
    required this.family,
    required this.difficulty,
    required this.waterInfo,
    required this.careCategories,
    required this.funFacts,
    required this.imageBase64,
    required this.analyzedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'plantName': plantName,
        'plantEmoji': plantEmoji,
        'scientificName': scientificName,
        'description': description,
        'family': family,
        'difficulty': difficulty,
        'waterInfo': waterInfo.toJson(),
        'careCategories': careCategories.map((c) => c.toJson()).toList(),
        'funFacts': funFacts,
        'imageBase64': imageBase64,
        'analyzedAt': analyzedAt.toIso8601String(),
      };

  factory PlantCare.fromJson(Map<String, dynamic> json) => PlantCare(
        id: json['id'] ?? '',
        plantName: json['plantName'] ?? 'Planta desconocida',
        plantEmoji: json['plantEmoji'] ?? '🌿',
        scientificName: json['scientificName'] ?? '',
        description: json['description'] ?? '',
        family: json['family'] ?? '',
        difficulty: json['difficulty'] ?? 'Intermedio',
        waterInfo: WaterInfo.fromJson(json['waterInfo'] ?? {}),
        careCategories: (json['careCategories'] as List? ?? [])
            .map((c) => CareCategory.fromJson(c))
            .toList(),
        funFacts: List<String>.from(json['funFacts'] ?? []),
        imageBase64: json['imageBase64'] ?? '',
        analyzedAt: json['analyzedAt'] != null
            ? DateTime.parse(json['analyzedAt'])
            : DateTime.now(),
      );
}

class WaterInfo {
  final String frequency;
  final String amount;
  final String bestTime;
  final String season;
  final List<String> tips;

  WaterInfo({
    required this.frequency,
    required this.amount,
    required this.bestTime,
    required this.season,
    required this.tips,
  });

  Map<String, dynamic> toJson() => {
        'frequency': frequency,
        'amount': amount,
        'bestTime': bestTime,
        'season': season,
        'tips': tips,
      };

  factory WaterInfo.fromJson(Map<String, dynamic> json) => WaterInfo(
        frequency: json['frequency'] ?? 'Cada 3 días',
        amount: json['amount'] ?? 'Moderada',
        bestTime: json['bestTime'] ?? 'Mañana',
        season: json['season'] ?? 'Todo el año',
        tips: List<String>.from(json['tips'] ?? []),
      );
}

class CareCategory {
  final String name;
  final String icon;
  final String value;
  final String detail;
  final Color color;

  CareCategory({
    required this.name,
    required this.icon,
    required this.value,
    required this.detail,
    required this.color,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'icon': icon,
        'value': value,
        'detail': detail,
        'colorValue': color.value,
      };

  factory CareCategory.fromJson(Map<String, dynamic> json) => CareCategory(
        name: json['name'] ?? '',
        icon: json['icon'] ?? '🌿',
        value: json['value'] ?? '',
        detail: json['detail'] ?? '',
        color: Color(json['colorValue'] ?? 0xFF2D6A4F),
      );
}