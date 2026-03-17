class Ingredient {
  final int id;
  final String name;
  final String category; 

  // ==========================================
  // 1. MACROS (%) y Energía
  // ==========================================
  final double calories;
  final double protein;
  final double fat;
  final double moisture;
  final double ash;
  final double fiber;

  // ==========================================
  // 2. AMINOÁCIDOS ESENCIALES (mg)
  // ==========================================
  final double lysine;
  final double leucine;
  final double arginine;
  final double valine;
  final double threonine;
  final double isoleucine;
  final double phenylalanine;
  final double methionine;
  final double histidine;
  final double tryptophan;
  final double taurine;

  // ==========================================
  // 3. MINERALES (mg)
  // ==========================================
  final double calcium;
  final double phosphorus;
  final double iron;
  final double zinc;
  final double potassium;
  final double sodium;
  final double magnesium;
  final double copper;

  // ==========================================
  // 4. VITAMINAS (mg/mcg)
  // ==========================================
  final double vitaminA;
  final double vitaminD3;
  final double vitaminE;
  final double vitaminB3; 
  final double vitaminB12;
  final double vitaminB6;
  final double vitaminB1; 
  final double vitaminB2; 
  final double vitaminB5; 
  final double vitaminB9; 
  final double choline;

  // ==========================================
  // 5. ÁCIDOS GRASOS (g/mg)
  // ==========================================
  final double omega6; 
  final double omega3; 
  final double polyunsaturatedFats;
  final double monounsaturatedFats;
  final double saturatedFats;

  Ingredient({
    required this.id,
    required this.name,
    required this.category,
    required this.calories,
    required this.protein,
    required this.fat,
    required this.moisture,
    required this.ash,
    required this.fiber,
    required this.lysine,
    required this.leucine,
    required this.arginine,
    required this.valine,
    required this.threonine,
    required this.isoleucine,
    required this.phenylalanine,
    required this.methionine,
    required this.histidine,
    required this.tryptophan,
    required this.taurine,
    required this.calcium,
    required this.phosphorus,
    required this.iron,
    required this.zinc,
    required this.potassium,
    required this.sodium,
    required this.magnesium,
    required this.copper,
    required this.vitaminA,
    required this.vitaminD3,
    required this.vitaminE,
    required this.vitaminB3,
    required this.vitaminB12,
    required this.vitaminB6,
    required this.vitaminB1,
    required this.vitaminB2,
    required this.vitaminB5,
    required this.vitaminB9,
    required this.choline,
    required this.omega6,
    required this.omega3,
    required this.polyunsaturatedFats,
    required this.monounsaturatedFats,
    required this.saturatedFats,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    // Función auxiliar de seguridad
    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is int) return value.toDouble();
      if (value is double) return value;
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    return Ingredient(
      // AHORA SÍ: Traducimos del español de Laravel a las variables de Flutter
      id: json['id'] ?? json['id_alimento'] ?? 0,
      name: json['nombre'] ?? 'Ingrediente Desconocido',
      category: json['tipo_de_alimento'] ?? 'General',
      
      // Macros
      calories: parseDouble(json['calorias']),
      protein: parseDouble(json['proteina_bruta']),
      fat: parseDouble(json['grasa_bruta']),
      moisture: parseDouble(json['humedad']),
      ash: parseDouble(json['cenizas']),
      fiber: parseDouble(json['fibra']),

      // Aminoácidos
      lysine: parseDouble(json['lisina']),
      leucine: parseDouble(json['leucina']),
      arginine: parseDouble(json['arginina']),
      valine: parseDouble(json['valina']),
      threonine: parseDouble(json['treonina']),
      isoleucine: parseDouble(json['isoleucina']),
      phenylalanine: parseDouble(json['fenilalanina']),
      methionine: parseDouble(json['metionina']),
      histidine: parseDouble(json['histidina']),
      tryptophan: parseDouble(json['triptofano']),
      taurine: parseDouble(json['taurina']),

      // Minerales
      calcium: parseDouble(json['calcio']),
      phosphorus: parseDouble(json['fosforo']),
      iron: parseDouble(json['hierro']),
      zinc: parseDouble(json['zinc']),
      potassium: parseDouble(json['potasio']),
      sodium: parseDouble(json['sodio']),
      magnesium: parseDouble(json['magnesio']),
      copper: parseDouble(json['cobre']),

      // Vitaminas
      vitaminA: parseDouble(json['vitamina_a']),
      vitaminD3: parseDouble(json['vitamina_d3']),
      vitaminE: parseDouble(json['vitamina_e']),
      vitaminB3: parseDouble(json['vitamina_b3']),
      vitaminB12: parseDouble(json['vitamina_b12']),
      vitaminB6: parseDouble(json['vitamina_b6']),
      vitaminB1: parseDouble(json['vitamina_b1']),
      vitaminB2: parseDouble(json['vitamina_b2']),
      vitaminB5: parseDouble(json['vitamina_b5']),
      vitaminB9: parseDouble(json['vitamina_b9']),
      choline: parseDouble(json['colina']),

      // Ácidos Grasos
      omega6: parseDouble(json['omega_6']),
      omega3: parseDouble(json['omega_3']),
      polyunsaturatedFats: parseDouble(json['grasas_poliinsaturadas']),
      monounsaturatedFats: parseDouble(json['grasas_monoinsaturadas']),
      saturatedFats: parseDouble(json['grasas_saturadas']),
    );
  }
}