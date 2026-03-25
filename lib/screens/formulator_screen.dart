import 'package:flutter/material.dart';
import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import '../models/ingredient.dart';
import '../models/pet.dart';
import '../models/nutrition_plan.dart';
import '../services/ingredient_service.dart';
import '../services/nutrition_service.dart';
import '../services/pdf_service.dart'; // Importación para el PDF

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
  String _originalPlanName = ''; 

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
      
      if (widget.existingPlan != null) {
        _loadExistingPlan();
      }
    }
  }

  void _loadExistingPlan() {
    try {
      List<dynamic> items = [];
      String planName = '';

      if (widget.existingPlan is Map) {
        items = widget.existingPlan['items'] ?? [];
        planName = widget.existingPlan['name'] ?? '';
      } else {
        items = widget.existingPlan.items ?? [];
        planName = widget.existingPlan.name ?? '';
      }

      List<RecipeItem> loadedRecipe = [];

      for (var item in items) {
        int ingId = 0;
        double qty = 0.0;

        if (item is Map) {
          ingId = item['ingredient_id'] ?? 0;
          qty = double.tryParse(item['quantity'].toString()) ?? 0.0;
        }

        try {
          final ing = _availableIngredients.firstWhere((i) => i.id == ingId);
          loadedRecipe.add(RecipeItem(ingredient: ing, grams: qty));
        } catch (e) {
          // Ignorar ingredientes que ya no existan
        }
      }

      if (loadedRecipe.isNotEmpty) {
        setState(() {
          _currentRecipe = loadedRecipe;
          _originalPlanName = planName;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dieta base cargada correctamente'), backgroundColor: Colors.green)
        );
      }
    } catch (e) {
      print("Error al cargar plan existente: $e");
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

  String _getPetName() {
    try {
      if (widget.pet != null) return widget.pet.name ?? widget.pet.nombre ?? "PACIENTE";
    } catch (_) {
      try { return widget.pet['name'] ?? widget.pet['nombre'] ?? "PACIENTE"; } catch (_) {}
    }
    return "PACIENTE";
  }

  // --- FASE 6: ASISTENTE INTELIGENTE CLINICO ---
  void _evaluateDiet() {
    if (_currentRecipe.isEmpty) return;

    List<Map<String, dynamic>> alerts = [];

    // 1. EVALUACIÓN DE ENERGÍA (RER)
    final double totalEnergy = _calculateTotal((i) => i.calories);
    double petWeight = 0.0;
    try {
      if (widget.pet is Map) petWeight = (widget.pet['weight'] ?? widget.pet['peso'] ?? 0.0).toDouble();
      else if (widget.pet != null) petWeight = (widget.pet.weight ?? 0.0).toDouble();
    } catch (_) {}
    
    final double rer = petWeight > 0 ? (70 * pow(petWeight, 0.75)).toDouble() : 0.0;

    if (rer > 0) {
      final double coverage = totalEnergy / rer;
      if (coverage < 0.9) {
        alerts.add({'icon': Icons.warning_amber_rounded, 'color': Colors.orange, 'text': 'Déficit calórico: La dieta cubre menos del 90% del RER. Añade más cantidad o ingredientes calóricos.'});
      } else if (coverage > 1.1) {
        alerts.add({'icon': Icons.warning_amber_rounded, 'color': Colors.redAccent, 'text': 'Exceso calórico: Supera el 110% del RER. Riesgo de sobrepeso.'});
      } else {
        alerts.add({'icon': Icons.check_circle, 'color': Colors.greenAccent, 'text': 'Energía óptima: La receta cubre el RER adecuadamente.'});
      }
    }

    // 2. EVALUACIÓN RATIO Ca:P
    final double totalCa = _calculateTotal((i) => i.calcium);
    final double totalP = _calculateTotal((i) => i.phosphorus);
    final double caPRatio = totalP > 0 ? totalCa / totalP : 0.0;

    if (totalP == 0 && totalCa > 0) {
       alerts.add({'icon': Icons.science, 'color': Colors.redAccent, 'text': 'Sin fósforo: No hay fósforo en la dieta para calcular el ratio Ca:P.'});
    } else if (caPRatio < 1.1) {
      alerts.add({'icon': Icons.science, 'color': Colors.redAccent, 'text': 'Ratio Ca:P muy bajo (${caPRatio.toStringAsFixed(2)}). Añade una fuente de calcio (hueso carnoso, cáscara de huevo, carbonato).'});
    } else if (caPRatio > 1.5) {
      alerts.add({'icon': Icons.science, 'color': Colors.orange, 'text': 'Ratio Ca:P alto (${caPRatio.toStringAsFixed(2)}). Exceso de calcio. Reduce los huesos o aumenta el fósforo (carne muscular).'});
    } else {
      alerts.add({'icon': Icons.check_circle, 'color': Colors.greenAccent, 'text': 'Ratio Ca:P perfecto (${caPRatio.toStringAsFixed(2)}). Equilibrio mineral óptimo.'});
    }

    // 3. EVALUACIÓN MACROS (Proteína y Grasa)
    final double totalProtein = _calculateTotal((i) => i.protein);
    final double totalFat = _calculateTotal((i) => i.fat);
    final double proteinKcal = totalProtein * 4.0;
    final double fatKcal = totalFat * 9.0;
    final double totalMacrosKcal = proteinKcal + fatKcal + max(0, totalEnergy - (proteinKcal + fatKcal));

    if (totalMacrosKcal > 0) {
      final double proteinPct = (proteinKcal / totalMacrosKcal) * 100;
      final double fatPct = (fatKcal / totalMacrosKcal) * 100;

      if (proteinPct < 25) {
        alerts.add({'icon': Icons.fitness_center, 'color': Colors.orange, 'text': 'Proteína baja (${proteinPct.toStringAsFixed(1)}%). Considera aumentar la cantidad de carne magra.'});
      }
      if (fatPct > 55) {
        alerts.add({'icon': Icons.water_drop, 'color': Colors.redAccent, 'text': 'Grasa muy alta (${fatPct.toStringAsFixed(1)}%). Riesgo de pancreatitis o heces sueltas.'});
      }
    }

    // MOSTRAR EL PANEL DE DIAGNÓSTICO
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: const BorderSide(color: Colors.lightBlue, width: 2)),
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: Colors.lightBlue, size: 28),
            SizedBox(width: 10),
            Text('Asistente Clínico', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: alerts.map((a) => Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(a['icon'], color: a['color'], size: 28),
                  const SizedBox(width: 12),
                  Expanded(child: Text(a['text'], style: const TextStyle(color: Colors.white70, fontSize: 15, height: 1.4))),
                ],
              ),
            )).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ENTENDIDO', style: TextStyle(color: Colors.lightBlue, fontWeight: FontWeight.bold)),
          )
        ],
      )
    );
  }

  void _promptSaveDiet() {
    String defaultName = _originalPlanName.isNotEmpty 
        ? '$_originalPlanName (Copia)' 
        : 'Dieta de ${_getPetName()}';

    final TextEditingController nameController = TextEditingController(text: defaultName);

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
                Navigator.pop(context); 
                _executeSaveDiet(dietName); 
              },
              child: const Text('CONFIRMAR', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      }
    );
  }

  // --- FUNCIÓN DE GUARDADO EN LARAVEL Y CONEXIÓN CON PDF ---
  Future<void> _executeSaveDiet(String dietName) async {
    setState(() => _isSavingDiet = true);

    try {
      int petId = 0;
      double petWeight = 0.0;
      
      try {
        if (widget.pet is Map) { 
          petId = widget.pet['id'] ?? 0; 
          petWeight = (widget.pet['weight'] ?? widget.pet['peso'] ?? 0.0).toDouble();
        } else { 
          petId = widget.pet.id ?? 0; 
          petWeight = (widget.pet.weight ?? 0.0).toDouble();
        }
      } catch (_) {}

      if (petId == 0) throw Exception("Error: No se ha detectado el ID del paciente.");

      final payloadItems = _currentRecipe.map((item) => {
        'ingredient_id': item.ingredient.id,
        'quantity': item.grams
      }).toList();

      final dataToSave = {
        'pet_id': petId,
        'name': dietName,
        'notes': '', 
        'items': payloadItems 
      };

      await NutritionService.savePlan(dataToSave);

      if (mounted) {
        // MODAL PREMIUM DE ÉXITO Y PDF
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E1E),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: const BorderSide(color: Colors.greenAccent, width: 2)),
              title: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.greenAccent, size: 30),
                  SizedBox(width: 10),
                  Text('¡Dieta Guardada!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
              content: const Text(
                'La formulación se ha guardado correctamente en el historial clínico del paciente.\n\n¿Deseas generar el informe en PDF ahora mismo?',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext); 
                    Navigator.pop(context, true); 
                  },
                  child: const Text('VOLVER A LA FICHA', style: TextStyle(color: Colors.white54)),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
                  onPressed: () async {
                    Navigator.pop(dialogContext); // Cierra el modal de éxito
                    
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Generando documento PDF...'), backgroundColor: Colors.amber)
                    );

                    try {
                      // 1. Construimos el objeto Pet que pide tu PdfService
                      Pet pdfPet;
                      if (widget.pet is Pet) {
                        pdfPet = widget.pet;
                      } else if (widget.pet is Map<String, dynamic>) {
                        pdfPet = Pet.fromJson(widget.pet);
                      } else {
                        pdfPet = Pet(id: petId, name: _getPetName(), species: 'canine', breed: 'Desconocida', weight: petWeight);
                      }

                      // 2. Construimos un NutritionPlan local para el PDF
                      final String today = DateTime.now().toString().split(' ')[0];
                      NutritionPlan pdfPlan = NutritionPlan(
                        id: 0, petId: petId, name: dietName, date: today, notes: '', items: []
                      );

                      // 3. Formateamos los ingredientes tal y como los espera el PdfService
                      List<Map<String, dynamic>> pdfItems = _currentRecipe.map((item) => {
                        'ingredient': item.ingredient,
                        'quantity': item.grams,
                      }).toList();

                      // 4. Disparamos el Generador
                      await PdfService.generateAndPrintDiet(pdfPet, pdfPlan, pdfItems);
                      
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error al crear PDF: $e'), backgroundColor: Colors.redAccent)
                      );
                    }
                    
                    Navigator.pop(context, true); // Vuelve a la ficha tras generar PDF
                  },
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text('GENERAR PDF', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          }
        );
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

  Widget _buildLegendItem(Color color, String text) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(color: Colors.white70, fontSize: 13)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final String petName = _getPetName();
    final double totalWeight = _currentRecipe.fold(0.0, (sum, item) => sum + item.grams);
    final double totalEnergy = _calculateTotal((i) => i.calories);

    final double totalCa = _calculateTotal((i) => i.calcium);
    final double totalP = _calculateTotal((i) => i.phosphorus);
    final double caPRatio = totalP > 0 ? totalCa / totalP : 0.0;
    
    Color ratioColor = Colors.white54;
    if (caPRatio > 0) {
      ratioColor = (caPRatio >= 1.1 && caPRatio <= 1.5) ? Colors.greenAccent : Colors.redAccent;
    }

    double petWeight = 0.0;
    try {
      if (widget.pet is Map) {
        petWeight = (widget.pet['weight'] ?? widget.pet['peso'] ?? 0.0).toDouble();
      } else if (widget.pet != null) {
        petWeight = (widget.pet.weight ?? 0.0).toDouble();
      }
    } catch (_) {}
    
    final double rer = petWeight > 0 ? (70 * pow(petWeight, 0.75)).toDouble() : 0.0;
    final double energyPercentage = rer > 0 ? (totalEnergy / rer) : 0.0;

    final double totalProteinGrams = _calculateTotal((i) => i.protein);
    final double totalFatGrams = _calculateTotal((i) => i.fat);
    
    final double proteinKcal = totalProteinGrams * 4.0;
    final double fatKcal = totalFatGrams * 9.0;
    final double carbsKcal = max(0, totalEnergy - (proteinKcal + fatKcal));

    final double totalCalculatedKcal = proteinKcal + fatKcal + carbsKcal;
    
    final double proteinPct = totalCalculatedKcal > 0 ? (proteinKcal / totalCalculatedKcal) * 100 : 0;
    final double fatPct = totalCalculatedKcal > 0 ? (fatKcal / totalCalculatedKcal) * 100 : 0;
    final double carbsPct = totalCalculatedKcal > 0 ? (carbsKcal / totalCalculatedKcal) * 100 : 0;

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
        : Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100), 
              child: Padding(
                padding: const EdgeInsets.all(24.0), 
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- PANEL IZQUIERDO: LA RECETA ---
                    Expanded(
                      flex: 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Ingredientes de la Dieta', style: TextStyle(color: Colors.amber, fontSize: 22, fontWeight: FontWeight.bold)),
                              IconButton(
                                icon: const Icon(Icons.add_circle, color: Colors.amber), 
                                onPressed: _showIngredientPicker
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (_currentRecipe.isEmpty)
                            const Expanded(child: Center(child: Text('La receta está vacía.\nAñade ingredientes para empezar.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 16)))),
                          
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
                                              Text(item.ingredient.name, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                                              Text(item.ingredient.category, style: const TextStyle(color: Colors.white54, fontSize: 14)),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          width: 100,
                                          child: TextFormField(
                                            key: ValueKey('${item.ingredient.id}_${item.grams}'), 
                                            initialValue: item.grams.toStringAsFixed(0),
                                            keyboardType: TextInputType.number,
                                            style: const TextStyle(color: Colors.amber, fontSize: 18, fontWeight: FontWeight.bold),
                                            decoration: const InputDecoration(
                                              suffixText: 'g', 
                                              suffixStyle: TextStyle(color: Colors.white54), 
                                              isDense: true, 
                                              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                                              filled: true, 
                                              fillColor: Colors.black, 
                                              border: OutlineInputBorder()
                                            ),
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

                    const SizedBox(width: 30), 

                    // --- PANEL DERECHO: MATRIZ NUTRICIONAL Y BOTONES ---
                    Expanded(
                      flex: 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.bar_chart, color: Colors.amber),
                              SizedBox(width: 10),
                              Text('Análisis Nutricional', style: TextStyle(color: Colors.amber, fontSize: 22, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.white12)),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                                  children: [
                                    Column(
                                      children: [
                                        const Row(children: [Icon(Icons.bolt, color: Colors.amber, size: 20), SizedBox(width: 8), Text('Energía', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold))]),
                                        const SizedBox(height: 12),
                                        Text('${totalEnergy.toStringAsFixed(0)} kcal', style: const TextStyle(color: Colors.amber, fontSize: 24, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                    Container(width: 1, height: 50, color: Colors.white12),
                                    Column(
                                      children: [
                                        const Row(children: [Icon(Icons.scale, color: Colors.amber, size: 20), SizedBox(width: 8), Text('Ración', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold))]),
                                        const SizedBox(height: 12),
                                        Text('${totalWeight.toStringAsFixed(0)} g', style: const TextStyle(color: Colors.amber, fontSize: 24, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                    Container(width: 1, height: 50, color: Colors.white12),
                                    Column(
                                      children: [
                                        const Row(children: [Icon(Icons.balance, color: Colors.amber, size: 20), SizedBox(width: 8), Text('Ca:P', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold))]),
                                        const SizedBox(height: 12),
                                        Text(caPRatio > 0 ? caPRatio.toStringAsFixed(2) : '0.00', style: TextStyle(color: ratioColor, fontSize: 24, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                
                                if (rer > 0) ...[
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text('Cobertura RER', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                      Text('${(energyPercentage * 100).toStringAsFixed(1)}% de ${rer.toStringAsFixed(0)} kcal', style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12)),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: LinearProgressIndicator(
                                      value: energyPercentage.clamp(0.0, 1.0),
                                      minHeight: 8,
                                      backgroundColor: Colors.black26,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        energyPercentage > 1.1 ? Colors.redAccent : (energyPercentage >= 0.9 ? Colors.greenAccent : Colors.amber)
                                      ),
                                    ),
                                  ),
                                ] else ...[
                                  const Text('Falta el peso del paciente para calcular el RER', style: TextStyle(color: Colors.white38, fontSize: 12, fontStyle: FontStyle.italic)),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          if (totalEnergy > 0)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              margin: const EdgeInsets.only(bottom: 16),
                              decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.white12)),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 120,
                                    height: 120,
                                    child: PieChart(
                                      PieChartData(
                                        sectionsSpace: 2,
                                        centerSpaceRadius: 30,
                                        sections: [
                                          PieChartSectionData(color: Colors.lightBlue, value: proteinPct, title: '${proteinPct.toStringAsFixed(0)}%', radius: 20, titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                                          PieChartSectionData(color: Colors.redAccent, value: fatPct, title: '${fatPct.toStringAsFixed(0)}%', radius: 20, titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
                                          PieChartSectionData(color: Colors.amber, value: carbsPct, title: '${carbsPct.toStringAsFixed(0)}%', radius: 20, titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black)),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 24),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        _buildLegendItem(Colors.lightBlue, 'Proteína (${proteinPct.toStringAsFixed(1)}%)'),
                                        const SizedBox(height: 8),
                                        _buildLegendItem(Colors.redAccent, 'Grasa (${fatPct.toStringAsFixed(1)}%)'),
                                        const SizedBox(height: 8),
                                        _buildLegendItem(Colors.amber, 'Carbs/Otros (${carbsPct.toStringAsFixed(1)}%)'),
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            ),

                          const Text('Desglose sobre Materia Fresca', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 10),
                          
                          Expanded(
                            child: ListView(
                              children: [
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
                          
                          const SizedBox(height: 16),

                          // --- BOTÓN EVALUAR DIETA (ASISTENTE) ---
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.lightBlue,
                                side: const BorderSide(color: Colors.lightBlue, width: 2),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                              ),
                              onPressed: _currentRecipe.isEmpty ? null : _evaluateDiet,
                              icon: const Icon(Icons.auto_awesome, size: 24),
                              label: const Text('EVALUAR DIETA', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // --- BOTÓN GUARDAR DIETA ---
                          SizedBox(
                            width: double.infinity,
                            height: 60,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.amber, 
                                foregroundColor: Colors.black,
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
                  ],
                ),
              ),
            ),
          ),
    );
  }

  Widget _buildExpandableSection(String title, List<Map<String, dynamic>> items) {
    return Card(
      color: const Color(0xFF1E1E1E),
      margin: const EdgeInsets.only(bottom: 8),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), 
          iconColor: Colors.amber,
          collapsedIconColor: Colors.amber, 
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

  // MODAL AVANZADO DE INGREDIENTES CON BUSCADOR Y FILTROS
  void _showIngredientPicker() {
    String searchQuery = '';
    String selectedCategory = 'Todas';
    final List<String> categories = ['Todas', 'Carnes', 'Huesos Carnosos / Carcasas', 'Pescados', 'Órganos', 'Vegetales', 'Suplementos'];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            
            List<Ingredient> filteredList = _availableIngredients.where((ing) {
              final matchesSearch = ing.name.toLowerCase().contains(searchQuery.toLowerCase());
              final matchesCategory = selectedCategory == 'Todas' || ing.category == selectedCategory;
              return matchesSearch && matchesCategory;
            }).toList();

            return AlertDialog(
              backgroundColor: const Color(0xFF2C2C2C),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              title: const Text('Añadir Ingrediente', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
              content: SizedBox(
                width: double.maxFinite,
                height: 550, 
                child: Column(
                  children: [
                    TextField(
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Buscar alimento...',
                        hintStyle: const TextStyle(color: Colors.white54),
                        prefixIcon: const Icon(Icons.search, color: Colors.amber),
                        filled: true,
                        fillColor: const Color(0xFF1E1E1E),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.amber)),
                      ),
                      onChanged: (value) {
                        setStateDialog(() => searchQuery = value); 
                      },
                    ),
                    const SizedBox(height: 16),

                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: categories.map((cat) {
                          final isSelected = selectedCategory == cat;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: ChoiceChip(
                              label: Text(cat, style: TextStyle(color: isSelected ? Colors.black : Colors.white70, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                              selected: isSelected,
                              selectedColor: Colors.amber,
                              backgroundColor: const Color(0xFF1E1E1E),
                              side: BorderSide(color: isSelected ? Colors.amber : Colors.white12),
                              onSelected: (selected) {
                                setStateDialog(() => selectedCategory = cat);
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Expanded(
                      child: filteredList.isEmpty
                        ? const Center(child: Text('No hay ingredientes que coincidan.', style: TextStyle(color: Colors.white54, fontStyle: FontStyle.italic)))
                        : ListView.builder(
                            itemCount: filteredList.length,
                            itemBuilder: (context, index) {
                              final ing = filteredList[index];
                              return Card(
                                color: const Color(0xFF1E1E1E),
                                margin: const EdgeInsets.only(bottom: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                  title: Text(ing.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                  subtitle: Text('${ing.category} | ${ing.calories} kcal/100g', style: const TextStyle(color: Colors.white54)), 
                                  trailing: const Icon(Icons.add_circle, color: Colors.amber, size: 28),
                                  onTap: () {
                                    _addIngredientToRecipe(ing); 
                                    Navigator.pop(context); 
                                  },
                                ),
                              );
                            },
                          ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('CANCELAR', style: TextStyle(color: Colors.white54)),
                ),
              ],
            );
          }
        );
      },
    );
  }
}