import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';

class AuthService {
    // Llama a nuestro endpoint POST /auth/login
    static Future<bool> login(String email, String password) async {
        try {
            final response = await ApiService.instance.post(
                '/auth/login',
                data: {
                    'email': email,
                    'password': password,
                },
            );

            if (response.statusCode == 200) {
                // La API devuelve: status, data (con user y token), message
                final data = response.data['data'];
                final token = data['token'];
                final user = data['user'];

                final prefs = await SharedPreferences.getInstance();

                // 1. Guardamos el Token 
                await prefs.setString('auth_token', token);

                // 2. Guardamos la clínica por defecto
                if (user['clinics'] != null && user['clinics'].isNotEmpty) {
                    await prefs.setString('current_clinic_id', user['clinics'][0]['id'].toString());
                }

                return true;
            }
            return false;
        } catch (e) {
            print('Error en el login: $e');
            return false;
        }
    }

    static Future<bool> register(String name, String email, String password) async {
        try {
            final response = await ApiService.instance.post(
                '/auth/register',
                data: {
                    'name': name,
                    'email': email,
                    'password': password,
                    'password_confirmation': password,
                },
            );

            if (response.statusCode == 200 || response.statusCode == 201) {
                return true;
            }
            return false;
        } catch (e) {
            print('Error en el registro: $e');
            return false;
        }
    } 
    static Future<void> logout() async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('auth_token');
        await prefs.remove('current_clinic_id');
    }
}