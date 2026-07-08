import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/utils/responsive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_1/core/styles/button_styles.dart';
import 'dart:convert';
import 'package:flutter_application_1/app/user/screens/chatbot/chatbot_screen.dart';
import 'package:flutter_application_1/app/user/screens/dashboard/notifications_page.dart';
import 'package:flutter_application_1/app/user/screens/dashboard/settings_page.dart';
import 'package:flutter_application_1/app/user/screens/dashboard/admin_profile_view.dart';
import 'package:flutter_application_1/app/user/screens/shop/user_purchase_flow.dart';

// ==================== MODELOS ====================
class AdminProduct {
  String id;
  String nombre;
  double precio;
  String categoria;
  int stock;
  String imagen;

  AdminProduct({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.categoria,
    required this.stock,
    required this.imagen,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'nombre': nombre,
    'precio': precio,
    'categoria': categoria,
    'stock': stock,
    'imagen': imagen,
  };

  factory AdminProduct.fromMap(Map<String, dynamic> map) => AdminProduct(
    id: map['id'] ?? '',
    nombre: map['nombre'] ?? '',
    precio: (map['precio'] ?? 0).toDouble(),
    categoria: map['categoria'] ?? '',
    stock: map['stock'] ?? 0,
    imagen: map['imagen'] ?? '',
  );
}

class AdminOrder {
  String id;
  String clienteNombre;
  String clienteEmail;
  double total;
  String fecha;
  String estado; // pending, processing, completed, cancelled
  List<dynamic> items;

  AdminOrder({
    required this.id,
    required this.clienteNombre,
    required this.clienteEmail,
    required this.total,
    required this.fecha,
    required this.estado,
    required this.items,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'clienteNombre': clienteNombre,
    'clienteEmail': clienteEmail,
    'total': total,
    'fecha': fecha,
    'estado': estado,
    'items': items,
  };

  factory AdminOrder.fromMap(Map<String, dynamic> map) => AdminOrder(
    id: map['id'] ?? '',
    clienteNombre: map['clienteNombre'] ?? '',
    clienteEmail: map['clienteEmail'] ?? '',
    total: (map['total'] ?? 0).toDouble(),
    fecha: map['fecha'] ?? '',
    estado: map['estado'] ?? 'pending',
    items: map['items'] ?? [],
  );
}

// ==================== ADMIN DASHBOARD ====================
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedTab =
      0; // 0: Home, 1: Análisis, 2: Pendientes, 3: Notificaciones, 4: Productos, 5: Pedidos, 6: Inventario, 7: Usuarios, 8: Reportes, 9: Chatbot
  List<AdminProduct> _products = [];
  List<AdminOrder> _orders = [];
  List<Map<String, dynamic>> _customers = [];
  bool _isLoading = true;
  bool _sidebarExpanded = true;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _loadData();
    _cargarPerfilAdmin();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();

    // Cargar productos
    final productsJson = prefs.getString('admin_products');
    if (productsJson != null) {
      final list = jsonDecode(productsJson) as List;
      _products = list
          .map((e) => AdminProduct.fromMap(e as Map<String, dynamic>))
          .toList();
    } else {
      // Datos de ejemplo
      _products = [
        AdminProduct(
          id: '1',
          nombre: 'Mouse Gamer X',
          precio: 45.0,
          categoria: 'Mouse',
          stock: 50,
          imagen: 'assets/img/image.png',
        ),
        AdminProduct(
          id: '2',
          nombre: 'Teclado Mecánico',
          precio: 75.0,
          categoria: 'Teclados',
          stock: 30,
          imagen: 'assets/img/image.png',
        ),
      ];
      await _saveProducts();
    }

    // Cargar pedidos
    final ordersJson = prefs.getString('admin_orders');
    if (ordersJson != null) {
      final list = jsonDecode(ordersJson) as List;
      _orders = list
          .map((e) => AdminOrder.fromMap(e as Map<String, dynamic>))
          .toList();
    }

    // Cargar clientes desde purchases
    final purchasesJson = prefs.getString('purchases');
    if (purchasesJson != null) {
      final purchases = jsonDecode(purchasesJson) as List;
      _customers = purchases.cast<Map<String, dynamic>>();
    }

    setState(() => _isLoading = false);
  }

