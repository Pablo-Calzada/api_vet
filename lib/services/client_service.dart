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

  // --- FUNCIÓN UNIFICADA PARA CREAR CLIENTE (Usando tu ApiService) ---
  static Future<bool> createClient(Map<String, dynamic> clientData) async {
    try {
      // Tu ApiService ya le inyecta el token y hace la magia, le pasamos el Map directo
      final response = await ApiService.instance.post('/clients', data: clientData);
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        throw Exception('Rechazado por el servidor');
      }
    } catch (e) {
      print('Error al crear cliente: $e');
      throw Exception(e.toString()); // Lanzamos el error para que la ventana emergente lo avise
    }
  }

  // Elimina un cliente de la base de datos
  static Future<bool> deleteClient(int id) async {
    try {
      final response = await ApiService.instance.delete('/clients/$id');
      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      } else {
        throw Exception('El servidor rechazó la eliminación');
      }
    } catch (e) {
      print('Error al eliminar cliente: $e');
      throw Exception(e.toString()); // Lanzamos el error para que la UI se entere
    }
  }

  // Obtiene las mascotas de un cliente específico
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
        print('Error al obtener mascotas: $e');
        return [];
    }
  }
}