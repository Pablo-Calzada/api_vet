import 'package:flutter/material.dart';
import '../models/ingredient.dart';
import '../services/ingredient_service.dart';
import '../theme/app_theme.dart';

class IngredientSearchScreen extends StatefulWidget {
  const IngredientSearchScreen({super.key});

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

  void _loadIngredients() async {
    final ingredients = await IngredientService.getIngredients();
    if (!mounted) return;
    setState(() {
      _allIngredients = ingredients;
      _filteredIngredients = ingredients;
      _isLoading = false;
    });
  }

  // Función experta para quitar tildes y facilitar la búsqueda
  String _normalizeText(String text) {
    String normalized = text.toLowerCase();
    const withDia = 'áéíóúüñ';
    const withoutDia = 'aeiouun';
    for (int i = 0; i < withDia.length; i++) {
      normalized = normalized.replaceAll(withDia[i], withoutDia[i]);
    }
    return normalized;
  }

  void _filterIngredients(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredIngredients = _allIngredients;
      } else {
        final normalizedQuery = _normalizeText(query);
        _filteredIngredients = _allIngredients.where((ing) {
          final normalizedName = _normalizeText(ing.name);
          return normalizedName.contains(normalizedQuery);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.black,
      appBar: AppBar(
        title: const Text('Buscar Ingrediente', style: TextStyle(color: AppTheme.black, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.gold,
        iconTheme: const IconThemeData(color: AppTheme.black),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: _filterIngredients,
              style: const TextStyle(color: AppTheme.white),
              decoration: InputDecoration(
                hintText: 'Ej. Pechuga de pollo, higado, ciervo...',
                hintStyle: const TextStyle(color: Colors.white54),
                prefixIcon: const Icon(Icons.search, color: AppTheme.gold),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.white24),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: AppTheme.gold),
                ),
                filled: true,
                fillColor: AppTheme.grey,
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppTheme.gold))
                : _filteredIngredients.isEmpty
                    ? const Center(child: Text('No se encontraron ingredientes.', style: TextStyle(color: Colors.white54)))
                    : ListView.builder(
                        itemCount: _filteredIngredients.length,
                        itemBuilder: (context, index) {
                          final ing = _filteredIngredients[index];
                          return ListTile(
                            title: Text(ing.name, style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold)),
                            subtitle: Text('${ing.calories} kcal / 100g', style: const TextStyle(color: Colors.white70)),
                            trailing: const Icon(Icons.add_circle_outline, color: AppTheme.gold),
                            onTap: () {
                              Navigator.pop(context, ing); 
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}