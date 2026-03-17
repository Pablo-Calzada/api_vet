import 'package:flutter/material.dart';
import '../services/pet_service.dart';

class AddPetScreen extends StatefulWidget {
  final int clientId; // Necesitamos saber a qué dueño pertenece
  final String clientName;

  const AddPetScreen({Key? key, required this.clientId, required this.clientName}) : super(key: key);

  @override
  State<AddPetScreen> createState() => _AddPetScreenState();
}

class _AddPetScreenState extends State<AddPetScreen> {
  final _nameCtrl = TextEditingController();
  final _breedCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  String _selectedSpecies = 'canine'; // Por defecto será un perro
  bool _isLoading = false;

  Future<void> _savePet() async {
    if (_nameCtrl.text.isEmpty || _weightCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Por favor, rellena el nombre y el peso', style: TextStyle(color: Colors.white)), backgroundColor: Colors.redAccent));
      return;
    }

    setState(() => _isLoading = true);

    final success = await PetService.createPet(
      clientId: widget.clientId,
      name: _nameCtrl.text,
      species: _selectedSpecies,
      breed: _breedCtrl.text.isEmpty ? 'Mestizo' : _breedCtrl.text,
      weight: double.tryParse(_weightCtrl.text) ?? 0.0,
    );

    setState(() => _isLoading = false);

    if (success) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mascota registrada con éxito'), backgroundColor: Colors.green));
      Navigator.pop(context, true); // Volvemos a la ficha del cliente avisando de que hay cambios
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al guardar la mascota en la base de datos'), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.amber,
        title: const Text('Nueva Mascota', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dueño: ${widget.clientName}', style: const TextStyle(color: Colors.amber, fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            
            // CAMPO: NOMBRE
            TextField(
              controller: _nameCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Nombre de la mascota', labelStyle: TextStyle(color: Colors.grey), enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.amber))),
            ),
            const SizedBox(height: 20),

            // CAMPO: ESPECIE (Desplegable)
            const Text('Especie', style: TextStyle(color: Colors.grey, fontSize: 12)),
            DropdownButton<String>(
              value: _selectedSpecies,
              dropdownColor: const Color(0xFF1E1E1E),
              isExpanded: true,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              items: const [
                DropdownMenuItem(value: 'canine', child: Text('Perro (Canino)')),
                DropdownMenuItem(value: 'feline', child: Text('Gato (Felino)')),
              ],
              onChanged: (value) => setState(() => _selectedSpecies = value!),
            ),
            const SizedBox(height: 20),

            // CAMPO: RAZA
            TextField(
              controller: _breedCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Raza (Opcional)', labelStyle: TextStyle(color: Colors.grey), enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.amber))),
            ),
            const SizedBox(height: 20),

            // CAMPO: PESO
            TextField(
              controller: _weightCtrl,
              style: const TextStyle(color: Colors.white),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Peso actual (kg)', labelStyle: TextStyle(color: Colors.grey), enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.amber))),
            ),
            const SizedBox(height: 40),

            // BOTÓN GUARDAR
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                onPressed: _isLoading ? null : _savePet,
                child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.black)
                  : const Text('GUARDAR MASCOTA', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}