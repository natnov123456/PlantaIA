import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import 'camera_screen.dart';
import 'history_screen.dart';
import 'encyclopedia_screen.dart';
import 'stores_screen.dart';
import 'recipes_screen.dart';

enum AnalysisMode { disease, care }

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                _buildTopBar(context),
                const SizedBox(height: 24),
                _buildHero(),
                const SizedBox(height: 28),
                _buildSectionLabel('¿Qué necesitas hoy?'),
                const SizedBox(height: 12),
                _buildModeCard(
                  context: context,
                  emoji: '🔬',
                  title: 'Detectar Enfermedad',
                  subtitle: 'Fotografía tu planta y la IA detectará qué enfermedades tiene',
                  gradientColors: [const Color(0xFFE63946), const Color(0xFFFF6B6B)],
                  mode: AnalysisMode.disease,
                  delay: 300,
                ),
                const SizedBox(height: 12),
                _buildModeCard(
                  context: context,
                  emoji: '💚',
                  title: 'Guía de Cuidados',
                  subtitle: 'Descubre cómo cuidar tu planta: riego, luz, temperatura y más',
                  gradientColors: [AppTheme.primary, AppTheme.primaryLight],
                  mode: AnalysisMode.care,
                  delay: 420,
                ),
                const SizedBox(height: 28),
                _buildSectionLabel('📚 Explora'),
                const SizedBox(height: 12),
                _buildExploreGrid(context), // ✅ NUEVO: Grid de 3 opciones
                const SizedBox(height: 28),
                _buildSectionLabel('🌿 Datos PlantaIA'),
                const SizedBox(height: 12),
                _buildStatsRow(),
                const SizedBox(height: 24),
                _buildHistoryCard(context),
                const SizedBox(height: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bienvenido 👋',
              style: GoogleFonts.nunito(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            Text(
              'PlantaIA',
              style: GoogleFonts.playfairDisplay(fontSize: 26, fontWeight: FontWeight.w800, color: AppTheme.textPrimary),
            ),
          ],
        ),
        GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2))],
            ),
            child: const Icon(Icons.history_rounded, color: AppTheme.primary, size: 22),
          ),
        ),
      ],
    ).animate().fadeIn(duration: 400.ms).slideY(begin: -0.2, end: 0);
  }

  Widget _buildHero() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppTheme.primaryDark, Color(0xFF40916C)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(color: AppTheme.primaryDark.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'IA especializada\nen plantas 🌱',
                  style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white, height: 1.3),
                ),
                const SizedBox(height: 8),
                Text(
                  'Más de 30,000 especies y 400 enfermedades',
                  style: GoogleFonts.nunito(fontSize: 11, color: Colors.white.withOpacity(0.85), height: 1.4),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _heroBadge('Plant.id'),
                    const SizedBox(width: 6),
                    _heroBadge('Gemini AI'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(children: [const Text('🌿', style: TextStyle(fontSize: 46)), const Text('🔬', style: TextStyle(fontSize: 26))]),
        ],
      ),
    ).animate().fadeIn(delay: 150.ms, duration: 500.ms).slideY(begin: 0.3, end: 0);
  }

  Widget _heroBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withOpacity(0.25))),
      child: Text(text, style: GoogleFonts.nunito(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Text(text, style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary))
        .animate()
        .fadeIn(delay: 200.ms);
  }

  Widget _buildModeCard({
    required BuildContext context,
    required String emoji,
    required String title,
    required String subtitle,
    required List<Color> gradientColors,
    required AnalysisMode mode,
    required int delay,
  }) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CameraScreen(mode: mode))),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: gradientColors[0].withOpacity(0.12), blurRadius: 14, offset: const Offset(0, 5))],
          border: Border.all(color: gradientColors[0].withOpacity(0.15), width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 56, height: 56,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: gradientColors, begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: gradientColors[0].withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))],
              ),
              child: Center(child: Text(emoji, style: const TextStyle(fontSize: 28))),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: GoogleFonts.nunito(fontSize: 11, color: AppTheme.textSecondary, height: 1.4)),
                ],
              ),
            ),
            Container(
              width: 30, height: 30,
              decoration: BoxDecoration(color: gradientColors[0].withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(Icons.arrow_forward_ios_rounded, size: 14, color: gradientColors[0]),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: Duration(milliseconds: delay), duration: 400.ms).slideX(begin: 0.15, end: 0);
  }

  // ✅ NUEVA SECCIÓN: Grid de EXPLORA con 3 opciones
  Widget _buildExploreGrid(BuildContext context) {
    final exploreItems = [
      {'emoji': '🌱', 'title': 'Plantas', 'subtitle': 'Descubre especies', 'color': AppTheme.success, 'screen': const EncyclopediaScreen()},
      {'emoji': '📍', 'title': 'Tiendas', 'subtitle': 'Viveros y más', 'color': AppTheme.info, 'screen': const StoresScreen()},
      {'emoji': '🌿', 'title': 'Recetas', 'subtitle': 'Insecticidas caseros', 'color': AppTheme.warning, 'screen': const RecipesScreen()},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.9,
      ),
      itemCount: exploreItems.length,
      itemBuilder: (context, index) {
        final item = exploreItems[index];
        final color = item['color'] as Color;
        return GestureDetector(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => item['screen'] as Widget)),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [BoxShadow(color: color.withOpacity(0.12), blurRadius: 10, offset: const Offset(0, 4))],
              border: Border.all(color: color.withOpacity(0.15), width: 1.2),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 55, height: 55,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(child: Text(item['emoji'] as String, style: const TextStyle(fontSize: 28))),
                ),
                const SizedBox(height: 10),
                Text(item['title'] as String, style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
                const SizedBox(height: 3),
                Text(item['subtitle'] as String, style: GoogleFonts.nunito(fontSize: 10, color: AppTheme.textSecondary)),
              ],
            ),
          ),
        ).animate().fadeIn(delay: Duration(milliseconds: 480 + (index * 60))).scale(begin: const Offset(0.92, 0.92), end: const Offset(1, 1));
      },
    );
  }

  Widget _buildStatsRow() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem('🌿', '30K+', 'Especies', AppTheme.success),
          _statItem('🔬', '400+', 'Enfermedades', AppTheme.danger),
          _statItem('💚', '98%', 'Precisión', AppTheme.primary),
          _statItem('📚', '6', 'Guías', AppTheme.info),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms).scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1));
  }

  Widget _statItem(String emoji, String number, String label, Color color) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 26)),
        const SizedBox(height: 4),
        Text(number, style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
        Text(label, style: GoogleFonts.nunito(fontSize: 10, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildHistoryCard(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.primaryLight.withOpacity(0.3), width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.history_rounded, color: AppTheme.primary, size: 20),
            const SizedBox(width: 8),
            Text('Ver historial de análisis', style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.primary)),
            const SizedBox(width: 6),
            const Icon(Icons.arrow_forward_ios_rounded, color: AppTheme.primary, size: 12),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 600.ms);
  }
}