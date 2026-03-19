import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

// Colores de NUTRICIONE 
const Color nutricioneBlack = Color(0xFF1A1A1A); 
const Color nutricioneGold = Color(0xFFD4AF37);  
const Color nutricioneWhite = Colors.white;

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordConfirmController = TextEditingController();
  
  bool _isLoading = false;
  String _errorMessage = '';

  void _handleRegister() async {
    // Validación básica de contraseñas
    if (_passwordController.text != _passwordConfirmController.text) {
      setState(() {
        _errorMessage = 'Las contraseñas no coinciden.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    // Llamada a tu servicio de registro en Laravel
    final success = await AuthService.register(
      _nameController.text.trim(),
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );

    setState(() {
      _isLoading = false;
    });

    if (success) {
      if (!mounted) return;
      // Si el registro es un éxito, volvemos al Login para que entre
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    } else {
      setState(() {
        _errorMessage = 'Error al registrar. Verifica los datos o si el correo ya existe.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: nutricioneBlack, 
      body: Center( // 1. CENTRAMOS EN PANTALLA
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            // 🚨 EL TOPE WEB: Máximo 450px de ancho igual que el Login
            constraints: const BoxConstraints(maxWidth: 450),
            padding: const EdgeInsets.all(32.0),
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
                const Icon(Icons.person_add_alt_1, size: 60, color: nutricioneGold),
                const SizedBox(height: 16),
                const Text(
                  'CREAR CUENTA',
                  style: TextStyle(
                    fontSize: 24, 
                    fontWeight: FontWeight.bold, 
                    letterSpacing: 1.2,
                    color: nutricioneWhite 
                  ),
                ),
                const SizedBox(height: 32),
                
                if (_errorMessage.isNotEmpty) ...[
                  Text(_errorMessage, style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                ],

                // Campo: Nombre
                TextField(
                  controller: _nameController,
                  style: const TextStyle(color: nutricioneWhite), 
                  decoration: const InputDecoration(
                    labelText: 'Nombre completo',
                    labelStyle: TextStyle(color: nutricioneWhite), 
                    enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: nutricioneWhite)),
                    focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: nutricioneGold)),
                    prefixIcon: Icon(Icons.person_outline, color: nutricioneGold),
                  ),
                ),
                const SizedBox(height: 16),

                // Campo: Email
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: nutricioneWhite), 
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico',
                    labelStyle: TextStyle(color: nutricioneWhite), 
                    enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: nutricioneWhite)),
                    focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: nutricioneGold)),
                    prefixIcon: Icon(Icons.email_outlined, color: nutricioneGold),
                  ),
                ),
                const SizedBox(height: 16),

                // Campo: Contraseña
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  style: const TextStyle(color: nutricioneWhite),
                  decoration: const InputDecoration(
                    labelText: 'Contraseña',
                    labelStyle: TextStyle(color: nutricioneWhite),
                    enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: nutricioneWhite)),
                    focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: nutricioneGold)),
                    prefixIcon: Icon(Icons.lock_outline, color: nutricioneGold),
                  ),
                ),
                const SizedBox(height: 16),

                // Campo: Confirmar Contraseña
                TextField(
                  controller: _passwordConfirmController,
                  obscureText: true,
                  style: const TextStyle(color: nutricioneWhite),
                  decoration: const InputDecoration(
                    labelText: 'Confirmar Contraseña',
                    labelStyle: TextStyle(color: nutricioneWhite),
                    enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: nutricioneWhite)),
                    focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: nutricioneGold)),
                    prefixIcon: Icon(Icons.lock_reset, color: nutricioneGold),
                  ),
                ),
                const SizedBox(height: 32),

                // Botón de Registro
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleRegister,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: nutricioneGold, 
                      foregroundColor: nutricioneBlack, 
                      elevation: 5,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: _isLoading 
                        ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: nutricioneBlack, strokeWidth: 2))
                        : const Text('REGISTRARSE', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 16),

                // Botón para volver al Login
                TextButton(
                    onPressed: () {
                        Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => const LoginScreen()),
                        );
                    },
                    child: const Text(
                        '¿Ya tienes cuenta? Inicia sesión aquí',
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