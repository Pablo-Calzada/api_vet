import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';
import 'register_screen.dart';
import 'dashboard_screen.dart';

// Colores de NUTRICIONE
const Color nutricioneBlack = Color(0xFF1A1A1A); 
const Color nutricioneGold = Color(0xFFD4AF37);  
const Color nutricioneWhite = Colors.white;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController(); 
  bool _isLoading = false;
  String _errorMessage = '';

  void _handleLogin() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    final success = await AuthService.login(
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );

    setState(() {
      _isLoading = false;
    });

    if (success) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => DashboardScreen()),
      );
    } else {
      setState(() {
        _errorMessage = 'Credenciales incorrectas o error de conexión.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: nutricioneBlack, 
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            // 🚨 AQUÍ ESTÁ LA MAGIA WEB: Tope máximo de 450px de ancho
            constraints: const BoxConstraints(maxWidth: 450),
            padding: const EdgeInsets.all(32.0), // Un poco más de aire (de 24 a 32)
            decoration: BoxDecoration(
              color: const Color(0xFF2D2D2D), 
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: nutricioneGold.withOpacity(0.2), width: 1), 
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3), 
                  blurRadius: 15, 
                  offset: const Offset(0, 8)
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.local_hospital, size: 60, color: nutricioneGold),
                const SizedBox(height: 16),
                const Text(
                  'BIOSCAN PRO',
                  style: TextStyle(
                    fontSize: 24, 
                    fontWeight: FontWeight.bold, 
                    letterSpacing: 1.2,
                    color: nutricioneWhite 
                  ),
                ),
                const SizedBox(height: 32),
                if (_errorMessage.isNotEmpty) ...[
                  Text(_errorMessage, style: const TextStyle(color: Colors.redAccent)),
                  const SizedBox(height: 16),
                ],
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: nutricioneWhite), 
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico',
                    labelStyle: TextStyle(color: nutricioneWhite), 
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: nutricioneWhite), 
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: nutricioneGold), 
                    ),
                    prefixIcon: Icon(Icons.email_outlined, color: nutricioneGold),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  style: const TextStyle(color: nutricioneWhite),
                  decoration: const InputDecoration(
                    labelText: 'Contraseña',
                    labelStyle: TextStyle(color: nutricioneWhite),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: nutricioneWhite),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: nutricioneGold),
                    ),
                    prefixIcon: Icon(Icons.lock_outline, color: nutricioneGold),
                  ),
                ),
                const SizedBox(height: 32), // Un pelín más de espacio antes del botón
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: nutricioneGold, 
                      foregroundColor: nutricioneBlack, 
                      elevation: 5,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: _isLoading 
                        ? const SizedBox(
                            width: 24, 
                            height: 24, 
                            child: CircularProgressIndicator(color: nutricioneBlack, strokeWidth: 2)
                          )
                        : const Text('INICIAR SESIÓN', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 16),

                TextButton(
                    onPressed: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const RegisterScreen()),
                        );
                    },
                    child: const Text(
                        '¿No tienes cuenta? Regístrate aquí',
                        style: TextStyle(
                            color: nutricioneGold,
                            decoration: TextDecoration.underline,
                            decorationColor: nutricioneGold,
                        ),
                    ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}