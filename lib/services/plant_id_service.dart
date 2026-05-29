import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/plant_identification.dart';
import 'package:uuid/uuid.dart';

class PlantIdService {
  
  // ─────────────────────────────────────────────────────────
  // IDENTIFICACIÓN DE PLANTAS (v3 - CORREGIDO)
  // ─────────────────────────────────────────────────────────
  static Future<PlantIdentification> identifyPlantFromBytes(Uint8List imageBytes) async {
    final base64Image = base64Encode(imageBytes);

    final response = await http.post(
      Uri.parse(ApiConfig.plantIdUrl),
      headers: {
        'Content-Type': 'application/json',
        'Api-Key': ApiConfig.plantIdApiKey,
      },
      body: jsonEncode({
        'images': ['data:image/jpeg;base64,$base64Image'],
        'classification_level': 'species',
      }),
    );

    print('📡 Plant.id Response: ${response.statusCode}');
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Error Plant.id: ${response.statusCode}\n${response.body}');
    }

    final data = jsonDecode(response.body);
    return _parseIdentification(data, base64Image);
  }

  static Future<PlantIdentification> identifyPlant(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    return identifyPlantFromBytes(bytes);
  }

  static PlantIdentification _parseIdentification(
      Map<String, dynamic> data, String base64Image) {
    final result = data['result'];
    final classification = result?['classification'];
    final suggestions = classification?['suggestions'] as List?;

    String commonName = 'Planta detectada';
    String scientificName = '';
    String family = '';
    String genus = '';
    double probability = 0.0;

    if (suggestions != null && suggestions.isNotEmpty) {
      final top = suggestions[0];
      scientificName = top['name'] ?? 'Planta sp.';
      probability = (top['probability'] ?? 0.0).toDouble();

      final details = top['details'];
      if (details != null) {
        final commonNames = details['common_names'] as List?;
        if (commonNames != null && commonNames.isNotEmpty) {
          commonName = commonNames[0].toString();
        } else {
          commonName = scientificName.split(' ').first;
        }

        final taxonomy = details['taxonomy'] as Map?;
        if (taxonomy != null) {
          family = taxonomy['family'] ?? '';
          genus = taxonomy['genus'] ?? '';
        }
      }
    }

    return PlantIdentification(
      id: const Uuid().v4(),
      commonName: commonName,
      scientificName: scientificName,
      emoji: _getEmojiForPlant(commonName),
      probability: probability,
      description: '',
      family: family,
      genus: genus,
      imageBase64: base64Image,
      analyzedAt: DateTime.now(),
    );
  }

  // ─────────────────────────────────────────────────────────
  // DETECCIÓN DE ENFERMEDADES (v3 - CORREGIDO)
  // ─────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> assessPlantHealthFromBytes(Uint8List imageBytes) async {
    final base64Image = base64Encode(imageBytes);

    final response = await http.post(
      Uri.parse(ApiConfig.plantDiseaseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Api-Key': ApiConfig.plantIdApiKey,
      },
      body: jsonEncode({
        'images': ['data:image/jpeg;base64,$base64Image'],
      }),
    );

    print('📡 Plant.id Health Response: ${response.statusCode}');
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Error Plant.id Health: ${response.statusCode}\n${response.body}');
    }

    final data = jsonDecode(response.body);
    data['imageBase64'] = base64Image;
    return data;
  }

  static Future<Map<String, dynamic>> assessPlantHealth(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    return assessPlantHealthFromBytes(bytes);
  }

  static String _getEmojiForPlant(String name) {
    final n = name.toLowerCase();
    if (n.contains('rosa') || n.contains('rose')) return '🌹';
    if (n.contains('tomate') || n.contains('tomato')) return '🍅';
    if (n.contains('cactus')) return '🌵';
    if (n.contains('lavanda') || n.contains('lavender')) return '💜';
    if (n.contains('monstera')) return '🪴';
    if (n.contains('echeveria')) return '🌵';
    if (n.contains('sábila') || n.contains('aloe')) return '🌿';
    return '🌿';
  }
}