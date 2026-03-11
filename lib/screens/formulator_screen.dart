import 'package:flutter/material.dart';
import 'dart:math'; // Necesario para la fórmula matemática exponencial (pow)
import '../models/ingredient.dart';
import 'ingredient_search_screen.dart';

// EL MOLDE DE LA RECETA
class RecipeItem {
  final Ingredient ingredient;
  final double grams;

  RecipeItem({required this.ingredient, required this.grams});

  double calculate(double valuePer100g) {
    return (valuePer100g * grams) / 100;
  }
}

class FormulatorScreen extends StatefulWidget {
  const FormulatorScreen({Key? key}) : super(key: key);

  @override
  State<FormulatorScreen> createState() => _FormulatorScreenState();
}

class _FormulatorScreenState extends State<FormulatorScreen> {
  List<RecipeItem> currentRecipe = [];
  
  // VARIABLE PARA EL PESO DEL PERRO
  double dogWeight = 0.0;
  TextEditingController weightController = TextEditingController();

  double get _totalGrams => currentRecipe.fold(0, (sum, item) => sum + item.grams);
  double get _totalKcal => currentRecipe.fold(0, (sum, item) => sum + item.calculate(item.ingredient.calories));
  double get _totalProtein => currentRecipe.fold(0, (sum, item) => sum + item.calculate(item.ingredient.crudeProtein));
  double get _totalFat => currentRecipe.fold(0, (sum, item) => sum + item.calculate(item.ingredient.crudeFat));

  // Fórmula RER: 70 * (Peso en kg ^ 0.75)
  double get _targetKcal {
    if (dogWeight <= 0) return 0.0;
    return (70 * pow(dogWeight, 0.75)).toDouble(); 
  }

  void _showGramsDialog(Ingredient ingredient) {
    TextEditingController gramsController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title: Text(
            'Añadir ${ingredient.name}',
            style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: gramsController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(color: Colors.white, fontSize: 18),
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Cantidad en gramos (g)',
              labelStyle: TextStyle(color: Colors.grey),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.amber)),
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.amber, width: 2)),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
              onPressed: () {
                double grams = double.tryParse(gramsController.text.replaceAll(',', '.')) ?? 0.0;
                if (grams > 0) {
                  setState(() {
                    currentRecipe.add(RecipeItem(ingredient: ingredient, grams: grams));
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Añadir', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _navigateAndAddIngredient() async {
    final Ingredient? selectedIngredient = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const IngredientSearchScreen()),
    );

    if (selectedIngredient != null) {
      _showGramsDialog(selectedIngredient);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: const Text('Mesa de Formulación', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [

          // ZONA SUPERIOR: DATOS DEL PACIENTE Y BOTÓN
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Cajita para el peso del perro
                TextField(
                  controller: weightController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(color: Colors.amber, fontSize: 20, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    labelText: 'Peso del animal (kg)',
                    labelStyle: const TextStyle(color: Colors.grey),
                    prefixIcon: const Icon(Icons.pets, color: Colors.amber),
                    filled: true,
                    fillColor: const Color(0xFF1E1E1E),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      dogWeight = double.tryParse(value.replaceAll(',', '.')) ?? 0.0;
                    });
                  },
                ),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: const Icon(Icons.add, color: Colors.black, size: 28),
                    label: const Text(
                      'AÑADIR INGREDIENTE',
                      style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    onPressed: _navigateAndAddIngredient,
                  ),
                ),
              ],
            ),
          ),
          
          const Divider(color: Colors.white24, thickness: 1),

          // ZONA MEDIA: Lista de ingredientes
          Expanded(
            child: currentRecipe.isEmpty
                ? const Center(
                    child: Text(
                      'Tu receta está vacía.\nIntroduce el peso y añade ingredientes.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    itemCount: currentRecipe.length,
                    itemBuilder: (context, index) {
                      final item = currentRecipe[index];
                      final realCalories = item.calculate(item.ingredient.calories);
                      final realProtein = item.calculate(item.ingredient.crudeProtein);
                      
                      return Card(
                        color: const Color(0xFF1E1E1E),
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        child: ListTile(
                          title: Text(item.ingredient.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          subtitle: Text(
                            '${item.grams}g  •  ${realCalories.toStringAsFixed(1)} kcal  •  ${realProtein.toStringAsFixed(1)}g Prot', 
                            style: const TextStyle(color: Colors.amber)
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                            onPressed: () {
                              setState(() {
                                currentRecipe.removeAt(index);
                              });
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // ZONA INFERIOR: PANEL DE TOTALES
          Container(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 30),
            decoration: const BoxDecoration(
              color: Color(0xFF1E1E1E),
              border: Border(top: BorderSide(color: Colors.amber, width: 2)),
              boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 10, offset: Offset(0, -5))],
            ),
            child: SafeArea(
              child: Column(
                children: [
                  Text(
                    'OBJETIVO: ${_totalKcal.toStringAsFixed(0)} / ${_targetKcal > 0 ? _targetKcal.toStringAsFixed(0) : "---"} kcal',
                    style: TextStyle(
                      color: (_targetKcal > 0 && (_totalKcal >= _targetKcal * 0.95 && _totalKcal <= _targetKcal * 1.05)) 
                          ? Colors.greenAccent 
                          : Colors.amber, 
                      fontWeight: FontWeight.bold, 
                      letterSpacing: 1.2,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildTotalColumn('PESO TOTAL', '${_totalGrams.toStringAsFixed(0)} g'),
                      _buildTotalColumn('PROT', '${_totalProtein.toStringAsFixed(1)} g'),
                      _buildTotalColumn('GRASA', '${_totalFat.toStringAsFixed(1)} g'),
                    ],
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTotalColumn(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}