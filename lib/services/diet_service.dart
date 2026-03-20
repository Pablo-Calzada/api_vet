import 'package:dio/dio.dart';
import 'api_service.dart';

class DietService {
    static Future<bool> saveDiet(Map<String, dynamic> dietData) async {
        try {
            final response = await ApiService.instance.post('/diets', data: dietData);
            return response.statusCode == 200 || response.statusCode == 201;
        } catch (e) {
            if (e is DioException && e.response != null) {
               throw Exception('Error de Laravel: ${e.response?.data}'); 
            }
            throw Exception('Error al guardar la dieta; $e');
        }
    }

    // Función para leer las dietas de un perro concreto
    static Future<List<dynamic>> getDietsByPet(int petId) async {
        try {
            final response = await ApiService.instance.get('/diets?pet_id=$petId');
            if (response.statusCode == 200) {
                return response.data['data'] ?? [];
            }
            return [];
        } catch (e) {
            print('Error al obtener dietas: $e');
            return [];
        }
    }
}