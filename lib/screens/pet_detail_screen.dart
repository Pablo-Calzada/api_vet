import 'package:flutter/material.dart';
import 'dart:math';
import '../models/pet.dart';
import 'formulator_screen.dart';

class PetDetailScreen extends StatefulWidget {
    final Pet pet;

    const PetDetailScreen({Key? key, required this.pet}) : super(key: key);

    // Calculamos el RER directamente en su ficha
    double get _targetKcal {
        if (pet.weight <= 0) return 0.0;
        return (70 * pow(pet.weight, 0.75)).toDouble();
    }

    @override
    Widget build(BuildContext context) {
        return Scaffold(
            backgroundColor: const Color(0xFF121212),
            appBar: AppBar(
                backgroundColor: Colors.amber,
                title. Text('Ficha de ${pet.name}', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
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
                                    Text(pet.name, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                                    Text(pet.breed, style: const TextStyle(color: Colors.grey, fontSize: 16)),
                                    const Divider(color: Colors.white24, height: 30, thickness: 1),
                                    Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                                        children: [
                                            _buildInfoColumn('PESO', '${pet.weight} kg'),
                                            _buildInfoColumn('RER (Reposo)'), '${_targetKcal.toStringAsFixed(0)} kcal)',
                                        ],
                                    ),
                                ],
                            ),
                        ),

                        const Spacer(),

                        // BOTÓN PARA IR AL FORMULADOR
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
                                    'FORMULAR DIETA PARA ${pet.name.toUpperCase()}',
                                    style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1),
                                ),
                                onPressed () {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(builder: (context) => const FormulatorScreen()),
                                    );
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