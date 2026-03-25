class Client {
  final int id;
  final String nombre;
  final String? telefono; 
  final String? email;    
  final List<dynamic> mascotas; 

  Client({
    required this.id,
    required this.nombre,
    this.telefono, 
    this.email,    
    this.mascotas = const [], 
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    // 🔍 EL CHIVATO: Imprimimos el JSON puro que llega de Laravel
    print('=== RAW JSON DEL CLIENTE DESDE LARAVEL ===');
    print(json);
    print('==========================================');

    final userJson = json['user'] ?? {};

    return Client(
      id: json['id'] ?? 0,
      nombre: json['name'] ?? json['nombre'] ?? userJson['name'] ?? 'Sin nombre',
      telefono: json['phone'] ?? json['telefono'] ?? json['movil'] ?? userJson['phone'] ?? userJson['telefono'],
      email: json['email'] ?? json['correo'] ?? userJson['email'] ?? userJson['correo'],
      mascotas: json['mascotas'] ?? json['pets'] ?? [], 
    );
  }
}