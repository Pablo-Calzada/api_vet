import 'package:dio/dio.dart';
import 'api_service.dart';
import '../models/ingredient.dart';

class IngredientService {
  // Pide la lista de ingredientes
  static Future<List<Ingredient>> getIngredients() async {
    try {
      final response = await ApiService.instance.get('/ingredients');
      if (response.statusCode == 200) {
        List<dynamic> data = response.data['data'] ?? [];
        return data.map((json) => Ingredient.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error al obtener ingredientes: $e');
      return [];
    }
  }

  // Crea un nuevo ingrediente
  static Future<bool> createIngredient(Map<String, dynamic> ingredientData) async {
    try {
      final response = await ApiService.instance.post('/ingredients', data: ingredientData);
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      if (e is DioException && e.response != null) {
        throw Exception('Error de Laravel: ${e.response?.data}');
      }
      throw Exception('Error al crear ingrediente: $e');
    }
  }

  // Actualiza un ingrediente existente
  static Future<bool> updateIngredient(int id, Map<String, dynamic> ingredientData) async {
    try {
      final response = await ApiService.instance.put('/ingredients/$id', data: ingredientData);
      return response.statusCode == 200;
    } catch (e) {
      if (e is DioException && e.response != null) {
        throw Exception('Error de Laravel: ${e.response?.data}');
      }
      throw Exception('Error al actualizar ingrediente: $e');
    }
  }

  // Elimina un ingrediente de la base de datos
  static Future<bool> deleteIngredient(int id) async {
    try {
      final response = await ApiService.instance.delete('/ingredients/$id');
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      print('Error al eliminar ingrediente: $e');
      return false;
    }
  }
}