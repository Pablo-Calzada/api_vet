import 'api_service.dart';
import '../models/pet.dart';

class PetService {
    static Future<List<Pet>> getPets() async {
        try {
            final response = await ApiService.instance.get('/pets');

            if (response.statusCode == 200) {
                List<dynamic> data = response.data['data'] ?? response.data;
                return data.map((json) => Pet.fromJson(json)).toList();
            }
            return [];
        } catch (e) {
            print('Error al obtener pacientes: $e');
            return [];
        }
    }
}