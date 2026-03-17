import 'package:flutter/material.dart';
import '../models/ingredient.dart';
import '../theme/app_theme.dart';

class IngredientDetailScreen extends StatelessWidget {
    final Ingredient ingredient;

    const IngredientDetailScreen({super.key, required this.ingredient});

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            backgroundColor: AppTheme.black,
            appBar: AppBar(
                title: Text(ingredient.name, style: const TextStyle(color: AppTheme.black, fontWeight: FontWeight.bold)),
                backgroundColor: AppTheme.gold,
                iconTheme: const IconThemeData(color: AppTheme.black),
            ),
            body: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                        // Cabecera de calorías
                        Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                                color: AppTheme.grey,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppTheme.gold.withOpacity(0.5)),
                            ),
                            child: Column(
                                children: [
                                    const Text('ENERGÍA METABOLIZABLE', style: TextStyle(color: AppTheme.white, fontSize: 14, letterSpacing: 1.2)),
                                    const SizedBox(height: 8),
                                    Text('${ingredient.calories} kcal', style: const TextStyle(color: AppTheme.gold, fontSize: 32, fontWeight: FontWeight.bold)),
                                    const  Text('por cada 100g', style: TextStyle(color: Colors.white54, fontSize: 12)),
                                ],
                            ),
                        ),
                        const SizedBox(height: 24),

                        // Bloque 1: Macros
                        _buildDataBlock('Macros (%)', [
                            _RowData('Proteína Bruta', '${ingredient.protein}'),
                            _RowData('Grasa Bruta', '${ingredient.fat}'),
                            _RowData('Humedad', '${ingredient.moisture}'),
                            _RowData('Cenizas (Ash)', '${ingredient.ash}'),
                            _RowData('Fibra', '${ingredient.fiber}'),
                        ]),

                        // Bloque 2: Aminoácidos Esenciales
                        _buildDataBlock('Aminoácidos Esenciales (mg)', [
                            _RowData('Lisina', '${ingredient.lysine}'),
                            _RowData('Leucina', '${ingredient.leucine}'),
                            _RowData('Arginina', '${ingredient.arginine}'),
                            _RowData('Valina', '${ingredient.valine}'),
                            _RowData('Treonina', '${ingredient.threonine}'),
                            _RowData('Isoleucina', '${ingredient.isoleucine}'),
                            _RowData('Fenilalanina', '${ingredient.phenylalanine}'),
                            _RowData('Metionina', '${ingredient.methionine}'),
                            _RowData('Histidina', '${ingredient.histidine}'),
                            _RowData('Triptófano', '${ingredient.tryptophan}'),
                            _RowData('Taurina', '${ingredient.taurine}'),
                        ]),

                        // Bloque 3: Minerales
                        _buildDataBlock('Minerales (mg)', [
                            _RowData('Calcio', '${ingredient.calcium}'),
                            _RowData('Fósforo', '${ingredient.phosphorus}'),
                            _RowData('Hierro', '${ingredient.iron}'),
                            _RowData('Zinc', '${ingredient.zinc}'),
                            _RowData('Potasio', '${ingredient.potassium}'),
                            _RowData('Sodio', '${ingredient.sodium}'),
                            _RowData('Magnesio', '${ingredient.magnesium}'),
                            _RowData('Cobre', '${ingredient.copper}'),
                        ]),

                        // Bloque 4: Vitaminas
                        _buildDataBlock('Vitaminas (mg/mcg)', [
                            _RowData('Vitamina A', '${ingredient.vitaminA}'),
                            _RowData('Vitamina D3', '${ingredient.vitaminD3}'),
                            _RowData('Vitamina E', '${ingredient.vitaminE}'),
                            _RowData('B3 (Niacina)', '${ingredient.vitaminB3}'),
                            _RowData('B12', '${ingredient.vitaminB12}'),
                            _RowData('B6', '${ingredient.vitaminB6}'),
                            _RowData('B1 (Tiamina)', '${ingredient.vitaminB1}'),
                            _RowData('B2 (Riboflavina)', '${ingredient.vitaminB2}'),
                            _RowData('B5 (Ácido Pantoténico)', '${ingredient.vitaminB5}'),
                            _RowData('Colina', '${ingredient.choline}'),
                        ]),

                        // Bloque 5: Ácidos Grasos
                        _buildDataBlock('Ácidos Grasos (g/mg)', [
                            _RowData('Omega-6 (Linoleico)', '${ingredient.omega6}'),
                            _RowData('Omega-3 (EPA/DHA/ALA)', '${ingredient.omega3}'),
                            _RowData('Grasas Poliinsaturadas', '${ingredient.polyunsaturatedFats}'),
                            _RowData('Grasas Monoinsaturadas', '${ingredient.monounsaturatedFats}'),
                            _RowData('Grasas Saturadas', '${ingredient.saturatedFats}'),
                        ]),

                        const SizedBox(height: 32),
                    ],
                ),
            ),
        );
    }

    Widget _buildDataBlock(String title, List<_RowData> data) {
        return Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
                color: AppTheme.grey,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.white.withOpacity(0.1)),
            ),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                    Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: const BoxDecoration(
                            color: AppTheme.gold,
                            borderRadius: BorderRadius.only(topLeft: Radius.circular(7), topRight: Radius.circular(7)),
                        ),
                        child: Text(title, style: const TextStyle(color: AppTheme.black, fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                    Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                            children: data.map((item) => Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                        Text(item.label, style: const TextStyle(color: AppTheme.white)),
                                        Text(item.value, style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold)),
                                    ],
                                ),
                            )).toList(),
                        ),
                    )
                ],
            ),
        );
    }
}

class _RowData {
    final String label;
    final String value;
    _RowData(this.label, this.value);
}