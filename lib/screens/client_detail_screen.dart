import 'package:flutter/material.dart';
import 'pet_detail_screen.dart'; 

class ClientDetailScreen extends StatefulWidget {
  final dynamic client;

  const ClientDetailScreen({Key? key, this.client}) : super(key: key);

  @override
  State<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends State<ClientDetailScreen> {
  List<dynamic> _realPets = [];

  @override
  void initState() {
    super.initState();
    // 🔍 RADAR ACTIVADO: Esto imprimirá los datos exactos en tu terminal
    print('=================================');
    print('DATOS DEL CLIENTE RECIBIDOS:');
    print(widget.client);
    print('=================================');
    
    _extractRealPets();
  }

  void _extractRealPets() {
    try {
      if (widget.client is Map) {
        _realPets = widget.client['mascotas'] ?? widget.client['pets'] ?? [];
      } else {
        try {
          if (widget.client.mascotas != null) _realPets = widget.client.mascotas;
        } catch (_) {
          try {
            if (widget.client.pets != null) _realPets = widget.client.pets;
          } catch (_) {}
        }
      }
    } catch (e) {
      _realPets = [];
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // --- EXTRACCIÓN SÚPER BLINDADA: NOMBRE, TELÉFONO Y EMAIL ---
    String clientName = 'Cliente sin nombre';
    String clientPhone = 'Sin teléfono';
    String clientEmail = 'Sin email';

    if (widget.client != null) {
      if (widget.client is Map) {
        // Red de arrastre para Mapas/JSON (Incluye objetos anidados 'user')
        clientName = widget.client['name'] ?? widget.client['nombre'] ?? 
                     (widget.client['user'] != null ? widget.client['user']['name'] : null) ?? 'Cliente sin nombre';
                     
        clientPhone = widget.client['phone'] ?? widget.client['telefono'] ?? widget.client['movil'] ?? widget.client['celular'] ?? 
                      (widget.client['user'] != null ? widget.client['user']['phone'] ?? widget.client['user']['telefono'] : null) ?? 'Sin teléfono';
                      
        clientEmail = widget.client['email'] ?? widget.client['correo'] ?? widget.client['mail'] ?? 
                      (widget.client['user'] != null ? widget.client['user']['email'] ?? widget.client['user']['correo'] : null) ?? 'Sin email';
      } else {
        // 1. Escudos para el NOMBRE (Objetos)
        try { if (widget.client.name != null) clientName = widget.client.name.toString(); } catch (_) {}
        if (clientName == 'Cliente sin nombre') {
          try { if (widget.client.nombre != null) clientName = widget.client.nombre.toString(); } catch (_) {}
        }
        if (clientName == 'Cliente sin nombre') {
          try { if (widget.client.user != null && widget.client.user.name != null) clientName = widget.client.user.name.toString(); } catch (_) {}
        }

        // 2. Escudos para el TELÉFONO (Objetos)
        try { if (widget.client.phone != null) clientPhone = widget.client.phone.toString(); } catch (_) {}
        if (clientPhone == 'Sin teléfono') {
          try { if (widget.client.telefono != null) clientPhone = widget.client.telefono.toString(); } catch (_) {}
        }
        if (clientPhone == 'Sin teléfono') {
          try { if (widget.client.movil != null) clientPhone = widget.client.movil.toString(); } catch (_) {}
        }
        if (clientPhone == 'Sin teléfono') {
          try { if (widget.client.user != null && widget.client.user.phone != null) clientPhone = widget.client.user.phone.toString(); } catch (_) {}
        }

        // 3. Escudos para el EMAIL (Objetos)
        try { if (widget.client.email != null) clientEmail = widget.client.email.toString(); } catch (_) {}
        if (clientEmail == 'Sin email') {
          try { if (widget.client.correo != null) clientEmail = widget.client.correo.toString(); } catch (_) {}
        }
        if (clientEmail == 'Sin email') {
          try { if (widget.client.user != null && widget.client.user.email != null) clientEmail = widget.client.user.email.toString(); } catch (_) {}
        }
      }
    }

    // Limpieza final por si la base de datos devuelve el texto "null" literal o en blanco
    if (clientName.trim().isEmpty || clientName == 'null') clientName = 'Cliente sin nombre';
    if (clientPhone.trim().isEmpty || clientPhone == 'null') clientPhone = 'Sin teléfono';
    if (clientEmail.trim().isEmpty || clientEmail == 'null') clientEmail = 'Sin email';

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: const Text('Ficha del Cliente', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100), 
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // TARJETA DEL CLIENTE 
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white12)),
                        child: Column(
                          children: [
                            const CircleAvatar(radius: 40, backgroundColor: Colors.amber, child: Icon(Icons.person, size: 40, color: Colors.black)),
                            const SizedBox(height: 16),
                            Text(clientName, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 16),
                            const Divider(color: Colors.white12),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.phone, color: Colors.amber, size: 20),
                                const SizedBox(width: 8),
                                Text(clientPhone, style: const TextStyle(color: Colors.white70, fontSize: 16)),
                                const SizedBox(width: 30),
                                const Icon(Icons.email, color: Colors.amber, size: 20),
                                const SizedBox(width: 8),
                                Text(clientEmail, style: const TextStyle(color: Colors.white70, fontSize: 16)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 40),
                      const Text('MASCOTAS ASOCIADAS', style: TextStyle(color: Colors.amber, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                      const SizedBox(height: 16),

                      // LISTA DE MASCOTAS REALES
                      if (_realPets.isEmpty)
                        const Text('Este cliente aún no tiene mascotas registradas.', style: TextStyle(color: Colors.white54, fontStyle: FontStyle.italic))
                      else
                        ...List.generate(_realPets.length, (index) {
                          final pet = _realPets[index];
                          
                          String pName = 'Sin nombre';
                          String pSpecies = 'Desconocida';
                          String pBreed = 'Desconocida';
                          
                          try {
                            if (pet is Map) {
                              pName = pet['name'] ?? pet['nombre'] ?? 'Sin nombre';
                              pSpecies = pet['species'] ?? pet['especie'] ?? 'Desconocida';
                              pBreed = pet['breed'] ?? pet['raza'] ?? 'Desconocida';
                            } else {
                              try { pName = pet.name ?? 'Sin nombre'; } catch(_) { try { pName = pet.nombre ?? 'Sin nombre'; } catch(_) {} }
                              try { pSpecies = pet.species ?? 'Desconocida'; } catch(_) { try { pSpecies = pet.especie ?? 'Desconocida'; } catch(_) {} }
                              try { pBreed = pet.breed ?? 'Desconocida'; } catch(_) { try { pBreed = pet.raza ?? 'Desconocida'; } catch(_) {} }
                            }
                          } catch (_) {}

                          return Card(
                            color: const Color(0xFF2C2C2C),
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                              leading: const CircleAvatar(backgroundColor: Colors.amber, child: Icon(Icons.pets, color: Colors.black)),
                              title: Text(pName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                              subtitle: Text('$pSpecies • $pBreed', style: const TextStyle(color: Colors.white54)),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.amber, size: 16),
                              onTap: () {
                                Navigator.push(context, MaterialPageRoute(builder: (context) => PetDetailScreen(client: widget.client, pet: pet)));
                              },
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24.0),
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                    icon: const Icon(Icons.add),
                    label: const Text('AÑADIR MASCOTA', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.0)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}