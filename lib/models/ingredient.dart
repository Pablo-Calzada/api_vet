class Ingredient {
  final int id;
  final String name;
  
  // Macros
  final double calories;
  final double crudeProtein;
  final double crudeFat;
  final double moisture;
  final double ash;
  final double fiber;

  // Aminoácidos
  final double lysine; final double leucine; final double arginine;
  final double valine; final double threonine; final double isoleucine;
  final double phenylalanine; final double methionine; final double histidine;
  final double tryptophan; final double taurine;

  // Minerales
  final double calcium; final double phosphorus; final double iron;
  final double zinc; final double potassium; final double sodium;
  final double magnesium; final double copper;

  // Vitaminas
  final double vitA; final double vitD3; final double vitE;
  final double vitB3; final double vitB12; final double vitB6;
  final double vitB1; final double vitB2; final double vitB5;
  final double vitB9; final double choline;

  // Ácidos Grasos
  final double omega6; final double omega3;
  final double polyFat; final double monoFat; final double satFat;

  Ingredient({
    required this.id, required this.name,
    required this.calories, required this.crudeProtein, required this.crudeFat,
    required this.moisture, required this.ash, required this.fiber,
    required this.lysine, required this.leucine, required this.arginine,
    required this.valine, required this.threonine, required this.isoleucine,
    required this.phenylalanine, required this.methionine, required this.histidine,
    required this.tryptophan, required this.taurine,
    required this.calcium, required this.phosphorus, required this.iron,
    required this.zinc, required this.potassium, required this.sodium,
    required this.magnesium, required this.copper,
    required this.vitA, required this.vitD3, required this.vitE,
    required this.vitB3, required this.vitB12, required this.vitB6,
    required this.vitB1, required this.vitB2, required this.vitB5,
    required this.vitB9, required this.choline,
    required this.omega6, required this.omega3,
    required this.polyFat, required this.monoFat, required this.satFat,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    double p(dynamic v) {
      if (v == null) return 0.0;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString().replaceAll(',', '.')) ?? 0.0;
    }

    return Ingredient(
      id: p(json['id'] ?? json['id_alimento']).toInt(),
      name: json['nombre']?.toString() ?? 'Sin nombre',
      
      // Macros
      calories: p(json['calorias']),
      crudeProtein: p(json['proteina_bruta']),
      crudeFat: p(json['grasa_bruta']),
      moisture: p(json['humedad']),
      ash: p(json['cenizas']),
      fiber: p(json['fibra']),

      // Aminoácidos
      lysine: p(json['lisina']),
      leucine: p(json['leucina']),
      arginine: p(json['arginina']),
      valine: p(json['valina']),
      threonine: p(json['treonina']),
      isoleucine: p(json['isoleucina']),
      phenylalanine: p(json['fenilalanina']),
      methionine: p(json['metionina']),
      histidine: p(json['histidina']),
      tryptophan: p(json['triptofano']),
      taurine: p(json['taurina']),

      // Minerales
      calcium: p(json['calcio']),
      phosphorus: p(json['fosforo']),
      iron: p(json['hierro']),
      zinc: p(json['zinc']),
      potassium: p(json['potasio']),
      sodium: p(json['sodio']),
      magnesium: p(json['magnesio']),
      copper: p(json['cobre']),

      // Vitaminas (Mapeo corregido según tu última captura)
      vitA: p(json['vitamina_a']),
      vitD3: p(json['vitamina_d3']),
      vitE: p(json['vitamina_e']),
      vitB3: p(json['vitamina_b3']),
      vitB12: p(json['vitamina_b12']),
      vitB6: p(json['vitamina_b6']),
      vitB1: p(json['vitamina_b1']),
      vitB2: p(json['vitamina_b2']),
      vitB5: p(json['vitamina_b5']),
      vitB9: p(json['vitamina_b9']),
      choline: p(json['colina']),

      // Ácidos Grasos (Mapeo corregido según tu última captura)
      omega6: p(json['omega_6']),
      omega3: p(json['omega_3']),
      polyFat: p(json['grasas_poliinsaturadas']),
      monoFat: p(json['grasas_monoinsaturadas']),
      satFat: p(json['grasas_saturadas']),
    );
  }
}