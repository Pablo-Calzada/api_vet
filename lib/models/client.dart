class Client {
  final int id;
  final String nombre;
  // ... teléfono, email, etc.
  
  // ¡FALTA ESTO! La lista para guardar las mascotas que vienen de Laravel
  final List<dynamic> mascotas; 

  Client({
    required this.id,
    required this.nombre,
    this.mascotas = const [], // Por defecto vacía
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json['id'],
      nombre: json['name'] ?? json['nombre'] ?? 'Sin nombre',
      // ...
      
      // ¡Y FALTA ESTO! Leerlas del JSON que manda Laravel
      mascotas: json['mascotas'] ?? json['pets'] ?? [], 
    );
  }
}