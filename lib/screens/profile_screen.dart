import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Datos de ejemplo simulando al usuario logueado
    final String userName = "Roberto";
    final String userEmail = "roberto@nutricione.com";
    final String clinicName = "Hastatupunto S.L.";

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: const Text('Mi Perfil', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ListView(
            padding: const EdgeInsets.all(24.0),
            children: [
              // --- CABECERA DEL PERFIL ---
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.amber.withOpacity(0.5)),
                ),
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.amber,
                      child: Icon(Icons.psychology, size: 60, color: Colors.black),
                    ),
                    const SizedBox(height: 16),
                    Text(userName, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(userEmail, style: const TextStyle(color: Colors.white70, fontSize: 16)),
                    const SizedBox(height: 16),
                    Chip(
                      backgroundColor: Colors.amber.withOpacity(0.2),
                      side: const BorderSide(color: Colors.amber),
                      label: Text(clinicName, style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                    )
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // --- OPCIONES DE CONFIGURACIÓN ---
              const Text('CONFIGURACIÓN DE LA CUENTA', style: TextStyle(color: Colors.amber, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
              const SizedBox(height: 16),

              _buildSettingsCard(
                icon: Icons.edit_document,
                title: 'Datos de la Clínica',
                subtitle: 'Modifica el nombre, logo y dirección para los informes PDF.',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Próximamente: Editar clínica')));
                },
              ),
              _buildSettingsCard(
                icon: Icons.lock,
                title: 'Seguridad y Contraseña',
                subtitle: 'Cambia tu contraseña de acceso a NUTRICIONE.',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Próximamente: Cambiar contraseña')));
                },
              ),
              _buildSettingsCard(
                icon: Icons.subscriptions,
                title: 'Mi Suscripción',
                subtitle: 'Gestiona tu plan activo de BIOSCAN PRO.',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Próximamente: Suscripciones')));
                },
              ),

              const SizedBox(height: 30),

              // --- BOTÓN DE CERRAR SESIÓN ---
              SizedBox(
                height: 50,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.redAccent,
                    side: const BorderSide(color: Colors.redAccent, width: 2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                  ),
                  onPressed: () {
                    // Aquí iría la lógica para borrar el token y volver al Login
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cerrando sesión...'), backgroundColor: Colors.redAccent));
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('CERRAR SESIÓN', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsCard({required IconData icon, required String title, required String subtitle, required VoidCallback onTap}) {
    return Card(
      color: const Color(0xFF2C2C2C),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, color: Colors.amber),
        ),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(subtitle, style: const TextStyle(color: Colors.white54)),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 16),
        onTap: onTap,
      ),
    );
  }
}