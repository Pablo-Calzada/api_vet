import 'api_service.dart';
import '../models/ingredient.dart';

class IngredientService {
    static Future<List<Ingredient>> getIngredients() async {
        try {
            // Hacemos la petición Get a nuestro a endpoint de Laravel
            final response = await ApiService.instance.get('/ingredients');

            if (response.statusCode == 200) {
                // Extraemos la lista de datos del JSON
                List<dynamic> data = response.data['data'];

                print('DATOS CRUDOS DE LARAVEL: $data');

                // Mapeamos cada elemento JSON a nuestro modelo de Dart
                return data.map((json) => Ingredient.fromJson(json)).toList();
            }
            return [];
        } catch (e) {
            print('Error al obtener ingredientes: $e');
            return [];
        }
    }
}