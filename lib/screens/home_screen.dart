import 'package:flutter/material.dart';
import '../models/ingredient.dart';
import '../services/ingredient_service.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Ingredient>> _ingredientsFuture;

  @override
  void initState() {
    super.initState();
    // Nada más cargar la pantalla, mandamos a buscar los ingredientes
    _ingredientsFuture = IngredientService.getIngredients();
  }

  // Función para cerrar sesión y volver al login
  void _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.black,
      appBar: AppBar(
        title: const Text('Base de Datos', style: TextStyle(color: AppTheme.black, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.gold,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: AppTheme.black),
            onPressed: _logout,
          ),
        ],
      ),
      body: FutureBuilder<List<Ingredient>>(
        future: _ingredientsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.gold));
          } else if (snapshot.hasError) {
            return const Center(child: Text('Error de conexión', style: TextStyle(color: Colors.red)));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay ingredientes en la base de datos.', style: TextStyle(color: AppTheme.white)));
          }

          final ingredients = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: ingredients.length,
            itemBuilder: (context, index) {
              final ing = ingredients[index];
              return Card(
                color: AppTheme.grey,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: AppTheme.gold.withOpacity(0.3), width: 1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ExpansionTile(
                  iconColor: AppTheme.gold,
                  collapsedIconColor: AppTheme.gold,
                  title: Text(ing.name, style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 18)),
                  subtitle: Text('${ing.calories} kcal / 100g', style: const TextStyle(color: AppTheme.white)),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildMacroRow('Proteína Bruta', '${ing.crudeProtein}%'),
                          _buildMacroRow('Grasa Bruta', '${ing.crudeFat}%'),
                          _buildMacroRow('Humedad', '${ing.moisture}%'),
                          _buildMacroRow('Calcio', '${ing.calcium} mg'),
                          _buildMacroRow('Fósforo', '${ing.phosphorus} mg'),
                          const SizedBox(height: 10),
                          const Text('* Valores por 100g. Datos rigurosos NUTRICIONE.', style: TextStyle(color: Colors.white54, fontSize: 12, fontStyle: FontStyle.italic)),
                        ],
                      ),
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  // Pequeño widget reutilizable para pintar filas de datos
  Widget _buildMacroRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.white)),
          Text(value, style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}