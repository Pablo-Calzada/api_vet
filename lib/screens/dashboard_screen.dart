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
    try {
      final clients = await ClientService.getClients();
      final ingredients = await IngredientService.getIngredients();
      
      if (mounted) {
        setState(() {
          _clientCount = clients.length;
          _ingredientCount = ingredients.length;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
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
      drawer: _buildDrawer(context),
      // --- CORRECCIÓN WEB: Centramos y limitamos el ancho del body ---
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Colors.amber))
        : Center( // 1. Centramos todo el panel
            child: ConstrainedBox( // 2. Ponemos un tope de ancho para PC
              constraints: const BoxConstraints(maxWidth: 1100), 
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24), // Más margen en web
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Resumen del Sistema', style: TextStyle(color: Colors.amber, fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    
                    Row(
                      children: [
                        Expanded(child: _buildSummaryCard('Clientes Activos', _clientCount.toString(), Icons.people, Colors.blueAccent)),
                        const SizedBox(width: 24), // Más separación en web
                        Expanded(child: _buildSummaryCard('Ingredientes', _ingredientCount.toString(), Icons.eco, Colors.greenAccent)),
                      ],
                    ),
                    
                    const SizedBox(height: 50), // Más espacio
                    const Text('Distribución Ideal de Macros', style: TextStyle(color: Colors.amber, fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 30),

                    // Gráfica ajustada para web
                    SizedBox(
                      height: 300, 
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          PieChart(
                            PieChartData(
                              sectionsSpace: 4,
                              centerSpaceRadius: 70, // Círculo central más amplio
                              sections: [
                                PieChartSectionData(color: Colors.redAccent, value: 45, title: '45%', radius: 45, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
                                PieChartSectionData(color: Colors.amber, value: 35, title: '35%', radius: 45, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 16)),
                                PieChartSectionData(color: Colors.lightBlue, value: 20, title: '20%', radius: 45, titleStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
                              ],
                            ),
                          ),
                          const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.pets, color: Colors.amber, size: 40),
                              Text('Estándar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                            ],
                          )
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildLegendItem(Colors.redAccent, 'Proteína'),
                        const SizedBox(width: 25),
                        _buildLegendItem(Colors.amber, 'Grasa'),
                        const SizedBox(width: 25),
                        _buildLegendItem(Colors.lightBlue, 'Carbohidratos'),
                      ],
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(24), // Más padding interior
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.5), width: 2),
        boxShadow: [BoxShadow(color: color.withOpacity(0.1), blurRadius: 10, spreadRadius: 2)],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 50), // Icono más grande
          const SizedBox(height: 15),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.bold)), // Número más grande
          const SizedBox(height: 5),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, fontSize: 16)), // Texto más grande
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String text) {
    return Row(
      children: [
        Container(width: 16, height: 16, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(color: Colors.white70, fontSize: 16)),
      ],
    );
  }

  // --- EL MENÚ LATERAL OFICIAL UNIFICADO ---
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
              Navigator.pop(context); 
            },
          ),
          ListTile(
            leading: const Icon(Icons.groups, color: Colors.amber),
            title: const Text('Directorio de Clientes', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const ClientListScreen()));
            },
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