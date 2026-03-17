import 'package:flutter/material.dart';
import '../models/pet.dart';
import '../services/pet_service.dart';
import '../theme/app_theme.dart';
import 'add_patient_screen.dart';
import 'pet_detail_screen.dart';

class PatientsScreen extends StatefulWidget {
  const PatientsScreen({super.key});

  @override
  State<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends State<PatientsScreen> {
  late Future<List<Pet>> _petsFuture;

  @override
  void initState() {
    super.initState();
    _petsFuture = PetService.getPets();
  }

  // Función auxiliar para mostrar el icono correcto según la especie
  IconData _getSpeciesIcon(String species) {
    switch (species.toLowerCase()) {
      case 'feline':
      case 'cat':
        return Icons.pets; // Gato
      case 'ferret':
        return Icons.cruelty_free; // Hurón
      case 'canine':
      case 'dog':
      default:
        return Icons.pets; // Perro
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.black,
      appBar: AppBar(
        title: const Text('Mis Pacientes', style: TextStyle(color: AppTheme.black, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.gold,
        iconTheme: const IconThemeData(color: AppTheme.black),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.gold,
        child: const Icon(Icons.add, color: AppTheme.black),
        onPressed: () async {
          // Viajamos al formulario y esperamos la respuesta
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddPatientScreen(
              clientId: 1, 
              clientName: 'Cliente por Defecto',
)           ),
          );
          
          // Si el resultado es true (se guardó con éxito), recargamos la lista
          if (result == true) {
            setState(() {
              _petsFuture = PetService.getPets();
            });
          }
        },
      ),
      body: FutureBuilder<List<Pet>>(
        future: _petsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.gold));
          } else if (snapshot.hasError) {
            return const Center(child: Text('Error al cargar pacientes', style: TextStyle(color: Colors.red)));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay pacientes registrados.', style: TextStyle(color: AppTheme.white)));
          }

          final pets = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: pets.length,
            itemBuilder: (context, index) {
              final pet = pets[index];
              return Card(
                color: AppTheme.grey,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: AppTheme.gold.withOpacity(0.3), width: 1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.gold.withOpacity(0.2),
                    child: Icon(_getSpeciesIcon(pet.species), color: AppTheme.gold),
                  ),
                  title: Text(pet.name, style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, fontSize: 18)),
                  subtitle: Text('${pet.breed} • ${pet.weight} kg', style: const TextStyle(color: AppTheme.white)),
                  trailing: const Icon(Icons.arrow_forward_ios, color: AppTheme.gold, size: 16),
                  onTap: () {
                    // ¡AQUÍ ESTÁ LA MAGIA! Navegamos a la ficha del paciente
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PetDetailScreen(pet: pet),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}