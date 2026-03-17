import 'package:flutter/material.dart';
import '../services/ingredient_service.dart';

class AddIngredientScreen extends StatefulWidget {
  const AddIngredientScreen({Key? key}) : super(key: key);

  @override
  State<AddIngredientScreen> createState() => _AddIngredientScreenState();
}

class _AddIngredientScreenState extends State<AddIngredientScreen> {
  final _nameCtrl = TextEditingController();
  String _selectedCategory = 'Carnes'; 
  bool _isLoading = false;

  final Map<String, TextEditingController> _controllers = {};

  // AHORA SÍ: Las claves coinciden EXACTAMENTE con tu base de datos en Laravel
  final Map<String, Map<String, String>> _formStructure = {
    'Macros (%) y Energía': {
      'calorias': 'Calorías (kcal)', 'proteina_bruta': 'Proteína Bruta', 'grasa_bruta': 'Grasa Bruta',
      'humedad': 'Humedad', 'cenizas': 'Cenizas', 'fibra': 'Fibra'
    },
    'Aminoácidos Esenciales (mg)': {
      'lisina': 'Lisina', 'leucina': 'Leucina', 'arginina': 'Arginina', 'valina': 'Valina',
      'treonina': 'Treonina', 'isoleucina': 'Isoleucina', 'fenilalanina': 'Fenilalanina',
      'metionina': 'Metionina', 'histidina': 'Histidina', 'triptofano': 'Triptófano', 'taurina': 'Taurina'
    },
    'Minerales (mg)': {
      'calcio': 'Calcio', 'fosforo': 'Fósforo', 'hierro': 'Hierro', 'zinc': 'Zinc',
      'potasio': 'Potasio', 'sodio': 'Sodio', 'magnesio': 'Magnesio', 'cobre': 'Cobre'
    },
    'Vitaminas (mg/mcg)': {
      'vitamina_a': 'Vitamina A', 'vitamina_d3': 'Vitamina D3', 'vitamina_e': 'Vitamina E',
      'vitamina_b3': 'B3 (Niacina)', 'vitamina_b12': 'B12', 'vitamina_b6': 'B6',
      'vitamina_b1': 'B1 (Tiamina)', 'vitamina_b2': 'B2 (Riboflavina)', 'vitamina_b5': 'B5 (Ác. Pantoténico)',
      'vitamina_b9': 'B9 (Folato)', 'colina': 'Colina'
    },
    'Ácidos Grasos (g/mg)': {
      'omega_6': 'Omega-6', 'omega_3': 'Omega-3', 'grasas_poliinsaturadas': 'Poliinsaturadas',
      'grasas_monoinsaturadas': 'Monoinsaturadas', 'grasas_saturadas': 'Saturadas'
    }
  };

  @override
  void initState() {
    super.initState();
    _formStructure.values.forEach((section) {
      section.keys.forEach((key) {
        _controllers[key] = TextEditingController(text: '0.0');
      });
    });
  }

  Future<void> _saveIngredient() async {
    if (_nameCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('El nombre es obligatorio'), backgroundColor: Colors.redAccent));
      return;
    }

    setState(() => _isLoading = true);

    // Mapeamos el nombre y la categoría en español
    Map<String, dynamic> payload = {
      'nombre': _nameCtrl.text,
      'tipo_de_alimento': _selectedCategory,
    };

    _controllers.forEach((key, controller) {
      payload[key] = double.tryParse(controller.text) ?? 0.0;
    });

    final success = await IngredientService.createIngredient(payload);

    setState(() => _isLoading = false);

    if (success) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ingrediente guardado en la BD'), backgroundColor: Colors.green));
      Navigator.pop(context, true); 
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al conectar con Laravel'), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: const Text('Añadir Ingrediente', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          IconButton(
            icon: const Icon(Icons.save, size: 28),
            onPressed: _isLoading ? null : _saveIngredient,
          )
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Colors.amber))
        : ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('IDENTIFICACIÓN', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              const Divider(color: Colors.amber),
              TextField(
                controller: _nameCtrl,
                style: const TextStyle(color: Colors.white, fontSize: 18),
                decoration: const InputDecoration(labelText: 'Nombre del alimento (ej. Pechuga de Pollo)', labelStyle: TextStyle(color: Colors.grey)),
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                dropdownColor: const Color(0xFF1E1E1E),
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'Categoría', labelStyle: TextStyle(color: Colors.grey)),
                items: ['Carnes', 'Pescados', 'Vísceras', 'Vegetales', 'Suplementos']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (val) => setState(() => _selectedCategory = val!),
              ),
              const SizedBox(height: 30),

              ..._formStructure.entries.map((section) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(section.key.toUpperCase(), style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                    const Divider(color: Colors.amber),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2, 
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 2.5,
                      ),
                      itemCount: section.value.length,
                      itemBuilder: (context, index) {
                        String key = section.value.keys.elementAt(index);
                        String label = section.value.values.elementAt(index);
                        return TextField(
                          controller: _controllers[key],
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            labelText: label,
                            labelStyle: const TextStyle(color: Colors.grey, fontSize: 12),
                            enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
                            focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.amber)),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 30),
                  ],
                );
              }).toList(),

              SizedBox(
                height: 55,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
                  icon: const Icon(Icons.save, color: Colors.black),
                  label: const Text('GUARDAR INGREDIENTE', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
                  onPressed: _saveIngredient,
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
    );
  }
}