import 'package:flutter/material.dart';
import '../models/ingredient.dart';
import '../services/ingredient_service.dart';
import 'dashboard_screen.dart';
import 'client_list_screen.dart';

class IngredientListScreen extends StatefulWidget {
  const IngredientListScreen({Key? key}) : super(key: key);

  @override
  State<IngredientListScreen> createState() => _IngredientListScreenState();
}

class _IngredientListScreenState extends State<IngredientListScreen> {
  List<Ingredient> _ingredients = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadIngredients();
  }

  Future<void> _loadIngredients() async {
    setState(() => _isLoading = true);
    try {
      final ingredients = await IngredientService.getIngredients();
      if (mounted) {
        setState(() {
          _ingredients = ingredients;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _confirmDelete(Ingredient ingredient) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C2C),
        title: const Text('Eliminar Ingrediente', style: TextStyle(color: Colors.redAccent)),
        content: Text('¿Estás seguro de que deseas eliminar "${ingredient.name}" de la base de datos?', style: const TextStyle(color: Colors.white)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCELAR', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              Navigator.pop(context);
              setState(() => _isLoading = true);
              await IngredientService.deleteIngredient(ingredient.id);
              _loadIngredients();
            },
            child: const Text('ELIMINAR'),
          ),
        ],
      ),
    );
  }

  // FORMULARIO SUPREMO (CREAR Y EDITAR)
  void _showIngredientForm({Ingredient? ingredient}) {
    final bool isEditing = ingredient != null;
    bool _isSaving = false;

    // Controladores básicos
    final _nameCtrl = TextEditingController(text: ingredient?.name ?? '');
    final _categoryCtrl = TextEditingController(text: ingredient?.category ?? 'Carne');

    // Mapeo automático de nutrientes (Regla de 0.0 por defecto)
    final Map<String, TextEditingController> _nutrients = {
      // Macros
      'calories': TextEditingController(text: ingredient?.calories.toString() ?? '0.0'),
      'protein': TextEditingController(text: ingredient?.protein.toString() ?? '0.0'),
      'fat': TextEditingController(text: ingredient?.fat.toString() ?? '0.0'),
      'moisture': TextEditingController(text: ingredient?.moisture.toString() ?? '0.0'),
      'ash': TextEditingController(text: ingredient?.ash.toString() ?? '0.0'),
      'fiber': TextEditingController(text: ingredient?.fiber.toString() ?? '0.0'),
      // Aminoácidos
      'lysine': TextEditingController(text: ingredient?.lysine.toString() ?? '0.0'),
      'leucine': TextEditingController(text: ingredient?.leucine.toString() ?? '0.0'),
      'arginine': TextEditingController(text: ingredient?.arginine.toString() ?? '0.0'),
      'valine': TextEditingController(text: ingredient?.valine.toString() ?? '0.0'),
      'threonine': TextEditingController(text: ingredient?.threonine.toString() ?? '0.0'),
      'isoleucine': TextEditingController(text: ingredient?.isoleucine.toString() ?? '0.0'),
      'phenylalanine': TextEditingController(text: ingredient?.phenylalanine.toString() ?? '0.0'),
      'methionine': TextEditingController(text: ingredient?.methionine.toString() ?? '0.0'),
      'histidine': TextEditingController(text: ingredient?.histidine.toString() ?? '0.0'),
      'tryptophan': TextEditingController(text: ingredient?.tryptophan.toString() ?? '0.0'),
      'taurine': TextEditingController(text: ingredient?.taurine.toString() ?? '0.0'),
      // Minerales
      'calcium': TextEditingController(text: ingredient?.calcium.toString() ?? '0.0'),
      'phosphorus': TextEditingController(text: ingredient?.phosphorus.toString() ?? '0.0'),
      'iron': TextEditingController(text: ingredient?.iron.toString() ?? '0.0'),
      'zinc': TextEditingController(text: ingredient?.zinc.toString() ?? '0.0'),
      'potassium': TextEditingController(text: ingredient?.potassium.toString() ?? '0.0'),
      'sodium': TextEditingController(text: ingredient?.sodium.toString() ?? '0.0'),
      'magnesium': TextEditingController(text: ingredient?.magnesium.toString() ?? '0.0'),
      'copper': TextEditingController(text: ingredient?.copper.toString() ?? '0.0'),
      // Vitaminas
      'vitA': TextEditingController(text: ingredient?.vitA.toString() ?? '0.0'),
      'vitD3': TextEditingController(text: ingredient?.vitD3.toString() ?? '0.0'),
      'vitE': TextEditingController(text: ingredient?.vitE.toString() ?? '0.0'),
      'vitB3': TextEditingController(text: ingredient?.vitB3.toString() ?? '0.0'),
      'vitB12': TextEditingController(text: ingredient?.vitB12.toString() ?? '0.0'),
      'vitB6': TextEditingController(text: ingredient?.vitB6.toString() ?? '0.0'),
      'vitB1': TextEditingController(text: ingredient?.vitB1.toString() ?? '0.0'),
      'vitB2': TextEditingController(text: ingredient?.vitB2.toString() ?? '0.0'),
      'vitB5': TextEditingController(text: ingredient?.vitB5.toString() ?? '0.0'),
      'vitB9': TextEditingController(text: ingredient?.vitB9.toString() ?? '0.0'),
      'choline': TextEditingController(text: ingredient?.choline.toString() ?? '0.0'),
      // Ácidos Grasos
      'omega6': TextEditingController(text: ingredient?.omega6.toString() ?? '0.0'),
      'omega3': TextEditingController(text: ingredient?.omega3.toString() ?? '0.0'),
      'polyFat': TextEditingController(text: ingredient?.polyFat.toString() ?? '0.0'),
      'monoFat': TextEditingController(text: ingredient?.monoFat.toString() ?? '0.0'),
      'satFat': TextEditingController(text: ingredient?.satFat.toString() ?? '0.0'),
    };

    // Estructura visual de los bloques ordenados
    final Map<String, List<String>> sections = {
      'Macros (%)': ['calories', 'protein', 'fat', 'moisture', 'ash', 'fiber'],
      'Aminoácidos Esenciales (mg)': ['lysine', 'leucine', 'arginine', 'valine', 'threonine', 'isoleucine', 'phenylalanine', 'methionine', 'histidine', 'tryptophan', 'taurine'],
      'Minerales (mg)': ['calcium', 'phosphorus', 'iron', 'zinc', 'potassium', 'sodium', 'magnesium', 'copper'],
      'Vitaminas (mg/mcg)': ['vitA', 'vitD3', 'vitE', 'vitB3', 'vitB12', 'vitB6', 'vitB1', 'vitB2', 'vitB5', 'vitB9', 'choline'],
      'Ácidos Grasos (g/mg)': ['omega6', 'omega3', 'polyFat', 'monoFat', 'satFat'],
    };

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateModal) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E1E),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: BorderSide(color: Colors.amber.withOpacity(0.5))),
              title: Row(
                children: [
                  Icon(isEditing ? Icons.edit : Icons.add_circle, color: Colors.amber),
                  const SizedBox(width: 10),
                  Text(isEditing ? 'Editar Ingrediente' : 'Nuevo Ingrediente', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
              content: SizedBox(
                width: 600,
                height: MediaQuery.of(context).size.height * 0.7, 
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      TextField(
                        controller: _nameCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Nombre del Ingrediente *', labelStyle: TextStyle(color: Colors.white54), prefixIcon: Icon(Icons.eco, color: Colors.amber), enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white12)), focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.amber))),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _categoryCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'Categoría (ej. Carne, Pescado, Vegetal)', labelStyle: TextStyle(color: Colors.white54), prefixIcon: Icon(Icons.category, color: Colors.amber), enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white12)), focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.amber))),
                      ),
                      const SizedBox(height: 24),
                      const Text('Perfil Nutricional (Valores por 100g de Materia Fresca)', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),

                      ...sections.entries.map((section) {
                        return Card(
                          color: const Color(0xFF2C2C2C),
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Theme(
                            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                            child: ExpansionTile(
                              title: Text(section.key, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
                              iconColor: Colors.amber,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Wrap(
                                    spacing: 16,
                                    runSpacing: 16,
                                    children: section.value.map((key) {
                                      return SizedBox(
                                        width: 130, 
                                        child: TextField(
                                          controller: _nutrients[key],
                                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                          style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
                                          decoration: InputDecoration(
                                            labelText: key.toUpperCase(),
                                            labelStyle: const TextStyle(color: Colors.white54, fontSize: 12),
                                            filled: true,
                                            fillColor: Colors.black26,
                                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                )
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: _isSaving ? null : () => Navigator.pop(context), child: const Text('CANCELAR', style: TextStyle(color: Colors.white54))),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
                  onPressed: _isSaving ? null : () async {
                    if (_nameCtrl.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('El nombre es obligatorio'), backgroundColor: Colors.redAccent));
                      return;
                    }

                    setStateModal(() => _isSaving = true);

                    Map<String, dynamic> dataToSave = {
                      'name': _nameCtrl.text.trim(),
                      'category': _categoryCtrl.text.trim(),
                    };
                    
                    _nutrients.forEach((key, controller) {
                       dataToSave[key] = double.tryParse(controller.text.replaceAll(',', '.')) ?? 0.0;
                    });

                    try {
                      if (isEditing) {
                        await IngredientService.updateIngredient(ingredient.id, dataToSave);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ingrediente actualizado'), backgroundColor: Colors.green));
                      } else {
                        await IngredientService.createIngredient(dataToSave);
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ingrediente creado'), backgroundColor: Colors.green));
                      }
                      Navigator.pop(context);
                      _loadIngredients(); 
                    } catch (e) {
                      setStateModal(() => _isSaving = false);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.redAccent));
                    }
                  },
                  child: _isSaving 
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                      : Text(isEditing ? 'GUARDAR CAMBIOS' : 'AÑADIR INGREDIENTE', style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          }
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: const Text('Matriz de Ingredientes', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      drawer: _buildDrawer(context),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Row(
                        children: [
                          Icon(Icons.menu_book, color: Colors.amber, size: 30),
                          SizedBox(width: 10),
                          Text('Base de Datos Nutricional', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _ingredients.isEmpty
                          ? const Center(child: Text('No hay ingredientes registrados.', style: TextStyle(color: Colors.white54, fontSize: 18)))
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: _ingredients.length,
                              itemBuilder: (context, index) {
                                final ing = _ingredients[index];
                                return Card(
                                  color: const Color(0xFF1E1E1E),
                                  margin: const EdgeInsets.only(bottom: 12),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                    leading: CircleAvatar(
                                      backgroundColor: Colors.amber.withOpacity(0.2),
                                      child: const Icon(Icons.eco, color: Colors.amber),
                                    ),
                                    title: Text(ing.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                                    subtitle: Text('${ing.category} | ${ing.calories} kcal/100g', style: const TextStyle(color: Colors.white54)),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.edit, color: Colors.amber),
                                          tooltip: 'Editar valores',
                                          onPressed: () => _showIngredientForm(ingredient: ing),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete, color: Colors.redAccent),
                                          tooltip: 'Eliminar ingrediente',
                                          onPressed: () => _confirmDelete(ing),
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
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.amber,
        onPressed: () => _showIngredientForm(), 
        child: const Icon(Icons.add, color: Colors.black, size: 28),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF1E1E1E),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.amber),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(Icons.pets, size: 40, color: Colors.black),
                SizedBox(height: 10),
                Text('NUTRICIONE', style: TextStyle(color: Colors.black, fontSize: 24, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard, color: Colors.amber),
            title: const Text('Panel de Control', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const DashboardScreen()), (route) => false);
            },
          ),
          ListTile(
            leading: const Icon(Icons.groups, color: Colors.amber),
            title: const Text('Directorio de Clientes', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ClientListScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.eco, color: Colors.amber),
            title: const Text('Matriz de Ingredientes', style: TextStyle(color: Colors.white)),
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}