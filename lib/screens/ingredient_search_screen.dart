import 'package:flutter/material.dart';
import '../models/ingredient.dart';
import '../services/ingredient_service.dart';

class IngredientSearchScreen extends StatefulWidget {
  const IngredientSearchScreen({Key? key}) : super(key: key);

  @override
  State<IngredientSearchScreen> createState() => _IngredientSearchScreenState();
}

class _IngredientSearchScreenState extends State<IngredientSearchScreen> {
  List<Ingredient> _allIngredients = [];
  List<Ingredient> _filteredIngredients = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadIngredients();
  }

  Future<void> _loadIngredients() async {
    try {
      final ingredients = await IngredientService.getIngredients();
      setState(() {
        _allIngredients = ingredients;
        _filteredIngredients = ingredients;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _filterIngredients(String query) {
    setState(() {
      _filteredIngredients = _allIngredients
          .where((ing) => ing.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: const Text('Buscar Ingrediente', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              onChanged: _filterIngredients,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Ej. Pechuga de pollo, hígado, ciervo...',
                hintStyle: const TextStyle(color: Colors.grey),
                prefixIcon: const Icon(Icons.search, color: Colors.amber),
                filled: true,
                fillColor: const Color(0xFF1E1E1E),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.amber))
                : _filteredIngredients.isEmpty
                    ? const Center(
                        child: Text('No se encontraron ingredientes.', style: TextStyle(color: Colors.grey)))
                    : ListView.builder(
                        itemCount: _filteredIngredients.length,
                        itemBuilder: (context, index) {
                          final ingredient = _filteredIngredients[index];
                          return ListTile(
                            title: Text(ingredient.name, style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                            subtitle: Text('${ingredient.calories.toStringAsFixed(1)} kcal / 100g', style: const TextStyle(color: Colors.grey)),
                            trailing: IconButton(
                              icon: const Icon(Icons.add_circle_outline, color: Colors.amber),
                              onPressed: () {
                                Navigator.pop(context, ingredient);
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}