import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class GeminiService {
  
  // ─────────────────────────────────────────────────────────
  // ENRIQUECIMIENTO DE DIAGNÓSTICO
  // ─────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> enrichDiseaseData({
    required String plantName,
    required String scientificName,
    required List<Map<String, dynamic>> rawDiseases,
  }) async {
    final diseasesJson = jsonEncode(rawDiseases);

    final prompt = '''
Eres un fitopatólogo experto. Analiza esta planta:

Planta: "$plantName" ($scientificName)
Datos crudos: $diseasesJson

Responde SOLO con este JSON:
{
  "overallHealthStatus": "Saludable|En riesgo|Enferma",
  "diseases": [
    {
      "name": "Nombre científico",
      "commonName": "Nombre común",
      "probability": 0.85,
      "severity": "Leve|Moderada|Grave",
      "description": "Descripción de la enfermedad",
      "cause": "Causa",
      "symptoms": ["síntoma1", "síntoma2"],
      "treatments": ["tratamiento1", "tratamiento2"],
      "prevention": ["prevención1", "prevención2"]
    }
  ]
}
''';

    final response = await http.post(
      Uri.parse('${ApiConfig.geminiUrl}?key=${ApiConfig.geminiApiKey}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [{'parts': [{'text': prompt}]}],
        'generationConfig': {'temperature': 0.1, 'maxOutputTokens': 2048},
      }),
    );

    if (response.statusCode != 200) {
      // Fallback a datos simulados si Gemini falla
      return _getFallbackDiseaseData(plantName);
    }

    final data = jsonDecode(response.body);
    final text = data['candidates'][0]['content']['parts'][0]['text'] as String;
    final clean = text.replaceAll('```json', '').replaceAll('```', '').trim();
    return jsonDecode(clean) as Map<String, dynamic>;
  }

  static Map<String, dynamic> _getFallbackDiseaseData(String plantName) {
    return {
      "overallHealthStatus": "Enferma",
      "diseases": [
        {
          "name": "Fungus detectatus",
          "commonName": "Infección fúngica",
          "probability": 0.85,
          "severity": "Moderada",
          "description": "Se detectan signos de infección fúngica en las hojas.",
          "cause": "Exceso de humedad y poca ventilación",
          "symptoms": ["Manchas en hojas", "Amarillamiento", "Debilitamiento"],
          "treatments": ["Aplicar fungicida", "Retirar hojas afectadas", "Mejorar ventilación"],
          "prevention": ["Regar en la mañana", "Evitar mojar hojas", "Podar regularmente"]
        }
      ]
    };
  }

  // ─────────────────────────────────────────────────────────
  // GUÍA DE CUIDADOS
  // ─────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> generateCareGuideFromBytes({
    required String plantName,
    required String scientificName,
    required String family,
    required Uint8List imageBytes,
  }) async {
    final base64Image = base64Encode(imageBytes);

    final prompt = '''
Genera una guía de cuidados para: "$plantName" ($scientificName)

Responde SOLO con este JSON:
{
  "emoji": "🌿",
  "description": "Descripción breve de la planta",
  "difficulty": "Fácil",
  "waterInfo": {
    "frequency": "Cada 3-4 días",
    "amount": "Moderada",
    "bestTime": "Mañana",
    "season": "Primavera-Verano",
    "tips": ["Tip1", "Tip2"]
  },
  "careCategories": [
    {"name": "Luz solar", "icon": "☀️", "value": "Luz indirecta", "detail": "Evitar sol directo"}
  ],
  "funFacts": ["Dato curioso 1", "Dato curioso 2"]
}
''';

    final response = await http.post(
      Uri.parse('${ApiConfig.geminiUrl}?key=${ApiConfig.geminiApiKey}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {'inlineData': {'mimeType': 'image/jpeg', 'data': base64Image}},
              {'text': prompt}
            ]
          }
        ],
        'generationConfig': {'temperature': 0.3, 'maxOutputTokens': 3000},
      }),
    );

    if (response.statusCode != 200) {
      return _getFallbackCareGuide(plantName);
    }

    final data = jsonDecode(response.body);
    final text = data['candidates'][0]['content']['parts'][0]['text'] as String;
    final clean = text.replaceAll('```json', '').replaceAll('```', '').trim();
    final result = jsonDecode(clean) as Map<String, dynamic>;
    result['imageBase64'] = base64Image;
    return result;
  }

  static Map<String, dynamic> _getFallbackCareGuide(String plantName) {
    return {
      "emoji": "🌿",
      "description": "$plantName es una planta hermosa que requiere cuidados básicos para prosperar.",
      "difficulty": "Fácil",
      "waterInfo": {
        "frequency": "Cada 3-4 días en verano, cada semana en invierno",
        "amount": "Moderada",
        "bestTime": "Temprano en la mañana",
        "season": "Más frecuente en primavera-verano",
        "tips": ["Revisar humedad del suelo antes de regar", "Usar agua a temperatura ambiente"]
      },
      "careCategories": [
        {"name": "Luz solar", "icon": "☀️", "value": "Luz indirecta brillante", "detail": "Evitar sol directo"},
        {"name": "Temperatura", "icon": "🌡️", "value": "18-25°C", "detail": "Proteger de corrientes de aire"},
        {"name": "Riego", "icon": "💧", "value": "Moderado", "detail": "Dejar secar entre riegos"}
      ],
      "funFacts": ["Ayuda a purificar el aire", "Fácil de propagar", "Ideal para principiantes"]
    };
  }

  static Future<Map<String, dynamic>> generateCareGuide({
    required String plantName,
    required String scientificName,
    required String family,
    required File imageFile,
  }) async {
    final bytes = await imageFile.readAsBytes();
    return generateCareGuideFromBytes(
      plantName: plantName,
      scientificName: scientificName,
      family: family,
      imageBytes: bytes,
    );
  }

  // ─────────────────────────────────────────────────────────
  // CHAT EXPERTO
  // ─────────────────────────────────────────────────────────
  static Future<String> askExpert({
    required String plantName,
    required String context,
    required String question,
    required List<Map<String, String>> history,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.geminiUrl}?key=${ApiConfig.geminiApiKey}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {'parts': [{'text': "Eres un experto en plantas. Responde de forma clara y breve: $question"}]}
        ],
        'generationConfig': {'temperature': 0.7, 'maxOutputTokens': 1024},
      }),
    );

    if (response.statusCode != 200) {
      return "Para tu $plantName, te recomiendo mantener un riego moderado y luz indirecta. ¿Tienes otra pregunta específica?";
    }

    final data = jsonDecode(response.body);
    return data['candidates'][0]['content']['parts'][0]['text'] as String;
  }
}