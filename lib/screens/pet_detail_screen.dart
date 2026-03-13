import 'package:flutter/material.dart';
import 'dart:math';
import '../models/pet.dart';
import '../models/nutrition_plan.dart';
import '../services/nutrition_service.dart';
import 'formulator_screen.dart';
import 'diet_detail_screen.dart';

class PetDetailScreen extends StatefulWidget {
  final Pet pet;

  const PetDetailScreen({Key? key, required this.pet}) : super(key: key);

  @override
  State<PetDetailScreen> createState() => _PetDetailScreenState();
}

class _PetDetailScreenState extends State<PetDetailScreen> {
  late Future<List<NutritionPlan>> _plansFuture;

  @override
  void initState() {
    super.initState();
    _refreshPlans();
  }

  void _refreshPlans() {
    setState(() {
      _plansFuture = NutritionService.getPetPlans(widget.pet.id);
    });
  }

  double get _targetKcal {
    if (widget.pet.weight <= 0) return 0.0;
    return (70 * pow(widget.pet.weight, 0.75)).toDouble();
  }

  // MENÚ DE OPCIONES DE LA DIETA (EDITAR / ELIMINAR)
  void _showDietOptions(BuildContext context, NutritionPlan plan) {
    showModalBottomSheet(
      backgroundColor: const Color(0xFF1E1E1E),
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text('Opciones para "${plan.name}"', style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              ListTile(
                leading: const Icon(Icons.visibility, color: Colors.lightBlueAccent),
                title: const Text('Ver Informe Nutricional', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context); // Cierra el menú inferior
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DietDetailScreen(pet: widget.pet, plan: plan),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.edit, color: Colors.amber),
                title: const Text('Editar Dieta', style: TextStyle(color: Colors.white)),
                onTap: () async {
                  Navigator.pop(context); // Cierra el menú inferior
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => FormulatorScreen(pet: widget.pet, existingPlan: plan),
                    ),
                  );
                  _refreshPlans(); // Recarga la lista al volver
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.redAccent),
                title: const Text('Eliminar Dieta', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _confirmDelete(plan); // Abre el cuadro de diálogo de seguridad
                },
              ),
            ],
          ),
        );
      }
    );
  }

  // Cuadro de seguridad antes de borrar
  void _confirmDelete(NutritionPlan plan) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Eliminar Dieta', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
        content: Text('¿Seguro que quieres eliminar definitivamente "${plan.name}"? Esta acción no se puede deshacer.', style: const TextStyle(color: Colors.white)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              Navigator.pop(context);
              final success = await NutritionService.deletePlan(plan.id);
              if (success) {
                _refreshPlans();
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Dieta eliminada correctamente'), backgroundColor: Colors.green));
              } else {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al eliminar'), backgroundColor: Colors.red));
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      )
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: Text('Ficha de ${widget.pet.name}', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  const Icon(Icons.pets, size: 60, color: Colors.amber),
                  const SizedBox(height: 10),
                  Text(widget.pet.name, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                  Text(widget.pet.breed, style: const TextStyle(color: Colors.grey, fontSize: 16)),
                  const Divider(color: Colors.white24, height: 30, thickness: 1),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildInfoColumn('PESO', '${widget.pet.weight} kg'),
                      _buildInfoColumn('RER (Reposo)', '${_targetKcal.toStringAsFixed(0)} kcal'),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            const Text('DIETAS GUARDADAS', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            const Divider(color: Colors.amber, thickness: 1),

            Expanded(
              child: FutureBuilder<List<NutritionPlan>>(
                future: _plansFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: Colors.amber));
                  } else if (snapshot.hasError) {
                    return const Center(child: Text('Error al cargar dietas', style: TextStyle(color: Colors.red)));
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(child: Text('${widget.pet.name} aún no tiene ninguna dieta.', style: const TextStyle(color: Colors.grey)));
                  }

                  final plans = snapshot.data!;

                  return ListView.builder(
                    itemCount: plans.length,
                    itemBuilder: (context, index) {
                      final plan = plans[index];
                      return Card(
                        color: const Color(0xFF1E1E1E),
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          leading: const Icon(Icons.restaurant, color: Colors.amber),
                          title: Text(plan.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          subtitle: Text('Fecha: ${plan.date}', style: const TextStyle(color: Colors.grey)),
                          trailing: const Icon(Icons.more_vert, color: Colors.amber), // Icono de opciones
                          onTap: () => _showDietOptions(context, plan), // ¡Magia!
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                icon: const Icon(Icons.restaurant_menu, color: Colors.black, size: 28),
                label: Text(
                  'FORMULAR DIETA PARA ${widget.pet.name.toUpperCase()}',
                  style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1),
                ),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => FormulatorScreen(pet: widget.pet),
                    ),
                  );
                  _refreshPlans();
                },
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: Colors.amber, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}