import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';
import 'client_list_screen.dart'; 
import 'ingredient_list_screen.dart'; 
import 'formulator_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.black,
      appBar: AppBar(
        title: const Text('Panel de Control', style: TextStyle(color: AppTheme.black, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.gold,
        iconTheme: const IconThemeData(color: AppTheme.black),
      ),
      drawer: Drawer(
        backgroundColor: AppTheme.black,
        child: Column(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: AppTheme.gold),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.local_hospital, size: 50, color: AppTheme.black),
                    const SizedBox(height: 10),
                    const Text('BIOSCAN PRO', style: TextStyle(color: AppTheme.black, fontWeight: FontWeight.bold, fontSize: 20)),
                  ],
                ),
              ),
            ),
            // --- ENLACES DEL MENÚ LATERAL ACTUALIZADOS ---
            _buildDrawerItem(Icons.groups, 'Mis Pacientes', () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ClientListScreen()));
            }),
            _buildDrawerItem(Icons.science, 'Matriz de Ingredientes', () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const IngredientListScreen()));
            }),
            _buildDrawerItem(Icons.calculate, 'Formulador', () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const FormulatorScreen()));
            }),
            const Spacer(),
            const Divider(color: AppTheme.gold),
            _buildDrawerItem(Icons.settings, 'Configuración', () => Navigator.pop(context)),
            _buildDrawerItem(Icons.logout, 'Cerrar Sesión', _logout),
            const SizedBox(height: 20),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),
            const Text(
              'Área Clínica', 
              style: TextStyle(color: Colors.white54, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.5)
            ),
            const SizedBox(height: 16),
            
            // --- BOTÓN 1: PACIENTES (AHORA LLEVA AL DIRECTORIO DE CLIENTES/DUEÑOS) ---
            _buildDashboardCard(
              context,
              title: 'MIS PACIENTES',
              subtitle: 'Gestión de dueños y mascotas',
              icon: Icons.pets,
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const ClientListScreen()));
              },
            ),
            
            const SizedBox(height: 24),
            const Text(
              'Herramientas de Nutrición', 
              style: TextStyle(color: Colors.white54, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.5)
            ),
            const SizedBox(height: 16),

            // --- BOTÓN 2: INGREDIENTES (AHORA LLEVA AL ALMACÉN) ---
            _buildDashboardCard(
              context,
              title: 'MATRIZ DE INGREDIENTES',
              subtitle: 'Estándares rigurosos (FEDIAF / NRC)',
              icon: Icons.science,
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const IngredientListScreen()));
              },
            ),

            const SizedBox(height: 16),

            // BOTÓN 3: FORMULADOR
            _buildDashboardCard(
              context,
              title: 'FORMULADOR DE DIETAS',
              subtitle: 'Creación de recetas',
              icon: Icons.calculate,
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const FormulatorScreen()));
              },
            ),
          ],
        ),
      ),
    );
  }

  // Pequeño widget reutilizable para los items del Drawer
  Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.gold),
      title: Text(title, style: const TextStyle(color: AppTheme.white)),
      onTap: onTap,
    );
  }

  // Widget PREMIUM para los botones grandes del Dashboard
  Widget _buildDashboardCard(BuildContext context, {required String title, required String subtitle, required IconData icon, required VoidCallback onTap, bool isDisabled = false}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.grey,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDisabled ? Colors.white12 : AppTheme.gold.withOpacity(0.5), width: 1),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDisabled ? Colors.white12 : AppTheme.gold.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: isDisabled ? Colors.white38 : AppTheme.gold),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(color: isDisabled ? Colors.white38 : AppTheme.gold, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: TextStyle(color: isDisabled ? Colors.white38 : AppTheme.white, fontSize: 12)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: isDisabled ? Colors.white12 : AppTheme.gold, size: 16),
          ],
        ),
      ),
    );
  }
}