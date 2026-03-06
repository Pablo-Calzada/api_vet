import 'dart:convert';

class Ingredient {
  final int id;
  final String name;

  // Bloque 1: Macros (%)
  final double calories;
  final double crudeProtein;
  final double crudeFat;
  final double moisture;
  final double ash;
  final double fiber;

  // Bloque 2: Essential Amino Acids (mg)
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

  // Bloque 3: Minerals (mg)
  final double calcium;
  final double phosphorus;
  final double iron;
  final double zinc;
  final double potassium;
  final double sodium;
  final double magnesium;
  final double copper;

  // Bloque 4: Vitamins (mg/mcg)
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

  // Bloque 5: Fatty Acids (g/mg)
  final double omega6;
  final double omega3;
  final double polyFat;
  final double monoFat;
  final double satFat;

  Ingredient({
    required this.id,
    required this.name,
    required this.calories,
    required this.crudeProtein,
    required this.crudeFat,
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
    required this.vitA,
    required this.vitD3,
    required this.vitE,
    required this.vitB3,
    required this.vitB12,
    required this.vitB6,
    required this.vitB1,
    required this.vitB2,
    required this.vitB5,
    required this.vitB9,
    required this.choline,
    required this.omega6,
    required this.omega3,
    required this.polyFat,
    required this.monoFat,
    required this.satFat,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    // 1. Función ultra-segura para los números
    double parse(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    // 2. Función ultra-segura para extraer los bloques desde Laravel
    Map<String, dynamic> getBlock(dynamic blockData) {
      if (blockData == null) return {};
      if (blockData is Map<String, dynamic>) return blockData;
      if (blockData is String) {
        try {
          return jsonDecode(blockData);
        } catch (_) {
          return {};
        }
      }
      return {};
    }

    // Extraemos los bloques tal cual los manda tu terminal
    final macros = getBlock(json['macros']);
    final aminos = getBlock(json['amino_acids']);
    final minerals = getBlock(json['minerals']);
    final vitamins = getBlock(json['vitamins']);
    final fatty = getBlock(json['fatty_acids']);

    return Ingredient(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Desconocido',
      // Macros
      calories: parse(macros['kcal']),
      crudeProtein: parse(macros['protein']),
      crudeFat: parse(macros['fat']),
      moisture: parse(macros['moisture']),
      ash: parse(macros['ash']),
      fiber: parse(macros['fiber']),
      // Aminoácidos
      lysine: parse(aminos['lysine']),
      leucine: parse(aminos['leucine']),
      arginine: parse(aminos['arginine']),
      valine: parse(aminos['valine']),
      threonine: parse(aminos['threonine']),
      isoleucine: parse(aminos['isoleucine']),
      phenylalanine: parse(aminos['phenylalanine']),
      methionine: parse(aminos['methionine']),
      histidine: parse(aminos['histidine']),
      tryptophan: parse(aminos['tryptophan']),
      taurine: parse(aminos['taurine']),
      // Minerales
      calcium: parse(minerals['calcium']),
      phosphorus: parse(minerals['phosphorus']),
      iron: parse(minerals['iron']),
      zinc: parse(minerals['zinc']),
      potassium: parse(minerals['potassium']),
      sodium: parse(minerals['sodium']),
      magnesium: parse(minerals['magnesium']),
      copper: parse(minerals['copper']),
      // Vitaminas
      vitA: parse(vitamins['vitA']),
      vitD3: parse(vitamins['d3']),
      vitE: parse(vitamins['vitE']),
      vitB3: parse(vitamins['b3']),
      vitB12: parse(vitamins['b12']),
      vitB6: parse(vitamins['b6']),
      vitB1: parse(vitamins['b1']),
      vitB2: parse(vitamins['b2']),
      vitB5: parse(vitamins['b5']),
      vitB9: parse(vitamins['b9']),
      choline: parse(vitamins['choline']),
      // Ácidos Grasos
      omega6: parse(fatty['omega6']),
      omega3: parse(fatty['omega3']),
      polyFat: parse(fatty['poly']),
      monoFat: parse(fatty['mono']),
      satFat: parse(fatty['sat']),
    );
  }
}
