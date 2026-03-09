import 'package:flutter/material.dart';
import '../models/ingredient.dart';
import '../services/ingredient_service.dart';
import '../theme/app_theme.dart';
import 'ingredient_detail_screen.dart';

class IngredientsScreen extends StatefulWidget {
  const IngredientsScreen({super.key});

  @override
  State<IngredientsScreen> createState() => _IngredientsScreenState();
}

class _IngredientsScreenState extends State<IngredientsScreen> {
  late Future<List<Ingredient>> _ingredientsFuture;

  @override
  void initState() {
    super.initState();
    // Cargamos los ingredientes al abrir esta pantalla
    _ingredientsFuture = IngredientService.getIngredients();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.black,
      appBar: AppBar(
        title: const Text('Matriz de Ingredientes', style: TextStyle(color: AppTheme.black, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.gold,
        iconTheme: const IconThemeData(color: AppTheme.black),
      ),
      body: FutureBuilder<List<Ingredient>>(
        future: _ingredientsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.gold));
          } else if (snapshot.hasError) {
            return const Center(child: Text('Error de conexión', style: TextStyle(color: Colors.red)));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay ingredientes.', style: TextStyle(color: AppTheme.white)));
          }

          final ingredients = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
                        children: [
                          _buildMacroRow('Proteína Bruta', '${ing.crudeProtein}%'),
                          _buildMacroRow('Grasa Bruta', '${ing.crudeFat}%'),
                          _buildMacroRow('Humedad', '${ing.moisture}%'),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.gold,
                                foregroundColor: AppTheme.black,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                              ),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => IngredientDetailScreen(ingredient: ing)),
                                );
                              },
                              child: const Text('VER PERFIL COMPLETO', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ),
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