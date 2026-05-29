// lib/data/plant_database.dart
import '../models/plant_details.dart';

class PlantDatabase {
  static final List<PlantDetails> plants = [
    // ========== FÁCILES ==========
    PlantDetails(
      id: 'monstera',
      name: 'Monstera',
      scientificName: 'Monstera deliciosa',
      family: 'Araceae',
      genus: 'Monstera',
      commonNames: ['Costilla de Adán'],
      origin: 'México',
      description: 'Planta tropical con hojas perforadas, perfecta para interiores.',
      imageUrl: '',
      emoji: '🪴',
      characteristics: PlantCharacteristics(
        height: '1-3 metros', spread: '1-2 metros', growthRate: 'Rápida',
        bloomTime: 'Rara vez', flowerColor: 'Blanco', leafColor: 'Verde brillante',
        fragrance: 'Sin fragancia', fruit: 'Comestible',
      ),
      care: PlantCareInfo(
        waterNeeds: 'Moderado', lightNeeds: 'Luz indirecta', soilType: 'Bien drenado',
        soilPH: '5.5-7.0', temperature: '18-27°C', humidity: 'Alta',
        fertilizer: 'Cada 15 días', pruning: 'Podar hojas muertas', propagation: 'Esquejes',
      ),
      funFacts: ['Puede vivir más de 40 años', 'Purifica el aire'],
      uses: ['Decoración interior'], benefits: ['Elimina toxinas'],
      lifespan: '15-40 años', toxicity: 'Tóxico para mascotas',
      difficulty: 'Fácil', popularity: 0.98,
    ),
    PlantDetails(
      id: 'pothos',
      name: 'Polu',
      scientificName: 'Epipremnum aureum',
      family: 'Araceae',
      genus: 'Epipremnum',
      commonNames: ['Potus', 'Teléfono'],
      origin: 'Islas Salomón',
      description: 'Planta trepadora de hojas en corazón. Ideal para principiantes.',
      imageUrl: '',
      emoji: '🍃',
      characteristics: PlantCharacteristics(
        height: '1-3 metros', spread: '30-60 cm', growthRate: 'Rápida',
        bloomTime: 'Rara vez', flowerColor: 'Verde', leafColor: 'Verde variegado',
        fragrance: 'Sin fragancia', fruit: 'No produce',
      ),
      care: PlantCareInfo(
        waterNeeds: 'Moderado', lightNeeds: 'Luz indirecta', soilType: 'Bien drenado',
        soilPH: '6.0-7.5', temperature: '15-30°C', humidity: 'Media',
        fertilizer: 'Cada mes', pruning: 'Controlar crecimiento', propagation: 'Esquejes en agua',
      ),
      funFacts: ['Mejor purificadora de aire', 'Crece hasta 10 metros'],
      uses: ['Colgante', 'Trepadora'], benefits: ['Elimina formaldehído'],
      lifespan: '5-10 años', toxicity: 'Tóxico para mascotas',
      difficulty: 'Fácil', popularity: 0.96,
    ),
    // ========== INTERMEDIOS ==========
    PlantDetails(
      id: 'echeveria',
      name: 'Echeveria',
      scientificName: 'Echeveria elegans',
      family: 'Crassulaceae',
      genus: 'Echeveria',
      commonNames: ['Rosa de alabastro'],
      origin: 'México',
      description: 'Suculenta con forma de roseta. Muy resistente.',
      imageUrl: '',
      emoji: '🌵',
      characteristics: PlantCharacteristics(
        height: '10-15 cm', spread: '10-20 cm', growthRate: 'Lenta',
        bloomTime: 'Primavera', flowerColor: 'Rojo/Rosa', leafColor: 'Verde azulado',
        fragrance: 'Sin fragancia', fruit: 'Cápsula seca',
      ),
      care: PlantCareInfo(
        waterNeeds: 'Muy bajo', lightNeeds: 'Luz brillante', soilType: 'Para cactus',
        soilPH: '6.0-7.0', temperature: '18-26°C', humidity: 'Baja',
        fertilizer: 'Mensual diluido', pruning: 'Hojas secas', propagation: 'Hojas',
      ),
      funFacts: ['Cambia de color con temperatura', 'Sobrevive semanas sin agua'],
      uses: ['Terrarios'], benefits: ['Purifica aire nocturno'],
      lifespan: '3-5 años', toxicity: 'No tóxica',
      difficulty: 'Intermedio', popularity: 0.97,
    ),
    PlantDetails(
      id: 'lavender',
      name: 'Lavanda',
      scientificName: 'Lavandula angustifolia',
      family: 'Lamiaceae',
      genus: 'Lavandula',
      commonNames: ['Espliego'],
      origin: 'Mediterráneo',
      description: 'Planta aromática con flores moradas y fragancia relajante.',
      imageUrl: '',
      emoji: '💜',
      characteristics: PlantCharacteristics(
        height: '30-60 cm', spread: '30-50 cm', growthRate: 'Moderada',
        bloomTime: 'Verano', flowerColor: 'Morado', leafColor: 'Verde grisáceo',
        fragrance: 'Fuerte y floral', fruit: 'Nueces marrones',
      ),
      care: PlantCareInfo(
        waterNeeds: 'Bajo', lightNeeds: 'Sol pleno', soilType: 'Bien drenado',
        soilPH: '6.5-8.0', temperature: '15-25°C', humidity: 'Baja',
        fertilizer: 'Poco', pruning: 'Post floración', propagation: 'Esquejes',
      ),
      funFacts: ['Los romanos la usaban para bañarse', 'Repela mosquitos'],
      uses: ['Aromaterapia', 'Cocina'], benefits: ['Reduce ansiedad'],
      lifespan: '10-15 años', toxicity: 'No tóxica',
      difficulty: 'Intermedio', popularity: 0.95,
    ),
    // ========== DIFÍCILES ==========
    PlantDetails(
      id: 'aloe',
      name: 'Sábila',
      scientificName: 'Aloe vera',
      family: 'Asphodelaceae',
      genus: 'Aloe',
      commonNames: ['Aloe vera'],
      origin: 'Península Arábiga',
      description: 'Planta suculenta con propiedades medicinales.',
      imageUrl: '',
      emoji: '🌿',
      characteristics: PlantCharacteristics(
        height: '30-60 cm', spread: '30-50 cm', growthRate: 'Lenta',
        bloomTime: 'Invierno', flowerColor: 'Amarillo', leafColor: 'Verde grisáceo',
        fragrance: 'Suave herbácea', fruit: 'Cápsula',
      ),
      care: PlantCareInfo(
        waterNeeds: 'Bajo', lightNeeds: 'Sol parcial', soilType: 'Arenoso',
        soilPH: '6.0-8.0', temperature: '13-27°C', humidity: 'Baja',
        fertilizer: 'Primavera', pruning: 'Hojas externas', propagation: 'Hijuelos',
      ),
      funFacts: ['Usada por Cleopatra', 'Puede vivir 100 años'],
      uses: ['Medicinal', 'Cosmética'], benefits: ['Cicatrizante'],
      lifespan: '10-100 años', toxicity: 'No tóxica',
      difficulty: 'Difícil', popularity: 0.99,
    ),
    PlantDetails(
      id: 'christmas_cactus',
      name: 'Cactus de Navidad',
      scientificName: 'Schlumbergera truncata',
      family: 'Cactaceae',
      genus: 'Schlumbergera',
      commonNames: ['Santa Teresita'],
      origin: 'Brasil',
      description: 'Cactus epífito que florece en invierno.',
      imageUrl: '',
      emoji: '🌸',
      characteristics: PlantCharacteristics(
        height: '30-40 cm', spread: '30-50 cm', growthRate: 'Moderada',
        bloomTime: 'Invierno', flowerColor: 'Rosa/Rojo', leafColor: 'Verde oscuro',
        fragrance: 'Suave', fruit: 'Baya rosa',
      ),
      care: PlantCareInfo(
        waterNeeds: 'Moderado', lightNeeds: 'Luz indirecta', soilType: 'Bien drenado',
        soilPH: '6.0-7.0', temperature: '15-25°C', humidity: 'Media',
        fertilizer: 'Cada 15 días', pruning: 'No necesita', propagation: 'Esquejes',
      ),
      funFacts: ['Cactus sin espinas', 'Necesita oscuridad para florecer'],
      uses: ['Decoración navideña'], benefits: ['Florece en invierno'],
      lifespan: '20-30 años', toxicity: 'No tóxica',
      difficulty: 'Difícil', popularity: 0.92,
    ),
  ];

  static List<PlantDetails> getPopularPlants() {
    return plants;
  }

  static PlantDetails? getPlantById(String id) {
    try {
      return plants.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }
}