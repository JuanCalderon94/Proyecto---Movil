import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_1/app/data/carrito_global.dart';
import 'package:flutter_application_1/services/auth_service.dart';
import 'package:flutter_application_1/services/api.dart';
import 'package:flutter_application_1/core/config.dart';
import 'package:flutter_application_1/core/styles/button_styles.dart';
import 'package:flutter_application_1/core/utils/responsive.dart';
import 'package:flutter_application_1/core/styles/input_styles.dart';
import 'package:flutter_application_1/core/styles/text_styles.dart';
import 'package:flutter_application_1/core/validators/login_validators.dart';

// ==================== DATOS DE PRODUCTOS ====================
final List<Map<String, dynamic>> categorias = [
  {"nombre": "Tintas"},
  {"nombre": "Procesadores"},
  {"nombre": "Mouse"},
  {"nombre": "Teclados"},
  {"nombre": "Discos duros"},
  {"nombre": "Toners"},
  {"nombre": "Computadores"},
];

final List<Map<String, dynamic>> productos = [
  {
    "nombre": "Monitor Full",
    "precio": 199.0,
    "categoria": "Monitores",
    "imagen": "assets/imagenes_para_el_flutter/monitor_full.webp",
  },
  {
    "nombre": "Mouse Gamer X",
    "precio": 45.0,
    "categoria": "Mouse",
    "imagen": "assets/imagenes_para_el_flutter/mouse_gamer_x.jpg",
  },
  {
    "nombre": "Teclado Mecánico TKL",
    "precio": 75.0,
    "categoria": "Teclados",
    "imagen": "assets/imagenes_para_el_flutter/teclado_mecanico_tkl.webp",
  },
  {
    "nombre": "Tinta Negra Compatible",
    "precio": 12.0,
    "categoria": "Tintas",
    "imagen": "assets/imagenes_para_el_flutter/tinta_negra.webp",
  },
  {
    "nombre": "Disco Duro 1TB",
    "precio": 65.0,
    "categoria": "Discos duros",
    "imagen": "assets/imagenes_para_el_flutter/disco_duro.jpg",
  },
  {
    "nombre": "Procesador Ryzen 5",
    "precio": 180.0,
    "categoria": "Procesadores",
    "imagen": "assets/imagenes_para_el_flutter/procesador_rysen_5.jpg",
  },
  {
    "nombre": "Toner HP Genérico",
    "precio": 40.0,
    "categoria": "Toners",
    "imagen": "assets/imagenes_para_el_flutter/toner_generico.jpg",
  },
  {
    "nombre": "SSD 512GB",
    "precio": 95.0,
    "categoria": "Discos duros",
    "imagen": "assets/imagenes_para_el_flutter/ssd_512gb.jpg",
  },
  {
    "nombre": "Audífonos Inalámbricos",
    "precio": 55.0,
    "categoria": "Audio",
    "imagen": "assets/imagenes_para_el_flutter/audifonos_inalambricos.jpg",
  },
  {
    "nombre": "Webcam HD",
    "precio": 25.0,
    "categoria": "Accesorios",
    "imagen": "assets/imagenes_para_el_flutter/webcam_hd.jpg",
  },
];

// ==================== PANTALLA PRINCIPAL DE CATÁLOGO ====================
class VisitanteScreen extends StatefulWidget {
  const VisitanteScreen({super.key});

  @override
  State<VisitanteScreen> createState() => _VisitanteScreenState();
}

class _VisitanteScreenState extends State<VisitanteScreen> {
  String categoriaSeleccionada = "Todos";
  String busqueda = "";

  // Estado de sesión: por defecto no hay ningún usuario logueado (invitado).
  // Solo cambia cuando el usuario inicia sesión o se registra con éxito.
  String _currentUser = 'guest';
  bool get _isLoggedIn => _currentUser != 'guest' && _currentUser.isNotEmpty;

  // 1. Agregamos la lista dinámica y el estado de carga
  List<dynamic> productosApi = [];
  bool cargando = true;
  // Si true, siempre usa los assets locales mapeados por nombre
  // Usamos assets locales para mostrar todas las imágenes del folder
  final bool _forceLocalAssets = true;

  @override
  void initState() {
    super.initState();
    _checkSession();
    cargarDatos(); // Llamamos a la API al iniciar
  }

