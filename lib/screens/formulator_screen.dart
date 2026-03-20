import 'package:flutter/material.dart';
import '../models/ingredient.dart';
import '../services/ingredient_service.dart';
import '../services/diet_service.dart';

class RecipeItem {
  final Ingredient ingredient;
  double grams;
  RecipeItem({required this.ingredient, this.grams = 0.0});
}

class FormulatorScreen extends StatefulWidget {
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
  bool _isSavingDiet = false; 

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

  double _calculateTotal(double Function(Ingredient) nutrientSelector) {
    double total = 0.0;
    for (var item in _currentRecipe) {
      double factor = item.grams / 100.0;
      total += nutrientSelector(item.ingredient) * factor;
    }
    return total;
  }

  void _addIngredientToRecipe(Ingredient ingredient) {
    setState(() {
      _currentRecipe.add(RecipeItem(ingredient: ingredient, grams: 100.0));
    });
  }

  void _removeIngredient(int index) {
    setState(() {
      _currentRecipe.removeAt(index);
    });
  }

  // Helper para sacar el nombre del paciente en cualquier parte del código
  String _getPetName() {
    try {
      if (widget.pet != null) return widget.pet.name ?? widget.pet.nombre ?? "PACIENTE";
    } catch (_) {
      try { return widget.pet['name'] ?? widget.pet['nombre'] ?? "PACIENTE"; } catch (_) {}
    }
    return "PACIENTE";
  }

