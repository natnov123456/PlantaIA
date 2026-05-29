import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/disease_result.dart';
import '../services/history_service.dart';
import '../theme/app_theme.dart';
import 'disease_result_screen.dart';
import 'care_result_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  List<DiseaseAnalysis> _diseases = [];
  List<PlantCare> _cares = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _load();
  }

  Future<void> _load() async {
    final d = await HistoryService.loadDiseaseHistory();
    final c = await HistoryService.loadCareHistory();
    setState(() {
      _diseases = d;
      _cares = c;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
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
          'Historial',
          style: GoogleFonts.playfairDisplay(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary),
        ),
        actions: [
          if (_diseases.isNotEmpty || _cares.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded,
                  color: AppTheme.danger),
              onPressed: _confirmClear,
            ),
        ],
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: AppTheme.primary,
          indicatorWeight: 3,
          labelColor: AppTheme.primary,
          unselectedLabelColor: AppTheme.textSecondary,
          labelStyle:
              GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 14),
          tabs: [
            Tab(text: '🔬 Enfermedades (${_diseases.length})'),
            Tab(text: '💚 Cuidados (${_cares.length})'),
          ],
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primary))
          : TabBarView(
              controller: _tabs,
              children: [
                _buildList<DiseaseAnalysis>(
                  items: _diseases,
                  emptyEmoji: '🔬',
                  emptyTitle: 'Sin análisis de enfermedades',
                  emptySubtitle:
                      'Analiza tu primera planta y aparecerá aquí',
                  itemBuilder: (item, i) => _buildCard(
                    emoji: item.plantEmoji,
                    name: item.plantName,
                    sub: item.overallHealthStatus,
                    date: item.analyzedAt,
                    color: const Color(0xFFE63946),
                    delay: i * 80,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              DiseaseResultScreen(analysis: item)),
                    ),
                  ),
                ),
                _buildList<PlantCare>(
                  items: _cares,
                  emptyEmoji: '💚',
                  emptyTitle: 'Sin guías de cuidado',
                  emptySubtitle:
                      'Genera tu primera guía y aparecerá aquí',
                  itemBuilder: (item, i) => _buildCard(
                    emoji: item.plantEmoji,
                    name: item.plantName,
                    sub: item.difficulty.isNotEmpty
                        ? 'Cuidado ${item.difficulty.toLowerCase()}'
                        : item.scientificName,
                    date: item.analyzedAt,
                    color: AppTheme.primary,
                    delay: i * 80,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => CareResultScreen(care: item)),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildList<T>({
    required List<T> items,
    required String emptyEmoji,
    required String emptyTitle,
    required String emptySubtitle,
    required Widget Function(T item, int index) itemBuilder,
  }) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emptyEmoji, style: const TextStyle(fontSize: 60)),
            const SizedBox(height: 16),
            Text(emptyTitle,
                style: GoogleFonts.playfairDisplay(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary)),
            const SizedBox(height: 8),
            Text(emptySubtitle,
                style: GoogleFonts.nunito(
                    fontSize: 13, color: AppTheme.textSecondary),
                textAlign: TextAlign.center),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      physics: const BouncingScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (_, i) => itemBuilder(items[i], i),
    );
  }

  Widget _buildCard({
    required String emoji,
    required String name,
    required String sub,
    required DateTime date,
    required Color color,
    required int delay,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 3))
          ],
          border: Border.all(
              color: color.withOpacity(0.12), width: 1.2),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                  child: Text(emoji,
                      style: const TextStyle(fontSize: 26))),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: GoogleFonts.nunito(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sub,
                    style: GoogleFonts.nunito(
                        fontSize: 12,
                        color: AppTheme.textSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _ago(date),
                    style: GoogleFonts.nunito(
                        fontSize: 11,
                        color:
                            AppTheme.textSecondary.withOpacity(0.7)),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                color: color.withOpacity(0.6)),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(
            delay: Duration(milliseconds: delay), duration: 400.ms)
        .slideX(begin: 0.1, end: 0);
  }

  String _ago(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Hace ${diff.inHours} h';
    if (diff.inDays < 7) return 'Hace ${diff.inDays} días';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  void _confirmClear() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22)),
        title: Text('Borrar historial',
            style: GoogleFonts.playfairDisplay(
                fontWeight: FontWeight.w700)),
        content: Text(
          '¿Eliminar todo el historial? Esta acción no se puede deshacer.',
          style: GoogleFonts.nunito(fontSize: 14),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancelar',
                  style: GoogleFonts.nunito(
                      color: AppTheme.textSecondary))),
          TextButton(
            onPressed: () async {
              await HistoryService.clearAll();
              if (mounted) {
                Navigator.pop(context);
                _load();
              }
            },
            child: Text('Eliminar',
                style: GoogleFonts.nunito(
                    color: AppTheme.danger,
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }
}