import 'api_service.dart';
import '../models/ingredient.dart';

class IngredientService {
  static Future<List<Ingredient>> getIngredients() async {
    try {
      print('==================================================');
      print('🚀 LLAMANDO A LA BASE DE DATOS (/ingredients)...');
      
      final response = await ApiService.instance.get('/ingredients');
      
      print('✅ RESPUESTA DEL SERVIDOR: STATUS ${response.statusCode}');
      
      if (response.statusCode == 200) {
        List<dynamic> data = response.data['data'] ?? response.data;
        print('📦 ALIMENTOS ENCONTRADOS EN LA BBDD: ${data.length}');
        
        List<Ingredient> ingredients = [];
        
        for (var json in data) {
          try {
            ingredients.add(Ingredient.fromJson(json));
          } catch (e) {
            print('❌ ERROR LEYENDO UN INGREDIENTE: $e'); 
          }
        }
        print('==================================================');
        return ingredients;
      }
      return [];
    } catch (e) {
      print('==================================================');
      print('🚨 ERROR CRÍTICO DE RED (¿Está el servidor encendido y accesible?)');
      print(e.toString());
      print('==================================================');
      return [];
    }
  }
}