class Client {
    final int id;
    final String name;
    final String email;
    final String phone;

    Client({
        required this.id,
        required this.name,
        required this.email,
        required this.phone,
    });

    factory Client.fromJson(Map<String, dynamic> json) {
        return Client(
            id: json['id'] ?? 0,
            name: json['name'] ?? 'Cliente sin nombre',
            email: json['email'] ?? 'Sin email',
            phone: json['phone'] ?? 'Sin teléfono',
        );
    }
}