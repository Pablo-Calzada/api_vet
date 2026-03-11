class Pet {
    final int id;
    final String name;
    final String species;
    final String breed;
    final double weight;

    Pet({
        required this.id,
        required this.name,
        required this.species,
        required this.breed,
        required this.weight,
    });

    factory Pet.fromJson(Map<String, dynamic> json) {
        double p(dynamic v) {
            if (v == null) return 0.0;
            if (v is num) return v.toDouble();
            return double.tryParse(v.toString().replaceAll(',', '.')) ?? 0.0;
        }

        return Pet(
            id: json['id'] ?? 0,
            name: json['name']?.toString() ?? 'Desconocido',
            species: json['species']?.toString() ?? 'canine',
            breed: json['breed']?.toString() ?? 'Sin raza',
            weight: p(json['weight']),
        );
    }
}