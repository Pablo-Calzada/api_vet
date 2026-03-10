import 'package:flutter/material.dart';
import '../services/pet_service.dart';
import '../theme/app_theme.dart';

class AddPatientScreen extends StatefulWidget {
  const AddPatientScreen({super.key});

  @override
  State<AddPatientScreen> createState() => _AddPatientScreenState();
}

class _AddPatientScreenState extends State<AddPatientScreen> {
  final _nameController = TextEditingController();
  final _breedController = TextEditingController();
  final _weightController = TextEditingController();
  
  String _selectedSpecies = 'canine'; 
  bool _isLoading = false;

  void _savePatient() async {
    if (_nameController.text.isEmpty || _breedController.text.isEmpty || _weightController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Rellena todos los campos', style: TextStyle(color: AppTheme.black)), backgroundColor: AppTheme.gold),
      );
      return;
    }

    setState(() => _isLoading = true);

    // Convertimos el texto del campo de texto a un número decimal real
    final weight = double.tryParse(_weightController.text.replaceAll(',', '.')) ?? 0.0;

    final success = await PetService.createPet(
      name: _nameController.text.trim(),
      species: _selectedSpecies,
      breed: _breedController.text.trim(),
      weight: weight, // Enviamos el número limpio
    );

    setState(() => _isLoading = false);

    if (success) {
      if (!mounted) return;
      Navigator.pop(context, true); 
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error al guardar el paciente', style: TextStyle(color: Colors.white)), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.black,
      appBar: AppBar(
        title: const Text('Nuevo Paciente', style: TextStyle(color: AppTheme.black, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.gold,
        iconTheme: const IconThemeData(color: AppTheme.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('DATOS BIOMÉTRICOS', style: TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            const SizedBox(height: 24),
            
            _buildTextField(controller: _nameController, label: 'Nombre del paciente', icon: Icons.pets),
            const SizedBox(height: 16),
            
            DropdownButtonFormField<String>(
              value: _selectedSpecies,
              dropdownColor: AppTheme.grey,
              style: const TextStyle(color: AppTheme.white),
              decoration: const InputDecoration(
                labelText: 'Especie',
                labelStyle: TextStyle(color: AppTheme.white),
                enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
                focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: AppTheme.gold)),
                prefixIcon: Icon(Icons.category, color: AppTheme.gold),
              ),
              items: const [
                DropdownMenuItem(value: 'canine', child: Text('Canino (Perro)')),
                DropdownMenuItem(value: 'feline', child: Text('Felino (Gato)')),
                DropdownMenuItem(value: 'ferret', child: Text('Mustélido (Hurón)')),
              ],
              onChanged: (value) => setState(() => _selectedSpecies = value!),
            ),
            const SizedBox(height: 16),
            
            _buildTextField(controller: _breedController, label: 'Raza', icon: Icons.merge_type),
            const SizedBox(height: 16),
            
            _buildTextField(
              controller: _weightController, 
              label: 'Peso actual (kg)', 
              icon: Icons.scale, 
              isNumber: true
            ),
            const SizedBox(height: 32),
            
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _savePatient,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.gold,
                  foregroundColor: AppTheme.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: _isLoading 
                  ? const CircularProgressIndicator(color: AppTheme.black)
                  : const Text('REGISTRAR PACIENTE', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({required TextEditingController controller, required String label, required IconData icon, bool isNumber = false}) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
      style: const TextStyle(color: AppTheme.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppTheme.white),
        enabledBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.white24)),
        focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: AppTheme.gold)),
        prefixIcon: Icon(icon, color: AppTheme.gold),
      ),
    );
  }
}