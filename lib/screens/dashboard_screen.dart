import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'client_list_screen.dart';
import 'ingredient_list_screen.dart';
import 'profile_screen.dart'; // <-- Aquí está la importación de tu nueva pantalla

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: const Text('Panel de Control', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      drawer: _buildDrawer(context),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Resumen del Sistema', style: TextStyle(color: Colors.amber, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(child: _buildStatCard(Icons.groups, Colors.blueAccent, '3', 'Clientes Activos')),
                    const SizedBox(width: 24),
                    Expanded(child: _buildStatCard(Icons.eco, Colors.green, '236', 'Ingredientes')),
                  ],
                ),
                const SizedBox(height: 48),
                
                const Text('Distribución Ideal de Macros', style: TextStyle(color: Colors.amber, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 32),
                SizedBox(
                  height: 250,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 50,
                      sections: [
                        PieChartSectionData(color: Colors.red[400], value: 45, title: '45%', radius: 50, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        PieChartSectionData(color: Colors.amber[600], value: 35, title: '35%', radius: 50, titleStyle: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
                        PieChartSectionData(color: Colors.blue[600], value: 20, title: '20%', radius: 50, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildLegendItem(Colors.red[400]!, 'Proteína'),
                    const SizedBox(width: 24),
                    _buildLegendItem(Colors.amber[600]!, 'Grasa'),
                    const SizedBox(width: 24),
                    _buildLegendItem(Colors.blue[600]!, 'Carbohidratos'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- WIDGET PARA LAS TARJETAS DE ESTADÍSTICAS ---
  Widget _buildStatCard(IconData icon, Color iconColor, String value, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Icon(icon, size: 48, color: iconColor),
          const SizedBox(height: 16),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 16)),
        ],
      ),
    );
  }

  // --- WIDGET PARA LA LEYENDA DEL GRÁFICO ---
  Widget _buildLegendItem(Color color, String text) {
    return Row(
      children: [
        Container(width: 16, height: 16, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(color: Colors.white54, fontSize: 14)),
      ],
    );
  }

  // --- EL MENÚ LATERAL ACTUALIZADO ---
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
          // --- AQUÍ ESTÁ EL ACCESO A TU PERFIL ---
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
            onTap: () => Navigator.pop(context), // Ya estamos en el Dashboard, solo cierra el menú
          ),
          ListTile(
            leading: const Icon(Icons.groups, color: Colors.amber),
            title: const Text('Directorio de Clientes', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const ClientListScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.eco, color: Colors.amber),
            title: const Text('Matriz de Ingredientes', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const IngredientListScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}