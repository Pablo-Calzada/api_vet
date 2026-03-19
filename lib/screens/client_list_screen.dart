import 'package:flutter/material.dart';
import '../services/client_service.dart';
import 'dashboard_screen.dart';
import 'ingredient_list_screen.dart';
import 'client_detail_screen.dart'; 

class ClientListScreen extends StatefulWidget {
  const ClientListScreen({Key? key}) : super(key: key);

  @override
  State<ClientListScreen> createState() => _ClientListScreenState();
}

class _ClientListScreenState extends State<ClientListScreen> {
  List<dynamic> _clients = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadClients();
  }

  Future<void> _loadClients() async {
    try {
      final clients = await ClientService.getClients();
      if (mounted) {
        setState(() {
          _clients = clients;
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
        title: const Text('Directorio de Clientes', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      drawer: _buildDrawer(context),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.amber))
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: _clients.isEmpty
                    ? const Center(child: Text('No hay clientes registrados.', style: TextStyle(color: Colors.white54, fontSize: 18)))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                        itemCount: _clients.length,
                        itemBuilder: (context, index) {
                          final client = _clients[index];
                          
                          // --- EXTRACCIÓN SÚPER BLINDADA DEL NOMBRE ---
                          String clientName = 'Cliente sin nombre';
                          
                          try {
                            if (client is Map) {
                              // Si es un JSON/Map directo
                              clientName = client['name'] ?? client['nombre'] ?? 'Cliente sin nombre';
                            } else {
                              // Si es un Objeto instanciado, intentamos acceder con escudos individuales
                              dynamic tryGetName() {
                                try { return client.name; } catch (_) {}
                                try { return client.nombre; } catch (_) {}
                                return null;
                              }
                              
                              clientName = tryGetName() ?? 'Cliente sin nombre';
                            }
                          } catch (_) {}

                          // Si la base de datos devuelve un espacio en blanco "", lo corregimos
                          if (clientName.trim().isEmpty) {
                            clientName = 'Cliente sin nombre';
                          }

                          return Card(
                            color: const Color(0xFF1E1E1E),
                            margin: const EdgeInsets.only(bottom: 12),
                            elevation: 4,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.amber.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.person, color: Colors.amber),
                              ),
                              title: Text(clientName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                              subtitle: const Padding(
                                padding: EdgeInsets.only(top: 4.0),
                                child: Text('Ver mascotas y dietas', style: TextStyle(color: Colors.white54, fontSize: 14)),
                              ),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.amber, size: 16),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ClientDetailScreen(client: client),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.amber,
        onPressed: () {},
        child: const Icon(Icons.person_add, color: Colors.black, size: 28),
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
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.eco, color: Colors.amber),
            title: const Text('Matriz de Ingredientes', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const IngredientListScreen()));
            },
          ),
        ],
      ),
    );
  }
}