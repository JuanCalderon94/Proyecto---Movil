class Category {
  final int id;
  final String nombre;

  Category({required this.id, required this.nombre});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id:
          int.tryParse(
            json['Id']?.toString() ?? json['id']?.toString() ?? '0',
          ) ??
          0,
      nombre: (json['Nombre'] ?? json['nombre'] ?? '').toString(),
    );
  }
}
