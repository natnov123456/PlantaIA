import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/disease_result.dart';
import '../services/gemini_service.dart';
import '../theme/app_theme.dart';

class CareResultScreen extends StatefulWidget {
  final PlantCare care;
  const CareResultScreen({super.key, required this.care});

  @override
  State<CareResultScreen> createState() => _CareResultScreenState();
}

class _CareResultScreenState extends State<CareResultScreen> {
  bool _showChat = false;
  final TextEditingController _chatCtrl = TextEditingController();
  final List<Map<String, String>> _chatHistory = [];
  bool _chatLoading = false;

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    setState(() {
      _chatHistory.add({'role': 'user', 'text': text});
      _chatLoading = true;
    });
    _chatCtrl.clear();
    try {
      final reply = await GeminiService.askExpert(
        plantName: widget.care.plantName,
        context: 'Dificultad: ${widget.care.difficulty}',
        question: text,
        history: _chatHistory.sublist(0, _chatHistory.length - 1),
      );
      setState(() {
        _chatHistory.add({'role': 'ai', 'text': reply});
        _chatLoading = false;
      });
    } catch (_) {
      setState(() {
        _chatHistory.add({'role': 'ai', 'text': 'Error al consultar. Intenta de nuevo.'});
        _chatLoading = false;
      });
    }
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
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    _buildPlantInfo(),
                    const SizedBox(height: 8),
                    _buildWaterCardCompleta(),
                    const SizedBox(height: 10),
                    _buildLightCard(),
                    const SizedBox(height: 10),
                    _buildTemperatureCard(),
                    const SizedBox(height: 10),
                    _buildSoilCard(),
                    const SizedBox(height: 10),
                    _buildFertilizerCard(),
                    const SizedBox(height: 10),
                    _buildPruningCard(),
                    const SizedBox(height: 10),
                    _buildPestsCard(),
                    const SizedBox(height: 10),
                    _buildHealthSignsCard(),
                    if (widget.care.funFacts.isNotEmpty) _buildFunFact(),
                    if (_showChat) _buildChatSection(),
                    _buildChatButton(),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            if (_showChat) _buildChatInput(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final hasImg = widget.care.imageBase64.isNotEmpty;
    return Stack(
      children: [
        SizedBox(
          height: 170,
          width: double.infinity,
          child: hasImg
              ? Image.memory(base64Decode(widget.care.imageBase64), fit: BoxFit.cover)
              : Container(color: AppTheme.primary, child: const Center(child: Text('🌿', style: TextStyle(fontSize: 60)))),
        ),
        Positioned(
          top: 12, left: 12,
          child: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.black.withOpacity(0.4), shape: BoxShape.circle),
              child: const Icon(Icons.arrow_back_ios_rounded, size: 16, color: Colors.white),
            ),
          ),
        ),
        Positioned(
          bottom: 0, left: 0, right: 0,
          child: Container(height: 25, decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, AppTheme.background]))),
        ),
      ],
    );
  }

  Widget _buildPlantInfo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(widget.care.plantEmoji, style: const TextStyle(fontSize: 26)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  widget.care.plantName,
                  style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
                ),
              ),
              _difficultyBadge(),
            ],
          ),
          if (widget.care.scientificName.isNotEmpty)
            Text(widget.care.scientificName, style: GoogleFonts.nunito(fontSize: 11, fontStyle: FontStyle.italic, color: AppTheme.textSecondary)),
          const SizedBox(height: 6),
          Text(widget.care.description, style: GoogleFonts.nunito(fontSize: 12, color: AppTheme.textSecondary, height: 1.4)),
        ],
      ),
    );
  }

  Widget _difficultyBadge() {
    Color color;
    String icon;
    switch (widget.care.difficulty) {
      case 'Fácil': color = AppTheme.success; icon = '😊'; break;
      case 'Intermedio': color = AppTheme.warning; icon = '🌿'; break;
      default: color = AppTheme.danger; icon = '🧑‍🌾'; break;
    }
    return Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(12)), child: Row(children: [Text(icon, style: const TextStyle(fontSize: 10)), const SizedBox(width: 3), Text(widget.care.difficulty, style: GoogleFonts.nunito(fontSize: 10, fontWeight: FontWeight.w700, color: color))]));
  }

  Widget _buildWaterCardCompleta() {
    final w = widget.care.waterInfo;
    return _infoCard(
      title: '💧 Riego',
      color: const Color(0xFF0077B6),
      children: [
        _infoRow('📅 Frecuencia', w.frequency, Icons.calendar_today),
        _infoRow('🫗 Cantidad', w.amount, Icons.water_drop),
        _infoRow('⏰ Mejor hora', w.bestTime, Icons.access_time),
        _infoRow('🌤️ Época', w.season, Icons.calendar_month),
        if (w.tips.isNotEmpty) _infoRow('💡 Consejos', w.tips.join(' • '), Icons.lightbulb),
      ],
    );
  }

  Widget _buildLightCard() {
    // Datos extendidos de luz según la planta
    final lightData = widget.care.careCategories.firstWhere(
      (c) => c.name.toLowerCase().contains('luz'),
      orElse: () => CareCategory(name: 'Luz solar', icon: '☀️', value: 'Luz indirecta brillante', detail: 'Evitar sol directo', color: Colors.orange),
    );
    
    return _infoCard(
      title: '☀️ Luz',
      color: Colors.orange,
      children: [
        _infoRow('📌 Tipo', lightData.value, Icons.wb_sunny),
        _infoRow('📍 Ubicación', 'Cerca de ventana este/oeste', Icons.location_on),
        _infoRow('⏱️ Horas', '6-8 horas diarias', Icons.timer),
        _infoRow('⚠️ Precaución', lightData.detail, Icons.warning_amber),
        _infoRow('✅ Señal de buena luz', 'Hojas verdes brillantes y crecimiento constante', Icons.check_circle),
        _infoRow('❌ Señal de poca luz', 'Hojas amarillas, crecimiento lento', Icons.cancel),
      ],
    );
  }

  Widget _buildTemperatureCard() {
    return _infoCard(
      title: '🌡️ Temperatura',
      color: Colors.red,
      children: [
        _infoRow('📌 Rango ideal', '18°C - 25°C', Icons.thermostat),
        _infoRow('❄️ Mínima', 'No bajar de 10°C', Icons.ac_unit),
        _infoRow('🔥 Máxima', 'No superar 30°C', Icons.whatshot),
        _infoRow('⚠️ Evitar', 'Corrientes de aire frío', Icons.air),
        _infoRow('🌙 Noche', 'Temperatura puede bajar 3-5°C', Icons.nightlight),
      ],
    );
  }

  Widget _buildSoilCard() {
    return _infoCard(
      title: '🌱 Suelo',
      color: Colors.brown,
      children: [
        _infoRow('📌 Tipo', 'Bien drenado y rico en materia orgánica', Icons.landscape),
        _infoRow('⚗️ pH ideal', '6.0 - 7.0 (ligeramente ácido a neutro)', Icons.science),
        _infoRow('💨 Drenaje', 'Importante para evitar encharcamientos', Icons.water),
        _infoRow('🔄 Trasplante', 'Cada 1-2 años en primavera', Icons.repeat),
        _infoRow('✅ Señal de buen suelo', 'Agua drena rápido, raíces blancas', Icons.check_circle),
        _infoRow('❌ Señal de mal suelo', 'Agua estancada, raíces marrones', Icons.cancel),
      ],
    );
  }

  Widget _buildFertilizerCard() {
    return _infoCard(
      title: '💊 Fertilizante',
      color: Colors.green,
      children: [
        _infoRow('📌 Frecuencia', 'Cada 15 días en primavera/verano', Icons.calendar_month),
        _infoRow('🌿 Tipo', 'Fertilizante líquido balanceado (NPK 10-10-10)', Icons.science),
        _infoRow('⏸️ Descanso', 'No fertilizar en otoño/invierno', Icons.bedtime),
        _infoRow('💧 Cómo aplicar', 'Diluir en agua de riego', Icons.opacity),
        _infoRow('✅ Señal de buena fertilización', 'Hojas verdes y crecimiento activo', Icons.check_circle),
        _infoRow('⚠️ Exceso', 'Quemadura de puntas de hojas', Icons.warning_amber),
      ],
    );
  }

  Widget _buildPruningCard() {
    return _infoCard(
      title: '✂️ Poda',
      color: Colors.purple,
      children: [
        _infoRow('📌 Cuándo', 'Primavera o después de floración', Icons.calendar_today),
        _infoRow('✂️ Qué podar', 'Hojas secas, dañadas o enfermas', Icons.cleaning_services),
        _infoRow('🔧 Herramientas', 'Tijeras desinfectadas', Icons.build),
        _infoRow('✅ Beneficio', 'Estimula nuevo crecimiento', Icons.auto_awesome),
        _infoRow('⚠️ Precaución', 'No podar más del 30% de la planta', Icons.warning),
      ],
    );
  }

  Widget _buildPestsCard() {
    return _infoCard(
      title: '🐛 Plagas comunes',
      color: Colors.deepOrange,
      children: [
        _infoRow('🐜 Cochinilla', 'Pequeños bultos blancos algodonosos', Icons.bug_report),
        _infoRow('🕷️ Araña roja', 'Telarañas finas en el envés', Icons.bug_report),
        _infoRow('🦟 Mosca blanca', 'Pequeños insectos blancos voladores', Icons.bug_report),
        _infoRow('🧴 Tratamiento', 'Jabón potásico o aceite de neem', Icons.medical_services),
        _infoRow('🛡️ Prevención', 'Revisar hojas semanalmente', Icons.shield),
      ],
    );
  }

  Widget _buildHealthSignsCard() {
    return _infoCard(
      title: '✅ ¿Cómo saber si está sana?',
      color: AppTheme.success,
      children: [
        _infoRow('🌿 Hojas', 'Verdes brillantes, sin manchas', Icons.eco),
        _infoRow('📏 Crecimiento', 'Nuevas hojas regularmente', Icons.trending_up),
        _infoRow('💪 Tallos', 'Firmes y erguidos', Icons.vertical_align_top),
        _infoRow('🪴 Raíces', 'Blancas o crema, sin mal olor', Icons.grass),
        _infoRow('🌸 Floración', 'Flores coloridas y duraderas (si aplica)', Icons.local_florist),
      ],
    );
  }

  Widget _infoCard({
    required String title,
    required Color color,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: color.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 2))],
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
            ),
            child: Text(title, style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w800, color: color)),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: AppTheme.textSecondary),
          const SizedBox(width: 8),
          SizedBox(width: 70, child: Text(label, style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.textSecondary))),
          const SizedBox(width: 8),
          Expanded(child: Text(value, style: GoogleFonts.nunito(fontSize: 11, color: AppTheme.textPrimary, height: 1.3))),
        ],
      ),
    );
  }

  Widget _buildFunFact() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: AppTheme.warning.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          const Text('✨', style: TextStyle(fontSize: 18)),
          const SizedBox(width: 10),
          Expanded(child: Text(widget.care.funFacts.first, style: GoogleFonts.nunito(fontSize: 11, color: AppTheme.textSecondary, height: 1.3))),
        ],
      ),
    );
  }

  Widget _buildChatSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text('💬 Pregúntame', style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Wrap(spacing: 5, children: ['¿Cada cuánto regar?', '¿Necesita sol?', '¿Cómo podarla?', '¿Qué plagas atacan?'].map((q) => GestureDetector(onTap: () => _sendMessage(q), child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.08), borderRadius: BorderRadius.circular(15)), child: Text(q, style: GoogleFonts.nunito(fontSize: 10, color: AppTheme.primary))))).toList()),
          const SizedBox(height: 6),
          ..._chatHistory.map((msg) => Align(
            alignment: msg['role'] == 'user' ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
              decoration: BoxDecoration(color: msg['role'] == 'user' ? AppTheme.primary : Colors.white, borderRadius: BorderRadius.circular(10)),
              child: Text(msg['text']!, style: GoogleFonts.nunito(fontSize: 11, color: msg['role'] == 'user' ? Colors.white : AppTheme.textPrimary)),
            ),
          )),
          if (_chatLoading) const Padding(padding: EdgeInsets.all(6), child: SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))),
        ],
      ),
    );
  }

  Widget _buildChatButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: GestureDetector(
        onTap: () => setState(() => _showChat = !_showChat),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(12)),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(_showChat ? Icons.close : Icons.chat_bubble_outline, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Text(_showChat ? 'Cerrar' : 'Preguntar al experto', style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
          ]),
        ),
      ),
    );
  }

  Widget _buildChatInput() {
    return Container(
      padding: const EdgeInsets.all(10),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _chatCtrl,
              style: GoogleFonts.nunito(fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Escribe...',
                hintStyle: GoogleFonts.nunito(fontSize: 11, color: AppTheme.textSecondary),
                filled: true,
                fillColor: AppTheme.surface,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              ),
              onSubmitted: _sendMessage,
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => _sendMessage(_chatCtrl.text),
            child: Container(width: 36, height: 36, decoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle), child: const Icon(Icons.send_rounded, color: Colors.white, size: 16)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _chatCtrl.dispose();
    super.dispose();
  }
}