// lib/models/plant_details.dart
import 'package:flutter/material.dart';

class PlantDetails {
  final String id;
  final String name;
  final String scientificName;
  final String family;
  final String genus;
  final List<String> commonNames;
  final String origin;
  final String description;
  final String imageUrl;
  final String emoji;
  
  // Características
  final PlantCharacteristics characteristics;
  
  // Cuidados
  final PlantCareInfo care;
  
  // Curiosidades
  final List<String> funFacts;
  
  // Usos
  final List<String> uses;
  
  // Beneficios
  final List<String> benefits;
  
  // Datos adicionales
  final String lifespan;
  final String toxicity;
  final String difficulty;
  final double popularity; // 0-1

  PlantDetails({
    required this.id,
    required this.name,
    required this.scientificName,
    required this.family,
    required this.genus,
    required this.commonNames,
    required this.origin,
    required this.description,
    required this.imageUrl,
    required this.emoji,
    required this.characteristics,
    required this.care,
    required this.funFacts,
    required this.uses,
    required this.benefits,
    required this.lifespan,
    required this.toxicity,
    required this.difficulty,
    required this.popularity,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'scientificName': scientificName,
    'family': family,
    'genus': genus,
    'commonNames': commonNames,
    'origin': origin,
    'description': description,
    'imageUrl': imageUrl,
    'emoji': emoji,
    'characteristics': characteristics.toJson(),
    'care': care.toJson(),
    'funFacts': funFacts,
    'uses': uses,
    'benefits': benefits,
    'lifespan': lifespan,
    'toxicity': toxicity,
    'difficulty': difficulty,
    'popularity': popularity,
  };

  factory PlantDetails.fromJson(Map<String, dynamic> json) => PlantDetails(
    id: json['id'],
    name: json['name'],
    scientificName: json['scientificName'],
    family: json['family'],
    genus: json['genus'],
    commonNames: List<String>.from(json['commonNames']),
    origin: json['origin'],
    description: json['description'],
    imageUrl: json['imageUrl'],
    emoji: json['emoji'],
    characteristics: PlantCharacteristics.fromJson(json['characteristics']),
    care: PlantCareInfo.fromJson(json['care']),
    funFacts: List<String>.from(json['funFacts']),
    uses: List<String>.from(json['uses']),
    benefits: List<String>.from(json['benefits']),
    lifespan: json['lifespan'],
    toxicity: json['toxicity'],
    difficulty: json['difficulty'],
    popularity: json['popularity'],
  );
}

class PlantCharacteristics {
  final String height;
  final String spread;
  final String growthRate;
  final String bloomTime;
  final String flowerColor;
  final String leafColor;
  final String fragrance;
  final String fruit;

  PlantCharacteristics({
    required this.height,
    required this.spread,
    required this.growthRate,
    required this.bloomTime,
    required this.flowerColor,
    required this.leafColor,
    required this.fragrance,
    required this.fruit,
  });

  Map<String, dynamic> toJson() => {
    'height': height,
    'spread': spread,
    'growthRate': growthRate,
    'bloomTime': bloomTime,
    'flowerColor': flowerColor,
    'leafColor': leafColor,
    'fragrance': fragrance,
    'fruit': fruit,
  };

  factory PlantCharacteristics.fromJson(Map<String, dynamic> json) => PlantCharacteristics(
    height: json['height'],
    spread: json['spread'],
    growthRate: json['growthRate'],
    bloomTime: json['bloomTime'],
    flowerColor: json['flowerColor'],
    leafColor: json['leafColor'],
    fragrance: json['fragrance'],
    fruit: json['fruit'],
  );
}

class PlantCareInfo {
  final String waterNeeds;
  final String lightNeeds;
  final String soilType;
  final String soilPH;
  final String temperature;
  final String humidity;
  final String fertilizer;
  final String pruning;
  final String propagation;

  PlantCareInfo({
    required this.waterNeeds,
    required this.lightNeeds,
    required this.soilType,
    required this.soilPH,
    required this.temperature,
    required this.humidity,
    required this.fertilizer,
    required this.pruning,
    required this.propagation,
  });

  Map<String, dynamic> toJson() => {
    'waterNeeds': waterNeeds,
    'lightNeeds': lightNeeds,
    'soilType': soilType,
    'soilPH': soilPH,
    'temperature': temperature,
    'humidity': humidity,
    'fertilizer': fertilizer,
    'pruning': pruning,
    'propagation': propagation,
  };

  factory PlantCareInfo.fromJson(Map<String, dynamic> json) => PlantCareInfo(
    waterNeeds: json['waterNeeds'],
    lightNeeds: json['lightNeeds'],
    soilType: json['soilType'],
    soilPH: json['soilPH'],
    temperature: json['temperature'],
    humidity: json['humidity'],
    fertilizer: json['fertilizer'],
    pruning: json['pruning'],
    propagation: json['propagation'],
  );
}