class Ingredient {
  final int id;
  final String name;
  final String category;

  // 1. Macros (%)
  final double calories; // kcal
  final double protein;
  final double fat;
  final double moisture;
  final double ash;
  final double fiber;

  // 2. Aminoácidos Esenciales (mg)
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

  // 3. Minerales (mg)
  final double calcium;
  final double phosphorus;
  final double iron;
  final double zinc;
  final double potassium;
  final double sodium;
  final double magnesium;
  final double copper;

  // 4. Vitaminas (mg/mcg)
  final double vitA;
  final double vitD3;
  final double vitE;
  final double vitB3;
  final double vitB12;
  final double vitB6;
  final double vitB1;
  final double vitB2;
  final double vitB5;
  final double vitB9;
  final double choline;

  // 5. Ácidos Grasos (g/mg)
  final double omega6;
  final double omega3;
  final double polyFat;
  final double monoFat;
  final double satFat;

  Ingredient({
    required this.id,
    required this.name,
    required this.category,
    this.calories = 0.0,
    this.protein = 0.0,
    this.fat = 0.0,
    this.moisture = 0.0,
    this.ash = 0.0,
    this.fiber = 0.0,
    this.lysine = 0.0,
    this.leucine = 0.0,
    this.arginine = 0.0,
    this.valine = 0.0,
    this.threonine = 0.0,
    this.isoleucine = 0.0,
    this.phenylalanine = 0.0,
    this.methionine = 0.0,
    this.histidine = 0.0,
    this.tryptophan = 0.0,
    this.taurine = 0.0,
    this.calcium = 0.0,
    this.phosphorus = 0.0,
    this.iron = 0.0,
    this.zinc = 0.0,
    this.potassium = 0.0,
    this.sodium = 0.0,
    this.magnesium = 0.0,
    this.copper = 0.0,
    this.vitA = 0.0,
    this.vitD3 = 0.0,
    this.vitE = 0.0,
    this.vitB3 = 0.0,
    this.vitB12 = 0.0,
    this.vitB6 = 0.0,
    this.vitB1 = 0.0,
    this.vitB2 = 0.0,
    this.vitB5 = 0.0,
    this.vitB9 = 0.0,
    this.choline = 0.0,
    this.omega6 = 0.0,
    this.omega3 = 0.0,
    this.polyFat = 0.0,
    this.monoFat = 0.0,
    this.satFat = 0.0,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    // Función blindada: Si falla al leer el número, devuelve la REGLA DE ORO (0.0)
    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) {
        return double.tryParse(value.replaceAll(',', '.')) ?? 0.0;
      }
      return 0.0;
    }

    return Ingredient(
      id: json['id'] ?? 0,
      name: json['name'] ?? json['nombre'] ?? 'Ingrediente Desconocido',
      category: json['category'] ?? json['categoria'] ?? 'Sin Categoría',
      
      // Macros
      calories: parseDouble(json['calories'] ?? json['calorias']),
      protein: parseDouble(json['protein'] ?? json['proteina']),
      fat: parseDouble(json['fat'] ?? json['grasa']),
      moisture: parseDouble(json['moisture'] ?? json['humedad']),
      ash: parseDouble(json['ash'] ?? json['cenizas']),
      fiber: parseDouble(json['fiber'] ?? json['fibra']),

      // Aminoácidos
      lysine: parseDouble(json['lysine'] ?? json['lisina']),
      leucine: parseDouble(json['leucine'] ?? json['leucina']),
      arginine: parseDouble(json['arginine'] ?? json['arginina']),
      valine: parseDouble(json['valine'] ?? json['valina']),
      threonine: parseDouble(json['threonine'] ?? json['treonina']),
      isoleucine: parseDouble(json['isoleucine'] ?? json['isoleucina']),
      phenylalanine: parseDouble(json['phenylalanine'] ?? json['fenilalanina']),
      methionine: parseDouble(json['methionine'] ?? json['metionina']),
      histidine: parseDouble(json['histidine'] ?? json['histidina']),
      tryptophan: parseDouble(json['tryptophan'] ?? json['triptofano']),
      taurine: parseDouble(json['taurine'] ?? json['taurina']),

      // Minerales
      calcium: parseDouble(json['calcium'] ?? json['calcio']),
      phosphorus: parseDouble(json['phosphorus'] ?? json['fosforo']),
      iron: parseDouble(json['iron'] ?? json['hierro']),
      zinc: parseDouble(json['zinc']),
      potassium: parseDouble(json['potassium'] ?? json['potasio']),
      sodium: parseDouble(json['sodium'] ?? json['sodio']),
      magnesium: parseDouble(json['magnesium'] ?? json['magnesio']),
      copper: parseDouble(json['copper'] ?? json['cobre']),

      // Vitaminas
      vitA: parseDouble(json['vitA'] ?? json['vitamina_a']),
      vitD3: parseDouble(json['vitD3'] ?? json['vitamina_d3']),
      vitE: parseDouble(json['vitE'] ?? json['vitamina_e']),
      vitB3: parseDouble(json['vitB3'] ?? json['niacina']),
      vitB12: parseDouble(json['vitB12'] ?? json['vitamina_b12']),
      vitB6: parseDouble(json['vitB6'] ?? json['vitamina_b6']),
      vitB1: parseDouble(json['vitB1'] ?? json['tiamina']),
      vitB2: parseDouble(json['vitB2'] ?? json['riboflavina']),
      vitB5: parseDouble(json['vitB5'] ?? json['acido_pantotenico']),
      vitB9: parseDouble(json['vitB9'] ?? json['folato']),
      choline: parseDouble(json['choline'] ?? json['colina']),

      // Ácidos Grasos
      omega6: parseDouble(json['omega6']),
      omega3: parseDouble(json['omega3']),
      polyFat: parseDouble(json['polyFat'] ?? json['poliinsaturadas']),
      monoFat: parseDouble(json['monoFat'] ?? json['monoinsaturadas']),
      satFat: parseDouble(json['satFat'] ?? json['saturadas']),
    );
  }
}