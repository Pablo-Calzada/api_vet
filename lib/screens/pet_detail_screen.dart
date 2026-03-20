import 'package:flutter/material.dart';
import 'dart:math'; // Importante para la fórmula de las calorías
import 'formulator_screen.dart';

class PetDetailScreen extends StatefulWidget {
  final dynamic client;
  final dynamic pet;

  const PetDetailScreen({Key? key, this.client, this.pet}) : super(key: key);

  @override
  State<PetDetailScreen> createState() => _PetDetailScreenState();
}

class _PetDetailScreenState extends State<PetDetailScreen> {
  final List<Map<String, dynamic>> _medicalHistory = [
    {
      'icon': Icons.warning_amber_rounded,
      'color': Colors.redAccent,
      'title': 'Alergias Conocidas',
      'content': 'Intolerancia severa a la proteína de pollo. Causa dermatitis atópica.',
    },
    {
      'icon': Icons.monitor_heart,
      'color': Colors.lightBlue,
      'title': 'Patologías',
      'content': 'Leve sobrepeso. Artrosis en cadera derecha diagnosticada en 2024.',
    },
    {
      'icon': Icons.vaccines,
      'color': Colors.greenAccent,
      'title': 'Última Analítica',
      'content': 'Realizada el 15/02/2026. Valores hepáticos y renales dentro de la normalidad.',
    },
  ];

