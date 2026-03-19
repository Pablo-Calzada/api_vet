import 'package:flutter/material.dart';
import '../models/ingredient.dart';
import '../services/ingredient_service.dart';
import 'dashboard_screen.dart';
import 'client_list_screen.dart';
import 'add_ingredient_screen.dart'; 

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
    try {
      final ingredients = await IngredientService.getIngredients();
      if (mounted) {
        setState(() {
          _ingredients = ingredients;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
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
      
      // --- MAGIA WEB: CENTRAMOS Y LIMITAMOS EL ANCHO ---
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : Center( // 1. Centramos todo el bloque en la pantalla
              child: ConstrainedBox( // 2. Le ponemos el corsé de 1100px
                constraints: const BoxConstraints(maxWidth: 1100),
                child: _ingredients.isEmpty
                    ? const Center(child: Text('La matriz está vacía. Añade el primer alimento.', style: TextStyle(color: Colors.white54, fontSize: 18)))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16), // Espacio arriba y abajo
                        itemCount: _ingredients.length,
                        itemBuilder: (context, index) {
                          final ingredient = _ingredients[index];
                          return Card(
                            color: const Color(0xFF1E1E1E),
                            margin: const EdgeInsets.only(bottom: 12),
                            elevation: 4, // Un poco de sombra para que destaque
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), // Bordes redondeados suaves
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8), // Más aire por dentro
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.amber.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.science, color: Colors.amber),
                              ),
                              title: Text(ingredient.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Text('${ingredient.category} | ${ingredient.calories.toStringAsFixed(0)} kcal/100g', style: const TextStyle(color: Colors.white54, fontSize: 14)),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.edit, color: Colors.amber),
                                onPressed: () {
                                  // TODO: Futura pantalla para editar el ingrediente
                                },
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
            
      // BOTÓN PARA AÑADIR (Flotante abajo a la derecha)
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.amber,
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddIngredientScreen()),
          );

          if (result == true) {
            setState(() => _isLoading = true);
            _loadIngredients(); 
          }
        },
        child: const Icon(Icons.add, color: Colors.black, size: 28),
      ),
    );
  }

  // --- EL MENÚ LATERAL UNIFICADO ---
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
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const DashboardScreen()),
                (route) => false,
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.groups, color: Colors.amber),
            title: const Text('Directorio de Clientes', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ClientListScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.eco, color: Colors.amber),
            title: const Text('Matriz de Ingredientes', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}