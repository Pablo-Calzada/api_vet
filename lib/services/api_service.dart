import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
    static final Dio _dio = Dio(BaseOptions(
        baseUrl: 'http://127.0.0.1:8000/api/v1',
        headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
        },
    ));

    // Método para inicializar los interceptores de seguridad
    static void init() {
        _dio.interceptors.add(
            InterceptorsWrapper(
                onRequest: (options, handler) async {
                    // 1. Recuperamos las credenciales almacenadas
                    final prefs = await SharedPreferences.getInstance();
                    final token = prefs.getString('auth_token');
                    final clinicId = prefs.getString('current_clinic_id');

                    // 2. Inyectamos el Token
                    if (token != null) {
                        options.headers['Authorization'] = 'Bearer $token';
                    }

                    // 3. Inyectamos la cabecera Multi-clínica obligatoria
                    if (clinicId != null) {
                        options.headers['X-Clinic-ID'] = clinicId;
                    }

                    return handler.next(options);
                },
                onResponse: (response, handler) {
                    return handler.next(response);
                },
                onError: (DioException e, handler) async {
                    // Si el token expira (Error 401), lo borramos por seguridad
                    if (e.response?.statusCode == 401) {
                        final prefs = await SharedPreferences.getInstance();
                        await prefs.remove('auth_token');
                    }
                    return handler.next(e);
                },
            ),
        );
    }
    static Dio get instance => _dio;
}