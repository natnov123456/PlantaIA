import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/disease_result.dart';

class HistoryService {
  static const String _diseaseKey = 'disease_history_v2';
  static const String _careKey = 'care_history_v2';
  static const int _maxItems = 30;

  // ── Enfermedades ──────────────────────────────────────
  static Future<void> saveDiseaseAnalysis(DiseaseAnalysis analysis) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_diseaseKey) ?? [];
    list.insert(0, jsonEncode(analysis.toJson()));
    if (list.length > _maxItems) list.removeRange(_maxItems, list.length);
    await prefs.setStringList(_diseaseKey, list);
  }

  static Future<List<DiseaseAnalysis>> loadDiseaseHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_diseaseKey) ?? [];
    return list.map((s) {
      try {
        return DiseaseAnalysis.fromJson(jsonDecode(s));
      } catch (_) {
        return null;
      }
    }).whereType<DiseaseAnalysis>().toList();
  }

  // ── Cuidados ──────────────────────────────────────────
  static Future<void> savePlantCare(PlantCare care) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_careKey) ?? [];
    list.insert(0, jsonEncode(care.toJson()));
    if (list.length > _maxItems) list.removeRange(_maxItems, list.length);
    await prefs.setStringList(_careKey, list);
  }

  static Future<List<PlantCare>> loadCareHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_careKey) ?? [];
    return list.map((s) {
      try {
        return PlantCare.fromJson(jsonDecode(s));
      } catch (_) {
        return null;
      }
    }).whereType<PlantCare>().toList();
  }

  // ── Limpiar todo ──────────────────────────────────────
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_diseaseKey);
    await prefs.remove(_careKey);
  }
}