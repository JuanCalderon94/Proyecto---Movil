import 'package:flutter/material.dart';
import 'package:flutter_application_1/app/data/carrito_global.dart';
import 'package:flutter_application_1/core/styles/button_styles.dart';
import 'package:flutter_application_1/core/utils/responsive.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ==================== CARRITO SCREEN ====================
class CarritoScreen extends StatefulWidget {
  const CarritoScreen({super.key});

  @override
  State<CarritoScreen> createState() => _CarritoScreenState();
}

class _CarritoScreenState extends State<CarritoScreen> {
  bool _isLoggedIn = false;
  bool _showPaymentMethods = false;

  @override
  void initState() {
    super.initState();
    _checkUser();
  }

  Future<void> _checkUser() async {
    final prefs = await SharedPreferences.getInstance();
    final user = prefs.getString('current_user');
    if (!mounted) return;
    setState(() {
      _isLoggedIn = user != null && user.isNotEmpty && user != 'guest';
    });
  }

  void _handleProcederAPago() {
    print("Entro al botón");
    if (!_isLoggedIn) {
      print("No esta logueado");

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => MessageScreen(
            onSuccess: () {
              setState(() {
                _isLoggedIn = true;
                _showPaymentMethods = true;
              });
            },
          ),
        ),
      );
    } else {
      setState(() {
        _showPaymentMethods = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final carrito = CarritoGlobal().productos;

    double subtotal = 0;
    for (final p in carrito) {
      final precio = p['precio'];
      final cantidad = p['cantidad'] is int ? p['cantidad'] as int : 1;
      if (precio is num) subtotal += precio.toDouble() * cantidad;
    }

    const double envio = 10.0;

    return Scaffold(
      backgroundColor: const Color(0xFFE6F0FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF7DB6F5),
        elevation: 0,
        title: Text(
          'Mi Carrito (${carrito.length})',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (_isLoggedIn)
            IconButton(
              tooltip: 'Ver mis pedidos',
              icon: const Icon(Icons.history, color: Colors.white),
              onPressed: () {
                Navigator.pushNamed(context, 'alert');
              },
            ),
        ],
      ),
      body: carrito.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.shopping_cart_outlined,
                    size: 80,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Tu carrito está vacío",
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'Continuar comprando',
                    width: 220,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: 8.0,
              ),
              child: ListView.builder(
                itemCount: carrito.length,
                itemBuilder: (context, index) {
                  final producto = carrito[index];
                  final nombre = producto['nombre'] ?? 'Producto';
                  final precio = (producto['precio'] is num)
                      ? (producto['precio'] as num).toDouble()
                      : 0.0;
                  final imagen =
                      producto['imagen'] ??
                      'assets/imagenes_para_el_flutter/monitor_full.webp';

                  final cantidad = producto['cantidad'] is int
                      ? producto['cantidad'] as int
                      : 1;

                  return Container(
                    margin: const EdgeInsets.symmetric(
                      vertical: 8.0,
                      horizontal: 4.0,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.004),
                          blurRadius: 10,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(12),
                            bottomLeft: Radius.circular(12),
                          ),
                          child: Image.asset(
                            imagen,
                            width: Responsive.width(context, 80),
                            height: Responsive.width(context, 80),
                            fit: BoxFit.cover,
                            errorBuilder: (c, e, s) => Container(
                              width: Responsive.width(context, 80),
                              height: Responsive.width(context, 80),
                              color: const Color(0xFFF0F6FB),
                              child: const Icon(
                                Icons.image,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12.0,
                              vertical: 10.0,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  nombre,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: Responsive.fontSize(context, 16),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  producto['descripcion'] ??
                                      'Descripción breve del producto',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: Responsive.fontSize(context, 12),
                                  ),
                                ),
                                const SizedBox(height: 8),

                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    // Precio unitario, cantidad y subtotal de línea
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'S/${precio.toStringAsFixed(2)}',
                                          style: const TextStyle(
                                            color: Color(0xFF1A6DFF),
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '(x$cantidad)',
                                          style: TextStyle(
                                            color: Colors.grey[700],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'S/ ${(precio * cantidad).toStringAsFixed(2)}',
                                          style: const TextStyle(
                                            color: Color(0xFF1A6DFF),
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),

                                    // Controles de cantidad y eliminar
                                    Row(
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.remove_circle_outline,
                                          ),
                                          color: Colors.grey,
                                          onPressed: () {
                                            setState(() {
                                              CarritoGlobal()
                                                  .decrementarCantidadByName(
                                                    nombre.toString(),
                                                  );
                                            });
                                          },
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6.0,
                                          ),
                                          child: Text(
                                            '$cantidad',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.add_circle_outline,
                                          ),
                                          color: AppColors.primary,
                                          onPressed: () {
                                            setState(() {
                                              CarritoGlobal()
                                                  .incrementarCantidadByName(
                                                    nombre.toString(),
                                                  );
                                            });
                                          },
                                        ),
                                        IconButton(
                                          onPressed: () {
                                            setState(() {
                                              CarritoGlobal().eliminar(index);
                                            });
                                          },
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.redAccent,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
      bottomNavigationBar: carrito.isEmpty
          ? null
          : Container(
              color: Colors.transparent,
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.004),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Cantidad:',
                                style: TextStyle(color: Colors.grey[700]),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Subtotal:',
                                style: TextStyle(color: Colors.grey[700]),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Envío:',
                                style: TextStyle(color: Colors.grey[700]),
                              ),
                              const Divider(),
                              const SizedBox(height: 4),
                              const Text(
                                'Total:',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              (() {
                                final total = carrito.fold<int>(
                                  0,
                                  (sum, p) =>
                                      sum +
                                      ((p['cantidad'] is int)
                                          ? p['cantidad'] as int
                                          : 1),
                                );
                                return '$total artículo(s)';
                              })(),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'S/ ${subtotal.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'S/${envio.toStringAsFixed(2)}',
                              style: const TextStyle(color: Colors.grey),
                            ),
                            const Divider(),
                            const SizedBox(height: 4),
                            Text(
                              'S/ ${(subtotal + envio).toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A6DFF),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (!_showPaymentMethods)
                    PrimaryButton(
                      label: 'Proceder a Pago',
                      width: double.infinity,
                      onPressed: carrito.isEmpty ? null : _handleProcederAPago,
                    ),
                  if (_showPaymentMethods) ...[
                    const Divider(height: 32),
                    const Text(
                      "Selecciona un método de pago",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2B4C6F),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Aquí integramos los métodos de pago de la imagen
                    _buildPaymentOption(
                      title: "Pagar con Tarjeta",
                      subtitle: "Visa, Mastercard",
                      icon: Icons.credit_card,
                      color: const Color(0xFF1A6DFF),
                      onTap: () =>
                          Navigator.of(context).pushNamed('user_purchase_flow'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildPaymentOption(
                            title: "Yape",
                            subtitle: "Seleccionar",
                            icon: Icons.qr_code,
                            color: const Color(0xFF8E44AD),
                            onTap: () => Navigator.of(
                              context,
                            ).pushNamed('user_purchase_flow'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildPaymentOption(
                            title: "Plin",
                            subtitle: "Seleccionar",
                            icon: Icons.qr_code_scanner,
                            color: const Color(0xFF1ABC9C),
                            onTap: () => Navigator.of(
                              context,
                            ).pushNamed('user_purchase_flow'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildPaymentOption(
                      title: "Pago Efectivo",
                      subtitle: "Seleccionar",
                      icon: Icons.money,
                      color: const Color(0xFFF1C40F),
                      onTap: () =>
                          Navigator.of(context).pushNamed('user_purchase_flow'),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildPaymentOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.02),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: Colors.white, size: 32),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.08),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== MESSAGE SCREEN ====================
class MessageScreen extends StatelessWidget {
  final VoidCallback onSuccess;
  const MessageScreen({super.key, required this.onSuccess});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE6F0FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF7DB6F5),
        elevation: 0,
        title: const Text(
          "Continuar con la compra",
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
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
                child: Column(
                  children: [
                    const Icon(
                      Icons.lock_outline,
                      size: 64,
                      color: Color(0xFF7DB6F5),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Inicia sesión o regístrate",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2B4C6F),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "Para continuar con tu compra y poder pagar el producto, necesitas tener una cuenta.",
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    // Botón de Login
                    PrimaryButton(
                      label: 'Iniciar sesión',
                      width: double.infinity,
                      onPressed: () async {
                        final result = await Navigator.pushNamed(
                          context,
                          "login_visitante",
                        );
                        if (result == true) {
                          onSuccess();
                          if (context.mounted) Navigator.pop(context);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    // Botón de Registro
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        side: const BorderSide(
                          color: Color(0xFF7DB6F5),
                          width: 2,
                        ),
                      ),
                      onPressed: () async {
                        final result = await Navigator.pushNamed(
                          context,
                          "signup_visitante",
                        );
                        if (result == true) {
                          onSuccess();
                          if (context.mounted) Navigator.pop(context);
                        }
                      },
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.person_add, color: Color(0xFF7DB6F5)),
                          SizedBox(width: 8),
                          Text(
                            "Crear cuenta",
                            style: TextStyle(
                              fontSize: 18,
                              color: Color(0xFF7DB6F5),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  "Volver al carrito",
                  style: TextStyle(color: Color(0xFF7DB6F5)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
