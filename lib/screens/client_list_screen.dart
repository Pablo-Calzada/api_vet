import 'package:flutter/material.dart';
import '../services/client_service.dart';
import 'dashboard_screen.dart';
import 'ingredient_list_screen.dart';
import 'client_detail_screen.dart'; 
import 'profile_screen.dart'; // <-- Importamos la nueva pantalla de Perfil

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

  // --- FUNCIÓN SEGURA PARA ELIMINAR CLIENTES ---
  void _confirmDeleteClient(dynamic client, String clientName) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        bool isDeleting = false;

        return StatefulBuilder(
          builder: (context, setStateModal) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E1E),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15), 
                side: const BorderSide(color: Colors.redAccent, width: 2)
              ),
              title: const Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 30),
                  SizedBox(width: 10),
                  Text('Eliminar Cliente', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
              content: Text(
                '¿Estás absolutamente seguro de que deseas eliminar permanentemente a "$clientName"?\n\nEsta acción podría borrar también las mascotas y dietas asociadas y no se puede deshacer.',
                style: const TextStyle(color: Colors.white70, fontSize: 16),
              ),
              actions: [
                TextButton(
                  onPressed: isDeleting ? null : () => Navigator.pop(dialogContext),
                  child: const Text('CANCELAR', style: TextStyle(color: Colors.white54)),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent, 
                    foregroundColor: Colors.white
                  ),
                  onPressed: isDeleting ? null : () async {
                    setStateModal(() => isDeleting = true);
                    
                    try {
                      int clientId = 0;
                      if (client is Map) {
                        clientId = client['id'] ?? 0;
                      } else {
                        try { clientId = client.id ?? 0; } catch (_) {}
                      }

                      if (clientId == 0) throw Exception("No se ha detectado el ID del cliente");

                      await ClientService.deleteClient(clientId);

                      if (mounted) {
                        Navigator.pop(dialogContext);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('"$clientName" ha sido eliminado.'), backgroundColor: Colors.green)
                        );
                        _loadClients(); 
                      }
                    } catch (e) {
                      setStateModal(() => isDeleting = false);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error al eliminar: $e'), backgroundColor: Colors.redAccent)
                        );
                      }
                    }
                  },
                  icon: isDeleting 
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.delete_forever),
                  label: const Text('ELIMINAR PERMANENTEMENTE', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          }
        );
      }
    );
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
                    if (_nameController.text.trim().isEmpty || _surnameController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('El Nombre y los Apellidos son obligatorios.'), backgroundColor: Colors.redAccent));
                      return;
                    }

                    setStateModal(() => _isSaving = true);

                    try {
                      await ClientService.createClient({
                        'name': _nameController.text.trim(),
                        'surname': _surnameController.text.trim(),
                        'phone': _phoneController.text.trim(),
                        'email': _emailController.text.trim(),
                      });
                      
                      Navigator.pop(context); 
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('¡Cliente añadido con éxito!'), backgroundColor: Colors.green));
                      _loadClients(); 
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
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                    tooltip: 'Eliminar Cliente',
                                    onPressed: () => _confirmDeleteClient(client, clientName),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.arrow_forward_ios, color: Colors.amber, size: 16),
                                ],
                              ),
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
          // --- ACCESO A MI PERFIL ---
          ListTile(
            leading: const Icon(Icons.person, color: Colors.amber),
            title: const Text('Mi Perfil', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context); // Cierra el menú lateral
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileScreen()));
            },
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