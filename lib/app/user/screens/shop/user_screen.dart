import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/styles/button_styles.dart';
import 'package:flutter_application_1/core/utils/responsive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
// import removed: input_styles not used in this file

class UserScreen extends StatefulWidget {
  const UserScreen({super.key});

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  int _selectedIndex = 0;

  // Datos reales de quien inició sesión o se registró. Se llenan en
  // initState leyendo la sesión guardada; hasta entonces se muestra un
  // valor por defecto genérico (no debería verse en un flujo normal,
  // ya que a esta pantalla solo se llega logueado).
  String userName = "Usuario";
  String userEmail = "";
  // Path where the owner's profile image should be placed.
  // Put your provided image at this path: assets/imagenes_para_el_flutter/profile_owner.jpg
  final String profileImageUrl =
      "assets/imagenes_para_el_flutter/profile_owner.jpg";

  @override
  void initState() {
    super.initState();
    _cargarSesion();
  }

  Future<void> _cargarSesion() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user_data');
    if (userJson != null) {
      final user = jsonDecode(userJson);
      if (!mounted) return;
      setState(() {
        userName = (user['name'] ?? user['nombre'] ?? userName) as String;
        userEmail = (user['email'] ?? user['correo'] ?? userEmail) as String;
      });
      return;
    }
    final nombre = prefs.getString('user_name');
    final correo = prefs.getString('user_email');
    if (!mounted) return;
    setState(() {
      if (nombre != null && nombre.isNotEmpty) userName = nombre;
      if (correo != null && correo.isNotEmpty) userEmail = correo;
    });
  }

  Future<void> _cerrarSesionUsuario() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user');
    await prefs.remove('auth_token');
    await prefs.remove('user_data');
    await prefs.remove('refresh_token');
    await prefs.remove('user_name');
    await prefs.remove('user_email');

    if (!mounted) return;

    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil('select_user', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
        leadingWidth: 0,
        title: const SizedBox.shrink(),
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
          child: SingleChildScrollView(
            padding: Responsive.symmetric(context, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Profile header with gradient background
                Padding(
                  padding: Responsive.symmetric(context, horizontal: 20),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: Responsive.all(context, 16),
                      child: Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.03),
                                width: Responsive.width(context, 3),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 8,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Container(
                              width: Responsive.width(context, 88),
                              height: Responsive.width(context, 88),
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                              ),
                              child: ClipOval(
                                child: Image.asset(
                                  profileImageUrl,
                                  width: Responsive.width(context, 88),
                                  height: Responsive.width(context, 88),
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Image.asset(
                                      'assets/imagenes_para_el_flutter/webcam_hd.jpg',
                                      width: Responsive.width(context, 88),
                                      height: Responsive.width(context, 88),
                                      fit: BoxFit.cover,
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: Responsive.width(context, 16)),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  userName,
                                  style: TextStyle(
                                    fontSize: Responsive.fontSize(context, 18),
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: Responsive.height(context, 6)),
                                Text(
                                  userEmail,
                                  style: TextStyle(
                                    fontSize: Responsive.fontSize(context, 14),
                                    color: Colors.white70,
                                  ),
                                ),
                                SizedBox(height: Responsive.height(context, 8)),
                                Row(
                                  children: [
                                    Flexible(
                                      child: OutlinedButton.icon(
                                        onPressed: () => Navigator.pushNamed(
                                          context,
                                          'profile_view',
                                        ),
                                        icon: const Icon(
                                          Icons.visibility_outlined,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                        label: const Text(
                                          'Ver perfil',
                                          style: TextStyle(color: Colors.white),
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          side: const BorderSide(
                                            color: Colors.white70,
                                          ),
                                          padding: EdgeInsets.symmetric(
                                            horizontal: Responsive.width(
                                              context,
                                              10,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: Responsive.width(context, 8),
                                    ),
                                    Flexible(
                                      child: OutlinedButton.icon(
                                        onPressed: () => Navigator.pushNamed(
                                          context,
                                          'profile_edit',
                                        ),
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          size: 16,
                                          color: Colors.white,
                                        ),
                                        label: const Text(
                                          'Editar perfil',
                                          style: TextStyle(color: Colors.white),
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          side: const BorderSide(
                                            color: Colors.white70,
                                          ),
                                          padding: EdgeInsets.symmetric(
                                            horizontal: Responsive.width(
                                              context,
                                              10,
                                            ),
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
                    ),
                  ),
                ),
                SizedBox(height: Responsive.height(context, 16)),
                // Action buttons
                Padding(
                  padding: Responsive.symmetric(context, horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        child: PrimaryButton(
                          label: 'Pedidos',
                          onPressed: () =>
                              Navigator.pushNamed(context, 'alert'),
                          width: double.infinity,
                        ),
                      ),
                      SizedBox(width: Responsive.width(context, 12)),
                      Expanded(
                        child: SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.pushNamed(
                              context,
                              'metodo_pago_user',
                            ),
                            icon: const Icon(
                              Icons.payment,
                              color: Colors.black87,
                            ),
                            label: const Text(
                              'Pagos',
                              style: TextStyle(color: Colors.black87),
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(
                                vertical: Responsive.height(context, 14),
                              ),
                              side: BorderSide(color: AppColors.primaryLight),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              backgroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: Responsive.height(context, 20)),

                // Botón para cerrar sesión
                Padding(
                  padding: Responsive.symmetric(context, horizontal: 20),
                  child: OutlinedButton.icon(
                    onPressed: _cerrarSesionUsuario,
                    icon: const Icon(Icons.logout, color: Colors.redAccent),
                    label: const Text(
                      'Cerrar sesión',
                      style: TextStyle(color: Colors.redAccent),
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size(
                        double.infinity,
                        Responsive.height(context, 48),
                      ),
                      side: const BorderSide(color: Colors.redAccent),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: Responsive.height(context, 12)),

                // Contenido de perfil (sin cards de productos de ejemplo)
                SizedBox(height: Responsive.height(context, 8)),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8)],
          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        ),
        child: SafeArea(
          child: Padding(
            padding: Responsive.symmetric(context, horizontal: 8, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(Icons.person, 'Usuario', 0),
                _buildNavItem(Icons.store, 'Tienda', 1),
                _buildNavItem(Icons.shopping_cart, 'Carrito', 2),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final bool selected = _selectedIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedIndex = index);
        switch (index) {
          case 0:
            Navigator.pushReplacementNamed(context, 'user');
            break;
          case 1:
            Navigator.pushReplacementNamed(context, 'principal');
            break;
          case 2:
            Navigator.pushReplacementNamed(context, 'shop_cart');
            break;
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: selected ? Colors.white : Colors.white70),
          SizedBox(height: Responsive.height(context, 4)),
          Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : Colors.white70,
              fontSize: Responsive.fontSize(context, 12),
            ),
          ),
        ],
      ),
    );
  }
}
