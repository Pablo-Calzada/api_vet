import 'api_service.dart';
import '../models/pet.dart';

class PetService {
  // 1. Obtener la lista de pacientes (Mantenemos tu código original)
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

  // 2. Crear un nuevo paciente (¡AHORA ASIGNADO A SU DUEÑO REAL!)
  static Future<bool> createPet({
    required int clientId,
    required String name,
    required String species,
    required String breed,
    required double weight, 
  }) async {
    try {
      final response = await ApiService.instance.post(
        '/pets',
        data: {
          'client_id': clientId, 
          'name': name,
          'species': species,
          'breed': breed,
          'weight': weight,
          'birth_date': '2023-01-01',
        },
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('Error al crear paciente: $e');
      return false;
    }
  }
}