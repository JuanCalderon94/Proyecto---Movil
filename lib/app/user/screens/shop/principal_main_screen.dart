import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/utils/responsive.dart';
import 'package:flutter_application_1/core/utils/product_image_mapper.dart';
import 'package:flutter_application_1/core/styles/input_styles.dart';
import 'package:flutter_application_1/core/styles/button_styles.dart';
// Removed unused imports: carrito_global and shared_preferences
import 'package:flutter_application_1/core/config.dart';
import 'package:flutter_application_1/app/data/carrito_global.dart';
import 'package:flutter_application_1/models/product.dart';
import 'package:flutter_application_1/services/api.dart';
import 'package:flutter_application_1/app/user/screens/shop/product_detail.dart';
import 'package:flutter_application_1/models/category.dart';

class PrincipalMain extends StatefulWidget {
  const PrincipalMain({super.key});

  @override
  State<PrincipalMain> createState() => _PrincipalMainState();
}

class _PrincipalMainState extends State<PrincipalMain> {
  int selectedCategory = 0;
  int _selectedIndex = 1;
  late Future<List<Product>> _productsFuture;
  List<Category> _categories = [Category(id: 0, nombre: 'Todos')];
  late TextEditingController _searchController;
  // Animation controls
  final int _cardAnimDurationMs = 350;
  final int _staggerMs = 60;
  final Map<int, bool> _cardPressed = {};
  final Map<int, bool> _favPulse = {};
  final Set<int> _favorites = {};

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      final cats = await fetchCategories(baseUrl: kApiBaseUrl);
      setState(() {
        _categories = [Category(id: 0, nombre: 'Todos'), ...cats];
      });
    } catch (e) {
      // si falla, dejamos la lista por defecto con 'Todos'
      debugPrint('Error cargando categorías: $e');
    } finally {
      // carga productos (sin filtro inicial)
      setState(() {
        _productsFuture = fetchProducts(baseUrl: kApiBaseUrl);
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Product> _filteredProducts(
    List<Product> products,
    List<String> categories,
  ) {
    String searchTerm = _searchController.text.toLowerCase();
    String categoryName = categories[selectedCategory];

    return products.where((p) {
      bool matchesSearch =
          searchTerm.isEmpty || (p.nombre.toLowerCase().contains(searchTerm));
      bool matchesCategory =
          categoryName == 'Todos' || (p.categoria ?? 'General') == categoryName;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    // More granular responsive grid
    int crossAxisCount;
    double childAspectRatio;
    if (screenWidth < 480) {
      crossAxisCount = 1;
      childAspectRatio = 0.95;
    } else if (screenWidth < 700) {
      crossAxisCount = 2;
      childAspectRatio = 0.8;
    } else if (screenWidth < 1000) {
      crossAxisCount = 3;
      childAspectRatio = 0.85;
    } else if (screenWidth < 1400) {
      crossAxisCount = 4;
      childAspectRatio = 0.9;
    } else {
      crossAxisCount = 5;
      childAspectRatio = 0.95;
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 110,
        leadingWidth: 50,
        title: Hero(
          tag: 'logo',
          child: Image.asset(
            'assets/img/image.png',
            width: screenWidth < 700 ? 72 : 110,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade50, Colors.white],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              SizedBox(height: Responsive.height(context, 12)),
              Padding(
                padding: Responsive.symmetric(context, horizontal: 16),
                child: SizedBox(
                  width: screenWidth < 700 ? double.infinity : 550,
                  child: TextFormField(
                    controller: _searchController,
                    keyboardType: TextInputType.text,
                    onChanged: (_) => setState(() {}),
                    decoration: AppInputStyles.defaultInput(
                      label: '¿Que desea comprar?',
                      isPassword: false,
                      obscureText: false,
                      onToggleObscure: null,
                      suffix: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: Colors.grey),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                            )
                          : const Icon(Icons.search, color: Colors.grey),
                    ),
                  ),
                ),
              ),
              // Product grid
              Expanded(
                child: FutureBuilder<List<Product>>(
                  future: _productsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: Responsive.all(context, 16.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                size: 64,
                                color: Colors.red,
                              ),
                              SizedBox(height: Responsive.height(context, 16)),
                              Text(
                                'Error al cargar productos',
                                style: TextStyle(
                                  fontSize: Responsive.fontSize(context, 18),
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: Responsive.height(context, 8)),
                              Text(
                                '${snapshot.error}',
                                style: TextStyle(
                                  fontSize: Responsive.fontSize(context, 14),
                                ),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: Responsive.height(context, 16)),
                              PrimaryButton(
                                label: 'Reintentar',
                                width: Responsive.width(context, 160),
                                onPressed: () {
                                  setState(() {
                                    _productsFuture = fetchProducts(
                                      baseUrl: kApiBaseUrl,
                                    );
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    }
                    final products = snapshot.data ?? [];
                    final categoriesNames = _categories
                        .map((c) => c.nombre)
                        .toList();
                    if (selectedCategory >= categoriesNames.length) {
                      selectedCategory = 0;
                    }
                    final filtered = _filteredProducts(
                      products,
                      categoriesNames,
                    );

                    return Column(
                      children: [
                        Padding(
                          padding: Responsive.symmetric(
                            context,
                            horizontal: 16,
                          ),
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: _categories[selectedCategory].nombre,
                            icon: const Icon(Icons.expand_more),
                            iconSize: 24,
                            elevation: 16,
                            style: TextStyle(
                              color: Color.fromARGB(255, 22, 119, 199),
                              fontSize: Responsive.fontSize(context, 15),
                              fontWeight: FontWeight.w600,
                            ),
                            underline: Container(
                              height: Responsive.height(context, 2),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Color.fromARGB(255, 22, 119, 199),
                                    Colors.blue.shade400,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(1),
                              ),
                            ),
                            onChanged: (String? newValue) async {
                              if (newValue == null) return;
                              final index = _categories.indexWhere(
                                (c) => c.nombre == newValue,
                              );
                              if (index < 0) return;
                              setState(() {
                                selectedCategory = index;
                                _searchController.clear();
                                // solicitar productos filtrados por id (si index == 0 -> sin filtro)
                                final categoriaParam = (index == 0)
                                    ? null
                                    : _categories[index].id.toString();
                                _productsFuture = fetchProducts(
                                  baseUrl: kApiBaseUrl,
                                  categoria: categoriaParam,
                                );
                              });
                            },
                            items: _categories
                                .map<DropdownMenuItem<String>>(
                                  (Category c) => DropdownMenuItem<String>(
                                    value: c.nombre,
                                    child: Padding(
                                      padding: Responsive.symmetric(
                                        context,
                                        vertical: 8,
                                      ),
                                      child: Row(
                                        children: [
                                          if (c.id == 0)
                                            const Icon(
                                              Icons.apps,
                                              size: 18,
                                              color: Color.fromARGB(
                                                255,
                                                22,
                                                119,
                                                199,
                                              ),
                                            )
                                          else
                                            const Icon(
                                              Icons.category,
                                              size: 18,
                                              color: Color.fromARGB(
                                                255,
                                                22,
                                                119,
                                                199,
                                              ),
                                            ),
                                          SizedBox(
                                            width: Responsive.width(context, 8),
                                          ),
                                          Text(c.nombre),
                                        ],
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                        Expanded(
                          child: GridView.builder(
                            padding: Responsive.symmetric(
                              context,
                              horizontal: 16,
                              vertical: 8,
                            ),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: crossAxisCount,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: childAspectRatio,
                                ),
                            itemCount: filtered.length,
                            itemBuilder: (context, idx) {
                              final product = filtered[idx];
                              // Prefer a local asset that matches the product name.
                              // Use centralized product image mapping
                              String? image =
                                  product.imagenUrl ??
                                  getProductImagePath(product.nombre);
                              final descripcion =
                                  product.descripcion ?? 'Sin descripción';
                              final categoria = product.categoria ?? 'General';
                              return _buildProductCard(
                                context,
                                product,
                                image,
                                descripcion,
                                categoria,
                                idx,
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              SizedBox(height: Responsive.height(context, 12)),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 22, 119, 199),
          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8)],
          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        ),
        child: SafeArea(
          child: Padding(
            padding: Responsive.symmetric(
              context,
              horizontal: 8.0,
              vertical: 6.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() => _selectedIndex = 0);
                    Navigator.pushReplacementNamed(context, 'user');
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.person,
                        color: _selectedIndex == 0
                            ? Colors.white
                            : Colors.white70,
                      ),
                      SizedBox(height: Responsive.height(context, 4)),
                      Text(
                        'Usuario',
                        style: TextStyle(
                          color: _selectedIndex == 0
                              ? Colors.white
                              : Colors.white70,
                          fontSize: Responsive.fontSize(context, 12),
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() => _selectedIndex = 1);
                    Navigator.pushReplacementNamed(context, 'principal');
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.store,
                        color: _selectedIndex == 1
                            ? Colors.white
                            : Colors.white70,
                      ),
                      SizedBox(height: Responsive.height(context, 4)),
                      Text(
                        'Tienda',
                        style: TextStyle(
                          color: _selectedIndex == 1
                              ? Colors.white
                              : Colors.white70,
                          fontSize: Responsive.fontSize(context, 12),
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() => _selectedIndex = 2);
                    Navigator.pushNamed(context, 'carrito');
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.shopping_cart,
                        color: _selectedIndex == 2
                            ? Colors.white
                            : Colors.white70,
                      ),
                      SizedBox(height: Responsive.height(context, 4)),
                      Text(
                        'Carrito',
                        style: TextStyle(
                          color: _selectedIndex == 2
                              ? Colors.white
                              : Colors.white70,
                          fontSize: Responsive.fontSize(context, 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductCard(
    BuildContext context,
    Product product,
    String? image,
    String descripcion,
    String categoria,
    int index,
  ) {
    final delayMs = (index % 6) * _staggerMs;
    final totalMs = _cardAnimDurationMs + delayMs;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: totalMs),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        final scaledValue = value < (delayMs / totalMs)
            ? 0.0
            : ((value - (delayMs / totalMs)) / (1.0 - (delayMs / totalMs)));
        return Transform.scale(
          scale: 0.9 + 0.1 * scaledValue.clamp(0.0, 1.0),
          child: Opacity(opacity: scaledValue.clamp(0.0, 1.0), child: child),
        );
      },
      child: InkWell(
        onTapDown: (_) => setState(() => _cardPressed[index] = true),
        onTapCancel: () => setState(() => _cardPressed[index] = false),
        onTapUp: (_) => Future.delayed(const Duration(milliseconds: 120), () {
          if (mounted) setState(() => _cardPressed[index] = false);
        }),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProductDetailScreen(product: product),
            ),
          );
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              _buildColorfulCard(
                product,
                categoria,
                descripcion,
                image,
                context,
                index,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper method to get colors based on category
  Map<String, dynamic> _getColorScheme(String categoria) {
    final schemes = {
      'Mouse': {
        'primary': const Color(0xFF87EAF2), // pastel cyan
        'light': const Color(0xFFDFF9FB),
        'dark': const Color(0xFF00C2D1),
      },
      'Teclados': {
        'primary': const Color(0xFFD6B8FF), // pastel purple
        'light': const Color(0xFFF6EEFF),
        'dark': const Color(0xFFB07BEA),
      },
      'Tintas': {
        'primary': const Color(0xFFFFC1D9), // pastel pink
        'light': const Color(0xFFFFF0F6),
        'dark': const Color(0xFFFF7AB6),
      },
      'Discos duros': {
        'primary': const Color(0xFFA7D8FF), // pastel blue
        'light': const Color(0xFFF0F9FF),
        'dark': const Color(0xFF66B3FF),
      },
    };

    return schemes[categoria] ??
        {
          'primary': const Color(0xFF167FC7),
          'light': const Color(0xFF7DB6F5),
          'dark': const Color(0xFF1A6DFF),
        };
  }

  // Build colorful card widget
  Widget _buildColorfulCard(
    Product product,
    String categoria,
    String description,
    String? image,
    BuildContext context,
    int index,
  ) {
    final colorScheme = _getColorScheme(categoria);
    final primaryColor = colorScheme['primary'] as Color;
    final lightColor = colorScheme['light'] as Color;
    final darkColor = colorScheme['dark'] as Color;

    return AnimatedScale(
      scale: (_cardPressed[index] ?? false) ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Color.fromRGBO(
                primaryColor.r.toInt(),
                primaryColor.g.toInt(),
                primaryColor.b.toInt(),
                0.2,
              ),
              blurRadius: 16,
              spreadRadius: 2,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Premium Image Section with Colored Overlay
              Expanded(
                child: Stack(
                  children: [
                    // Image
                    ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                      child: image != null && image.isNotEmpty
                          ? Image(
                              image: getProductImageProvider(image),
                              fit: BoxFit.cover,
                              width: double.infinity,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [lightColor, primaryColor],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.image,
                                    size: 40,
                                    color: Colors.white,
                                  ),
                                );
                              },
                            )
                          : Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [lightColor, primaryColor],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.image,
                                size: 40,
                                color: Colors.white,
                              ),
                            ),
                    ),
                    // Colored gradient overlay
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Color.fromRGBO(
                              primaryColor.r.toInt(),
                              primaryColor.g.toInt(),
                              primaryColor.b.toInt(),
                              0.25,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Category Badge - Colorful
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [primaryColor, darkColor],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Color.fromRGBO(
                                primaryColor.r.toInt(),
                                primaryColor.g.toInt(),
                                primaryColor.b.toInt(),
                                0.5,
                              ),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: Text(
                          categoria,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: Responsive.fontSize(context, 11),
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                    // Favorite Button with pulse animation
                    Positioned(
                      top: 10,
                      left: 10,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            final id = product.id;
                            if (_favorites.contains(id)) {
                              _favorites.remove(id);
                            } else {
                              _favorites.add(id);
                              _favPulse[index] = true;
                              Future.delayed(
                                const Duration(milliseconds: 260),
                                () {
                                  if (mounted) {
                                    setState(() => _favPulse[index] = false);
                                  }
                                },
                              );
                            }
                          });
                        },
                        child: AnimatedScale(
                          scale: (_favPulse[index] ?? false) ? 1.25 : 1.0,
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeOutBack,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Color.fromRGBO(
                                    Colors.black.r.toInt(),
                                    Colors.black.g.toInt(),
                                    Colors.black.b.toInt(),
                                    0.12,
                                  ),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            padding: Responsive.all(context, 8),
                            child: Icon(
                              _favorites.contains(product.id)
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: _favorites.contains(product.id)
                                  ? Colors.red.shade400
                                  : primaryColor,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Colorful Content Section
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white,
                      Color.fromRGBO(
                        lightColor.r.toInt(),
                        lightColor.g.toInt(),
                        lightColor.b.toInt(),
                        0.1,
                      ),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    Responsive.width(context, 14),
                    Responsive.height(context, 14),
                    Responsive.width(context, 14),
                    Responsive.height(context, 12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Name
                      Text(
                        product.nombre,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: Responsive.fontSize(context, 14),
                          color: darkColor,
                          letterSpacing: -0.3,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: Responsive.height(context, 6)),
                      // Description
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: Responsive.fontSize(context, 11.5),
                          color: Colors.grey[600],
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: Responsive.height(context, 12)),
                      // Price and Button Row - make flexible to avoid overflow on narrow screens
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Price with Currency (takes remaining space)
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'S/${product.costoUnit.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: Responsive.fontSize(context, 16),
                                    color: primaryColor,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                SizedBox(height: Responsive.height(context, 6)),
                                Text(
                                  'Stock: ${product.stock}',
                                  style: TextStyle(
                                    fontSize: Responsive.fontSize(context, 11),
                                    color: Colors.grey[700],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Botón rápido para agregar al carrito
                          IconButton(
                            icon: const Icon(Icons.add_shopping_cart_outlined),
                            color: primaryColor,
                            tooltip: 'Agregar al carrito',
                            onPressed: () {
                              final productoMap = {
                                'id': product.id,
                                'nombre': product.nombre,
                                'precio': product.costoUnit,
                                'descripcion': description,
                                'categoria': categoria,
                                'imagen': product.imagenUrl ?? image,
                              };
                              CarritoGlobal().agregar(productoMap, cantidad: 1);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Producto agregado al carrito'),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                              setState(() {});
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
