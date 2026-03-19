import 'package:flutter/material.dart';
import '../models/ingredient.dart';
import '../services/ingredient_service.dart';

// Pequeña clase interna para manejar cada línea de la receta
class RecipeItem {
  final Ingredient ingredient;
  double grams;

  RecipeItem({required this.ingredient, this.grams = 0.0});
}

class FormulatorScreen extends StatefulWidget {
  // Aceptamos la mascota y el plan desde pet_detail_screen sin romper las importaciones
  final dynamic pet; 
  final dynamic existingPlan;

  const FormulatorScreen({Key? key, this.pet, this.existingPlan}) : super(key: key);

  @override
  State<FormulatorScreen> createState() => _FormulatorScreenState();
}

class _FormulatorScreenState extends State<FormulatorScreen> {
  List<Ingredient> _availableIngredients = [];
  List<RecipeItem> _currentRecipe = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMatrix();
  }

  Future<void> _loadMatrix() async {
    final ingredients = await IngredientService.getIngredients();
    if (mounted) {
      setState(() {
        _availableIngredients = ingredients;
        _isLoading = false;
      });
    }
  }

  // MOTOR MATEMÁTICO: Calcula el total de un nutriente específico en tiempo real
  double _calculateTotal(double Function(Ingredient) nutrientSelector) {
    double total = 0.0;
    for (var item in _currentRecipe) {
      // Fórmula: (Valor por cada 100g / 100) * gramos reales
      double factor = item.grams / 100.0;
      total += nutrientSelector(item.ingredient) * factor;
    }
    return total;
  }

  void _addIngredientToRecipe(Ingredient ingredient) {
    setState(() {
      _currentRecipe.add(RecipeItem(ingredient: ingredient, grams: 100.0)); // 100g por defecto
    });
  }

  void _removeIngredient(int index) {
    setState(() {
      _currentRecipe.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Intentamos sacar el nombre del perro si nos lo envían, si no, ponemos un genérico
    String petName = "PACIENTE";
    try {
      if (widget.pet != null) {
        petName = widget.pet.name; // Asumiendo que el modelo Pet usa 'name'
      }
    } catch (e) {
      petName = "THOR";
    }

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: const Text('FORMULADOR DE DIETAS', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(
              child: Text('Paciente: $petName 🐶', style: const TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Colors.amber))
        : Row(
            children: [
              // ==========================================
              // PANEL IZQUIERDO: LA RECETA
              // ==========================================
              Expanded(
                flex: 3,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Ingredientes de la Dieta', style: TextStyle(color: Colors.amber, fontSize: 24, fontWeight: FontWeight.bold)),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
                            icon: const Icon(Icons.add),
                            label: const Text('AÑADIR INGREDIENTE'),
                            onPressed: _showIngredientPicker,
                          ),
                        ],
                      ),
                      const Divider(color: Colors.white24, height: 30, thickness: 2),
                      
                      if (_currentRecipe.isEmpty)
                        const Expanded(child: Center(child: Text('La receta está vacía.\nAñade ingredientes para empezar a formular.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 18)))),
                      
                      Expanded(
                        child: ListView.builder(
                          itemCount: _currentRecipe.length,
                          itemBuilder: (context, index) {
                            final item = _currentRecipe[index];
                            return Card(
                              color: const Color(0xFF1E1E1E),
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                                      onPressed: () => _removeIngredient(index),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          // Usamos .name y .category de tu modelo
                                          Text(item.ingredient.name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                                          Text(item.ingredient.category, style: const TextStyle(color: Colors.white54, fontSize: 14)),
                                        ],
                                      ),
                                    ),
                                    // CAMPO DE GRAMOS
                                    SizedBox(
                                      width: 120,
                                      child: TextFormField(
                                        initialValue: item.grams.toStringAsFixed(0),
                                        keyboardType: TextInputType.number,
                                        style: const TextStyle(color: Colors.amber, fontSize: 20, fontWeight: FontWeight.bold),
                                        decoration: const InputDecoration(
                                          suffixText: 'g',
                                          suffixStyle: TextStyle(color: Colors.white54),
                                          filled: true,
                                          fillColor: Colors.black,
                                          border: OutlineInputBorder(),
                                        ),
                                        onChanged: (value) {
                                          setState(() {
                                            item.grams = double.tryParse(value) ?? 0.0;
                                          });
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ==========================================
              // PANEL DERECHO: EL LABORATORIO
              // ==========================================
              Expanded(
                flex: 2,
                child: Container(
                  color: const Color(0xFF1E1E1E),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Análisis Nutricional', style: TextStyle(color: Colors.amber, fontSize: 24, fontWeight: FontWeight.bold)),
                      const Text('Cálculo exacto sobre la materia fresca total', style: TextStyle(color: Colors.white54)),
                      const SizedBox(height: 30),
                      
                      // RESULTADOS MATEMÁTICOS (Usando .calories, .protein y .fat de tu modelo)
                      _buildResultRow('Energía Total', _calculateTotal((i) => i.calories), 'kcal', Colors.orange),
                      const SizedBox(height: 16),
                      _buildResultRow('Proteína Bruta', _calculateTotal((i) => i.protein), 'g', Colors.redAccent),
                      const SizedBox(height: 16),
                      _buildResultRow('Grasa Bruta', _calculateTotal((i) => i.fat), 'g', Colors.amber),
                      
                      const Spacer(),
                      
                      // Resumen de la ración
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(10)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Peso Total de la Ración:', style: TextStyle(color: Colors.white, fontSize: 18)),
                            Text('${_currentRecipe.fold(0.0, (sum, item) => sum + item.grams).toStringAsFixed(0)} g', style: const TextStyle(color: Colors.amber, fontSize: 24, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
    );
  }

  Widget _buildResultRow(String title, double value, String unit, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
            Text('${value.toStringAsFixed(2)} $unit', style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: value > 0 ? 0.5 : 0.0,
          backgroundColor: Colors.white12,
          color: color,
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }

  void _showIngredientPicker() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2C2C2C),
          title: const Text('Seleccionar Ingrediente', style: TextStyle(color: Colors.amber)),
          content: SizedBox(
            width: double.maxFinite,
            height: 400,
            child: ListView.builder(
              itemCount: _availableIngredients.length,
              itemBuilder: (context, index) {
                final ing = _availableIngredients[index];
                return ListTile(
                  title: Text(ing.name, style: const TextStyle(color: Colors.white)),
                  subtitle: Text(ing.category, style: const TextStyle(color: Colors.white54)), 
                  trailing: const Icon(Icons.add_circle, color: Colors.amber),
                  onTap: () {
                    _addIngredientToRecipe(ing);
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }
}