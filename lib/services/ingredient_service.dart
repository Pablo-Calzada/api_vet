import 'api_service.dart';
import '../models/ingredient.dart';

class IngredientService {
  
  // Función 1: Pide la lista de ingredientes (con el micrófono oculto)
  static Future<List<Ingredient>> getIngredients() async {
    try {
      final response = await ApiService.instance.get('/ingredients');
      
      if (response.statusCode == 200) {
        // Por si Laravel lo manda directamente como lista o dentro de 'data'
        List<dynamic> data = response.data['data'] ?? response.data;
        
        // 🚨 AQUÍ ESTÁ EL MICRÓFONO: Imprimiremos el primer ingrediente en la terminal
        if (data.isNotEmpty) {
          print('=============================================');
          print('MIRA AQUÍ, ESTO MANDA LARAVEL:');
          print(data[0]);
          print('=============================================');
        }

        return data.map((json) => Ingredient.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error al obtener ingredientes: $e');
      return [];
    }
  }

  // Función 2: Envía un ingrediente completo a Laravel
  static Future<bool> createIngredient(Map<String, dynamic> ingredientData) async {
    try {
      final response = await ApiService.instance.post('/ingredients', data: ingredientData);
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('Error al crear ingrediente: $e');
      return false;
    }
  }
}