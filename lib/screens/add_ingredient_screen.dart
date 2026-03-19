import 'package:flutter/material.dart';
import '../services/ingredient_service.dart'; // Importamos tu servicio

class AddIngredientScreen extends StatefulWidget {
  const AddIngredientScreen({Key? key}) : super(key: key);

  @override
  State<AddIngredientScreen> createState() => _AddIngredientScreenState();
}

class _AddIngredientScreenState extends State<AddIngredientScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final TextEditingController _nameController = TextEditingController();
  String _selectedType = 'Carnes';
  final List<String> _ingredientTypes = ['Carnes', 'Huesos Carnosos / Carcasas', 'Pescados', 'Órganos', 'Vegetales', 'Suplementos'];

  // ESTRUCTURA ESTRICTA DE NUTRIENTES (Manteniendo el orden de NUTRICIONE)
  final List<String> _macros = ['Calorías (kcal)', 'Proteína Bruta', 'Grasa Bruta', 'Humedad', 'Cenizas', 'Fibra'];
  final List<String> _aminos = ['Lisina', 'Leucina', 'Arginina', 'Valina', 'Treonina', 'Isoleucina', 'Fenilalanina', 'Metionina', 'Histidina', 'Triptófano', 'Taurina'];
  final List<String> _minerals = ['Calcio', 'Fósforo', 'Hierro', 'Zinc', 'Potasio', 'Sodio', 'Magnesio', 'Cobre'];
  final List<String> _vitamins = ['Vitamina A', 'Vitamina D3', 'Vitamina E', 'Vitamina B3', 'Vitamina B12', 'Vitamina B6', 'Vitamina B1', 'Vitamina B2', 'Vitamina B5', 'Vitamina B9', 'Colina'];
  final List<String> _fats = ['Omega-6', 'Omega-3', 'Grasas Poliinsaturadas', 'Grasas Monoinsaturadas', 'Grasas Saturadas'];

  final Map<String, TextEditingController> _controllers = {};
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // La Regla de Oro: Inicializamos todos los campos a '0.0'
    for (var list in [_macros, _aminos, _minerals, _vitamins, _fats]) {
      for (var item in list) {
        _controllers[item] = TextEditingController(text: '0.0');
      }
    }
  }

  // --- ESTA ES LA FUNCIÓN QUE HEMOS CONECTADO CON TU SERVICIO ---
  Future<void> _saveIngredient() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);
      
      // 1. Recolectamos los datos y aseguramos el 0.0 matemáticamente
      Map<String, double> values = {};
      _controllers.forEach((key, controller) {
        values[key] = double.tryParse(controller.text) ?? 0.0;
      });

      // 2. Traducción a las columnas exactas de la BD en Laravel
      // (OJO: Ajusta estos nombres si en tu base de datos de Laravel se llaman diferente)
      Map<String, dynamic> dataToSave = {
        'nombre': _nameController.text,
        'tipo_de_alimento': _selectedType,
        'precio': 0.0, 
        
        // MACROS
        'calorias': values['Calorías (kcal)'],
        'proteina_bruta': values['Proteína Bruta'],
        'grasa_bruta': values['Grasa Bruta'],
        'humedad': values['Humedad'],
        'cenizas': values['Cenizas'],
        'fibra': values['Fibra'],
        
        // AMINOÁCIDOS
        'lisina': values['Lisina'],
        'leucina': values['Leucina'],
        'arginina': values['Arginina'],
        'valina': values['Valina'],
        'treonina': values['Treonina'],
        'isoleucina': values['Isoleucina'],
        'fenilalanina': values['Fenilalanina'],
        'metionina': values['Metionina'],
        'histidina': values['Histidina'],
        'triptofano': values['Triptófano'],
        'taurina': values['Taurina'],
        
        // MINERALES
        'calcio': values['Calcio'],
        'fosforo': values['Fósforo'],
        'hierro': values['Hierro'],
        'zinc': values['Zinc'],
        'potasio': values['Potasio'],
        'sodio': values['Sodio'],
        'magnesio': values['Magnesio'],
        'cobre': values['Cobre'],
        
        // VITAMINAS
        'vitamina_a': values['Vitamina A'],
        'vitamina_d3': values['Vitamina D3'],
        'vitamina_e': values['Vitamina E'],
        'vitamina_b3': values['Vitamina B3'],
        'vitamina_b12': values['Vitamina B12'],
        'vitamina_b6': values['Vitamina B6'],
        'vitamina_b1': values['Vitamina B1'],
        'vitamina_b2': values['Vitamina B2'],
        'vitamina_b5': values['Vitamina B5'],
        'vitamina_b9': values['Vitamina B9'],
        'colina': values['Colina'],
        
        // GRASAS
        'omega_6': values['Omega-6'],
        'omega_3': values['Omega-3'],
        'grasas_poliinsaturadas': values['Grasas Poliinsaturadas'],
        'grasas_monoinsaturadas': values['Grasas Monoinsaturadas'],
        'grasas_saturadas': values['Grasas Saturadas'],
      };

      // 3. Enviamos a Laravel usando tu función createIngredient
      bool success = await IngredientService.createIngredient(dataToSave);

      if (mounted) {
        setState(() => _isSaving = false);
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('¡Ingrediente guardado con éxito!'), backgroundColor: Colors.green),
          );
          // Devolvemos true para que la lista del almacén se recargue sola
          Navigator.pop(context, true);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Error al guardar. Revisa la consola o Laravel.'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        backgroundColor: const Color(0xFF121212),
        appBar: AppBar(
          backgroundColor: Colors.amber,
          title: const Text('Añadir Ingrediente a la Matriz', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          iconTheme: const IconThemeData(color: Colors.black),
          bottom: const TabBar(
            isScrollable: true,
            labelColor: Colors.black,
            unselectedLabelColor: Colors.black54,
            indicatorColor: Colors.black,
            indicatorWeight: 4,
            tabs: [
              Tab(text: 'MACROS (%)'),
              Tab(text: 'AMINOÁCIDOS (mg)'),
              Tab(text: 'MINERALES (mg)'),
              Tab(text: 'VITAMINAS (mg/mcg)'),
              Tab(text: 'ÁCIDOS GRASOS (g/mg)'),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.amber),
                icon: _isSaving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.amber, strokeWidth: 2)) : const Icon(Icons.save),
                label: Text(_isSaving ? 'GUARDANDO...' : 'GUARDAR EN BASE DE DATOS'),
                onPressed: _isSaving ? null : _saveIngredient,
              ),
            )
          ],
        ),
        body: Form(
          key: _formKey,
          child: Column(
            children: [
              // PANEL SUPERIOR: Nombre, Tipo y Alertas
              Container(
                padding: const EdgeInsets.all(20),
                color: const Color(0xFF1E1E1E),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _nameController,
                        style: const TextStyle(color: Colors.white, fontSize: 20),
                        decoration: const InputDecoration(
                          labelText: 'Nombre del Ingrediente (Ej: Carcasa de Pollo)',
                          labelStyle: TextStyle(color: Colors.amber),
                          enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.amber)),
                          focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.amber, width: 2)),
                        ),
                        validator: (value) => value!.isEmpty ? 'Requerido' : null,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      flex: 1,
                      child: DropdownButtonFormField<String>(
                        value: _selectedType,
                        dropdownColor: const Color(0xFF2C2C2C),
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Tipo de Alimento',
                          labelStyle: TextStyle(color: Colors.amber),
                          enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.amber)),
                        ),
                        items: _ingredientTypes.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
                        onChanged: (value) => setState(() => _selectedType = value!),
                      ),
                    ),
                  ],
                ),
              ),
              
              // ALERTAS INTELIGENTES
              if (_selectedType == 'Huesos Carnosos / Carcasas')
                Container(
                  width: double.infinity,
                  color: Colors.redAccent.withOpacity(0.2),
                  padding: const EdgeInsets.all(12),
                  child: const Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
                      SizedBox(width: 10),
                      Text('ATENCIÓN: Alimento con hueso. Asegure alta precisión en los valores de Calcio y Fósforo.', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              if (_selectedType == 'Pescados')
                Container(
                  width: double.infinity,
                  color: Colors.blueAccent.withOpacity(0.2),
                  padding: const EdgeInsets.all(12),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.lightBlue),
                      SizedBox(width: 10),
                      Text('RECOMENDACIÓN: Alimento marino. Priorice el desglose de EPA/DHA en el bloque de Omega-3.', style: TextStyle(color: Colors.lightBlue, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),

              // PESTAÑAS (TABS)
              Expanded(
                child: TabBarView(
                  children: [
                    _buildGridForm(_macros),
                    _buildGridForm(_aminos),
                    _buildGridForm(_minerals),
                    _buildGridForm(_vitamins),
                    _buildGridForm(_fats),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGridForm(List<String> fields) {
    return GridView.builder(
      padding: const EdgeInsets.all(24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4, 
        childAspectRatio: 3,
        crossAxisSpacing: 20,
        mainAxisSpacing: 20,
      ),
      itemCount: fields.length,
      itemBuilder: (context, index) {
        String fieldName = fields[index];
        return TextFormField(
          controller: _controllers[fieldName],
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            labelText: fieldName,
            labelStyle: const TextStyle(color: Colors.grey),
            filled: true,
            fillColor: const Color(0xFF1E1E1E),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.amber)),
          ),
        );
      },
    );
  }
}