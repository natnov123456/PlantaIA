// lib/screens/recipes_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key});

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  int _selectedCategory = 0;
  
  final List<Map<String, dynamic>> categories = [
    {'name': 'TODOS', 'icon': '📚', 'color': AppTheme.primary},
    {'name': 'INSECTICIDAS', 'icon': '🐛', 'color': Color(0xFFE63946)},
    {'name': 'FUNGICIDAS', 'icon': '🍄', 'color': Color(0xFF4CAF50)},
    {'name': 'FERTILIZANTES', 'icon': '🌱', 'color': Color(0xFFFF9800)},
    {'name': 'REPELENTES', 'icon': '🦟', 'color': Color(0xFF9C27B0)},
  ];

  final List<Map<String, dynamic>> recipes = [
    // ==================== INSECTICIDAS (2) ====================
    {
      'title': 'Insecticida de Ajo',
      'icon': '🧄',
      'color': 0xFFE8D5B7,
      'category': 'INSECTICIDAS',
      'description': 'Elimina pulgones, ácaros y mosca blanca',
      'target': '🐛 Pulgones, ácaros, mosca blanca',
      'ingredients': ['4 dientes de ajo', '1 litro de agua', '1 cucharada de jabón neutro'],
      'steps': [
        'Machacar los dientes de ajo hasta hacer una pasta',
        'Mezclar con 1 litro de agua y dejar reposar 24 horas',
        'Colar la mezcla y añadir el jabón neutro',
        'Aplicar con atomizador en hojas y tallos cada 3 días',
      ],
      'precautions': ['Probar en una hoja pequeña primero', 'No aplicar en días muy soleados'],
    },
    {
      'title': 'Aceite de Neem',
      'icon': '🌿',
      'color': 0xFFD5E8D4,
      'category': 'INSECTICIDAS',
      'description': 'Insecticida natural contra más de 200 plagas',
      'target': '🐛 Pulgones, cochinillas, araña roja, trips',
      'ingredients': ['5ml aceite de neem', '1 litro de agua tibia', '2ml jabón neutro'],
      'steps': [
        'Mezclar el aceite de neem con agua',
        'Añadir jabón neutro como emulsificante',
        'Agitar bien antes de cada uso',
        'Aplicar al atardecer cada 5 días',
      ],
      'precautions': ['No aplicar en días calurosos', 'Evitar contacto con ojos'],
    },
    // ==================== FUNGICIDAS (2) ====================
    {
      'title': 'Cola de Caballo',
      'icon': '🌾',
      'color': 0xFFE0F7E8,
      'category': 'FUNGICIDAS',
      'description': 'Fungicida natural contra hongos y mildiu',
      'target': '🍄 Mildiu, roya, oídio',
      'ingredients': ['100g cola de caballo seca', '1 litro de agua', '1 cucharada de bicarbonato'],
      'steps': [
        'Hervir la cola de caballo en agua por 30 minutos',
        'Dejar reposar 12 horas',
        'Colar y añadir bicarbonato',
        'Aplicar cada 5 días en hojas y tallos',
      ],
      'precautions': ['Usar en días nublados', 'No aplicar en floración'],
    },
    {
      'title': 'Bicarbonato + Jabón',
      'icon': '🥄',
      'color': 0xFFFCE4EC,
      'category': 'FUNGICIDAS',
      'description': 'Fungicida casero para mildiu y oídio',
      'target': '🍄 Mildiu, oídio, botrytis',
      'ingredients': ['1 cucharada bicarbonato', '1 litro agua', '1/2 cucharada jabón neutro'],
      'steps': [
        'Mezclar bicarbonato con agua',
        'Añadir jabón neutro',
        'Revolver bien hasta disolver',
        'Aplicar cada 4-5 días',
      ],
      'precautions': ['Probar en una hoja primero', 'No usar en plantas con hojas sensibles'],
    },
    // ==================== FERTILIZANTES (2) ====================
    {
      'title': 'Cáscaras de Huevo',
      'icon': '🥚',
      'color': 0xFFFFF3E0,
      'category': 'FERTILIZANTES',
      'description': 'Aporta calcio y minerales a la tierra',
      'target': '🌱 Tomates, pimientos, plantas de interior',
      'ingredients': ['Cáscaras de 5 huevos', '1 litro de agua', 'Opcional: vinagre'],
      'steps': [
        'Lavar y secar las cáscaras de huevo',
        'Triturar hasta hacer polvo fino',
        'Mezclar con la tierra al trasplantar',
        'O hervir en agua y usar el agua para regar',
      ],
      'precautions': ['No usar cáscaras crudas sin lavar', 'El polvo puede atraer hormigas'],
    },
    {
      'title': 'Compost de Banano',
      'icon': '🍌',
      'color': 0xFFFDE2C4,
      'category': 'FERTILIZANTES',
      'description': 'Rico en potasio para flores y frutos',
      'target': '🌱 Plantas con flores, frutales, rosales',
      'ingredients': ['Cáscaras de 3 bananas', '1 litro de agua', '1 cucharada de azúcar'],
      'steps': [
        'Cortar las cáscaras en trozos pequeños',
        'Dejar reposar en agua por 3 días',
        'Colar el líquido',
        'Regar las plantas con la mezcla diluida (1:1)',
      ],
      'precautions': ['Usar en 24 horas después de preparado', 'No aplicar en exceso'],
    },
    // ==================== REPELENTES (2) ====================
    {
      'title': 'Cáscaras de Cítricos',
      'icon': '🍊',
      'color': 0xFFFDE2C4,
      'category': 'REPELENTES',
      'description': 'Ahuyenta hormigas, pulgones y moscas',
      'target': '🦟 Hormigas, pulgones, moscas blancas',
      'ingredients': ['Cáscaras de 2 naranjas o limones', '500ml de agua', '1 cucharada de jabón neutro'],
      'steps': [
        'Hervir las cáscaras en agua por 20 minutos',
        'Dejar reposar hasta que enfríe',
        'Colar y agregar jabón neutro',
        'Aplicar con atomizador en zona afectada',
      ],
      'precautions': ['No almacenar por más de una semana', 'Aplicar cada 4 días'],
    },
    {
      'title': 'Vinagre y Albahaca',
      'icon': '🧴',
      'color': 0xFFE8F5E9,
      'category': 'REPELENTES',
      'description': 'Repela mosquitos y moscas',
      'target': '🦟 Mosquitos, moscas, pulgones',
      'ingredients': ['1 taza de vinagre blanco', '1 taza de agua', 'Hojas de albahaca'],
      'steps': [
        'Machacar las hojas de albahaca',
        'Mezclar con vinagre y agua',
        'Dejar reposar 24 horas',
        'Colar y aplicar alrededor de las plantas',
      ],
      'precautions': ['No aplicar directamente en frutos', 'Probar en una hoja primero'],
    },
  ];

  List<Map<String, dynamic>> get _filteredRecipes {
    if (_selectedCategory == 0) return recipes;
    return recipes.where((r) => r['category'] == categories[_selectedCategory]['name']).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.primary,
        elevation: 0,
        title: Text(
          '🌿 Recetas Naturales',
          style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Categorías destacadas
          _buildCategoriesBar(),
          const SizedBox(height: 8),
          // Contador de resultados
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  '${_filteredRecipes.length} recetas',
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
                          Text('Limpiar filtro', style: GoogleFonts.nunito(fontSize: 10, color: AppTheme.textSecondary)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          // Lista de recetas
          Expanded(
            child: _filteredRecipes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('📭', style: TextStyle(fontSize: 48)),
                        SizedBox(height: 12),
                        Text(
                          'No hay recetas en esta categoría',
                          style: GoogleFonts.nunito(fontSize: 14, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    physics: const BouncingScrollPhysics(),
                    itemCount: _filteredRecipes.length,
                    itemBuilder: (context, index) => _buildRecipeCard(_filteredRecipes[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesBar() {
    return Container(
      height: 85,
      margin: const EdgeInsets.symmetric(vertical: 12),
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
                      fontSize: 13,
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

  Widget _buildRecipeCard(Map<String, dynamic> recipe) {
    final color = Color(recipe['color'] as int);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header con categoría visible
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withOpacity(0.25), color.withOpacity(0.05)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            ),
            child: Row(
              children: [
                Text(recipe['icon'], style: const TextStyle(fontSize: 38)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(recipe['title'], style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.textPrimary)),
                      const SizedBox(height: 4),
                      Text(recipe['description'], style: GoogleFonts.nunito(fontSize: 11, color: AppTheme.textSecondary)),
                    ],
                  ),
                ),
                // Badge de categoría
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 6)],
                  ),
                  child: Row(
                    children: [
                      Text(categories.firstWhere((c) => c['name'] == recipe['category'])['icon'], style: TextStyle(fontSize: 12)),
                      const SizedBox(width: 4),
                      Text(
                        recipe['category'],
                        style: GoogleFonts.nunito(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white),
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
                // Target
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(recipe['target'], style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
                ),
                const SizedBox(height: 12),
                // Ingredientes
                Text('📋 Ingredientes', style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.primary)),
                const SizedBox(height: 6),
                ...(recipe['ingredients'] as List).map((i) => Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Row(children: [const Text('• ', style: TextStyle(fontSize: 12)), Expanded(child: Text(i, style: GoogleFonts.nunito(fontSize: 11, color: AppTheme.textSecondary)))]),
                )),
                const SizedBox(height: 10),
                // Preparación
                Text('👨‍🍳 Preparación', style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.primary)),
                const SizedBox(height: 6),
                ...(recipe['steps'] as List).asMap().entries.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(width: 18, height: 18, decoration: BoxDecoration(color: color.withOpacity(0.2), borderRadius: BorderRadius.circular(9)), child: Center(child: Text('${e.key + 1}', style: GoogleFonts.nunito(fontSize: 10, fontWeight: FontWeight.w700, color: color)))),
                    const SizedBox(width: 8),
                    Expanded(child: Text(e.value, style: GoogleFonts.nunito(fontSize: 11, color: AppTheme.textSecondary))),
                  ]),
                )),
                const SizedBox(height: 10),
                // Precauciones
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.warning.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.warning.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded, size: 16, color: AppTheme.warning),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '⚠️ ${(recipe['precautions'] as List).join(' • ')}',
                          style: GoogleFonts.nunito(fontSize: 10, color: AppTheme.textSecondary),
                        ),
                      ),
                    ],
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