  void _deleteRecord(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C2C),
        title: const Text('Eliminar Registro', style: TextStyle(color: Colors.redAccent)),
        content: const Text('¿Estás seguro de que deseas eliminar este registro médico?', style: TextStyle(color: Colors.white)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCELAR', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              setState(() => _medicalHistory.removeAt(index));
              Navigator.pop(context);
            },
            child: const Text('ELIMINAR'),
          ),
        ],
      ),
    );
  }

  void _showRecordForm({int? index}) {
    final bool isEditing = index != null;
    final _titleController = TextEditingController(text: isEditing ? _medicalHistory[index!]['title'] : '');
    final _contentController = TextEditingController(text: isEditing ? _medicalHistory[index!]['content'] : '');
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C2C),
        title: Text(isEditing ? 'Editar Registro' : 'Nuevo Registro', style: const TextStyle(color: Colors.amber)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _titleController, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Título', labelStyle: TextStyle(color: Colors.amber))),
            const SizedBox(height: 10),
            TextField(controller: _contentController, maxLines: 3, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Descripción', labelStyle: TextStyle(color: Colors.amber))),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCELAR', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
            onPressed: () {
              setState(() {
                final newRecord = {
                  'icon': Icons.medical_information,
                  'color': Colors.lightBlue,
                  'title': _titleController.text,
                  'content': _contentController.text,
                };
                if (isEditing) _medicalHistory[index!] = newRecord;
                else _medicalHistory.add(newRecord);
              });
              Navigator.pop(context);
            },
            child: const Text('GUARDAR'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // --- EXTRACCIÓN SÚPER SEGURA ---
    dynamic getVal(dynamic obj, String keyEs, String keyEn) {
      if (obj == null) return null;
      if (obj is Map) return obj[keyEs] ?? obj[keyEn];
      try {
        if (keyEn == 'name') return obj.nombre ?? obj.name;
        if (keyEn == 'weight') return obj.peso ?? obj.weight;
        if (keyEn == 'breed') return obj.raza ?? obj.breed;
        if (keyEn == 'species') return obj.especie ?? obj.species;
      } catch (_) {}
      return null;
    }

    // Función exclusiva para leer números sin que Flutter se cuelgue
    double parseDoubleSafely(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    final String petName = getVal(widget.pet, 'nombre', 'name') ?? 'Mascota';
    final String clientName = getVal(widget.client, 'nombre', 'name') ?? 'Cliente';
    final String petBreed = getVal(widget.pet, 'raza', 'breed') ?? 'Desconocida';
    final String petSpecies = getVal(widget.pet, 'especie', 'species') ?? 'Desconocida';
    
    // Leemos el peso exacto (Si viene nulo o da error, ponemos 0.0)
    final double exactWeight = parseDoubleSafely(getVal(widget.pet, 'peso', 'weight'));

    // Cálculo del RER (Requerimiento Energético en Reposo): 70 * Peso^0.75
    final double rer = exactWeight > 0 ? (70 * pow(exactWeight, 0.75)).toDouble() : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: Text('Ficha Clínica - $petName', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100), 
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                _buildHeader(petName, clientName, petSpecies, petBreed, exactWeight),
                const SizedBox(height: 30),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 1, child: _buildMedicalSection()),
                    const SizedBox(width: 30),
                    Expanded(flex: 1, child: _buildNutritionSection(rer)), // Pasamos el cálculo al panel derecho
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(String name, String owner, String species, String breed, double weight) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.amber.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          const CircleAvatar(radius: 40, backgroundColor: Colors.amber, child: Icon(Icons.pets, size: 40, color: Colors.black)),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                Text('Dueño/a: $owner | $species | $breed', style: const TextStyle(color: Colors.white54, fontSize: 16)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('Peso Actual', style: TextStyle(color: Colors.white54)),
              Text('${weight.toStringAsFixed(1)} kg', style: const TextStyle(color: Colors.amber, fontSize: 28, fontWeight: FontWeight.bold)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildMedicalSection() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Historial Médico', style: TextStyle(color: Colors.amber, fontSize: 22, fontWeight: FontWeight.bold)),
            IconButton(icon: const Icon(Icons.add_circle, color: Colors.amber), onPressed: () => _showRecordForm()),
          ],
        ),
        const SizedBox(height: 16),
        ...List.generate(_medicalHistory.length, (index) {
          final record = _medicalHistory[index];
          return _buildMedicalCard(
            icon: record['icon'],
            color: record['color'],
            title: record['title'],
            content: record['content'],
            onEdit: () => _showRecordForm(index: index),
            onDelete: () => _deleteRecord(index),
          );
        }),
      ],
    );
  }

  Widget _buildNutritionSection(double rer) {
    // Dietas de prueba simuladas (hasta que conectemos con Laravel)
    final List<Map<String, String>> _savedDiets = [
      {'name': 'Dieta Pollo y Zanahoria', 'date': '18/03/2026', 'kcal': '650 kcal'},
      {'name': 'Dieta Transición Pescado', 'date': '05/02/2026', 'kcal': '610 kcal'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.restaurant, color: Colors.amber),
            SizedBox(width: 10),
            Text('Gestión Nutricional', style: TextStyle(color: Colors.amber, fontSize: 22, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 16),
        
        // REQUERIMIENTO ENERGÉTICO
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.white12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.bolt, color: Colors.amber, size: 20),
                  SizedBox(width: 8),
                  Text('Requerimiento Energético Base', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                rer > 0 ? '${rer.toStringAsFixed(0)} kcal / día' : 'Introduce el peso para calcular.', 
                style: TextStyle(color: rer > 0 ? Colors.amber : Colors.white54, fontSize: 28, fontWeight: FontWeight.bold)
              ),
              const SizedBox(height: 4),
              const Text('Fórmula estándar (RER) basada en el peso actual.', style: TextStyle(color: Colors.white54, fontSize: 12)),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // HISTORIAL DE DIETAS
        const Text('Dietas Formuladas', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        ..._savedDiets.map((dieta) => Card(
          color: const Color(0xFF1E1E1E),
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: const CircleAvatar(backgroundColor: Colors.black26, child: Icon(Icons.receipt_long, color: Colors.amber)),
            title: Text(dieta['name']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            subtitle: Text('Formulada el ${dieta['date']} | ${dieta['kcal']}', style: const TextStyle(color: Colors.white54)),
            trailing: IconButton(
              icon: const Icon(Icons.remove_red_eye, color: Colors.amber),
              onPressed: () {
                // TODO: Abrir el Formulador en modo "Ver/Editar"
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Abriendo dieta...')));
              },
            ),
          ),
        )).toList(),

        const SizedBox(height: 24),

        // BOTÓN CREAR NUEVA DIETA
        SizedBox(
          width: double.infinity,
          height: 60,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => FormulatorScreen(pet: widget.pet))),
            icon: const Icon(Icons.calculate, size: 28),
            label: const Text('FORMULAR NUEVA DIETA', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 1.5)),
          ),
        ),
      ],
    );
  }

  Widget _buildMedicalCard({required IconData icon, required Color color, required String title, required String content, required VoidCallback onEdit, required VoidCallback onDelete}) {
    return Card(
      color: const Color(0xFF1E1E1E),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        subtitle: Text(content, style: const TextStyle(color: Colors.white70)),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: Colors.white54),
          onSelected: (val) => val == 'edit' ? onEdit() : onDelete(),
          itemBuilder: (ctx) => [
            const PopupMenuItem(value: 'edit', child: Text('Editar')),
            const PopupMenuItem(value: 'delete', child: Text('Eliminar', style: TextStyle(color: Colors.redAccent))),
          ],
        ),
      ),
    );
  }
}