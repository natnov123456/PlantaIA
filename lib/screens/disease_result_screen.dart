import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/disease_result.dart';
import '../services/gemini_service.dart';
import '../theme/app_theme.dart';
import '../widgets/confidence_bar.dart';
import '../widgets/info_chip.dart';

class DiseaseResultScreen extends StatefulWidget {
  final DiseaseAnalysis analysis;
  const DiseaseResultScreen({super.key, required this.analysis});

  @override
  State<DiseaseResultScreen> createState() => _DiseaseResultScreenState();
}

class _DiseaseResultScreenState extends State<DiseaseResultScreen> {
  bool _showChat = false;
  final TextEditingController _chatCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  final List<Map<String, String>> _chatHistory = [];
  bool _chatLoading = false;

  Color get _statusColor {
    switch (widget.analysis.overallHealthStatus.toLowerCase()) {
      case 'saludable':
        return AppTheme.success;
      case 'en riesgo':
        return AppTheme.warning;
      case 'enferma':
        return const Color(0xFFE63946);
      case 'crítica':
        return const Color(0xFFAF0000);
      default:
        return AppTheme.info;
    }
  }

  String get _statusEmoji {
    switch (widget.analysis.overallHealthStatus.toLowerCase()) {
      case 'saludable':
        return '✅';
      case 'en riesgo':
        return '⚠️';
      case 'enferma':
        return '🤒';
      case 'crítica':
        return '🚨';
      default:
        return '🔍';
    }
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    final a = widget.analysis;
    setState(() {
      _chatHistory.add({'role': 'user', 'text': text});
      _chatLoading = true;
    });
    _chatCtrl.clear();
    _scrollDown();

    try {
      final context = 'Estado: ${a.overallHealthStatus}. '
          'Enfermedades detectadas: ${a.diseases.map((d) => d.commonName).join(", ")}';
      final reply = await GeminiService.askExpert(
        plantName: a.plantName,
        context: context,
        question: text,
        history: _chatHistory.sublist(0, _chatHistory.length - 1),
      );
      setState(() {
        _chatHistory.add({'role': 'ai', 'text': reply});
        _chatLoading = false;
      });
    } catch (_) {
      setState(() {
        _chatHistory.add(
            {'role': 'ai', 'text': 'Error al consultar. Intenta de nuevo.'});
        _chatLoading = false;
      });
    }
    _scrollDown();
  }

