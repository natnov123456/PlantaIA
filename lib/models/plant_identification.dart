class PlantIdentification {
  final String id;
  final String commonName;
  final String scientificName;
  final String emoji;
  final double probability;
  final String description;
  final String family;
  final String genus;
  final String imageBase64;
  final DateTime analyzedAt;

  PlantIdentification({
    required this.id,
    required this.commonName,
    required this.scientificName,
    required this.emoji,
    required this.probability,
    required this.description,
    required this.family,
    required this.genus,
    required this.imageBase64,
    required this.analyzedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'commonName': commonName,
        'scientificName': scientificName,
        'emoji': emoji,
        'probability': probability,
        'description': description,
        'family': family,
        'genus': genus,
        'imageBase64': imageBase64,
        'analyzedAt': analyzedAt.toIso8601String(),
      };

  factory PlantIdentification.fromJson(Map<String, dynamic> json) =>
      PlantIdentification(
        id: json['id'] ?? '',
        commonName: json['commonName'] ?? 'Planta desconocida',
        scientificName: json['scientificName'] ?? '',
        emoji: json['emoji'] ?? '🌿',
        probability: (json['probability'] ?? 0.0).toDouble(),
        description: json['description'] ?? '',
        family: json['family'] ?? '',
        genus: json['genus'] ?? '',
        imageBase64: json['imageBase64'] ?? '',
        analyzedAt: json['analyzedAt'] != null
            ? DateTime.parse(json['analyzedAt'])
            : DateTime.now(),
      );
}