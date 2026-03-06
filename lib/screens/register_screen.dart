import 'package:flutter/material.dart';
import '../services/auth_service.dart';

// Mantenemos los colores corporativos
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
  bool _isLoading = false;
  String _errorMessage = '';

  void _handleRegister() async {
    // Validaciones básicas antes de enviar a internet
    if (_nameController.text.isEmpty || _emailController.text.isEmpty || _passwordController.text.isEmpty) {
      setState(() => _errorMessage = 'Por favor, rellena todos los campos.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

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
      // Mostramos un mensaje de éxito y volvemos al Login
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cuenta creada con éxito. Ya puedes iniciar sesión.', style: TextStyle(color: nutricioneBlack)),
          backgroundColor: nutricioneGold,
        ),
      );
      Navigator.pop(context); // Esto cierra la pantalla de registro y vuelve atrás
    } else {
      setState(() {
        _errorMessage = 'Error al crear la cuenta. Es posible que el correo ya exista.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: nutricioneBlack,
      appBar: AppBar(
        backgroundColor: nutricioneBlack,
        iconTheme: const IconThemeData(color: nutricioneGold),
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Container(
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: const Color(0xFF2D2D2D),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: nutricioneGold.withOpacity(0.2), width: 1),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.person_add_alt_1, size: 50, color: nutricioneGold),
                const SizedBox(height: 16),
                const Text(
                  'CREAR CUENTA',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: nutricioneWhite),
                ),
                const SizedBox(height: 32),
                if (_errorMessage.isNotEmpty) ...[
                  Text(_errorMessage, style: const TextStyle(color: Colors.redAccent), textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                ],
                // Input de Nombre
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
                // Input de Correo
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
                // Input de Contraseña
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
                const SizedBox(height: 24),
                // Botón de Registro
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleRegister,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: nutricioneGold,
                      foregroundColor: nutricioneBlack,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: _isLoading 
                        ? const CircularProgressIndicator(color: nutricioneBlack)
                        : const Text('REGISTRARSE', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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