  // Revisa si hay una sesión guardada; si no, se queda como invitado (guest).
  Future<void> _checkSession() async {
    final prefs = await SharedPreferences.getInstance();
    final user = prefs.getString('current_user') ?? 'guest';
    if (!mounted) return;
    setState(() {
      _currentUser = user;
    });
  }

  Future<void> _cerrarSesionVisitante() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user');
    await prefs.remove('auth_token');
    if (!mounted) return;
    setState(() {
      _currentUser = 'guest';
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Sesión cerrada')));
  }

  // 2. Implementamos la función que trae los datos de tu api.dart
  Future<void> cargarDatos() async {
    try {
      // Llamamos a tu función fetchProducts con la URL configurada
      final nuevosProductos = await fetchProducts(baseUrl: kApiBaseUrl);

      if (mounted) {
        setState(() {
          // Si forzamos assets locales, usamos la lista local `productos`.
          if (_forceLocalAssets) {
            productosApi = productos;
          } else {
            productosApi = nuevosProductos.isNotEmpty
                ? nuevosProductos
                : productos;
          }
          // Asignar ruta final de imagen a cada producto para evitar
          // calcularla repetidamente en el build.
          for (var i = 0; i < productosApi.length; i++) {
            final p = productosApi[i];
            if (p is Map) {
              final nombre = p['nombre'] ?? p['titulo'] ?? p['name'];
              final imagenFromApi = p['imagen'] ?? p['imagen_url'];
              String imagenFinal;
              if (imagenFromApi != null &&
                  imagenFromApi.toString().isNotEmpty) {
                imagenFinal = imagenFromApi.toString();
              } else {
                imagenFinal = _findAssetForName(nombre?.toString());
                if (imagenFinal.isEmpty) {
                  imagenFinal = _assetForProduct(nombre?.toString());
                }
              }
              p['imagen'] = imagenFinal;
            }
          }
          cargando = false;
        });
        // Precache assets after the frame so we can detect missing assets early.
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          for (final p in productosApi) {
            try {
              final img = (p is Map) ? (p['imagen'] ?? '') : '';
              if (img != null &&
                  img.toString().isNotEmpty &&
                  img.toString().startsWith('assets')) {
                await precacheImage(AssetImage(img.toString()), context);
                debugPrint('Precached asset: $img');
              }
            } catch (e) {
              debugPrint('Precache failed for product image: $e');
            }
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => cargando = false);
      }
      debugPrint("Error cargando productos: $e");
    }
  }

  String _assetForProduct(String? nombre) {
    if (nombre == null) {
      return '';
    }
    final n = nombre.toString().toLowerCase();
    if (n.contains('mouse')) {
      return 'assets/imagenes_para_el_flutter/mouse_gamer_x.jpg';
    }
    if (n.contains('teclado') || n.contains('tkl')) {
      return 'assets/imagenes_para_el_flutter/teclado_mecanico_tkl.webp';
    }
    if (n.contains('tinta')) {
      return 'assets/imagenes_para_el_flutter/tinta_negra.webp';
    }
    if (n.contains('disco') || n.contains('disco duro')) {
      return 'assets/imagenes_para_el_flutter/disco_duro.jpg';
    }
    if (n.contains('procesador') ||
        n.contains('ryzen') ||
        n.contains('rysen')) {
      return 'assets/imagenes_para_el_flutter/procesador_rysen_5.jpg';
    }
    if (n.contains('toner')) {
      return 'assets/imagenes_para_el_flutter/toner_generico.jpg';
    }
    if (n.contains('ssd')) {
      return 'assets/imagenes_para_el_flutter/ssd_512gb.jpg';
    }
    return '';
  }

  // Lista de archivos disponibles en assets/imagenes_para_el_flutter
  // (sin la ruta). Si añades/quitas archivos en la carpeta, actualiza esta lista.
  final List<String> _availableAssetFiles = [
    'audifonos_inalambricos.jpg',
    'disco_duro.jpg',
    'monitor_full.webp',
    'mouse_gamer_x.jpg',
    'procesador_rysen_5.jpg',
    'profile_owner.jpg',
    'ssd_512gb.jpg',
    'teclado_mecanico_tkl.webp',
    'tinta_negra.webp',
    'toner_generico.jpg',
    'webcam_hd.jpg',
  ];

  String _normalize(String s) {
    var out = s.toLowerCase();
    out = out
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ñ', 'n');
    out = out.replaceAll(RegExp(r'[^a-z0-9 ]'), ' ');
    out = out.replaceAll(RegExp(r'\s+'), ' ').trim();
    return out;
  }

  // Intenta encontrar un asset en la carpeta por coincidencia con el nombre.
  String _findAssetForName(String? nombre) {
    if (nombre == null) return '';
    final n = _normalize(nombre);
    for (final file in _availableAssetFiles) {
      final base = file.split('.').first.replaceAll('_', ' ');
      final b = _normalize(base);
      if (b.contains(n) || n.contains(b)) {
        return 'assets/imagenes_para_el_flutter/$file';
      }
      final nTokens = n.split(' ');
      final bTokens = b.split(' ');
      final common = nTokens.where((t) => bTokens.contains(t)).length;
      if (common >= 1) {
        return 'assets/imagenes_para_el_flutter/$file';
      }
    }
    return '';
  }

  List<dynamic> get productosFiltrados {
    // Cambiamos 'productos' por 'productosApi'
    var lista = productosApi;

    if (categoriaSeleccionada != "Todos") {
      lista = lista.where((p) {
        final cat = (p is Map) ? (p['categoria'] ?? '') : (p.categoria ?? '');
        return cat.toString() == categoriaSeleccionada;
      }).toList();
    }

    // Filtrar por búsqueda
    if (busqueda.isNotEmpty) {
      final q = busqueda.toLowerCase();
      lista = lista.where((p) {
        final nombre = (p is Map)
            ? (p['nombre'] ?? p['titulo'] ?? p['name'] ?? '')
            : ((p.nombre ?? ''));
        return nombre.toString().toLowerCase().contains(q);
      }).toList();
    }

    return lista;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromRGBO(
        // ignore: deprecated_member_use
        (AppColors.primaryLight.value >> 16) & 0xFF,
        // ignore: deprecated_member_use
        (AppColors.primaryLight.value >> 8) & 0xFF,
        // ignore: deprecated_member_use
        AppColors.primaryLight.value & 0xFF,
        0.12,
      ),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: const Text(
          "Catálogo",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          if (!_isLoggedIn)
            TextButton.icon(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (c) => const LoginScreen()),
                );
                if (result == true) {
                  _checkSession();
                }
              },
              icon: const Icon(Icons.login, color: Colors.white, size: 20),
              label: const Text(
                'Iniciar sesión',
                style: TextStyle(color: Colors.white),
              ),
            ),
          if (_isLoggedIn)
            PopupMenuButton<String>(
              icon: const Icon(Icons.account_circle, color: Colors.white),
              onSelected: (value) {
                if (value == 'logout') {
                  _cerrarSesionVisitante();
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem<String>(
                  enabled: false,
                  child: Text(
                    _currentUser,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem<String>(
                  value: 'logout',
                  child: Row(
                    children: [
                      Icon(Icons.logout, size: 18, color: Colors.redAccent),
                      SizedBox(width: 8),
                      Text('Cerrar sesión'),
                    ],
                  ),
                ),
              ],
            ),
          IconButton(
            icon: const Icon(Icons.shopping_cart, color: Colors.white),
            onPressed: () {
              Navigator.pushNamed(context, 'carrito_visitante');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Perfil del cliente: solo aparece si inició sesión o se registró.
          // Antes de eso, no se muestra ningún nombre ni perfil.
          if (_isLoggedIn)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Color(0xFF7DB6F5),
                    radius: 20,
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _currentUser,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Cliente',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          // Buscador
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: (value) => setState(() => busqueda = value),
              decoration: InputDecoration(
                hintText: "Búsqueda",
                prefixIcon: Icon(Icons.search, color: AppColors.primaryLight),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          // Categorías
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildCategoriaChip("Todos"),
                ...categorias.map((cat) => _buildCategoriaChip(cat["nombre"])),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Grid de productos
          cargando
              ? Expanded(
                  child: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                )
              : Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final w = constraints.maxWidth;
                      int crossAxis = 2;
                      double aspect = 0.75;
                      if (w < 480) {
                        crossAxis = 1;
                        aspect = 1.05;
                      } else if (w < 800) {
                        crossAxis = 2;
                        aspect = 0.85;
                      } else if (w < 1200) {
                        crossAxis = 3;
                        aspect = 0.85;
                      } else {
                        crossAxis = 4;
                        aspect = 0.95;
                      }

                      final items = productosFiltrados;

                      if (items.isEmpty) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.inbox,
                                  size: 64,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'No hay productos disponibles',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Intenta cambiar la categoría o recarga más tarde.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.black54),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxis,
                          childAspectRatio: aspect,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                        ),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final producto = items[index];
                          // Si tu modelo Product tiene un método toMap(), úsalo:
                          // return _buildProductCard(producto.toMap());

                          // O si prefieres pasar los datos manualmente para probar:
                          final nombreProd = (producto is Map)
                              ? (producto['nombre'] ??
                                    producto['titulo'] ??
                                    producto['name'])
                              : (producto.nombre ?? 'Sin nombre');
                          final imagenFromApi = (producto is Map)
                              ? (producto['imagen'] ?? producto['imagen_url'])
                              : (producto.imagenUrl ?? producto.imagen);

                          // Preferir la ruta definida en el producto cuando exista
                          // Si no viene de la API, intentar encontrar un asset
                          // coincidente dentro de la carpeta de imágenes.
                          String imagenFinal;
                          if (imagenFromApi != null &&
                              imagenFromApi.toString().isNotEmpty) {
                            imagenFinal = imagenFromApi.toString();
                          } else {
                            imagenFinal = _findAssetForName(
                              nombreProd?.toString(),
                            );
                            if (imagenFinal.isEmpty) {
                              imagenFinal = _assetForProduct(
                                nombreProd?.toString(),
                              );
                            }
                          }

                          // Debug: imprimir la ruta final de la imagen para verificar
                          debugPrint(
                            'Visitante - producto: ${nombreProd ?? 'sin-nombre'} -> $imagenFinal',
                          );

                          return _buildProductCard({
                            'nombre': nombreProd ?? 'Sin nombre',
                            'precio': (producto is Map)
                                ? (producto['precio'] ?? 0.0)
                                : (producto.precio ?? 0.0),
                            'imagen': imagenFinal,
                            'categoria': (producto is Map)
                                ? (producto['categoria'] ?? 'Sin categoría')
                                : (producto.categoria ?? 'Sin categoría'),
                          });
                        },
                      );
                    },
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildCategoriaChip(String nombre) {
    final isSelected = categoriaSeleccionada == nombre;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(nombre),
        selected: isSelected,
        onSelected: (selected) {
          setState(() => categoriaSeleccionada = nombre);
        },
        selectedColor: AppColors.primary,
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildProductCard(dynamic producto) {
    // Manejo de propiedades dinámicas que pueden venir de la API
    final nombre =
        (producto is Map ? producto['nombre'] : producto.nombre) ??
        'Sin nombre';
    final precio =
        (producto is Map ? producto['precio'] : producto.precio) ?? 0.0;
    final imagen =
        (producto is Map ? producto['imagen'] : producto.imagen) ?? '';
    final categoria =
        (producto is Map ? producto['categoria'] : producto.categoria) ??
        'Sin categoría';

    final int cartQty = CarritoGlobal().cantidadDe(nombre.toString());

    return Card(
      color: AppColors.primaryLight.withAlpha((0.12 * 255).round()),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: (imagen != null && imagen.toString().isNotEmpty)
                  ? (imagen.toString().startsWith('http')
                        ? Image.network(
                            imagen,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              debugPrint(
                                'Network image error: $imagen -> $error',
                              );
                              return Container(
                                color: const Color(0xFFE6F0FA),
                                child: const Icon(
                                  Icons.image,
                                  size: 50,
                                  color: Colors.grey,
                                ),
                              );
                            },
                          )
                        : Image.asset(
                            imagen,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              debugPrint(
                                'Asset image error: $imagen -> $error',
                              );
                              return Container(
                                color: const Color(0xFFE6F0FA),
                                child: const Icon(
                                  Icons.image,
                                  size: 50,
                                  color: Colors.grey,
                                ),
                              );
                            },
                          ))
                  : Container(
                      color: const Color(0xFFE6F0FA),
                      child: const Icon(
                        Icons.image_not_supported,
                        size: 50,
                        color: Colors.grey,
                      ),
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nombre.toString(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  "S/ ${(precio is num ? precio : 0.0).toStringAsFixed(2)}",
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                // Fila con controles de cantidad y botón de detalles
                Row(
                  children: [
                    Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        // ignore: deprecated_member_use
                        color: AppColors.primary.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            iconSize: 22,
                            padding: const EdgeInsets.all(4),
                            constraints: const BoxConstraints(
                              minWidth: 36,
                              minHeight: 36,
                            ),
                            icon: const Icon(Icons.remove_circle_outline),
                            color: cartQty > 0
                                ? AppColors.primary
                                : Colors.grey,
                            onPressed: () async {
                              final prefs =
                                  await SharedPreferences.getInstance();
                              final currentUser =
                                  prefs.getString('current_user') ?? 'guest';
                              if (currentUser == 'guest' ||
                                  currentUser.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text(
                                      'Debes iniciar sesión para modificar el carrito',
                                    ),
                                    action: SnackBarAction(
                                      label: 'Iniciar sesión',
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (c) => LoginScreen(
                                              producto: producto is Map
                                                  ? Map<String, dynamic>.from(
                                                      producto,
                                                    )
                                                  : {
                                                      'nombre': nombre,
                                                      'precio': precio,
                                                      'categoria': categoria,
                                                      'imagen': imagen,
                                                    },
                                            ),
                                          ),
                                        ).then((result) {
                                          if (result == true) _checkSession();
                                        });
                                      },
                                    ),
                                  ),
                                );
                                return;
                              }

                              if (cartQty > 0) {
                                CarritoGlobal().decrementarCantidadByName(
                                  nombre.toString(),
                                );
                                setState(() {});
                              }
                            },
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6.0,
                            ),
                            child: Text(
                              '$cartQty',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            iconSize: 22,
                            padding: const EdgeInsets.all(4),
                            constraints: const BoxConstraints(
                              minWidth: 36,
                              minHeight: 36,
                            ),
                            icon: const Icon(Icons.add_circle_outline),
                            color: AppColors.primary,
                            onPressed: () async {
                              final prefs =
                                  await SharedPreferences.getInstance();
                              final currentUser =
                                  prefs.getString('current_user') ?? 'guest';

                              final productoMap = <String, dynamic>{};
                              if (producto is Map) {
                                producto.forEach((k, v) {
                                  productoMap[k.toString()] = v;
                                });
                              } else {
                                productoMap['nombre'] = nombre;
                                productoMap['precio'] = precio;
                                productoMap['categoria'] = categoria;
                                productoMap['imagen'] = imagen;
                              }

                              if (currentUser == 'guest' ||
                                  currentUser.isEmpty) {
                                await prefs.setString(
                                  'pending_action',
                                  jsonEncode({
                                    'type': 'add',
                                    'producto': productoMap,
                                    'cantidad': 1,
                                  }),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text(
                                      'Debes iniciar sesión para completar la compra',
                                    ),
                                    action: SnackBarAction(
                                      label: 'Iniciar sesión',
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (c) => LoginScreen(
                                              producto: productoMap,
                                            ),
                                          ),
                                        ).then((result) {
                                          if (result == true) _checkSession();
                                        });
                                      },
                                    ),
                                  ),
                                );
                              } else {
                                final now = DateTime.now().toIso8601String();
                                final item = Map<String, dynamic>.from(
                                  productoMap,
                                );
                                item['fecha'] = now;
                                item['user'] = currentUser;
                                CarritoGlobal().agregar(item, cantidad: 1);
                                setState(() {});
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text(
                                      'Producto agregado al carrito',
                                    ),
                                    action: SnackBarAction(
                                      label: 'Ver carrito',
                                      onPressed: () => Navigator.pushNamed(
                                        context,
                                        'carrito_visitante',
                                      ),
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                          onPressed: () {
                            // Ir a detalles (mantener comportamiento previo)
                            final productoMap2 = <String, dynamic>{};
                            if (producto is Map) {
                              producto.forEach((k, v) {
                                productoMap2[k.toString()] = v;
                              });
                            } else {
                              productoMap2['nombre'] = nombre;
                              productoMap2['precio'] = precio;
                              productoMap2['categoria'] = categoria;
                              productoMap2['imagen'] = imagen;
                            }
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    ProcesoVentaScreen(producto: productoMap2),
                              ),
                            );
                          },
                          child: const Text(
                            "Ver Detalles",
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== PROCESO DE VENTA (DETALLE Y OPCIÓN COMPRA) ====================
class ProcesoVentaScreen extends StatefulWidget {
  final Map<String, dynamic> producto;
  const ProcesoVentaScreen({super.key, required this.producto});

  @override
  State<ProcesoVentaScreen> createState() => _ProcesoVentaScreenState();
}

class _ProcesoVentaScreenState extends State<ProcesoVentaScreen> {
  int cantidad = 1;
  bool _isLoading = false;

  Future<void> _agregarAlCarrito() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final currentUser = prefs.getString('current_user') ?? 'guest';

      if (currentUser == 'guest') {
        // Guardar acción pendiente
        final serializable = <String, dynamic>{};
        widget.producto.forEach((k, v) {
          if (v is String || v is num || v is bool) {
            serializable[k] = v;
          }
        });
        await prefs.setString(
          'pending_action',
          jsonEncode({
            'type': 'add',
            'producto': serializable,
            'cantidad': cantidad,
          }),
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Por favor inicia sesión para continuar'),
            ),
          );
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => LoginScreen(producto: widget.producto),
            ),
          );
        }
        return;
      }

      // Usuario autenticado: agregar al carrito (manejo por cantidad)
      final now = DateTime.now().toIso8601String();
      final baseItem = Map<String, dynamic>.from(widget.producto);
      baseItem['fecha'] = now;
      baseItem['user'] = currentUser;
      CarritoGlobal().agregar(baseItem, cantidad: cantidad);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Se agregaron $cantidad unidad(es) al carrito'),
          ),
        );
        Navigator.pushNamed(context, 'carrito_visitante');
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6F0FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF7DB6F5),
        elevation: 0,
        title: const Text(
          "Detalles del Producto",
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Imagen del producto
              Container(
                width: double.infinity,
                height: 300,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color.fromRGBO(0, 0, 0, 0.1),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child:
                      (widget.producto["imagen"] != null &&
                          widget.producto["imagen"].toString().isNotEmpty)
                      ? (widget.producto["imagen"].toString().startsWith('http')
                            ? Image.network(
                                widget.producto["imagen"],
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  debugPrint(
                                    'Network detail image error: ${widget.producto["imagen"]} -> $error',
                                  );
                                  return const Icon(
                                    Icons.image,
                                    size: 100,
                                    color: Colors.grey,
                                  );
                                },
                              )
                            : Image.asset(
                                widget.producto["imagen"],
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  debugPrint(
                                    'Asset detail image error: ${widget.producto["imagen"]} -> $error',
                                  );
                                  return const Icon(
                                    Icons.image,
                                    size: 100,
                                    color: Colors.grey,
                                  );
                                },
                              ))
                      : const Center(
                          child: Icon(
                            Icons.image_not_supported,
                            size: 100,
                            color: Colors.grey,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 24),
              // Nombre
              Text(
                widget.producto["nombre"],
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2B4C6F),
                ),
              ),
              const SizedBox(height: 8),
              // Categoría
              Chip(
                label: Text(widget.producto["categoria"]),
                backgroundColor: const Color(0xFF7DB6F5),
                labelStyle: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 16),
              // Precio
              Text(
                "S/ ${widget.producto["precio"].toStringAsFixed(2)}",
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A6DFF),
                ),
              ),
              const SizedBox(height: 24),
              // Cantidad
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const Text(
                    "Cantidad:",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(width: 16),
                  IconButton(
                    onPressed: cantidad > 1
                        ? () => setState(() => cantidad--)
                        : null,
                    icon: const Icon(Icons.remove_circle),
                  ),
                  Text(
                    "$cantidad",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(() => cantidad++),
                    icon: const Icon(Icons.add_circle),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              // Botones de acción
              PrimaryButton(
                label: _isLoading ? 'Cargando...' : 'Agregar al Carrito',
                width: double.infinity,
                onPressed: _isLoading ? null : _agregarAlCarrito,
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _isLoading ? null : () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                  side: BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'Volver al Catálogo',
                  style: TextStyle(fontSize: 18, color: AppColors.primary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================== SIGN UP ====================
class SignUpScreen extends StatefulWidget {
  final Map<String, dynamic>? producto;
  const SignUpScreen({super.key, this.producto});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _correoController = TextEditingController();
  final _nombresController = TextEditingController();
  final _apellidosController = TextEditingController();
  final _passController = TextEditingController();
  final _confirmPassController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;
  late final AnimationController _animController;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.16),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _fade = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _correoController.dispose();
    _nombresController.dispose();
    _apellidosController.dispose();
    _passController.dispose();
    _confirmPassController.dispose();
    _animController.dispose();
    super.dispose();
  }

  String? _confirmPasswordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Confirma tu contraseña';
    }
    if (value != _passController.text) {
      return 'Las contraseñas no coinciden';
    }
    return null;
  }

  Future<void> _handleSignUp() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final nombreCompleto =
        '${_nombresController.text.trim()} ${_apellidosController.text.trim()}'
            .trim();

    setState(() => _isLoading = true);
    try {
      final auth = AuthService();
      final result = await auth.signUp(
        nombre: _nombresController.text.trim(),
        email: _correoController.text,
        password: _passController.text,
        passwordConfirm: _confirmPassController.text,
      );

      if (!result['success']) {
        if (mounted) {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Error'),
              content: Text(result['message'] ?? 'Error en el registro.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
        return;
      }

      // Guardar usuario
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('current_user', result['user']['name']);
      if (result['token'] != null) {
        await prefs.setString('auth_token', result['token']);
      }

      // Procesar acción pendiente si existe
      final pending = prefs.getString('pending_action');
      if (pending != null && mounted) {
        try {
          final action = jsonDecode(pending) as Map<String, dynamic>;
          await prefs.remove('pending_action');

          if (action['type'] == 'add') {
            final producto = Map<String, dynamic>.from(
              action['producto'] ?? {},
            );
            final cantidadA = (action['cantidad'] ?? 1) as int;
            final now = DateTime.now().toIso8601String();
            final item = Map<String, dynamic>.from(producto);
            item['fecha'] = now;
            item['user'] = nombreCompleto;
            CarritoGlobal().agregar(item, cantidad: cantidadA);
            if (mounted) {
              Navigator.pop(context, true);
            }
            return;
          }
        } catch (e) {
          // Ignore and continue
        }
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final formWidth = screenWidth < 420 ? screenWidth * 0.9 : 420.0;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: FadeTransition(
                opacity: _fade,
                child: SlideTransition(
                  position: _slide,
                  child: SingleChildScrollView(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          const SizedBox(width: double.maxFinite),
                          Hero(
                            tag: 'logo',
                            child: Image.asset(
                              'assets/img/image.png',
                              width: Responsive.width(context, 100),
                            ),
                          ),
                          SizedBox(height: Responsive.height(context, 10)),
                          Text('Usuario', style: AppTextStyles.h1),
                          SizedBox(height: Responsive.height(context, 10)),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              GestureDetector(
                                onTap: () => Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        LoginScreen(producto: widget.producto),
                                  ),
                                ),
                                child: Container(
                                  padding: Responsive.symmetric(
                                    context,
                                    horizontal: 18,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(28),
                                    border: Border.all(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                  child: Text(
                                    'Iniciar sesión',
                                    style: AppTextStyles.h2,
                                  ),
                                ),
                              ),
                              SizedBox(width: Responsive.width(context, 12)),
                              PrimaryButton(
                                label: 'Registrarse',
                                onPressed: () {},
                                width: Responsive.width(context, 150),
                              ),
                            ],
                          ),
                          SizedBox(height: Responsive.height(context, 20)),
                          SizedBox(
                            width: formWidth,
                            child: TextFormField(
                              controller: _correoController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: AppInputStyles.defaultInput(
                                label: 'Correo electronico',
                                isPassword: false,
                                obscureText: false,
                                onToggleObscure: null,
                                suffix: null,
                              ),
                              validator: Validators.email,
                            ),
                          ),
                          SizedBox(height: Responsive.height(context, 12)),
                          SizedBox(
                            width: formWidth,
                            child: TextFormField(
                              controller: _nombresController,
                              decoration: AppInputStyles.defaultInput(
                                label: 'Nombres',
                                isPassword: false,
                                obscureText: false,
                                onToggleObscure: null,
                                suffix: null,
                              ),
                              validator: (value) =>
                                  value == null || value.isEmpty
                                  ? 'Ingresa tus nombres'
                                  : null,
                            ),
                          ),
                          SizedBox(height: Responsive.height(context, 12)),
                          SizedBox(
                            width: formWidth,
                            child: TextFormField(
                              controller: _apellidosController,
                              decoration: AppInputStyles.defaultInput(
                                label: 'Apellidos',
                                isPassword: false,
                                obscureText: false,
                                onToggleObscure: null,
                                suffix: null,
                              ),
                              validator: (value) =>
                                  value == null || value.isEmpty
                                  ? 'Ingresa tus apellidos'
                                  : null,
                            ),
                          ),
                          SizedBox(height: Responsive.height(context, 12)),
                          SizedBox(
                            width: formWidth,
                            child: TextFormField(
                              controller: _passController,
                              obscureText: _obscurePassword,
                              obscuringCharacter: '*',
                              decoration: AppInputStyles.defaultInput(
                                label: 'Contraseña',
                                isPassword: true,
                                obscureText: _obscurePassword,
                                onToggleObscure: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                                suffix: null,
                              ),
                              validator: Validators.password,
                            ),
                          ),
                          SizedBox(height: Responsive.height(context, 12)),
                          SizedBox(
                            width: formWidth,
                            child: TextFormField(
                              controller: _confirmPassController,
                              obscureText: _obscureConfirmPassword,
                              obscuringCharacter: '*',
                              decoration: AppInputStyles.defaultInput(
                                label: 'Confirmar Contraseña',
                                isPassword: true,
                                obscureText: _obscureConfirmPassword,
                                onToggleObscure: () {
                                  setState(() {
                                    _obscureConfirmPassword =
                                        !_obscureConfirmPassword;
                                  });
                                },
                                suffix: null,
                              ),
                              validator: _confirmPasswordValidator,
                            ),
                          ),
                          SizedBox(height: Responsive.height(context, 20)),
                          PrimaryButton(
                            label: _isLoading ? 'Creando...' : 'Crear cuenta',
                            width: formWidth,
                            icon: _isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : const Icon(
                                    Icons.login,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                            onPressed: _isLoading ? null : _handleSignUp,
                          ),
                          SizedBox(height: Responsive.height(context, 10)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Text(
              "Al ingresar aceptas los ''Terminos y Condiciones''",
              style: TextStyle(fontSize: Responsive.fontSize(context, 14)),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: Responsive.height(context, 20)),
          ],
        ),
      ),
    );
  }
}

// ==================== LOGIN ====================
class LoginScreen extends StatefulWidget {
  final Map<String, dynamic>? producto;
  const LoginScreen({super.key, this.producto});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _correoController = TextEditingController();
  final _passController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _correoController.dispose();
    _passController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);
    try {
      final auth = AuthService();
      final result = await auth.login(
        email: _correoController.text,
        password: _passController.text,
      );

      if (!result['success']) {
        if (mounted) {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Error'),
              content: Text(result['message'] ?? 'Credenciales inválidas.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
        return;
      }

      // Guardar usuario y token
      final prefs = await SharedPreferences.getInstance();
      if (result['token'] != null) {
        await prefs.setString('auth_token', result['token']);
      }
      final username = result['user']['name'];
      await prefs.setString('current_user', username);

      // Procesar acción pendiente si existe
      final pending = prefs.getString('pending_action');
      if (pending != null && mounted) {
        try {
          final action = jsonDecode(pending) as Map<String, dynamic>;
          await prefs.remove('pending_action');

          if (action['type'] == 'add') {
            final producto = Map<String, dynamic>.from(
              action['producto'] ?? {},
            );
            final cantidadA = (action['cantidad'] ?? 1) as int;
            final now = DateTime.now().toIso8601String();
            final item = Map<String, dynamic>.from(producto);
            item['fecha'] = now;
            item['user'] = username;
            CarritoGlobal().agregar(item, cantidad: cantidadA);
            if (mounted) {
              Navigator.pop(context, true);
            }
            return;
          }
        } catch (e) {
          // Ignore and continue
        }
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6F0FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF7DB6F5),
        elevation: 0,
        title: const Text(
          'Iniciar Sesión',
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Bienvenido',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2B4C6F),
                  ),
                ),
                const SizedBox(height: 32),
                TextFormField(
                  controller: _correoController,
                  decoration: InputDecoration(
                    labelText: 'CORREO',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Ingrese su correo' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passController,
                  decoration: InputDecoration(
                    labelText: 'CONTRASEÑA',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: Colors.grey,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                  ),
                  obscureText: _obscurePassword,
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Ingrese una contraseña' : null,
                ),
                const SizedBox(height: 32),
                PrimaryButton(
                  label: _isLoading ? 'Cargando...' : 'Iniciar Sesión',
                  width: double.infinity,
                  icon: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : null,
                  onPressed: _isLoading ? null : _handleLogin,
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          SignUpScreen(producto: widget.producto),
                    ),
                  ),
                  child: const Text(
                    '¿No tienes cuenta? Regístrate',
                    style: TextStyle(color: Color(0xFF7DB6F5)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