  void _scrollDown() {
    Future.delayed(const Duration(milliseconds: 200), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollCtrl,
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    _buildImageHeader(),
                    _buildPlantCard(),
                    _buildStatusCard(),
                    _buildDiseasesSection(),
                    if (_showChat) _buildChatSection(),
                    _buildChatToggleBtn(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            if (_showChat) _buildChatInputBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildImageHeader() {
    final hasImage = widget.analysis.imageBase64.isNotEmpty;
    return SizedBox(
      height: 230,
      child: Stack(
        fit: StackFit.expand,
        children: [
          hasImage
              ? Image.memory(
                  base64Decode(widget.analysis.imageBase64),
                  fit: BoxFit.cover,
                )
              : Container(
                  color: AppTheme.surface,
                  child: const Center(
                      child: Text('🌿', style: TextStyle(fontSize: 80)))),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, AppTheme.background],
                stops: [0.4, 1.0],
              ),
            ),
          ),
          Positioned(
            top: 14,
            left: 14,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.92),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8)
                  ],
                ),
                child: const Icon(Icons.arrow_back_ios_rounded,
                    size: 16, color: AppTheme.textPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlantCard() {
    final a = widget.analysis;
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${a.plantEmoji} ${a.plantName}',
            style: GoogleFonts.playfairDisplay(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          if (a.plantScientificName.isNotEmpty)
            Text(
              a.plantScientificName,
              style: GoogleFonts.nunito(
                fontSize: 13,
                fontStyle: FontStyle.italic,
                color: AppTheme.textSecondary,
              ),
            ),
          const SizedBox(height: 12),
          ConfidenceBar(
            value: a.plantProbability,
            label: 'Confianza de identificación',
            color: AppTheme.primary,
          ),
        ],
      ),
    ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildStatusCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: _statusColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border:
              Border.all(color: _statusColor.withOpacity(0.3), width: 1.5),
        ),
        child: Row(
          children: [
            Text(_statusEmoji, style: const TextStyle(fontSize: 38)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Estado general',
                    style: GoogleFonts.nunito(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w600),
                  ),
                  Text(
                    widget.analysis.overallHealthStatus,
                    style: GoogleFonts.nunito(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: _statusColor),
                  ),
                  const SizedBox(height: 6),
                  ConfidenceBar(
                    value: widget.analysis.healthProbability,
                    label: 'Certeza del diagnóstico',
                    color: _statusColor,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 250.ms).slideX(begin: -0.15, end: 0);
  }

  Widget _buildDiseasesSection() {
    final a = widget.analysis;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          Text(
            'Diagnóstico detallado',
            style: GoogleFonts.playfairDisplay(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 12),
          ...a.diseases.asMap().entries.map((e) =>
              _buildDiseaseCard(e.value, e.key)
                  .animate()
                  .fadeIn(
                      delay: Duration(milliseconds: 350 + e.key * 120),
                      duration: 500.ms)
                  .slideY(begin: 0.15, end: 0)),
        ],
      ),
    );
  }

  Widget _buildDiseaseCard(PlantDisease disease, int index) {
    final isHealthy = disease.commonName
            .toLowerCase()
            .contains('sin enfermedades') ||
        disease.severity == 'Ninguna' ||
        disease.probability >= 0.98 &&
            disease.commonName.toLowerCase().contains('sin');

    final sevColor = {
          'Ninguna': AppTheme.success,
          'Leve': const Color(0xFFE9C46A),
          'Moderada': const Color(0xFFFF7043),
          'Grave': const Color(0xFFE63946),
        }[disease.severity] ??
        AppTheme.info;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
              color: sevColor.withOpacity(0.14),
              blurRadius: 16,
              offset: const Offset(0, 5)),
        ],
        border: Border.all(color: sevColor.withOpacity(0.2), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cabecera
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: sevColor.withOpacity(0.07),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(22)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isHealthy ? '✅' : '🦠',
                    style: const TextStyle(fontSize: 26)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        disease.commonName.isNotEmpty
                            ? disease.commonName
                            : disease.name,
                        style: GoogleFonts.nunito(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary),
                      ),
                      if (disease.name.isNotEmpty &&
                          disease.name != disease.commonName)
                        Text(
                          disease.name,
                          style: GoogleFonts.nunito(
                              fontSize: 11,
                              fontStyle: FontStyle.italic,
                              color: AppTheme.textSecondary),
                        ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          InfoChip(
                              label: disease.severity,
                              color: sevColor,
                              emoji: isHealthy ? '✅' : '⚠️'),
                          const SizedBox(width: 6),
                          if (disease.probability > 0)
                            InfoChip(
                              label:
                                  '${(disease.probability * 100).toInt()}% prob.',
                              color: AppTheme.info,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Cuerpo
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (disease.description.isNotEmpty) ...[
                  Text(
                    disease.description,
                    style: GoogleFonts.nunito(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                        height: 1.55),
                  ),
                  const SizedBox(height: 12),
                ],
                if (disease.cause.isNotEmpty) ...[
                  _inlineInfo('🔬 Causa:', disease.cause),
                  const SizedBox(height: 12),
                ],
                if (!isHealthy && disease.symptoms.isNotEmpty) ...[
                  _bulletSection('🔍 Síntomas observables',
                      disease.symptoms, AppTheme.warning),
                  const SizedBox(height: 12),
                ],
                if (!isHealthy && disease.treatments.isNotEmpty) ...[
                  _bulletSection('💊 Tratamientos recomendados',
                      disease.treatments, AppTheme.success),
                  const SizedBox(height: 12),
                ],
                if (!isHealthy && disease.prevention.isNotEmpty)
                  _bulletSection('🛡️ Prevención futura',
                      disease.prevention, AppTheme.info),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _inlineInfo(String label, String value) {
    return RichText(
      text: TextSpan(
        style: GoogleFonts.nunito(fontSize: 13, color: AppTheme.textSecondary),
        children: [
          TextSpan(
            text: '$label ',
            style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary),
          ),
          TextSpan(text: value),
        ],
      ),
    );
  }

  Widget _bulletSection(String title, List<String> items, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary)),
        const SizedBox(height: 7),
        ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    margin:
                        const EdgeInsets.only(top: 5, right: 9),
                    decoration: BoxDecoration(
                        color: color, shape: BoxShape.circle),
                  ),
                  Expanded(
                    child: Text(item,
                        style: GoogleFonts.nunito(
                            fontSize: 13,
                            color: AppTheme.textSecondary,
                            height: 1.45)),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildChatSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '🤖 Pregunta al experto',
            style: GoogleFonts.playfairDisplay(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 12),
          ..._chatHistory.map((msg) => _chatBubble(msg)),
          if (_chatLoading)
            _chatBubble(
                {'role': 'ai', 'text': '...', 'loading': 'true'}),
          const SizedBox(height: 10),
          _buildQuickQuestions(),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _chatBubble(Map<String, String> msg) {
    final isUser = msg['role'] == 'user';
    final isLoading = msg['loading'] == 'true';
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.78),
        decoration: BoxDecoration(
          color: isUser ? AppTheme.primary : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: isUser
                ? const Radius.circular(18)
                : const Radius.circular(4),
            bottomRight: isUser
                ? const Radius.circular(4)
                : const Radius.circular(18),
          ),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: isLoading
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: AppTheme.primary)),
                  const SizedBox(width: 8),
                  Text('Pensando...',
                      style: GoogleFonts.nunito(
                          fontSize: 13,
                          color: AppTheme.textSecondary)),
                ],
              )
            : Text(
                msg['text']!,
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  color: isUser ? Colors.white : AppTheme.textPrimary,
                  height: 1.5,
                ),
              ),
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.15, end: 0);
  }

  Widget _buildQuickQuestions() {
    final qs = [
      '¿Cómo aplico el tratamiento?',
      '¿Cuánto tarda en recuperarse?',
      '¿Puedo comerla si está enferma?',
      '¿Es contagiosa para otras plantas?',
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: qs
          .map((q) => GestureDetector(
                onTap: () => _sendMessage(q),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: AppTheme.primary.withOpacity(0.25)),
                  ),
                  child: Text(q,
                      style: GoogleFonts.nunito(
                          fontSize: 12,
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w600)),
                ),
              ))
          .toList(),
    );
  }

  Widget _buildChatToggleBtn() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
      child: GestureDetector(
        onTap: () => setState(() => _showChat = !_showChat),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.primary, AppTheme.primaryLight],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                  color: AppTheme.primary.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 5))
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.chat_bubble_rounded,
                  color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Text(
                _showChat
                    ? 'Cerrar chat del experto'
                    : '¿Tienes dudas? Pregunta al experto 🤖',
                style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: 600.ms);
  }

  Widget _buildChatInputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, -4))
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _chatCtrl,
              style: GoogleFonts.nunito(fontSize: 14),
              decoration: InputDecoration(
                hintText:
                    'Pregunta sobre ${widget.analysis.plantName}...',
                hintStyle: GoogleFonts.nunito(
                    fontSize: 13, color: AppTheme.textSecondary),
                filled: true,
                fillColor: AppTheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
              ),
              onSubmitted: _sendMessage,
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () => _sendMessage(_chatCtrl.text),
            child: Container(
              width: 46,
              height: 46,
              decoration: const BoxDecoration(
                  color: AppTheme.primary, shape: BoxShape.circle),
              child: const Icon(Icons.send_rounded,
                  color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _chatCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }
}