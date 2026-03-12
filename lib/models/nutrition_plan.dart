class NutritionPlan {
  final int id;
  final int petId;
  final String name;
  final String notes;
  final String date;
  final List<dynamic> items;

  NutritionPlan({
    required this.id,
    required this.petId,
    required this.name,
    required this.notes,
    required this.date,
    required this.items,
  });

  factory NutritionPlan.fromJson(Map<String, dynamic> json) {
    return NutritionPlan(
      id: json['id'] ?? 0,
      petId: json['pet_id'] ?? 0,
      name: json['name'] ?? 'Dieta sin nombre',
      notes: json['notes'] ?? '',
      date: json['created_at'] != null ? json['created_at'].toString().substring(0, 10) : 'Fecha desconocida',
      items: json['items'] ?? [],
    );
  }
}