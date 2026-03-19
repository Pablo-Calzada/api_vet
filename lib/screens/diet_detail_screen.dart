import 'package:flutter/material.dart';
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
  List<Map<String, dynamic>> _detailedItems = [];
  
  double _totalKcal = 0.0;
  double _totalProtein = 0.0;
  double _totalFat = 0.0;
  double _totalWeight = 0.0;

  @override
  void initState() {
    super.initState();
    _loadDietDetails();
  }

  Future<void> _loadDietDetails() async {
    try {
      // 1. Traemos todos los ingredientes del almacén
      final allIngredients = await IngredientService.getIngredients();
      List<Map<String, dynamic>> loadedItems = [];
      
      double tempKcal = 0;
      double tempProt = 0;
      double tempFat = 0;
      double tempWeight = 0;

      // 2. Emparejamos los IDs de la receta con los ingredientes reales
      for (var item in widget.plan.items) {
        int ingId = item['ingredient_id'];
        double qty = double.tryParse(item['quantity'].toString()) ?? 0.0;
        
        try {
          final match = allIngredients.firstWhere((ing) => ing.id == ingId);
          loadedItems.add({
            'ingredient': match,
            'quantity': qty,
          });

          // Sumamos los macros para el resumen visual
          tempWeight += qty;
          tempKcal += (match.calories * qty) / 100;
          tempProt += (match.protein * qty) / 100;
          tempFat += (match.fat * qty) / 100;
        } catch (e) {
          // Si el ingrediente ya no existe en la BD, lo ignoramos
          print('Ingrediente con ID $ingId no encontrado en el almacén.');
        }
      }

      if (mounted) {
        setState(() {
          _detailedItems = loadedItems;
          _totalKcal = tempKcal;
          _totalProtein = tempProt;
          _totalFat = tempFat;
          _totalWeight = tempWeight;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al cargar los ingredientes'), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: Text('Informe: ${widget.plan.name}', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          // ==========================================
          // EL BOTÓN MÁGICO DE EXPORTAR A PDF
          // ==========================================
          if (!_isLoading && _detailedItems.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.picture_as_pdf, size: 28, color: Colors.red),
              tooltip: 'Generar PDF',
              onPressed: () async {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Generando documento PDF...'), backgroundColor: Colors.amber, duration: Duration(seconds: 1)),
                );
                // Llamamos a tu servicio experto pasándole la lista preparada
                await PdfService.generateAndPrintDiet(widget.pet, widget.plan, _detailedItems);
              },
            ),
          const SizedBox(width: 10),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : Column(
              children: [
                // PANEL DE RESUMEN SUPERIOR
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Color(0xFF1E1E1E),
                    border: Border(bottom: BorderSide(color: Colors.amber, width: 2)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Paciente: ${widget.pet.name}', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text('Fecha: ${widget.plan.date}', style: const TextStyle(color: Colors.grey)),
                            ],
                          ),
                          const Icon(Icons.assignment, color: Colors.amber, size: 40),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatColumn('PESO TOTAL', '${_totalWeight.toStringAsFixed(0)}g'),
                          _buildStatColumn('KCAL', _totalKcal.toStringAsFixed(0)),
                          _buildStatColumn('PROT', '${_totalProtein.toStringAsFixed(1)}g'),
                          _buildStatColumn('GRASA', '${_totalFat.toStringAsFixed(1)}g'),
                        ],
                      ),
                    ],
                  ),
                ),

                // NOTAS DEL FORMULADOR
                if (widget.plan.notes.isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.amber.withOpacity(0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('NOTAS:', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 5),
                        Text(widget.plan.notes, style: const TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),

                // LISTA DE INGREDIENTES
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text('RECETA DIARIA', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                  ),
                ),
                
                Expanded(
                  child: ListView.builder(
                    itemCount: _detailedItems.length,
                    itemBuilder: (context, index) {
                      final item = _detailedItems[index];
                      final Ingredient ing = item['ingredient'];
                      final double qty = item['quantity'];

                      return Card(
                        color: const Color(0xFF1E1E1E),
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        child: ListTile(
                          leading: const Icon(Icons.eco, color: Colors.amber),
                          title: Text(ing.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          subtitle: Text('${ing.calories} kcal/100g', style: const TextStyle(color: Colors.grey)),
                          trailing: Text('${qty.toStringAsFixed(1)} g', style: const TextStyle(color: Colors.amber, fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildStatColumn(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}