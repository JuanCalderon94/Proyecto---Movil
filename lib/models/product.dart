class Product {
  final int id;
  final String nombre;
  final String? descripcion;
  final String? marca;
  final int? idCategoria;
  final double costoUnit;
  final String? fechaRegistro;
  final String? fechaUltimoLote;
  final int stock;
  final String? imagenUrl;
  final String? categoria;

  Product({
    required this.id,
    required this.nombre,
    this.descripcion,
    this.marca,
    this.idCategoria,
    this.costoUnit = 0.0,
    this.fechaRegistro,
    this.fechaUltimoLote,
    this.stock = 0,
    this.imagenUrl,
    this.categoria,
  });

  factory Product.fromJson(Map<String, dynamic> j) {
    final imagenPath = j['imagen_path']?.toString();
    final imagenes = j['imagenes'];
    final imagenFromList = imagenes is List && imagenes.isNotEmpty
        ? imagenes[0]['ruta']?.toString()
        : null;

    return Product(
      id: int.tryParse(j['id']?.toString() ?? '') ?? 0,
      nombre: (j['nombre'] ?? 'Producto sin nombre').toString(),
      descripcion: j['descripcion']?.toString(),
      marca: j['marca']?.toString(),
      idCategoria: int.tryParse(j['id_categoria']?.toString() ?? ''),
      costoUnit: double.tryParse(j['costo_unit']?.toString() ?? '0') ?? 0.0,
      fechaRegistro: j['fecha_registro']?.toString(),
      fechaUltimoLote: j['fecha_ultimo_lote']?.toString(),
      stock: int.tryParse(j['stock']?.toString() ?? '0') ?? 0,
      imagenUrl: imagenPath?.isNotEmpty == true ? imagenPath : imagenFromList,
      categoria: j['categoria'] is Map
          ? (j['categoria']['Nombre'] ?? j['categoria']['nombre'])?.toString()
          : j['categoria']?.toString(),
    );
  }
}
