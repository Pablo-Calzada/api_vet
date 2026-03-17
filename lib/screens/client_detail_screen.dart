import 'package:flutter/material.dart';
import '../models/client.dart';
import '../models/pet.dart'; // <-- Importamos el modelo de la mascota
import '../services/client_service.dart';
import 'add_patient_screen.dart';
import 'pet_detail_screen.dart'; // <-- ¡OJO! Cambia esto si tu pantalla se llama diet_detail_screen.dart

class ClientDetailScreen extends StatefulWidget {
  final Client client;

  const ClientDetailScreen({Key? key, required this.client}) : super(key: key);

  @override
  State<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends State<ClientDetailScreen> {
  late Future<List<dynamic>> _petsFuture;

  @override
  void initState() {
    super.initState();
    // Pedimos las mascotas al abrir la ficha
    _petsFuture = ClientService.getClientPets(widget.client.id);
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Eliminar Cliente', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
        content: Text('¿Estás seguro de que deseas eliminar a ${widget.client.name}?', style: const TextStyle(color: Colors.white)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await ClientService.deleteClient(widget.client.id);
              if (success) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cliente eliminado'), backgroundColor: Colors.green));
                Navigator.pop(context, true); 
              } else {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al eliminar'), backgroundColor: Colors.red));
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: const Text('Ficha del Cliente', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent, size: 28),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ==========================================
            // 1. DATOS DEL DUEÑO
            // ==========================================
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.amber,
                    child: Icon(Icons.person, size: 50, color: Colors.black),
                  ),
                  const SizedBox(height: 15),
                  Text(widget.client.name, style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  const Divider(color: Colors.white24, thickness: 1),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.phone, color: Colors.amber, size: 20),
                      const SizedBox(width: 8),
                      Text(widget.client.phone, style: const TextStyle(color: Colors.grey, fontSize: 16)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.email, color: Colors.amber, size: 20),
                      const SizedBox(width: 8),
                      Text(widget.client.email, style: const TextStyle(color: Colors.grey, fontSize: 16)),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            
            // ==========================================
            // 2. MASCOTAS ASOCIADAS
            // ==========================================
            const Text('MASCOTAS ASOCIADAS', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            const Divider(color: Colors.amber, thickness: 1),
            
            Expanded(
              child: FutureBuilder<List<dynamic>>(
                future: _petsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: Colors.amber));
                  } else if (snapshot.hasError) {
                    return const Center(child: Text('Error al cargar mascotas', style: TextStyle(color: Colors.red)));
                  } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return _buildEmptyPetsMessage();
                  }

                  final allPets = snapshot.data!;
                  // Filtramos localmente para asegurar que solo salgan las de este cliente
                  final clientPets = allPets.where((pet) => 
                    pet['client_id'].toString() == widget.client.id.toString()
                  ).toList();

                  if (clientPets.isEmpty) {
                    return _buildEmptyPetsMessage();
                  }

                  return ListView.builder(
                    itemCount: clientPets.length,
                    itemBuilder: (context, index) {
                      final petJson = clientPets[index];
                      final petName = petJson['name'] ?? 'Mascota';
                      final petSpecies = petJson['species'] == 'feline' ? 'Gato' : 'Perro';
                      
                      return Card(
                        color: const Color(0xFF2A2A2A),
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.amber.withOpacity(0.2),
                            child: Icon(petJson['species'] == 'feline' ? Icons.pets : Icons.pets, color: Colors.amber),
                          ),
                          title: Text(petName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          subtitle: Text('$petSpecies • ${petJson['breed'] ?? 'Sin raza'}', style: const TextStyle(color: Colors.grey)),
                          trailing: const Icon(Icons.arrow_forward_ios, color: Colors.amber, size: 16),
                          onTap: () {
                            // 1. Convertimos el JSON de Laravel en un objeto Pet
                            final petObject = Pet.fromJson(petJson);

                            // 2. Navegamos a su ficha clínica/calculadora
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                // ¡OJO! Si tu clase se llama de otra forma, cámbialo aquí
                                builder: (context) => PetDetailScreen(pet: petObject),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // ==========================================
            // 3. BOTÓN AÑADIR MASCOTA
            // ==========================================
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                icon: const Icon(Icons.add, color: Colors.black),
                label: const Text('AÑADIR MASCOTA', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
                onPressed: () async { 
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddPatientScreen(
                        clientId: widget.client.id, 
                        clientName: widget.client.name
                      ),
                    ),
                  );

                  // Si se guardó una mascota nueva, recargamos la lista
                  if (result == true) {
                    setState(() {
                      _petsFuture = ClientService.getClientPets(widget.client.id);
                    });
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Mensaje cuando no hay mascotas
  Widget _buildEmptyPetsMessage() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.pets, size: 60, color: Colors.grey.withOpacity(0.3)),
          const SizedBox(height: 10),
          const Text('Este cliente aún no tiene mascotas.', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}