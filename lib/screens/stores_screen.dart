// lib/screens/stores_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import 'dart:html' as html;

class StoresScreen extends StatelessWidget {
  const StoresScreen({super.key});

  final List<Map<String, dynamic>> stores = const [
    {
      'name': 'Vivero Municipal La Paz',
      'address': 'Av. del Poeta #123, Sopocachi, La Paz',
      'phone': '+591 2 2112345',
      'rating': 4.7,
      'products': ['🌿 Plantas', '🧪 Insecticidas', '🌱 Fertilizantes', '🪴 Macetas'],
      'schedule': 'Lun-Sáb 9am-7pm',
      'emoji': '🌳',
    },
    {
      'name': 'AgroCenter Bolivia',
      'address': 'Calle 21 #45, Calacoto, La Paz',
      'phone': '+591 2 2776543',
      'rating': 4.6,
      'products': ['🌿 Plantas', '🧪 Insecticidas', '🌱 Fertilizantes', '📚 Guías'],
      'schedule': 'Lun-Dom 8am-8pm',
      'emoji': '🏪',
    },
    {
      'name': 'Vivero Jardín Botánico',
      'address': 'Av. Ecuador, Miraflores, La Paz',
      'phone': '+591 2 2223344',
      'rating': 4.9,
      'products': ['🌿 Plantas nativas', '🌱 Abono orgánico', '🪴 Macetas ecológicas'],
      'schedule': 'Mar-Dom 9am-5pm',
      'emoji': '🌱',
    },
    {
      'name': 'Vivero San Miguel',
      'address': 'Av. Ballivián #789, San Miguel, La Paz',
      'phone': '+591 2 2789988',
      'rating': 4.8,
      'products': ['🌿 Plantas ornamentales', '🧪 Insecticidas orgánicos', '🪴 Macetas'],
      'schedule': 'Lun-Sáb 9am-8pm',
      'emoji': '🌸',
    },
    {
      'name': 'Agropecuaria Los Andes',
      'address': 'Av. Juan Pablo II, El Alto',
      'phone': '+591 2 2856677',
      'rating': 4.5,
      'products': ['🌿 Plantas de exterior', '🧪 Insecticidas', '🌱 Fertilizantes', '✂️ Herramientas'],
      'schedule': 'Lun-Sáb 8am-6pm',
      'emoji': '🏬',
    },
  ];

  void _openMap(String address, String name) {
    // Crear la URL de Google Maps
    final query = Uri.encodeComponent('$name $address La Paz Bolivia');
    final url = 'https://www.google.com/maps/search/?api=1&query=$query';
    
    // Usar html.window.open para web (no necesita url_launcher)
    // ignore: deprecated_member_use
    html.window.open(url, '_blank');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        elevation: 0,
        title: Text(
          '📍 Tiendas y Viveros',
          style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          _buildInfoBanner(),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              physics: const BouncingScrollPhysics(),
              itemCount: stores.length,
              itemBuilder: (context, index) => _buildStoreCard(stores[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [AppTheme.info.withOpacity(0.1), AppTheme.primaryLight.withOpacity(0.05)]),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.info.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.location_on, color: AppTheme.info, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '📍 La Paz, Bolivia | Los precios pueden variar.',
              style: GoogleFonts.nunito(fontSize: 11, color: AppTheme.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoreCard(Map<String, dynamic> store) {
    Color ratingColor;
    if (store['rating'] >= 4.8) ratingColor = AppTheme.success;
    else if (store['rating'] >= 4.5) ratingColor = AppTheme.primary;
    else ratingColor = AppTheme.warning;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            ),
            child: Row(
              children: [
                Text(store['emoji'], style: const TextStyle(fontSize: 32)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(store['name'], style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w800)),
                      Row(
                        children: [
                          Icon(Icons.star, size: 14, color: ratingColor),
                          const SizedBox(width: 3),
                          Text(store['rating'].toString(), style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: ratingColor)),
                          const SizedBox(width: 8),
                          Icon(Icons.access_time, size: 12, color: AppTheme.textSecondary),
                          const SizedBox(width: 3),
                          Text(store['schedule'], style: GoogleFonts.nunito(fontSize: 10, color: AppTheme.textSecondary)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Body
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 16, color: AppTheme.textSecondary),
                    const SizedBox(width: 8),
                    Expanded(child: Text(store['address'], style: GoogleFonts.nunito(fontSize: 12, color: AppTheme.textPrimary))),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.phone, size: 16, color: AppTheme.textSecondary),
                    const SizedBox(width: 8),
                    Text(store['phone'], style: GoogleFonts.nunito(fontSize: 12, color: AppTheme.primary, fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: (store['products'] as List).map((p) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(p, style: GoogleFonts.nunito(fontSize: 10, color: AppTheme.primary)),
                  )).toList(),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () => _openMap(store['address'], store['name']),
                  icon: const Icon(Icons.location_on, size: 18, color: Colors.white),
                  label: Text('Ver en Google Maps', style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}