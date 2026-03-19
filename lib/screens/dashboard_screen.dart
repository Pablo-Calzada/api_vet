import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/client_service.dart';
import '../services/ingredient_service.dart';
import 'client_list_screen.dart';
import 'ingredient_list_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _clientCount = 0;
  int _ingredientCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    // Pedimos a Laravel las listas para saber cuántos hay
    final clients = await ClientService.getClients();
    final ingredients = await IngredientService.getIngredients();
    
    if (mounted) {
      setState(() {
        _clientCount = clients.length;
        _ingredientCount = ingredients.length;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: const Text('NUTRICIONE - Panel de Control', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      // Mantenemos el Drawer para poder navegar
      drawer: _buildDrawer(context),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Colors.amber))
        : SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Resumen del Sistema', style: TextStyle(color: Colors.amber, fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                
                // 1. TARJETAS DE RESUMEN
                Row(
                  children: [
                    Expanded(child: _buildSummaryCard('Clientes Activos', _clientCount.toString(), Icons.people, Colors.blueAccent)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildSummaryCard('Ingredientes', _ingredientCount.toString(), Icons.eco, Colors.greenAccent)),
                  ],
                ),
                
                const SizedBox(height: 40),
                const Text('Distribución Ideal de Macros', style: TextStyle(color: Colors.amber, fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 30),

                // 2. GRÁFICA VISUAL (fl_chart)
                SizedBox(
                  height: 250,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 4,
                          centerSpaceRadius: 60,
                          sections: [
                            PieChartSectionData(color: Colors.redAccent, value: 45, title: '45%', radius: 40, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                            PieChartSectionData(color: Colors.amber, value: 35, title: '35%', radius: 40, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
                            PieChartSectionData(color: Colors.lightBlue, value: 20, title: '20%', radius: 40, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                          ],
                        ),
                      ),
                      const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.pets, color: Colors.amber, size: 30),
                          Text('Estándar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ],
                      )
                    ],
                  ),
                ),
                
                const SizedBox(height: 20),
                // LEYENDA DE LA GRÁFICA
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildLegendItem(Colors.redAccent, 'Proteína'),
                    const SizedBox(width: 15),
                    _buildLegendItem(Colors.amber, 'Grasa'),
                    const SizedBox(width: 15),
                    _buildLegendItem(Colors.lightBlue, 'Carbohidratos'),
                  ],
                ),
              ],
            ),
          ),
    );
  }

  // Componente visual para las tarjetas de resumen
  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.5), width: 2),
        boxShadow: [BoxShadow(color: color.withOpacity(0.1), blurRadius: 10, spreadRadius: 2)],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 40),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        ],
      ),
    );
  }

  // Componente visual para la leyenda
  Widget _buildLegendItem(Color color, String text) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text(text, style: const TextStyle(color: Colors.white70)),
      ],
    );
  }

  // El menú lateral para poder ir al resto de la app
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
            onTap: () => Navigator.pop(context), // Ya estamos aquí
          ),
          ListTile(
            leading: const Icon(Icons.people, color: Colors.amber),
            title: const Text('Directorio de Clientes', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const ClientListScreen()));
            },
          ),
          ListTile(
            leading: const Icon(Icons.eco, color: Colors.amber),
            title: const Text('Almacén Nutricional', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const IngredientListScreen()));
            },
          ),
        ],
      ),
    );
  }
}