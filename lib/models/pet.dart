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
        return Pet (
            id: json['id'] ?? 0,
            name: json['name'] ?? 'Desconocido',
            species: json['species'] ?? 'canine',
            breed: json['breed'] ?? 'Sin raza',
            weight: (json['weight'] ?? 0.0).toDouble(),
        );
    }
}