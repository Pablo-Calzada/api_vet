import 'package:flutter/material.dart';

class IngredientFormScreen extends StatefulWidget {
  const IngredientFormScreen({Key? key}) : super(key: key);

  @override
  State<IngredientFormScreen> createState() => _IngredientFormScreenState();
}

class _IngredientFormScreenState extends State<IngredientFormScreen> {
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

  // Controladores dinámicos para todos los parámetros
  final Map<String, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    // Inicializamos todos los campos a '0.0' por la Regla de Oro
    for (var list in [_macros, _aminos, _minerals, _vitamins, _fats]) {
      for (var item in list) {
        _controllers[item] = TextEditingController(text: '0.0');
      }
    }
  }

  void _saveIngredient() {
    if (_formKey.currentState!.validate()) {
      // Aquí recolectamos los datos asegurando el 0.0 si el usuario borró algo
      Map<String, double> finalData = {};
      _controllers.forEach((key, controller) {
        finalData[key] = double.tryParse(controller.text) ?? 0.0;
      });

      // TODO: Enviar a Laravel a través de IngredientService
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Guardando ${_nameController.text} con precisión al milímetro...'), backgroundColor: Colors.amber, textColor: Colors.black),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5, // 5 Bloques nutricionales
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
                icon: const Icon(Icons.save),
                label: const Text('GUARDAR EN BASE DE DATOS'),
                onPressed: _saveIngredient,
              ),
            )
          ],
        ),
        body: Form(
          key: _formKey,
          child: Column(
            children: [
              // PANEL SUPERIOR: Nombre, Tipo y Alertas Inteligentes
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
              
              // ALERTAS INTELIGENTES DEPENDIENDO DEL TIPO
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

              // ÁREA DE PESTAÑAS (TABS) PARA LOS DATOS TÉCNICOS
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

  // Constructor automático de la cuadrícula para PC
  Widget _buildGridForm(List<String> fields) {
    return GridView.builder(
      padding: const EdgeInsets.all(24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4, // 4 columnas ideales para pantallas de PC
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
          onChanged: (value) {
            // Si el usuario borra todo, la regla exige 0.0 al guardar, pero lo dejamos limpiar la celda mientras escribe
          },
        );
      },
    );
  }
}