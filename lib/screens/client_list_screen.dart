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
    setState(() => _isLoading = true);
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

  // FORMULARIO MODAL PARA AÑADIR CLIENTE
  void _showAddClientDialog() {
    final _nameController = TextEditingController();
    final _surnameController = TextEditingController();
    final _phoneController = TextEditingController();
    final _emailController = TextEditingController();
    bool _isSaving = false;

    showDialog(
      context: context,
      barrierDismissible: false, 
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateModal) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E1E),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: BorderSide(color: Colors.amber.withOpacity(0.5))),
              title: const Row(
                children: [
                  Icon(Icons.person_add, color: Colors.amber),
                  SizedBox(width: 10),
                  Text('Añadir Nuevo Cliente', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
              content: SizedBox(
                width: 500, 
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Rellena los datos para registrar un nuevo cliente en la base de datos.', style: TextStyle(color: Colors.white54)),
                      const SizedBox(height: 20),
                      _buildTextField(_nameController, 'Nombre *', Icons.badge),
                      const SizedBox(height: 16),
                      _buildTextField(_surnameController, 'Apellidos *', Icons.badge_outlined),
                      const SizedBox(height: 16),
                      _buildTextField(_phoneController, 'Teléfono', Icons.phone),
                      const SizedBox(height: 16),
                      _buildTextField(_emailController, 'Correo Electrónico', Icons.email),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: _isSaving ? null : () => Navigator.pop(context),
                  child: const Text('CANCELAR', style: TextStyle(color: Colors.white54)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
                  onPressed: _isSaving ? null : () async {
                    // Validación básica
                    if (_nameController.text.trim().isEmpty || _surnameController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('El Nombre y los Apellidos son obligatorios.'), backgroundColor: Colors.redAccent));
                      return;
                    }

                    setStateModal(() => _isSaving = true);

                    try {
                      // LLamada a Laravel
                      await ClientService.createClient({
                        'name': _nameController.text.trim(),
                        'surname': _surnameController.text.trim(),
                        'phone': _phoneController.text.trim(),
                        'email': _emailController.text.trim(),
                      });
                      
                      Navigator.pop(context); // Cerramos el modal
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('¡Cliente añadido con éxito!'), backgroundColor: Colors.green));
                      _loadClients(); // Recargamos la lista automáticamente
                    } catch (e) {
                      setStateModal(() => _isSaving = false);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent));
                    }
                  },
                  child: _isSaving 
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2))
                      : const Text('GUARDAR CLIENTE', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          }
        );
      }
    );
  }

  // --- WIDGET PARA DIBUJAR LOS CAMPOS DE TEXTO ---
  Widget _buildTextField(TextEditingController controller, String label, IconData icon) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: Colors.amber),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.white12)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.amber)),
        filled: true,
        fillColor: const Color(0xFF2C2C2C),
      ),
    );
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
                          
                          String clientName = 'Cliente sin nombre';
                          try {
                            if (client is Map) {
                              clientName = client['name'] ?? client['nombre'] ?? 'Cliente sin nombre';
                            } else {
                              dynamic tryGetName() {
                                try { return client.name; } catch (_) {}
                                try { return client.nombre; } catch (_) {}
                                return null;
                              }
                              clientName = tryGetName() ?? 'Cliente sin nombre';
                            }
                          } catch (_) {}

                          if (clientName.trim().isEmpty) clientName = 'Cliente sin nombre';

                          return Card(
                            color: const Color(0xFF1E1E1E),
                            margin: const EdgeInsets.only(bottom: 12),
                            elevation: 4,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(color: Colors.amber.withOpacity(0.2), shape: BoxShape.circle),
                                child: const Icon(Icons.person, color: Colors.amber),
                              ),
                              title: Text(clientName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                              subtitle: const Padding(
                                padding: EdgeInsets.only(top: 4.0),
                                child: Text('Ver mascotas y dietas', style: TextStyle(color: Colors.white54, fontSize: 14)),
                              ),
                              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.amber, size: 16),
                              onTap: () {
                                Navigator.push(context, MaterialPageRoute(builder: (context) => ClientDetailScreen(client: client)));
                              },
                            ),
                          );
                        },
                      ),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.amber,
        onPressed: _showAddClientDialog, 
        tooltip: 'Añadir nuevo cliente',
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