  Future<void> _saveProducts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'admin_products',
      jsonEncode(_products.map((p) => p.toMap()).toList()),
    );
  }

  Future<void> _saveOrders() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'admin_orders',
      jsonEncode(_orders.map((o) => o.toMap()).toList()),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final isMobile = screenWidth < 860;
        final sidebarWidth = screenWidth >= 1200
            ? 280.0
            : screenWidth >= 1000
            ? 260.0
            : 240.0;

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            leading: IconButton(
              icon: Icon(
                isMobile
                    ? Icons.menu
                    : _sidebarExpanded
                    ? Icons.menu_open
                    : Icons.menu,
                color: Colors.white,
              ),
              onPressed: () {
                if (isMobile) {
                  _scaffoldKey.currentState?.openDrawer();
                  return;
                }
                setState(() => _sidebarExpanded = !_sidebarExpanded);
              },
            ),
            title: const Text(
              'Panel de Administración',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            elevation: 0,
            actions: [
              IconButton(
                tooltip: 'Escanear venta (QR)',
                icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => QRScannerScreen(
                        title: 'Escanear venta',
                        onScan: (code) async {
                          final ok = await _verifyPurchaseFromQr(code);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                ok
                                    ? 'Venta verificada'
                                    : 'No se encontró la compra',
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Notificaciones',
                icon: const Icon(Icons.notifications_none, color: Colors.white),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const NotificationsPage(),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Configuración',
                icon: const Icon(Icons.settings, color: Colors.white),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SettingsPage()),
                  );
                },
              ),
              IconButton(
                tooltip: 'Chatbot',
                icon: const Icon(
                  Icons.chat_bubble_outline,
                  color: Colors.white,
                ),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ChatbotScreen()),
                  );
                },
              ),
            ],
          ),
          drawer: isMobile
              ? Drawer(
                  child: SafeArea(child: _buildSidebarContent(isMobile: true)),
                )
              : null,
          body: isMobile
              ? _buildContent()
              : Row(
                  children: [
                    if (_sidebarExpanded)
                      Container(
                        width: sidebarWidth,
                        color: AppColors.surface,
                        child: _buildSidebarContent(isMobile: false),
                      ),
                    Expanded(child: _buildContent()),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildSidebarContent({required bool isMobile}) {
    return SingleChildScrollView(
      padding: Responsive.symmetric(context, horizontal: 12, vertical: 16),
      child: Column(
        children: [
          _buildProfileDropdown(),
          SizedBox(height: Responsive.height(context, 12)),
          _buildStyledSection(
            icon: Icons.dashboard_customize,
            title: 'Panel de Control',
            children: [
              _buildNestedItem(
                'Resumen General',
                0,
                Icons.dashboard,
                closeOnTap: isMobile,
              ),
              _buildNestedItem(
                'Análisis de ventas',
                1,
                Icons.show_chart,
                closeOnTap: isMobile,
              ),
              _buildNestedItem(
                'Lista de pendientes',
                2,
                Icons.list_alt,
                closeOnTap: isMobile,
              ),
            ],
          ),
          SizedBox(height: Responsive.height(context, 8)),
          _buildStyledSection(
            icon: Icons.storefront,
            title: 'Gestión de Tienda',
            children: [
              _buildNestedItem(
                'Ver productos',
                4,
                Icons.inventory_2,
                closeOnTap: isMobile,
              ),
              _buildNestedItem(
                'Pedidos',
                5,
                Icons.shopping_cart,
                closeOnTap: isMobile,
              ),
              _buildNestedItem(
                'Inventario',
                6,
                Icons.store,
                closeOnTap: isMobile,
              ),
              ListTile(
                dense: true,
                leading: const Icon(
                  Icons.add_box,
                  size: 18,
                  color: AppColors.primaryDark,
                ),
                title: const Text('Nuevo producto'),
                onTap: () {
                  if (isMobile) Navigator.of(context).maybePop();
                  _showAddProductDialog();
                },
              ),
            ],
          ),
          SizedBox(height: Responsive.height(context, 8)),
          _buildStyledSection(
            icon: Icons.admin_panel_settings,
            title: 'Administración',
            children: [
              _buildNestedItem(
                'Usuarios',
                7,
                Icons.people,
                closeOnTap: isMobile,
              ),
              _buildNestedItem(
                'Reportes',
                8,
                Icons.assessment,
                closeOnTap: isMobile,
              ),
            ],
          ),
          SizedBox(height: Responsive.height(context, 18)),
          Padding(
            padding: Responsive.symmetric(context, horizontal: 0),
            child: PrimaryButton(
              label: 'Cerrar Sesión',
              width: double.infinity,
              onPressed: () => _cerrarSesionAdmin(isMobile: isMobile),
            ),
          ),
          SizedBox(height: Responsive.height(context, 24)),
        ],
      ),
    );
  }

  Future<void> _cerrarSesionAdmin({bool isMobile = false}) async {
    // Cierra el drawer si está abierto en vista móvil
    if (isMobile && Navigator.of(context).canPop()) {
      Navigator.of(context).maybePop();
    }

    // Limpia cualquier dato de sesión guardado localmente
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');
    await prefs.remove('refresh_token');

    if (!mounted) return;

    // Regresa a la pantalla de selección de usuario y elimina
    // todo el historial de navegación del admin
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil('select_user', (route) => false);
  }

  Widget _buildNestedItem(
    String title,
    int index,
    IconData icon, {
    bool closeOnTap = false,
  }) {
    final isSelected = _selectedTab == index;
    return ListTile(
      dense: true,
      leading: Icon(
        icon,
        size: 18,
        color: isSelected ? AppColors.primary : AppColors.primaryDark,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? AppColors.primary : AppColors.primaryDark,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          fontSize: Responsive.fontSize(context, 13),
        ),
      ),
      onTap: () {
        if (closeOnTap) {
          Navigator.of(context).maybePop();
        }
        setState(() => _selectedTab = index);
      },
    );
  }

  Future<bool> _verifyPurchaseFromQr(String code) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('purchases');
    final List list = raw != null ? jsonDecode(raw) as List : [];
    String producto = '';
    String user = '';
    for (final line in code.split('\n')) {
      final l = line.trim();
      final lower = l.toLowerCase();
      if (lower.startsWith('producto:')) {
        producto = l.substring('Producto:'.length).trim();
      } else if (lower.startsWith('usuario:')) {
        user = l.substring('Usuario:'.length).trim();
      }
    }
    bool updated = false;
    for (int i = 0; i < list.length; i++) {
      final m = Map<String, dynamic>.from(list[i]);
      final matchProducto = producto.isEmpty || m['producto'] == producto;
      final matchUser = user.isEmpty || m['user'] == user;
      if (matchProducto && matchUser) {
        if (m['verified'] != true) {
          m['verified'] = true;
          m['verifiedAt'] = DateTime.now().toIso8601String();
          list[i] = m;
          updated = true;
          break;
        }
      }
    }
    await prefs.setString('purchases', jsonEncode(list));
    if (updated) {
      setState(() {});
    }
    return updated;
  }

  Widget _buildStyledSection({
    required IconData icon,
    required String title,
    List<Widget>? children,
    VoidCallback? onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 8),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: children == null
          ? ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryLight, AppColors.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              title: Text(
                title,
                style: const TextStyle(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: onTap,
            )
          : ExpansionTile(
              tilePadding: Responsive.symmetric(context, horizontal: 12),
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryLight, AppColors.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              title: Text(
                title,
                style: const TextStyle(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
              children: children,
            ),
    );
  }

  String _adminName = 'Carlos Yepes';
  final String _adminEmailLabel = 'Dueño de la tienda';

  Future<void> _cargarPerfilAdmin() async {
    final prefs = await SharedPreferences.getInstance();
    final nombre = prefs.getString('admin_name');
    if (!mounted) return;
    setState(() {
      if (nombre != null && nombre.isNotEmpty) _adminName = nombre;
    });
  }

  Widget _buildProfileDropdown() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 8),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ExpansionTile(
        tilePadding: Responsive.symmetric(context, horizontal: 12, vertical: 8),
        leading: const CircleAvatar(
          radius: 22,
          backgroundImage: AssetImage(
            'assets/imagenes_para_el_flutter/profile_owner.jpg',
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _adminName,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF2B4C6F),
              ),
            ),
            SizedBox(height: Responsive.height(context, 4)),
            Text(
              _adminEmailLabel,
              style: TextStyle(
                fontSize: Responsive.fontSize(context, 12),
                color: Color(0xFF2B4C6F),
              ),
            ),
          ],
        ),
        childrenPadding: Responsive.symmetric(context, horizontal: 12),
        children: [
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.person_outline),
            title: const Text('Ver perfil'),
            onTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AdminProfileViewPage()),
              );
              _cargarPerfilAdmin();
            },
          ),
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.edit),
            title: const Text('Editar perfil'),
            onTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AdminProfileEditPage()),
              );
              _cargarPerfilAdmin();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    switch (_selectedTab) {
      case 0:
        return _buildDashboard();
      case 1:
        return _buildAnalysisTab();
      case 2:
        return _buildPendingListTab();
      case 3:
        return _buildNotificationsTab();
      case 4:
        return _buildProductsTab();
      case 5:
        return _buildOrdersTab();
      case 6:
        return _buildInventoryTab();
      case 7:
        return _buildUsersTab();
      case 8:
        return _buildReportsTab();
      case 9:
        return const Center(
          child: Text(
            'El Chatbot está disponible en el botón flotante o superior',
          ),
        );
      default:
        return _buildDashboard();
    }
  }

  Widget _buildAnalysisTab() {
    final totalRevenue = _orders.fold<double>(
      0,
      (sum, order) => sum + order.total,
    );
    final _ = _orders.isEmpty ? 0.0 : totalRevenue / _orders.length;

    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 450;
    final padding = isSmallScreen ? 12.0 : 24.0;
    final spacing = isSmallScreen ? 8.0 : 12.0;

    return SingleChildScrollView(
      padding: Responsive.all(context, padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Análisis de Ventas',
            style: TextStyle(
              fontSize: Responsive.fontSize(context, isSmallScreen ? 20 : 24),
              fontWeight: FontWeight.bold,
              color: Color(0xFF2B4C6F),
            ),
          ),

          SizedBox(height: Responsive.height(context, isSmallScreen ? 16 : 24)),
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final cross = w >= 1200
                  ? 3
                  : w >= 900
                  ? 3
                  : w >= 600
                  ? 2
                  : w >= 400
                  ? 2
                  : 1;
              final childAspect = isSmallScreen ? 1.1 : 1.0;
              return GridView.count(
                crossAxisCount: cross,
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
                childAspectRatio: childAspect,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildStatCard(
                    'Ventas Entregadas',
                    _orders.length.toString(),
                    Icons.shopping_cart,
                    Colors.green,
                  ),
                  _buildStatCard(
                    'Producto más vendido',
                    _orders.length.toString(),
                    Icons.shopping_bag,
                    Colors.blue,
                  ),
                  _buildStatCard(
                    'Ganancias del Mes ("Junio")',
                    'S/. ${totalRevenue.toStringAsFixed(2)}',
                    Icons.trending_up,
                    Colors.green,
                  ),
                  _buildStatCard(
                    'Total Clientes',
                    _orders.length.toString(),
                    Icons.people,
                    Colors.orange,
                  ),
                ],
              );
            },
          ),
          SizedBox(height: Responsive.height(context, isSmallScreen ? 20 : 24)),
          Text(
            'Últimos 10 pedidos',
            style: TextStyle(
              fontSize: Responsive.fontSize(context, isSmallScreen ? 16 : 18),
              fontWeight: FontWeight.bold,
              color: Color(0xFF2B4C6F),
            ),
          ),
          SizedBox(height: Responsive.height(context, isSmallScreen ? 12 : 12)),
          _buildOrdersTable(_orders.reversed.take(10).toList()),
        ],
      ),
    );
  }

  // ==================== LISTA DE PENDIENTES ====================
  Widget _buildPendingListTab() {
    final pending = _orders.where((o) => o.estado == 'pending').toList();
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 450;
    final padding = isSmallScreen ? 12.0 : 24.0;

    return SingleChildScrollView(
      padding: Responsive.all(context, padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Lista de pendientes',
            style: TextStyle(
              fontSize: Responsive.fontSize(context, isSmallScreen ? 20 : 24),
              fontWeight: FontWeight.bold,
              color: Color(0xFF2B4C6F),
            ),
          ),
          SizedBox(height: Responsive.height(context, isSmallScreen ? 12 : 16)),
          pending.isEmpty
              ? Padding(
                  padding: Responsive.all(context, isSmallScreen ? 12 : 24),
                  child: Text('No hay pendientes'),
                )
              : _buildOrdersTable(pending),
        ],
      ),
    );
  }

  // ==================== NOTIFICACIONES ====================
  Widget _buildNotificationsTab() {
    final notifications = [
      {
        'title': 'Stock bajo',
        'body': 'El producto Teclado Mecánico está bajo en stock.',
      },
      {
        'title': 'Nuevo pedido',
        'body': 'Se ha generado un nuevo pedido desde la tienda web.',
      },
      {
        'title': 'Backup diario',
        'body': 'Copia de seguridad completada correctamente.',
      },
    ];

    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 450;
    final padding = isSmallScreen ? 12.0 : 24.0;

    return SingleChildScrollView(
      padding: Responsive.all(context, padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Notificaciones y alertas',
            style: TextStyle(
              fontSize: Responsive.fontSize(context, isSmallScreen ? 20 : 24),
              fontWeight: FontWeight.bold,
              color: Color(0xFF2B4C6F),
            ),
          ),
          SizedBox(height: Responsive.height(context, isSmallScreen ? 12 : 16)),
          ...notifications.map(
            (n) => Card(
              child: ListTile(
                dense: isSmallScreen,
                leading: const Icon(
                  Icons.notification_important,
                  color: Colors.orange,
                ),
                title: Text(
                  n['title']!,
                  style: TextStyle(
                    fontSize: Responsive.fontSize(
                      context,
                      isSmallScreen ? 13 : 14,
                    ),
                  ),
                ),
                subtitle: Text(
                  n['body']!,
                  style: TextStyle(
                    fontSize: Responsive.fontSize(
                      context,
                      isSmallScreen ? 12 : 13,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== INVENTARIO ====================
  Widget _buildInventoryTab() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 450;
    final padding = isSmallScreen ? 12.0 : 24.0;

    return SingleChildScrollView(
      padding: Responsive.all(context, padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Gestión de Inventario',
            style: TextStyle(
              fontSize: Responsive.fontSize(context, isSmallScreen ? 20 : 24),
              fontWeight: FontWeight.bold,
              color: Color(0xFF2B4C6F),
            ),
          ),
          SizedBox(height: Responsive.height(context, isSmallScreen ? 12 : 16)),
          if (_products.isEmpty)
            Padding(
              padding: Responsive.all(context, isSmallScreen ? 12 : 24),
              child: Text('No hay productos'),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final isMobileList = constraints.maxWidth < 780;
                if (isMobileList) {
                  return Column(
                    children: _products.map((p) {
                      return Card(
                        margin: EdgeInsets.only(bottom: isSmallScreen ? 8 : 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Padding(
                          padding: Responsive.all(
                            context,
                            isSmallScreen ? 12 : 16,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      p.nombre,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: Responsive.fontSize(
                                          context,
                                          isSmallScreen ? 14 : 16,
                                        ),
                                        color: Color(0xFF2B4C6F),
                                      ),
                                    ),
                                  ),
                                  Text(
                                    'ID ${p.id}',
                                    style: TextStyle(
                                      fontSize: Responsive.fontSize(
                                        context,
                                        isSmallScreen ? 11 : 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: Responsive.height(context, 8)),
                              Text(
                                'Stock: ${p.stock}',
                                style: TextStyle(
                                  fontSize: Responsive.fontSize(
                                    context,
                                    isSmallScreen ? 12 : 13,
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: Responsive.height(
                                  context,
                                  isSmallScreen ? 8 : 12,
                                ),
                              ),
                              Row(
                                children: [
                                  PrimaryButton(
                                    label: 'Reabastecer',
                                    width: isSmallScreen ? 100 : 110,
                                    onPressed: () async {
                                      p.stock += 10;
                                      setState(() {});
                                      await _saveProducts();
                                    },
                                  ),
                                  SizedBox(width: Responsive.width(context, 8)),
                                  OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                        color: Colors.redAccent,
                                      ),
                                      minimumSize: Size(
                                        isSmallScreen ? 90 : 100,
                                        36,
                                      ),
                                    ),
                                    onPressed: () async {
                                      p.stock = 0;
                                      setState(() {});
                                      await _saveProducts();
                                    },
                                    child: Text(
                                      'Agotado',
                                      style: TextStyle(
                                        color: Colors.redAccent,
                                        fontSize: Responsive.fontSize(
                                          context,
                                          isSmallScreen ? 11 : 12,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  );
                }

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: [
                      DataColumn(label: Text('ID')),
                      DataColumn(label: Text('Nombre')),
                      DataColumn(label: Text('Stock')),
                      DataColumn(label: Text('Acciones')),
                    ],
                    rows: _products.map((p) {
                      return DataRow(
                        cells: [
                          DataCell(Text(p.id)),
                          DataCell(Text(p.nombre)),
                          DataCell(Text(p.stock.toString())),
                          DataCell(
                            Row(
                              children: [
                                PrimaryButton(
                                  label: 'Reabastecer',
                                  width: 96,
                                  onPressed: () async {
                                    p.stock += 10;
                                    setState(() {});
                                    await _saveProducts();
                                  },
                                ),
                                SizedBox(width: Responsive.width(context, 8)),
                                OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(
                                      color: Colors.redAccent,
                                    ),
                                    minimumSize: const Size(100, 36),
                                  ),
                                  onPressed: () async {
                                    p.stock = 0;
                                    setState(() {});
                                    await _saveProducts();
                                  },
                                  child: const Text(
                                    'Agotado',
                                    style: TextStyle(color: Colors.redAccent),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  // ==================== USUARIOS ====================
  Widget _buildUsersTab() {
    // Usamos _customers como fuente simple de usuarios (email o id)
    final users = <String, Map<String, dynamic>>{};
    for (final purchase in _customers) {
      final user = purchase['user'] ?? purchase['email'] ?? 'anonymous';
      users.putIfAbsent(user, () => {'user': user, 'visits': 0});
      users[user]!['visits'] = (users[user]!['visits'] as int) + 1;
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 450;
    final padding = isSmallScreen ? 12.0 : 24.0;

    return SingleChildScrollView(
      padding: Responsive.all(context, padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Usuarios',
            style: TextStyle(
              fontSize: Responsive.fontSize(context, isSmallScreen ? 20 : 24),
              fontWeight: FontWeight.bold,
              color: Color(0xFF2B4C6F),
            ),
          ),
          SizedBox(height: Responsive.height(context, isSmallScreen ? 12 : 16)),
          if (users.isEmpty)
            Padding(
              padding: Responsive.all(context, isSmallScreen ? 12 : 24),
              child: Text('No hay usuarios'),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final isMobileList = constraints.maxWidth < 780;
                if (isMobileList) {
                  return Column(
                    children: users.values.map((u) {
                      return Card(
                        margin: EdgeInsets.only(bottom: isSmallScreen ? 8 : 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: ListTile(
                          dense: isSmallScreen,
                          title: Text(
                            u['user'] as String,
                            style: TextStyle(
                              fontSize: Responsive.fontSize(
                                context,
                                isSmallScreen ? 13 : 14,
                              ),
                            ),
                          ),
                          subtitle: Text(
                            'Visitas: ${u['visits']}',
                            style: TextStyle(
                              fontSize: Responsive.fontSize(
                                context,
                                isSmallScreen ? 11 : 12,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                }

                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: [
                      DataColumn(label: Text('Usuario')),
                      DataColumn(label: Text('Visitas/Compras')),
                    ],
                    rows: users.values.map((u) {
                      return DataRow(
                        cells: [
                          DataCell(Text(u['user'] as String)),
                          DataCell(Text((u['visits'] as int).toString())),
                        ],
                      );
                    }).toList(),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  // ==================== DASHBOARD HOME ====================
  Widget _buildDashboard() {
    final totalProducts = _products.length;
    final totalOrders = _orders.length;
    final totalCustomers = _customers.length;
    final totalRevenue = _orders.fold<double>(
      0,
      (sum, order) => sum + order.total,
    );

    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 450;
    final padding = isSmallScreen ? 12.0 : 24.0;
    final spacing = isSmallScreen ? 8.0 : 12.0;

    return SingleChildScrollView(
      padding: Responsive.all(context, padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Resumen General',
            style: TextStyle(
              fontSize: Responsive.fontSize(context, isSmallScreen ? 20 : 24),
              fontWeight: FontWeight.bold,
              color: Color(0xFF2B4C6F),
            ),
          ),
          SizedBox(height: Responsive.height(context, isSmallScreen ? 16 : 24)),
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final cross = w >= 1200
                  ? 4
                  : w >= 900
                  ? 3
                  : w >= 600
                  ? 2
                  : w >= 400
                  ? 2
                  : 1;
              final childAspect = isSmallScreen ? 1.1 : 1.0;
              return GridView.count(
                crossAxisCount: cross,
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
                childAspectRatio: childAspect,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildStatCard(
                    'Productos',
                    totalProducts.toString(),
                    Icons.inventory_2,
                    Colors.blue,
                  ),
                  _buildStatCard(
                    'Pedidos',
                    totalOrders.toString(),
                    Icons.shopping_cart,
                    Colors.green,
                  ),
                  _buildStatCard(
                    'Clientes',
                    totalCustomers.toString(),
                    Icons.people,
                    Colors.orange,
                  ),
                  _buildStatCard(
                    'Ingresos',
                    'S/. ${totalRevenue.toStringAsFixed(2)}',
                    Icons.attach_money,
                    Colors.purple,
                  ),
                ],
              );
            },
          ),
          SizedBox(height: Responsive.height(context, isSmallScreen ? 20 : 32)),
          Text(
            'Últimos Pedidos',
            style: TextStyle(
              fontSize: Responsive.fontSize(context, isSmallScreen ? 16 : 18),
              fontWeight: FontWeight.bold,
              color: Color(0xFF2B4C6F),
            ),
          ),
          SizedBox(height: Responsive.height(context, isSmallScreen ? 12 : 16)),
          _buildOrdersTable(_orders.take(5).toList()),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final screenWidth = MediaQuery.of(context).size.width;
        final isSmallScreen = screenWidth < 450;

        final iconSize = isSmallScreen
            ? 24.0
            : w < 200
            ? 22.0
            : 28.0;
        final valueSize = isSmallScreen
            ? 18.0
            : w < 200
            ? 16.0
            : 20.0;
        final titleSize = isSmallScreen
            ? 13.0
            : w < 200
            ? 12.0
            : 13.0;
        final padding = isSmallScreen
            ? 12.0
            : w < 200
            ? 10.0
            : 12.0;

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: EdgeInsets.all(padding),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: iconSize, color: color),
                SizedBox(height: Responsive.height(context, 6)),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: valueSize,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2B4C6F),
                  ),
                ),
                SizedBox(height: Responsive.height(context, 4)),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: titleSize, color: Colors.grey),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==================== GESTIÓN DE PRODUCTOS ====================
  Widget _buildProductsTab() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 450;
    final padding = isSmallScreen ? 12.0 : 24.0;

    return SingleChildScrollView(
      padding: Responsive.all(context, padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 700;
              return Flex(
                direction: isNarrow ? Axis.vertical : Axis.horizontal,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: isNarrow
                    ? CrossAxisAlignment.stretch
                    : CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      'Gestión de Productos',
                      style: TextStyle(
                        fontSize: Responsive.fontSize(
                          context,
                          isSmallScreen ? 20 : 24,
                        ),
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2B4C6F),
                      ),
                    ),
                  ),
                  if (isNarrow)
                    SizedBox(
                      height: Responsive.height(
                        context,
                        isSmallScreen ? 12 : 16,
                      ),
                    ),
                  ElevatedButton.icon(
                    onPressed: () => _showAddProductDialog(),
                    icon: const Icon(Icons.add),
                    label: Text(
                      'Nuevo Producto',
                      style: TextStyle(
                        fontSize: Responsive.fontSize(
                          context,
                          isSmallScreen ? 11 : 13,
                        ),
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A6DFF),
                    ),
                  ),
                ],
              );
            },
          ),
          SizedBox(height: Responsive.height(context, isSmallScreen ? 16 : 24)),
          _buildProductsTable(),
        ],
      ),
    );
  }

  Widget _buildProductsTable() {
    if (_products.isEmpty) {
      return Center(
        child: Padding(
          padding: Responsive.all(context, 32),
          child: Text('No hay productos registrados'),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobileTable = constraints.maxWidth < 780;
        if (isMobileTable) {
          return Column(
            children: _products.map((product) {
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: Responsive.all(context, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              product.nombre,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: Responsive.fontSize(context, 16),
                                color: Color(0xFF2B4C6F),
                              ),
                            ),
                          ),
                          Text(
                            'ID ${product.id}',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                      SizedBox(height: Responsive.height(context, 8)),
                      Text('Categoría: ${product.categoria}'),
                      SizedBox(height: Responsive.height(context, 4)),
                      Text('Precio: S/. ${product.precio.toStringAsFixed(2)}'),
                      SizedBox(height: Responsive.height(context, 4)),
                      Text('Stock: ${product.stock}'),
                      SizedBox(height: Responsive.height(context, 12)),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => _showEditProductDialog(product),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteProduct(product.id),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              DataColumn(label: Text('ID')),
              DataColumn(label: Text('Nombre')),
              DataColumn(label: Text('Categoría')),
              DataColumn(label: Text('Precio')),
              DataColumn(label: Text('Stock')),
              DataColumn(label: Text('Acciones')),
            ],
            rows: _products.map((product) {
              return DataRow(
                cells: [
                  DataCell(Text(product.id)),
                  DataCell(Text(product.nombre)),
                  DataCell(Text(product.categoria)),
                  DataCell(Text('S/. ${product.precio.toStringAsFixed(2)}')),
                  DataCell(Text(product.stock.toString())),
                  DataCell(
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _showEditProductDialog(product),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteProduct(product.id),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        );
      },
    );
  }

  void _showAddProductDialog() {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final categoryCtrl = TextEditingController();
    final stockCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo Producto'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              TextField(
                controller: categoryCtrl,
                decoration: const InputDecoration(labelText: 'Categoría'),
              ),
              TextField(
                controller: priceCtrl,
                decoration: const InputDecoration(labelText: 'Precio'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: stockCtrl,
                decoration: const InputDecoration(labelText: 'Stock'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          PrimaryButton(
            label: 'Guardar',
            width: 120,
            onPressed: () async {
              final newProduct = AdminProduct(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                nombre: nameCtrl.text,
                precio: double.tryParse(priceCtrl.text) ?? 0,
                categoria: categoryCtrl.text,
                stock: int.tryParse(stockCtrl.text) ?? 0,
                imagen: 'assets/img/image.png',
              );
              setState(() => _products.add(newProduct));
              await _saveProducts();
              if (!mounted) return;
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  void _showEditProductDialog(AdminProduct product) {
    final nameCtrl = TextEditingController(text: product.nombre);
    final priceCtrl = TextEditingController(text: product.precio.toString());
    final categoryCtrl = TextEditingController(text: product.categoria);
    final stockCtrl = TextEditingController(text: product.stock.toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Editar Producto'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              TextField(
                controller: categoryCtrl,
                decoration: const InputDecoration(labelText: 'Categoría'),
              ),
              TextField(
                controller: priceCtrl,
                decoration: const InputDecoration(labelText: 'Precio'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: stockCtrl,
                decoration: const InputDecoration(labelText: 'Stock'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          PrimaryButton(
            label: 'Guardar Cambios',
            width: 160,
            onPressed: () async {
              final index = _products.indexWhere((p) => p.id == product.id);
              _products[index] = AdminProduct(
                id: product.id,
                nombre: nameCtrl.text,
                precio: double.tryParse(priceCtrl.text) ?? 0,
                categoria: categoryCtrl.text,
                stock: int.tryParse(stockCtrl.text) ?? 0,
                imagen: product.imagen,
              );
              setState(() {});
              await _saveProducts();
              if (!mounted) return;
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _deleteProduct(String id) async {
    _products.removeWhere((p) => p.id == id);
    setState(() {});
    await _saveProducts();
  }

  // ==================== GESTIÓN DE PEDIDOS ====================
  Widget _buildOrdersTab() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 450;
    final padding = isSmallScreen ? 12.0 : 24.0;

    return SingleChildScrollView(
      padding: Responsive.all(context, padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Gestión de Pedidos',
            style: TextStyle(
              fontSize: Responsive.fontSize(context, isSmallScreen ? 20 : 24),
              fontWeight: FontWeight.bold,
              color: Color(0xFF2B4C6F),
            ),
          ),
          SizedBox(height: Responsive.height(context, isSmallScreen ? 16 : 24)),
          _buildOrdersTable(_orders),
        ],
      ),
    );
  }

  Widget _buildOrdersTable(List<AdminOrder> orders) {
    if (orders.isEmpty) {
      return Center(
        child: Padding(
          padding: Responsive.all(context, 32),
          child: Text('No hay pedidos registrados'),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobileTable = constraints.maxWidth < 780;
        if (isMobileTable) {
          return Column(
            children: orders.map((order) {
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: Responsive.all(context, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Pedido #${order.id}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: Responsive.fontSize(context, 16),
                                color: Color(0xFF2B4C6F),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _getStatusColor(order.estado),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              order.estado,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: Responsive.fontSize(context, 12),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: Responsive.height(context, 10)),
                      Text('Cliente: ${order.clienteNombre}'),
                      SizedBox(height: Responsive.height(context, 4)),
                      Text('Email: ${order.clienteEmail}'),
                      SizedBox(height: Responsive.height(context, 4)),
                      Text('Total: S/. ${order.total.toStringAsFixed(2)}'),
                      SizedBox(height: Responsive.height(context, 4)),
                      Text('Fecha: ${order.fecha}'),
                      const Divider(height: 24),
                      Align(
                        alignment: Alignment.centerRight,
                        child: PopupMenuButton(
                          itemBuilder: (ctx) => [
                            PopupMenuItem(
                              child: const Text('Pendiente'),
                              onTap: () =>
                                  _updateOrderStatus(order.id, 'pending'),
                            ),
                            PopupMenuItem(
                              child: const Text('Procesando'),
                              onTap: () =>
                                  _updateOrderStatus(order.id, 'processing'),
                            ),
                            PopupMenuItem(
                              child: const Text('Completado'),
                              onTap: () =>
                                  _updateOrderStatus(order.id, 'completed'),
                            ),
                            PopupMenuItem(
                              child: const Text('Cancelado'),
                              onTap: () =>
                                  _updateOrderStatus(order.id, 'cancelled'),
                            ),
                          ],
                          child: const Icon(Icons.more_vert),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        }

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              DataColumn(label: Text('ID')),
              DataColumn(label: Text('Cliente')),
              DataColumn(label: Text('Email')),
              DataColumn(label: Text('Total')),
              DataColumn(label: Text('Fecha')),
              DataColumn(label: Text('Estado')),
              DataColumn(label: Text('Acciones')),
            ],
            rows: orders.map((order) {
              return DataRow(
                cells: [
                  DataCell(Text(order.id)),
                  DataCell(Text(order.clienteNombre)),
                  DataCell(Text(order.clienteEmail)),
                  DataCell(Text('S/. ${order.total.toStringAsFixed(2)}')),
                  DataCell(Text(order.fecha)),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(order.estado),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        order.estado,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: Responsive.fontSize(context, 12),
                        ),
                      ),
                    ),
                  ),
                  DataCell(
                    PopupMenuButton(
                      itemBuilder: (ctx) => [
                        PopupMenuItem(
                          child: const Text('Pendiente'),
                          onTap: () => _updateOrderStatus(order.id, 'pending'),
                        ),
                        PopupMenuItem(
                          child: const Text('Procesando'),
                          onTap: () =>
                              _updateOrderStatus(order.id, 'processing'),
                        ),
                        PopupMenuItem(
                          child: const Text('Completado'),
                          onTap: () =>
                              _updateOrderStatus(order.id, 'completed'),
                        ),
                        PopupMenuItem(
                          child: const Text('Cancelado'),
                          onTap: () =>
                              _updateOrderStatus(order.id, 'cancelled'),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'processing':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<void> _updateOrderStatus(String orderId, String newStatus) async {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index >= 0) {
      _orders[index].estado = newStatus;
      setState(() {});
      await _saveOrders();
    }
  }

  // ==================== REPORTES ====================
  Widget _buildReportsTab() {
    final totalRevenue = _orders.fold<double>(
      0,
      (sum, order) => sum + order.total,
    );
    final averageOrderValue = _orders.isEmpty
        ? 0.0
        : totalRevenue / _orders.length;
    final _ = _products.isNotEmpty
        ? _products.reduce((a, b) => a.stock > b.stock ? a : b)
        : null;

    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 450;
    final padding = isSmallScreen ? 12.0 : 24.0;
    final spacing = isSmallScreen ? 8.0 : 16.0;

    return SingleChildScrollView(
      padding: Responsive.all(context, padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Reportes y Análisis',
            style: TextStyle(
              fontSize: Responsive.fontSize(context, isSmallScreen ? 20 : 24),
              fontWeight: FontWeight.bold,
              color: Color(0xFF2B4C6F),
            ),
          ),
          SizedBox(height: Responsive.height(context, isSmallScreen ? 16 : 24)),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final crossAxis = width >= 1200
                  ? 3
                  : width >= 900
                  ? 2
                  : width >= 600
                  ? 2
                  : width >= 400
                  ? 2
                  : 1;
              final childAspect = isSmallScreen ? 1.1 : 1.0;
              return GridView.count(
                crossAxisCount: crossAxis,
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
                childAspectRatio: childAspect,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildReportCard(
                    'Entregados',
                    _customers.length.toString(),
                    Colors.green,
                  ),
                  _buildReportCard(
                    'Ingresos Totales',
                    'S/. ${averageOrderValue.toStringAsFixed(2)}',
                    Colors.blue,
                  ),
                  _buildReportCard(
                    'Pendientes',
                    _customers.length.toString(),
                    Colors.orange,
                  ),
                  _buildReportCard(
                    'Total Pedidos',
                    _orders.length.toString(),
                    Colors.purple,
                  ),
                  _buildReportCard(
                    'Cancelados',
                    _customers.length.toString(),
                    Colors.red,
                  ),
                  _buildReportCard(
                    'Total de Productos',
                    _products.length.toString(),
                    Colors.teal,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildReportCard(String title, String value, Color color) {
    final int v = color.toARGB32();
    final int r = (v >> 16) & 0xFF;
    final int g = (v >> 8) & 0xFF;
    final int b = v & 0xFF;

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final screenWidth = MediaQuery.of(context).size.width;
        final isSmallScreen = screenWidth < 450;

        final valueSize = isSmallScreen
            ? 18.0
            : w < 200
            ? 16.0
            : 20.0;
        final titleSize = isSmallScreen
            ? 13.0
            : w < 200
            ? 12.0
            : 13.0;
        final padding = isSmallScreen
            ? 12.0
            : w < 200
            ? 10.0
            : 12.0;

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                colors: [
                  Color.fromRGBO(r, g, b, 0.8),
                  Color.fromRGBO(r, g, b, 0.3),
                ],
              ),
            ),
            child: Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: valueSize,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: Responsive.height(context, 4)),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: titleSize,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
