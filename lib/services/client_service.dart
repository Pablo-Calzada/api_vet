import 'api_service.dart';
import '../models/client.dart';

class ClientService {
  // Pide la lista de clientes
  static Future<List<Client>> getClients() async {
    try {
      final response = await ApiService.instance.get('/clients');
      if (response.statusCode == 200) {
        List<dynamic> data = response.data['data'] ?? [];
        return data.map((json) => Client.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error al obtener clientes: $e');
      return [];
    }
  }

  // Envía un cliente nuevo
  static Future<bool> createClient(String name, String email, String phone) async {
    try {
      final response = await ApiService.instance.post('/clients', data: {
        'name': name,
        'email': email,
        'phone': phone,
      });
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('Error al crear cliente: $e');
      return false;
    }
  }

  // Elimina un cliente de la base de datos
  static Future<bool> deleteClient(int id) async {
    try {
      final response = await ApiService.instance.delete('/clients/$id');
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      print('Error al eliminar cliente: $e');
      return false;
    }
  }

  static Future<List<dynamic>> getClientPets(int clientId) async {
    try {
        final response = await ApiService.instance.get('/pets', queryParameters: {
            'client_id': clientId
        });

        if (response.statusCode == 200) {
            return response.data['data'] ?? [];
        }
        return [];
    } catch (e) {
        print('Erro al obtener mascotas: $e');
        return [];
    }
  }
}