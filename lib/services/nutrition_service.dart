import 'api_service.dart';
import '../models/nutrition_plan.dart';
import 'package:dio/dio.dart';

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

  // Función para guardar el plan nutricional
  static Future<bool> savePlan(Map<String, dynamic> planData) async {
    try {
      final response = await ApiService.instance.post('/nutrition-plans', data: planData);
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      if (e is DioException && e.response != null) {
        throw Exception('Error de Laravel: ${e.response?.data}');
      }
      throw Exception('Error al guardar la dieta: $e');
    }
  }

  // Función para eliminar dieta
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