import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../config/api_config.dart';
import '../models/disease_result.dart';
import '../services/plant_id_service.dart';  
import '../services/gemini_service.dart';    
import '../services/history_service.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'disease_result_screen.dart';
import 'care_result_screen.dart';
class CameraScreen extends StatefulWidget {
  final AnalysisMode mode;
  const CameraScreen({super.key, required this.mode});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  Uint8List? _imageBytes;
  bool _analyzing = false;
  String _step = '';
  int _stepIndex = 0;
  final ImagePicker _picker = ImagePicker();

  bool get _isDiseaseMode => widget.mode == AnalysisMode.disease;

  List<String> get _steps => _isDiseaseMode
      ? [
          '🔍 Identificando la planta...',
          '🦠 Analizando enfermedades...',
          '💊 Generando tratamientos...',
          '✅ Preparando resultados...',
        ]
      : [
          '🔍 Identificando la planta...',
          '📚 Consultando base de datos...',
          '💚 Generando guía de cuidados...',
          '✅ Preparando resultados...',
        ];

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 95,
        maxWidth: 2000,
        maxHeight: 2000,
        preferredCameraDevice: CameraDevice.rear,
      );
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        print('📸 Tamaño de la imagen: ${bytes.length / 1024} KB'); 
        setState(() {
          _imageBytes = bytes;
        });
      }
    } catch (e) {
      _showError('No se pudo acceder a la cámara o galería: $e');
    }
  }

  Future<void> _analyze() async {
    if (_imageBytes == null) return;

    // Verificar que las keys están configuradas (no vacías)
    if (ApiConfig.geminiApiKey.isEmpty || 
        ApiConfig.plantIdApiKey.isEmpty ||
        ApiConfig.geminiApiKey.contains('YOUR_') ||
        ApiConfig.plantIdApiKey.contains('YOUR_')) {
      _showApiKeyDialog();
      return;
    }

    setState(() {
      _analyzing = true;
      _stepIndex = 0;
      _step = _steps[0];
    });

    try {
      // PASO 1: Identificar la planta con Plant.id
      _setStep(0);
      final plant = await PlantIdService.identifyPlantFromBytes(_imageBytes!);

      if (_isDiseaseMode) {
        // PASO 2 y 3: Detectar enfermedades
        _setStep(1);
        final rawHealth = await PlantIdService.assessPlantHealthFromBytes(_imageBytes!);

        _setStep(2);
        // Extraer enfermedades del resultado de Plant.id
        final result = rawHealth['result'];
        final disease = result?['disease'];
        final suggestions = (disease?['suggestions'] as List?)?.cast<Map<String, dynamic>>() ?? [];

        // Enriquecer con Gemini
        final enriched = await GeminiService.enrichDiseaseData(
          plantName: plant.commonName,
          scientificName: plant.scientificName,
          rawDiseases: suggestions
              .map((s) => {
                    'name': s['name'] ?? '',
                    'probability': s['probability'] ?? 0.0,
                    'details': s['details'] ?? {},
                  })
              .toList(),
        );

        _setStep(3);

        // Armar el objeto final
        final diseases = (enriched['diseases'] as List? ?? [])
            .map((d) => PlantDisease(
                  name: d['name'] ?? '',
                  commonName: d['commonName'] ?? '',
                  probability: (d['probability'] ?? 0.0).toDouble(),
                  description: d['description'] ?? '',
                  cause: d['cause'] ?? '',
                  severity: d['severity'] ?? 'Desconocida',
                  symptoms: List<String>.from(d['symptoms'] ?? []),
                  treatments: List<String>.from(d['treatments'] ?? []),
                  prevention: List<String>.from(d['prevention'] ?? []),
                ))
            .toList();

        final analysis = DiseaseAnalysis(
          id: const Uuid().v4(),
          plantName: plant.commonName,
          plantEmoji: plant.emoji,
          plantScientificName: plant.scientificName,
          plantProbability: plant.probability,
          overallHealthStatus: enriched['overallHealthStatus'] ?? 'Analizado',
          healthProbability: (result?['is_healthy']?['probability'] ?? 0.5).toDouble(),
          diseases: diseases,
          imageBase64: base64Encode(_imageBytes!),
          analyzedAt: DateTime.now(),
        );

        await HistoryService.saveDiseaseAnalysis(analysis);

        if (mounted) {
          setState(() => _analyzing = false);
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (_) => DiseaseResultScreen(analysis: analysis)),
          );
        }
      } else {
        // MODO CUIDADOS
        _setStep(1);
        await Future.delayed(const Duration(milliseconds: 500));

        _setStep(2);
        final careData = await GeminiService.generateCareGuideFromBytes(
          plantName: plant.commonName,
          scientificName: plant.scientificName,
          family: plant.family,
          imageBytes: _imageBytes!,
        );

        _setStep(3);
        await Future.delayed(const Duration(milliseconds: 300));

        final waterData = careData['waterInfo'] as Map<String, dynamic>? ?? {};
        final categoriesData = careData['careCategories'] as List? ?? [];

        final categoryColors = [
          const Color(0xFFFF9800),
          const Color(0xFFE63946),
          const Color(0xFF795548),
          const Color(0xFF4CAF50),
          const Color(0xFF2196F3),
          AppTheme.primaryLight,
        ];

        final categories = categoriesData
            .asMap()
            .entries
            .map((e) {
              final d = e.value as Map<String, dynamic>;
              return CareCategory(
                name: d['name'] ?? '',
                icon: d['icon'] ?? '🌿',
                value: d['value'] ?? '',
                detail: d['detail'] ?? '',
                color: categoryColors[e.key % categoryColors.length],
              );
            })
            .toList();

        final care = PlantCare(
          id: const Uuid().v4(),
          plantName: plant.commonName,
          plantEmoji: careData['emoji'] ?? plant.emoji,
          scientificName: plant.scientificName,
          description: careData['description'] ?? '',
          family: plant.family,
          difficulty: careData['difficulty'] ?? 'Intermedio',
          waterInfo: WaterInfo(
            frequency: waterData['frequency'] ?? 'Cada 3 días',
            amount: waterData['amount'] ?? 'Moderada',
            bestTime: waterData['bestTime'] ?? 'Mañana',
            season: waterData['season'] ?? 'Todo el año',
            tips: List<String>.from(waterData['tips'] ?? []),
          ),
          careCategories: categories,
          funFacts: List<String>.from(careData['funFacts'] ?? []),
          imageBase64: base64Encode(_imageBytes!),
          analyzedAt: DateTime.now(),
        );

        await HistoryService.savePlantCare(care);

        if (mounted) {
          setState(() => _analyzing = false);
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (_) => CareResultScreen(care: care)),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _analyzing = false);
        _showError(e.toString());
      }
    }
  }

  void _setStep(int index) {
    if (mounted) {
      setState(() {
        _stepIndex = index;
        _step = _steps[index];
      });
    }
  }

  void _showError(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text('⚠️ Algo salió mal',
            style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w700)),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Posibles causas:',
                  style: GoogleFonts.nunito(
                      fontWeight: FontWeight.w700, fontSize: 14)),
              const SizedBox(height: 8),
              _errorItem('Verifica tu conexión a internet'),
              _errorItem('Revisa que tus API keys sean correctas'),
              _errorItem('La foto debe ser clara y de una planta'),
              _errorItem('Intenta con otra foto más iluminada'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Error técnico: $message',
                  style: GoogleFonts.nunito(
                      fontSize: 11, color: Colors.grey[600]),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Entendido',
                style: GoogleFonts.nunito(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _errorItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_outline,
              size: 15, color: AppTheme.primary),
          const SizedBox(width: 7),
          Expanded(
              child: Text(text,
                  style: GoogleFonts.nunito(fontSize: 13))),
        ],
      ),
    );
  }

  void _showApiKeyDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text('🔑 Configura tus API Keys',
            style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Antes de usar la app necesitas configurar dos API Keys gratuitas en el archivo lib/config/api_config.dart:',
              style: GoogleFonts.nunito(fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 14),
            _apiKeyItem(
              '1. Gemini AI (Google)',
              'aistudio.google.com/app/apikey',
              'Gratis, sin tarjeta de crédito',
            ),
            const SizedBox(height: 10),
            _apiKeyItem(
              '2. Plant.id',
              'plant.id → Get API Key',
              '50 análisis/día gratis',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Entendido',
                style: GoogleFonts.nunito(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _apiKeyItem(String title, String url, String note) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: GoogleFonts.nunito(
                  fontWeight: FontWeight.w800, fontSize: 13)),
          Text(url,
              style: GoogleFonts.nunito(
                  fontSize: 12,
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w600)),
          Text(note,
              style: GoogleFonts.nunito(
                  fontSize: 11, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: _analyzing
            ? null
            : IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.07),
                          blurRadius: 10,
                          offset: const Offset(0, 2))
                    ],
                  ),
                  child: const Icon(Icons.arrow_back_ios_rounded,
                      size: 18, color: AppTheme.textPrimary),
                ),
              ),
        title: Text(
          _isDiseaseMode ? '🔬 Detectar Enfermedad' : '💚 Guía de Cuidados',
          style: GoogleFonts.playfairDisplay(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary),
        ),
      ),
      body: Stack(
        children: [
          _buildBody(),
          if (_analyzing) _buildLoadingOverlay(),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          _buildInstructionBanner(),
          const SizedBox(height: 20),
          _buildImageArea(),
          const SizedBox(height: 20),
          _buildPickerRow(),
          const SizedBox(height: 20),
          if (_imageBytes != null) ...[
            _buildQualityTips(),
            const SizedBox(height: 16),
            _buildAnalyzeButton(),
          ],
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildInstructionBanner() {
    final color = _isDiseaseMode ? const Color(0xFFE63946) : AppTheme.primary;
    final tips = _isDiseaseMode
        ? [
            '📸 Fotografía hojas, tallos o partes afectadas',
            '💡 Busca buena iluminación natural',
            '🔍 Acércate a los síntomas visibles',
          ]
        : [
            '📸 Fotografía la planta completa si es posible',
            '💡 Usa luz natural para mejor resultado',
            '🌿 Incluye las hojas y el tallo en la foto',
          ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.22), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _isDiseaseMode
                ? '¿Cómo tomar la foto?'
                : '¿Cómo obtener mejor resultado?',
            style: GoogleFonts.nunito(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 10),
          ...tips.map((t) => Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(t,
                    style: GoogleFonts.nunito(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                        height: 1.4)),
              )),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildImageArea() {
    return GestureDetector(
      onTap: () => _pickImage(ImageSource.gallery),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: double.infinity,
        height: 270,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: _imageBytes != null
                ? (_isDiseaseMode
                    ? const Color(0xFFE63946)
                    : AppTheme.primary)
                : AppTheme.primaryLight.withOpacity(0.3),
            width: _imageBytes != null ? 2.5 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: (_isDiseaseMode
                      ? const Color(0xFFE63946)
                      : AppTheme.primary)
                  .withOpacity(0.1),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: _imageBytes != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Image.memory(_imageBytes!, fit: BoxFit.cover),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate_rounded,
                    size: 56,
                    color: AppTheme.primaryLight.withOpacity(0.6),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Toca para seleccionar',
                    style: GoogleFonts.nunito(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'foto de tu galería',
                    style: GoogleFonts.nunito(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
      ),
    )
        .animate()
        .fadeIn(delay: 200.ms, duration: 500.ms)
        .scale(
            begin: const Offset(0.96, 0.96),
            end: const Offset(1.0, 1.0));
  }

  Widget _buildPickerRow() {
    final color = _isDiseaseMode ? const Color(0xFFE63946) : AppTheme.primary;
    return Row(
      children: [
        Expanded(
          child: _pickerBtn(
            icon: Icons.camera_alt_rounded,
            label: 'Usar Cámara',
            color: color,
            onTap: () => _pickImage(ImageSource.camera),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _pickerBtn(
            icon: Icons.photo_library_rounded,
            label: 'Galería',
            color: color,
            onTap: () => _pickImage(ImageSource.gallery),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 300.ms);
  }

  Widget _pickerBtn({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(label,
                style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: color)),
          ],
        ),
      ),
    );
  }

  Widget _buildQualityTips() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.success.withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: AppTheme.success.withOpacity(0.25), width: 1),
      ),
      child: Row(
        children: [
          const Text('✅', style: TextStyle(fontSize: 18)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Foto seleccionada. ¿Lista para analizar? Toca el botón de abajo.',
              style: GoogleFonts.nunito(
                  fontSize: 13,
                  color: AppTheme.success,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildAnalyzeButton() {
    final color = _isDiseaseMode ? const Color(0xFFE63946) : AppTheme.primary;
    final label = _isDiseaseMode
        ? 'Analizar enfermedades 🔬'
        : 'Generar guía de cuidados 💚';

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _analyze,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          elevation: 4,
          shadowColor: color.withOpacity(0.4),
        ),
        child: Text(
          label,
          style: GoogleFonts.nunito(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Colors.white),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms)
        .slideY(begin: 0.2, end: 0);
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.65),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 40),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🌿', style: TextStyle(fontSize: 56))
                  .animate(onPlay: (c) => c.repeat())
                  .scale(
                    begin: const Offset(0.85, 0.85),
                    end: const Offset(1.12, 1.12),
                    duration: 900.ms,
                    curve: Curves.easeInOut,
                  )
                  .then()
                  .scale(
                    begin: const Offset(1.12, 1.12),
                    end: const Offset(0.85, 0.85),
                    duration: 900.ms,
                  ),
              const SizedBox(height: 22),
              // Indicador de pasos
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _steps.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: i == _stepIndex ? 20 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: i == _stepIndex
                          ? AppTheme.primary
                          : i < _stepIndex
                              ? AppTheme.success
                              : AppTheme.surface,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                _step,
                style: GoogleFonts.nunito(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const LinearProgressIndicator(
                color: AppTheme.primary,
                backgroundColor: AppTheme.surface,
                minHeight: 6,
              ),
              const SizedBox(height: 12),
              Text(
                'Analizando con IA especializada en plantas...',
                style: GoogleFonts.nunito(
                    fontSize: 12, color: AppTheme.textSecondary),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}