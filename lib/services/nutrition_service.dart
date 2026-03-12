import 'api_service.dart';
import '../models/nutrition_plan.dart';

class NutritionService {
  static Future<List<NutritionPlan>> getPetPlans(int petId) async {
    try {
      final response = await ApiService.instance.get('/nutrition-plans');
      if (response.statusCode == 200) {
        List<dynamic> data = response.data['data'] ?? [];
        return data.map((json) => NutritionPlan.fromJson(json)).where((plan) => plan.petId == petId).toList();
      }
      return [];
    } catch (e) {
      print('Error al obtener dietas: $e');
      return [];
    }
  }

  // NUEVO: Función para eliminar dieta
  static Future<bool> deletePlan(int planId) async {
    try {
      final response = await ApiService.instance.delete('/nutrition-plans/$planId');
      return response.statusCode == 200;
    } catch (e) {
      print('Error al eliminar dieta: $e');
      return false;
    }
  }
}