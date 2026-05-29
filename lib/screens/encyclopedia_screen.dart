// lib/screens/encyclopedia_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/plant_database.dart';
import '../models/plant_details.dart';
import '../theme/app_theme.dart';
import 'plant_detail_screen.dart';

class EncyclopediaScreen extends StatefulWidget {
  const EncyclopediaScreen({super.key});

  @override
  State<EncyclopediaScreen> createState() => _EncyclopediaScreenState();
}

class _EncyclopediaScreenState extends State<EncyclopediaScreen> {
  int _selectedCategory = 0;
  
  final List<Map<String, dynamic>> categories = [
    {'name': 'TODAS', 'icon': '🌿', 'color': AppTheme.primary, 'difficulty': 'all'},
    {'name': 'FÁCIL', 'icon': '😊', 'color': AppTheme.success, 'difficulty': 'Fácil'},
    {'name': 'INTERMEDIO', 'icon': '🌱', 'color': AppTheme.warning, 'difficulty': 'Intermedio'},
    {'name': 'DIFÍCIL', 'icon': '🧑‍🌾', 'color': AppTheme.danger, 'difficulty': 'Difícil'},
  ];

  List<PlantDetails> get _filteredPlants {
    if (_selectedCategory == 0) return PlantDatabase.getPopularPlants();
    final difficulty = categories[_selectedCategory]['difficulty'];
    return PlantDatabase.getPopularPlants().where((p) => p.difficulty == difficulty).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        elevation: 0,
        title: Text(
          '🌿 Enciclopedia',
          style: GoogleFonts.playfairDisplay(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Título motivacional
          _buildMotivationalHeader(),
          // Categorías
          _buildCategoriesBar(),
          const SizedBox(height: 8),
          // Contador
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  '${_filteredPlants.length} plantas encontradas',
                  style: GoogleFonts.nunito(fontSize: 12, color: AppTheme.textSecondary),
                ),
                const Spacer(),
                if (_selectedCategory != 0)
                  GestureDetector(
                    onTap: () => setState(() => _selectedCategory = 0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.close, size: 12, color: AppTheme.textSecondary),
                          const SizedBox(width: 4),
                          Text('Ver todas', style: GoogleFonts.nunito(fontSize: 10, color: AppTheme.textSecondary)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Lista de plantas
          Expanded(
            child: _filteredPlants.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('🌱', style: TextStyle(fontSize: 48)),
                        const SizedBox(height: 12),
                        Text(
                          'No hay plantas en esta categoría',
                          style: GoogleFonts.nunito(fontSize: 14, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    physics: const BouncingScrollPhysics(),
                    itemCount: _filteredPlants.length,
                    itemBuilder: (context, index) => _buildPlantCard(_filteredPlants[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMotivationalHeader() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primary.withOpacity(0.1), AppTheme.primaryLight.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primary.withOpacity(0.15)),
      ),
      child: Row(
        children: [
          const Text('🌱', style: TextStyle(fontSize: 32)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '¿Quieres cuidar una planta?',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Elige según tu experiencia y empieza tu jardín',
                  style: GoogleFonts.nunito(fontSize: 12, color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesBar() {
    return Container(
      height: 80,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = _selectedCategory == index;
          final color = cat['color'] as Color;
          
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategory = index;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? LinearGradient(
                        colors: [color, color.withOpacity(0.7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: isSelected ? null : Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: color.withOpacity(0.4), width: 1.5),
                boxShadow: isSelected
                    ? [BoxShadow(color: color.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 4))]
                    : [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4, offset: const Offset(0, 2))],
              ),
              child: Row(
                children: [
                  Text(cat['icon'], style: TextStyle(fontSize: 22)),
                  const SizedBox(width: 10),
                  Text(
                    cat['name'],
                    style: GoogleFonts.nunito(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: isSelected ? Colors.white : color,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlantCard(PlantDetails plant) {
    Color difficultyColor;
    String difficultyIcon;
    switch (plant.difficulty) {
      case 'Fácil':
        difficultyColor = AppTheme.success;
        difficultyIcon = '😊';
        break;
      case 'Intermedio':
        difficultyColor = AppTheme.warning;
        difficultyIcon = '🌱';
        break;
      default:
        difficultyColor = AppTheme.danger;
        difficultyIcon = '🧑‍🌾';
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => PlantDetailScreen(plant: plant)));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: difficultyColor.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 3))],
          border: Border.all(color: difficultyColor.withOpacity(0.15)),
        ),
        child: Row(
          children: [
            Container(
              width: 55, height: 55,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [difficultyColor.withOpacity(0.2), difficultyColor.withOpacity(0.05)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(child: Text(plant.emoji, style: const TextStyle(fontSize: 30))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(plant.name, style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w800))),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: difficultyColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Text(difficultyIcon, style: const TextStyle(fontSize: 10)),
                            const SizedBox(width: 4),
                            Text(plant.difficulty, style: GoogleFonts.nunito(fontSize: 10, fontWeight: FontWeight.w700, color: difficultyColor)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(plant.scientificName, style: GoogleFonts.nunito(fontSize: 11, fontStyle: FontStyle.italic, color: AppTheme.textSecondary)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _quickChip('💧', plant.care.waterNeeds),
                      const SizedBox(width: 6),
                      _quickChip('☀️', plant.care.lightNeeds),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: difficultyColor.withOpacity(0.5), size: 22),
          ],
        ),
      ),
    );
  }

  Widget _quickChip(String emoji, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(8)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(emoji, style: const TextStyle(fontSize: 10)),
        const SizedBox(width: 2),
        Text(text.length > 10 ? '${text.substring(0, 8)}...' : text, style: GoogleFonts.nunito(fontSize: 10, color: AppTheme.textSecondary)),
      ]),
    );
  }
}