  // 1. VENTANA EMERGENTE PARA PEDIR EL NOMBRE DE LA DIETA
  void _promptSaveDiet() {
    final TextEditingController nameController = TextEditingController(text: 'Dieta de ${_getPetName()}');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: BorderSide(color: Colors.amber.withOpacity(0.5))),
          title: const Text('Guardar Nueva Dieta', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Asigna un nombre descriptivo a esta formulación para el historial médico:', style: TextStyle(color: Colors.white70, fontSize: 14)),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  labelText: 'Nombre de la dieta *',
                  labelStyle: const TextStyle(color: Colors.white54),
                  prefixIcon: const Icon(Icons.receipt_long, color: Colors.amber),
                  filled: true,
                  fillColor: Colors.black26,
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.white12)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.amber)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context), 
              child: const Text('CANCELAR', style: TextStyle(color: Colors.white54))
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
              onPressed: () {
                final dietName = nameController.text.trim();
                if (dietName.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('El nombre no puede estar vacío'), backgroundColor: Colors.redAccent));
                  return;
                }
                Navigator.pop(context); // Cerramos el modal
                _executeSaveDiet(dietName); // Disparamos el guardado real
              },
              child: const Text('CONFIRMAR', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      }
    );
  }

  // 2. EL MOTOR DE GUARDADO REAL EN LARAVEL
  Future<void> _executeSaveDiet(String dietName) async {
    setState(() => _isSavingDiet = true);

    try {
      int petId = 0;
      try {
        if (widget.pet is Map) { petId = widget.pet['id'] ?? 0; } 
        else { petId = widget.pet.id ?? 0; }
      } catch (_) {}

      if (petId == 0) throw Exception("Error: No se ha detectado el ID del paciente.");

      final totalEnergy = _calculateTotal((i) => i.calories);
      final recipePayload = _currentRecipe.map((item) => {
        'ingredient_id': item.ingredient.id,
        'name': item.ingredient.name,
        'grams': item.grams
      }).toList();

      final dataToSave = {
        'pet_id': petId,
        'name': dietName, // ¡Usamos el nombre personalizado!
        'total_kcal': totalEnergy,
        'recipe': recipePayload
      };

      await DietService.saveDiet(dataToSave);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('¡Dieta guardada con éxito en la base de datos!'), backgroundColor: Colors.green)
        );
        Navigator.pop(context); 
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.redAccent)
        );
      }
    } finally {
      if (mounted) setState(() => _isSavingDiet = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String petName = _getPetName();
    final double totalWeight = _currentRecipe.fold(0.0, (sum, item) => sum + item.grams);
    final double totalEnergy = _calculateTotal((i) => i.calories);

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: const Text('FORMULADOR DE DIETAS', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Center(child: Text('Paciente: $petName 🐶', style: const TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.bold))),
          )
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Colors.amber))
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // PANEL IZQUIERDO: LA RECETA
              Expanded(
                flex: 3,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(border: Border(right: BorderSide(color: Colors.white12, width: 2))),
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
                                    IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent), onPressed: () => _removeIngredient(index)),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(item.ingredient.name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                                          Text(item.ingredient.category, style: const TextStyle(color: Colors.white54, fontSize: 14)),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      width: 120,
                                      child: TextFormField(
                                        initialValue: item.grams.toStringAsFixed(0),
                                        keyboardType: TextInputType.number,
                                        style: const TextStyle(color: Colors.amber, fontSize: 20, fontWeight: FontWeight.bold),
                                        decoration: const InputDecoration(suffixText: 'g', suffixStyle: TextStyle(color: Colors.white54), filled: true, fillColor: Colors.black, border: OutlineInputBorder()),
                                        onChanged: (value) => setState(() => item.grams = double.tryParse(value) ?? 0.0),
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

              // PANEL DERECHO: MATRIZ NUTRICIONAL Y BOTÓN DE GUARDAR
              Expanded(
                flex: 3,
                child: Container(
                  color: const Color(0xFF1E1E1E),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: const BoxDecoration(color: Color(0xFF2C2C2C), border: Border(bottom: BorderSide(color: Colors.amber, width: 2))),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Column(
                              children: [
                                const Text('Energía Total', style: TextStyle(color: Colors.white54, fontSize: 16)),
                                Text('${totalEnergy.toStringAsFixed(0)} kcal', style: const TextStyle(color: Colors.orange, fontSize: 28, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            Container(width: 2, height: 40, color: Colors.white12),
                            Column(
                              children: [
                                const Text('Peso de Ración', style: TextStyle(color: Colors.white54, fontSize: 16)),
                                Text('${totalWeight.toStringAsFixed(0)} g', style: const TextStyle(color: Colors.amber, fontSize: 28, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            const Text('Desglose sobre Materia Fresca', style: TextStyle(color: Colors.white54, fontStyle: FontStyle.italic)),
                            const SizedBox(height: 16),
                            _buildExpandableSection('Macros (%)', [
                              {'name': 'Proteína Bruta', 'value': _calculateTotal((i) => i.protein), 'unit': 'g'},
                              {'name': 'Grasa Bruta', 'value': _calculateTotal((i) => i.fat), 'unit': 'g'},
                              {'name': 'Humedad', 'value': _calculateTotal((i) => i.moisture), 'unit': '%'},
                              {'name': 'Cenizas', 'value': _calculateTotal((i) => i.ash), 'unit': '%'},
                              {'name': 'Fibra Bruta', 'value': _calculateTotal((i) => i.fiber), 'unit': '%'},
                            ]),
                            _buildExpandableSection('Aminoácidos Esenciales (mg)', [
                              {'name': 'Lisina', 'value': _calculateTotal((i) => i.lysine), 'unit': 'mg'},
                              {'name': 'Leucina', 'value': _calculateTotal((i) => i.leucine), 'unit': 'mg'},
                            ]),
                            _buildExpandableSection('Minerales (mg)', [
                              {'name': 'Calcio', 'value': _calculateTotal((i) => i.calcium), 'unit': 'mg'},
                              {'name': 'Fósforo', 'value': _calculateTotal((i) => i.phosphorus), 'unit': 'mg'},
                            ]),
                            _buildExpandableSection('Vitaminas (mg/mcg)', [
                              {'name': 'Vitamina A', 'value': _calculateTotal((i) => i.vitA), 'unit': 'UI'},
                              {'name': 'Vitamina D3', 'value': _calculateTotal((i) => i.vitD3), 'unit': 'UI'},
                            ]),
                            _buildExpandableSection('Ácidos Grasos (g/mg)', [
                              {'name': 'Omega-3', 'value': _calculateTotal((i) => i.omega3), 'unit': 'g'},
                              {'name': 'Omega-6', 'value': _calculateTotal((i) => i.omega6), 'unit': 'g'},
                            ]),
                          ],
                        ),
                      ),
                      
                      // BOTÓN FUNCIONAL DE GUARDAR DIETA (Ahora lanza el prompt)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          color: Color(0xFF2C2C2C),
                          border: Border(top: BorderSide(color: Colors.white12)),
                        ),
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.amber, 
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                          ),
                          onPressed: _currentRecipe.isEmpty || _isSavingDiet ? null : _promptSaveDiet,
                          icon: _isSavingDiet 
                              ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                              : const Icon(Icons.save, size: 28),
                          label: Text(_isSavingDiet ? 'GUARDANDO...' : 'GUARDAR DIETA', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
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

  Widget _buildExpandableSection(String title, List<Map<String, dynamic>> items) {
    return Card(
      color: const Color(0xFF2C2C2C),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(title, style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 16)),
          iconColor: Colors.amber,
          collapsedIconColor: Colors.white54,
          children: items.map((item) {
            double val = item['value'] as double;
            bool isZero = val == 0.0;
            String displayValue = isZero ? '0.0' : val.toStringAsFixed(2);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(item['name'], style: TextStyle(color: isZero ? Colors.white38 : Colors.white70)),
                  Text('$displayValue ${item['unit']}', style: TextStyle(color: isZero ? Colors.white38 : Colors.amber, fontWeight: FontWeight.bold)),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showIngredientPicker() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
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
      ),
    );
  }
}