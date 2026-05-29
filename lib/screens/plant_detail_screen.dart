// lib/screens/plant_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/plant_details.dart';
import '../theme/app_theme.dart';

class PlantDetailScreen extends StatelessWidget {
  final PlantDetails plant;
  const PlantDetailScreen({super.key, required this.plant});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTagsRow(),
                  const SizedBox(height: 10),
                  _buildDescriptionCard(),
                  const SizedBox(height: 14),
                  _buildCharacteristicsSection(),
                  const SizedBox(height: 14),
                  _buildCareSection(),
                  const SizedBox(height: 14),
                  if (plant.funFacts.isNotEmpty) _buildFunFactsSection(),
                  const SizedBox(height: 14),
                  _buildUsesAndBenefitsSection(),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 10, 16, 14),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryDark, AppTheme.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.18),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 18),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 50, height: 50,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              shape: BoxShape.circle,
            ),
            child: Center(child: Text(plant.emoji, style: const TextStyle(fontSize: 28))),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plant.name,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white,
                  ),
                ),
                Text(
                  plant.scientificName,
                  style: GoogleFonts.nunito(
                    fontSize: 11, fontStyle: FontStyle.italic, color: Colors.white.withOpacity(0.78),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTagsRow() {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        _tag(plant.origin, Icons.public_rounded, const Color(0xFF6C63FF)),
        _tag(plant.lifespan, Icons.timer_outlined, AppTheme.warning),
        _tag(plant.difficulty, Icons.eco_rounded, AppTheme.success),
      ],
    );
  }

  Widget _tag(String text, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(text, style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }

  Widget _buildDescriptionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.accent,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: AppTheme.primary, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              plant.description,
              style: GoogleFonts.nunito(fontSize: 12, color: AppTheme.textPrimary, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  // Título más grande y visible
  Widget _sectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.primary),
          const SizedBox(width: 8),
          Text(
            title,
            style: GoogleFonts.nunito(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
          Expanded(
            child: Container(height: 1, margin: const EdgeInsets.only(left: 10), color: AppTheme.primaryLight.withOpacity(0.3)),
          ),
        ],
      ),
    );
  }

  // ========== CARACTERÍSTICAS ==========
  Widget _buildCharacteristicsSection() {
    final chars = plant.characteristics;
    final items = [
      {'icon': '📏', 'label': 'Altura', 'value': chars.height},
      {'icon': '📐', 'label': 'Ancho', 'value': chars.spread},
      {'icon': '⚡', 'label': 'Crecimiento', 'value': chars.growthRate},
      {'icon': '🌸', 'label': 'Floración', 'value': chars.bloomTime},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Características', Icons.straighten),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Text(item['icon'] as String, style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 90,
                    child: Text(
                      item['label'] as String,
                      style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.textSecondary),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      item['value'] as String,
                      style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  // ========== CUIDADOS (títulos grandes, rectángulos horizontales) ==========
  Widget _buildCareSection() {
    final care = plant.care;
    final items = [
      {'icon': '💧', 'label': 'RIEGO', 'value': care.waterNeeds},
      {'icon': '☀️', 'label': 'LUZ', 'value': care.lightNeeds},
      {'icon': '🌡️', 'label': 'TEMPERATURA', 'value': care.temperature},
      {'icon': '💨', 'label': 'HUMEDAD', 'value': care.humidity},
      {'icon': '🌱', 'label': 'SUELO', 'value': care.soilType},
      {'icon': '💊', 'label': 'FERTILIZANTE', 'value': care.fertilizer},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Cuidados esenciales', Icons.grass),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            Color color;
            switch (item['label']) {
              case 'RIEGO': color = const Color(0xFF0077B6); break;
              case 'LUZ': color = const Color(0xFFFF9800); break;
              case 'TEMPERATURA': color = const Color(0xFFE63946); break;
              case 'HUMEDAD': color = const Color(0xFF00B4D8); break;
              case 'SUELO': color = const Color(0xFF795548); break;
              default: color = const Color(0xFF4CAF50);
            }
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: color.withOpacity(0.2)),
                boxShadow: [BoxShadow(color: color.withOpacity(0.08), blurRadius: 6, offset: const Offset(0, 2))],
              ),
              child: Row(
                children: [
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(child: Text(item['icon'] as String, style: const TextStyle(fontSize: 24))),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['label'] as String,
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: color,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      SizedBox(
                        width: MediaQuery.of(context).size.width - 120,
                        child: Text(
                          item['value'] as String,
                          style: GoogleFonts.nunito(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildFunFactsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Dato curioso', Icons.auto_awesome),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.warning.withOpacity(0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.warning.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              const Text('✨', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  plant.funFacts.first,
                  style: GoogleFonts.nunito(fontSize: 12, color: AppTheme.textSecondary, height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUsesAndBenefitsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Usos y beneficios', Icons.workspace_premium),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.primary.withOpacity(0.15)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.check, size: 14, color: AppTheme.primary),
                        ),
                        const SizedBox(width: 6),
                        Text('Usos', style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w800)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...plant.uses.map((use) => Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Row(
                        children: [
                          const Text('•', style: TextStyle(fontSize: 12, color: AppTheme.primary)),
                          const SizedBox(width: 6),
                          Expanded(child: Text(use, style: GoogleFonts.nunito(fontSize: 11, color: AppTheme.textSecondary))),
                        ],
                      ),
                    )),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.success.withOpacity(0.15)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: AppTheme.success.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.favorite, size: 14, color: AppTheme.success),
                        ),
                        const SizedBox(width: 6),
                        Text('Beneficios', style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w800)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...plant.benefits.map((benefit) => Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Row(
                        children: [
                          const Text('✓', style: TextStyle(fontSize: 12, color: AppTheme.success)),
                          const SizedBox(width: 6),
                          Expanded(child: Text(benefit, style: GoogleFonts.nunito(fontSize: 11, color: AppTheme.textSecondary))),
                        ],
                      ),
                    )),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}