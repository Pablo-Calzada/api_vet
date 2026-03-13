import 'package:flutter/material.dart';
import 'dart:math';
import '../models/pet.dart';
import '../models/nutrition_plan.dart';
import '../models/ingredient.dart';
import '../services/ingredient_service.dart';
import '../services/pdf_service.dart';

class DietDetailScreen extends StatefulWidget {
  final Pet pet;
  final NutritionPlan plan;

  const DietDetailScreen({Key? key, required this.pet, required this.plan}) : super(key: key);

  @override
  State<DietDetailScreen> createState() => _DietDetailScreenState();
}

class _DietDetailScreenState extends State<DietDetailScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _recipeItems = [];
  
  double _totalGrams = 0;
  double _totalKcal = 0;
  double _totalProtein = 0;
  double _totalFat = 0;

  int _daysToCook = 1;

  @override
  void initState() {
    super.initState();
    _loadDietDetails();
  }

  Future<void> _loadDietDetails() async {
    try {
      final allIngredients = await IngredientService.getIngredients();
      List<Map<String, dynamic>> loadedItems = [];
      
      double calcGrams = 0;
      double calcKcal = 0;
      double calcProt = 0;
      double calcFat = 0;

      for (var item in widget.plan.items) {
        int ingId = item['ingredient_id'];
        double qty = double.tryParse(item['quantity'].toString()) ?? 0.0;
        
        try {
          final Ingredient match = allIngredients.firstWhere((ing) => ing.id == ingId);
          loadedItems.add({
            'ingredient': match,
            'quantity': qty,
          });

          calcGrams += qty;
          calcKcal += (match.calories * qty) / 100;
          calcProt += (match.crudeProtein * qty) / 100;
          calcFat += (match.crudeFat * qty) / 100;
        } catch (e) {
          // Ignorar si el ingrediente fue eliminado
        }
      }

      setState(() {
        _recipeItems = loadedItems;
        _totalGrams = calcGrams;
        _totalKcal = calcKcal;
        _totalProtein = calcProt;
        _totalFat = calcFat;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  double get _targetKcal {
    if (widget.pet.weight <= 0) return 0.0;
    return (70 * pow(widget.pet.weight, 0.75)).toDouble();
  }

  // ==========================================
  // MOTOR DE ALERTAS INTELIGENTES (SEMÁFOROS)
  // ==========================================
  List<Widget> _generateAlerts() {
    List<Widget> alerts = [];

    // 1. Alerta de Calorías (RER)
    if (_targetKcal > 0) {
      double ratio = _totalKcal / _targetKcal;
      if (ratio < 0.90) {
        alerts.add(_buildAlertBanner(Icons.warning_amber_rounded, 'Déficit Calórico', 'La dieta aporta menos del 90% del RER. El animal podría perder peso.', Colors.orangeAccent));
      } else if (ratio > 1.15) {
        alerts.add(_buildAlertBanner(Icons.warning_amber_rounded, 'Exceso Calórico', 'Supera el 115% del RER. Hay riesgo de sobrepeso si no tiene alta actividad.', Colors.orangeAccent));
      } else {
        alerts.add(_buildAlertBanner(Icons.check_circle, 'Calorías Óptimas', 'El aporte calórico está perfectamente balanceado.', Colors.greenAccent));
      }
    }

    // 2. Alerta de Proteínas según Especie
    double protPerKg = widget.pet.weight > 0 ? (_totalProtein / widget.pet.weight) : 0;
    String species = widget.pet.species.toLowerCase();
    
    if (species == 'feline' || species == 'cat' || species == 'gato') {
      if (protPerKg < 3.0) {
        alerts.add(_buildAlertBanner(Icons.error_outline, 'Proteína Crítica (Felino)', 'Los gatos necesitan mucha proteína. Esta dieta tiene solo ${protPerKg.toStringAsFixed(1)}g/kg. ¡Debería ser >3g/kg!', Colors.redAccent));
      } else {
        alerts.add(_buildAlertBanner(Icons.pets, 'Proteína Felina OK', 'Nivel de proteína excelente para un gato carnívoro estricto.', Colors.greenAccent));
      }
    } else {
      // Asumimos Perro
      if (protPerKg < 2.0) {
        alerts.add(_buildAlertBanner(Icons.error_outline, 'Proteína Baja (Canino)', 'Poca proteína para un perro (${protPerKg.toStringAsFixed(1)}g/kg). Lo mínimo recomendable es >2g/kg.', Colors.redAccent));
      }
    }

    return alerts;
  }

  Widget _buildAlertBanner(IconData icon, String title, String message, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.5)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(message, style: const TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: Text('Informe: ${widget.plan.name}', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          if (!_isLoading)
            IconButton(
              icon: const Icon(Icons.picture_as_pdf, color: Colors.black, size: 28),
              tooltip: 'Exportar a PDF',
              onPressed: () {
                final scaledItems = _recipeItems.map((item) => {
                  'ingredient': item['ingredient'],
                  'quantity': item['quantity'] * _daysToCook,
                }).toList();
                
                PdfService.generateAndPrintDiet(widget.pet, widget.plan, scaledItems, days: _daysToCook);
              },
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. PANEL DE MACRONUTRIENTES
                  const Text('ANÁLISIS NUTRICIONAL (Diario)', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.amber.withOpacity(0.3)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Calorías Aportadas:', style: TextStyle(color: Colors.white, fontSize: 16)),
                            Text('${_totalKcal.toStringAsFixed(1)} kcal', style: const TextStyle(color: Colors.amber, fontSize: 18, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Objetivo RER (Reposo):', style: TextStyle(color: Colors.grey, fontSize: 14)),
                            Text('${_targetKcal.toStringAsFixed(1)} kcal', style: const TextStyle(color: Colors.grey, fontSize: 14)),
                          ],
                        ),
                        const Divider(color: Colors.white24, height: 30),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildMacroColumn('PROT', '${_totalProtein.toStringAsFixed(1)}g', Colors.blueAccent),
                            _buildMacroColumn('GRASA', '${_totalFat.toStringAsFixed(1)}g', Colors.orangeAccent),
                            _buildMacroColumn('PESO', '${_totalGrams.toStringAsFixed(0)}g', Colors.white),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // 2. SEMÁFOROS Y ALERTAS (NUEVO)
                  const Text('DIAGNÓSTICO VETERINARIO', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                  const SizedBox(height: 10),
                  ..._generateAlerts(),

                  const SizedBox(height: 25),
                  
                  // 3. CONTROLES DE BATCH COOKING
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('PREPARACIÓN POR LOTES', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1E1E),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.amber.withOpacity(0.5)),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove, color: Colors.amber, size: 20),
                              onPressed: () {
                                if (_daysToCook > 1) setState(() => _daysToCook--);
                              },
                            ),
                            Text('$_daysToCook DÍAS', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                            IconButton(
                              icon: const Icon(Icons.add, color: Colors.amber, size: 20),
                              onPressed: () => setState(() => _daysToCook++),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 10),
                  
                  // 4. LISTA DE INGREDIENTES MULTIPLICADA
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _recipeItems.length,
                    itemBuilder: (context, index) {
                      final item = _recipeItems[index];
                      final Ingredient ing = item['ingredient'];
                      
                      final double baseQty = item['quantity'];
                      final double qty = baseQty * _daysToCook; 
                      
                      final double kcal = (ing.calories * qty) / 100;
                      final double prot = (ing.crudeProtein * qty) / 100;

                      return Card(
                        color: const Color(0xFF1E1E1E),
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: const Icon(Icons.shopping_cart, color: Colors.amber),
                          title: Text(ing.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          subtitle: Text('${qty.toStringAsFixed(1)}g  •  ${kcal.toStringAsFixed(1)} kcal', style: const TextStyle(color: Colors.grey)),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildMacroColumn(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}