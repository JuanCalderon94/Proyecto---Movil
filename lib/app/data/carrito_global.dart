class CarritoGlobal {
  static final CarritoGlobal _instancia = CarritoGlobal._internal();
  factory CarritoGlobal() => _instancia;
  CarritoGlobal._internal();

  final List<Map<String, dynamic>> productos = [];
  bool isFromCart = false;

  int _indexOfName(String nombre) {
    for (var i = 0; i < productos.length; i++) {
      final n = productos[i]['nombre']?.toString() ?? '';
      if (n == nombre) return i;
    }
    return -1;
  }

  void agregar(Map<String, dynamic> producto, {int cantidad = 1}) {
    // Guardar una copia para evitar mutar la definición original
    final nombre = producto['nombre']?.toString() ?? '';
    final idx = _indexOfName(nombre);
    if (idx != -1) {
      final cur = productos[idx]['cantidad'] is int
          ? productos[idx]['cantidad'] as int
          : 1;
      productos[idx]['cantidad'] = cur + cantidad;
    } else {
      final nueva = Map<String, dynamic>.from(producto);
      nueva['cantidad'] = cantidad;
      productos.add(nueva);
    }
  }

  void incrementarCantidadByName(String nombre, [int by = 1]) {
    final idx = _indexOfName(nombre);
    if (idx != -1) {
      final cur = productos[idx]['cantidad'] is int
          ? productos[idx]['cantidad'] as int
          : 1;
      productos[idx]['cantidad'] = cur + by;
    }
  }

  void decrementarCantidadByName(String nombre, [int by = 1]) {
    final idx = _indexOfName(nombre);
    if (idx != -1) {
      final cur = productos[idx]['cantidad'] is int
          ? productos[idx]['cantidad'] as int
          : 1;
      final next = cur - by;
      if (next > 0) {
        productos[idx]['cantidad'] = next;
      } else {
        productos.removeAt(idx);
      }
    }
  }

  int cantidadDe(String nombre) {
    final idx = _indexOfName(nombre);
    if (idx != -1) {
      return productos[idx]['cantidad'] is int
          ? productos[idx]['cantidad'] as int
          : 1;
    }
    return 0;
  }

  void limpiar() {
    productos.clear();
  }

  void eliminar(int index) {
    if (index >= 0 && index < productos.length) {
      productos.removeAt(index);
    }
  }
}
