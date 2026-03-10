import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/ingredient.dart';
import 'ingredient_search_screen.dart'; 

// Pequeño modelo local para saber cuántos gramos hemos echado de cada ingrediente
class RecipeItem {
  final Ingredient ingredient;
  final double grams;

  RecipeItem({required this.ingredient, required this.grams});
}

class FormulatorScreen extends StatefulWidget {
  const FormulatorScreen({super.key});

  @override
  State<FormulatorScreen> createState() => _FormulatorScreenState();
}

class _FormulatorScreenState extends State<FormulatorScreen> {
  // Aquí guardaremos los ingredientes de nuestro "bol"
  final List<RecipeItem> _recipeItems = [];

  // Cálculos matemáticos en tiempo real basados en los 100g de la base de datos
  double get _totalGrams => _recipeItems.fold(0, (sum, item) => sum + item.grams);
  double get _totalKcal => _recipeItems.fold(0, (sum, item) => sum + (item.ingredient.calories * item.grams / 100));
  double get _totalProtein => _recipeItems.fold(0, (sum, item) => sum + (item.ingredient.crudeProtein * item.grams / 100));
  double get _totalFat => _recipeItems.fold(0, (sum, item) => sum + (item.ingredient.crudeFat * item.grams / 100));

  void _openIngredientSearch() async {
    // 1. Abrimos el buscador y esperamos a que el usuario elija
    final selectedIngredient = await Navigator.push<Ingredient>(
      context,
      MaterialPageRoute(builder: (context) => const IngredientSearchScreen()),
    );

    // 2. Si eligió uno, le preguntamos los gramos
    if (selectedIngredient != null && mounted) {
      _showGramsDialog(selectedIngredient);
    }
  }

  void _showGramsDialog(Ingredient ingredient) {
    final TextEditingController gramsController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.grey,
        title: Text('Añadir ${ingredient.name}', style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold)),
        content: TextField(
          controller: gramsController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(color: AppTheme.white),
          decoration: const InputDecoration(
            labelText: 'Cantidad en gramos (g)',
            labelStyle: TextStyle(color: Colors.white54),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
            focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.gold)),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCELAR', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.gold, foregroundColor: AppTheme.black),
            onPressed: () {
              final grams = double.tryParse(gramsController.text.replaceAll(',', '.')) ?? 0.0;
              if (grams > 0) {
                setState(() {
                  _recipeItems.add(RecipeItem(ingredient: ingredient, grams: grams));
                });
                Navigator.pop(context); // Cerramos el diálogo
              }
            },
            child: const Text('AÑADIR AL BOL', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _removeIngredient(int index) {
    setState(() {
      _recipeItems.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.black,
      appBar: AppBar(
        title: const Text('Formulador de Dietas', style: TextStyle(color: AppTheme.black, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.gold,
        iconTheme: const IconThemeData(color: AppTheme.black),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Panel Superior: Resumen en tiempo real
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.grey,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.gold.withOpacity(0.5)),
              ),
              child: Column(
                children: [
                  const Text('RESUMEN DE LA RECETA', style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                  const SizedBox(height: 12),
                  const Divider(color: Colors.white24, height: 1),
                  const SizedBox(height: 12),
                  _buildSummaryRow('Peso Total', '${_totalGrams.toStringAsFixed(1)} g'),
                  _buildSummaryRow('Energía Total', '${_totalKcal.toStringAsFixed(1)} kcal'),
                  _buildSummaryRow('Proteína Bruta', '${_totalProtein.toStringAsFixed(1)} g'),
                  _buildSummaryRow('Grasa Bruta', '${_totalFat.toStringAsFixed(1)} g'),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            const Text('INGREDIENTES DEL BOL', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            const SizedBox(height: 8),
            
            // Área central: Lista de ingredientes añadidos
            Expanded(
              child: _recipeItems.isEmpty
                  ? const Center(
                      child: Text(
                        'El bol está vacío.\nAñade ingredientes para formular.', 
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white38, fontSize: 16)
                      ),
                    )
                  : ListView.builder(
                      itemCount: _recipeItems.length,
                      itemBuilder: (context, index) {
                        final item = _recipeItems[index];
                        return Card(
                          color: AppTheme.grey,
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            title: Text(item.ingredient.name, style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold)),
                            subtitle: Text('${item.grams} g  •  ${(item.ingredient.calories * item.grams / 100).toStringAsFixed(1)} kcal', style: const TextStyle(color: AppTheme.white)),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                              onPressed: () => _removeIngredient(index),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            
            const SizedBox(height: 16),

            // Botón Inferior: Añadir Ingrediente
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.gold,
                  foregroundColor: AppTheme.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                icon: const Icon(Icons.add, size: 28),
                label: const Text('AÑADIR INGREDIENTE', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                onPressed: _openIngredientSearch,
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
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