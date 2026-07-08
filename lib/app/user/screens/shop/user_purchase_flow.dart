import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/utils/responsive.dart';
import 'package:flutter_application_1/core/utils/product_image_mapper.dart';
import 'package:flutter_application_1/core/styles/button_styles.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart' show initializeDateFormatting;
import 'package:qr_flutter/qr_flutter.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:flutter_application_1/app/data/carrito_global.dart';

// Reusable QR Scanner Screen
class QRScannerScreen extends StatelessWidget {
  final String title;
  final Function(String) onScan;

  const QRScannerScreen({super.key, required this.title, required this.onScan});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final frameSize = (screenWidth * 0.6).clamp(200.0, 280.0);

    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: const TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF2B4C6F),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          // Cámara (MobileScanner) - sin obstáculos
          MobileScanner(
            onDetect: (capture) {
              final List<Barcode> barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                if (barcode.rawValue != null) {
                  onScan(barcode.rawValue!);
                  Navigator.pop(context);
                  break;
                }
              }
            },
          ),
          // Overlay transparente con marco (no bloquea el escaneo)
          IgnorePointer(
            child: Container(
              color: Colors.transparent,
              child: Column(
                children: [
                  // Área superior oscura
                  Expanded(
                    flex: 3,
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.05),
                    ),
                  ),
                  // Fila con marco centrado
                  SizedBox(
                    height: frameSize,
                    child: Row(
                      children: [
                        // Lado izquierdo oscuro
                        Expanded(
                          child: Container(
                            color: Colors.black.withValues(alpha: 0.05),
                          ),
                        ),
                        // Marco centrado
                        Container(
                          width: frameSize,
                          height: frameSize,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.white, width: 3),
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        // Lado derecho oscuro
                        Expanded(
                          child: Container(
                            color: Colors.black.withValues(alpha: 0.05),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Área inferior oscura con texto
                  Expanded(
                    flex: 3,
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.05),
                      child: Center(
                        child: Text(
                          'Coloca el código QR dentro del marco',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// This file implements user purchase flow screens (User version of visitante flows)

// Reusable payment gateway card
class PaymentGatewayCard extends StatelessWidget {
  final String label;
  final String asset;
  final VoidCallback? onTap;
  final double height;
  final List<Color>? gradientColors;

  const PaymentGatewayCard({
    super.key,
    required this.label,
    required this.asset,
    this.onTap,
    this.height = 140,
    this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    final colors = gradientColors ?? [Color(0xFF2E7DAF), Color(0xFF1B3F66)];
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 450;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        margin: Responsive.symmetric(context, vertical: 8, horizontal: 4),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width - 32,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.012),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: isSmallScreen
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      flex: 4,
                      child: Container(
                        padding: Responsive.all(context, 8),
                        child: Image.asset(asset, fit: BoxFit.contain),
                      ),
                    ),
                    Expanded(
                      flex: 6,
                      child: Padding(
                        padding: Responsive.symmetric(context, horizontal: 8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              label,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: Responsive.fontSize(context, 16),
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: Responsive.height(context, 4)),
                            const Text(
                              'Seleccionar',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Container(
                        padding: Responsive.all(context, 12),
                        child: Image.asset(asset, fit: BoxFit.contain),
                      ),
                    ),
                    Expanded(
                      flex: 6,
                      child: Padding(
                        padding: Responsive.symmetric(context, horizontal: 12),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              label,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: Responsive.fontSize(context, 18),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: Responsive.height(context, 6)),
                            const Text(
                              'Seleccionar',
                              style: TextStyle(color: Colors.white70),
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

class MetodoPagoUserScreen extends StatelessWidget {
  const MetodoPagoUserScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 450;

    return Scaffold(
      backgroundColor: Color.fromRGBO(
        AppColors.primaryLight.r.toInt(),
        AppColors.primaryLight.g.toInt(),
        AppColors.primaryLight.b.toInt(),
        0.12,
      ),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text("Metodos de Pago", style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: Responsive.all(context, isSmallScreen ? 12.0 : 20.0),
        children: [
          Text(
            "Tarjeta",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: Responsive.fontSize(context, 20),
            ),
          ),
          SizedBox(height: Responsive.height(context, 12)),
          PaymentGatewayCard(
            label: 'Pagar con Tarjeta',
            asset: 'assets/img/visa.png',
            gradientColors: [Color(0xFF1E78C8), Color(0xFF0F3B5B)],
            onTap: () => Navigator.of(context).pushNamed('pago_tarjeta_user'),
            height: Responsive.height(context, isSmallScreen ? 110 : 140),
          ),
          SizedBox(height: Responsive.height(context, 18)),
          Text(
            "Billetera Virtual",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: Responsive.fontSize(context, 20),
            ),
          ),
          SizedBox(height: Responsive.height(context, 12)),
          isSmallScreen
              ? Column(
                  children: [
                    PaymentGatewayCard(
                      label: 'Yape',
                      asset: 'assets/img/yape.png',
                      gradientColors: [Color(0xFF9B59D6), Color(0xFF7B3DBA)],
                      onTap: () =>
                          Navigator.of(context).pushNamed('pago_yape_user'),
                      height: Responsive.height(context, 100),
                    ),
                    SizedBox(height: Responsive.height(context, 12)),
                    PaymentGatewayCard(
                      label: 'Plin',
                      asset: 'assets/img/plin.png',
                      gradientColors: [Color(0xFF27D1E0), Color(0xFF0FB0C0)],
                      onTap: () =>
                          Navigator.of(context).pushNamed('pago_yape_user'),
                      height: Responsive.height(context, 100),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      child: PaymentGatewayCard(
                        label: 'Yape',
                        asset: 'assets/img/yape.png',
                        gradientColors: [Color(0xFF9B59D6), Color(0xFF7B3DBA)],
                        onTap: () =>
                            Navigator.of(context).pushNamed('pago_yape_user'),
                        height: Responsive.height(context, 120),
                      ),
                    ),
                    SizedBox(width: Responsive.width(context, 12)),
                    Expanded(
                      child: PaymentGatewayCard(
                        label: 'Plin',
                        asset: 'assets/img/plin.png',
                        gradientColors: [Color(0xFF27D1E0), Color(0xFF0FB0C0)],
                        onTap: () =>
                            Navigator.of(context).pushNamed('pago_yape_user'),
                        height: Responsive.height(context, 120),
                      ),
                    ),
                  ],
                ),
          SizedBox(height: Responsive.height(context, 18)),
          Center(
            child: PaymentGatewayCard(
              label: 'Pago Efectivo',
              asset: 'assets/img/pagoefectivo.png',
              gradientColors: [Color(0xFFF1C232), Color(0xFFE0AA1A)],
              onTap: () =>
                  Navigator.of(context).pushNamed('pago_efectivo_user'),
              height: Responsive.height(context, 100),
            ),
          ),
        ],
      ),
    );
  }
}

class PagoTarjetaUserScreen extends StatelessWidget {
  const PagoTarjetaUserScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 450;

    return Scaffold(
      backgroundColor: const Color(0xFFE6F0FA),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text("Pago con Tarjeta", style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: Responsive.all(context, isSmallScreen ? 16.0 : 24.0),
          child: Column(
            children: [
              PaymentGatewayCard(
                label: 'Visa / MasterCard',
                asset: 'assets/img/visa.png',
                gradientColors: [Color(0xFF1E78C8), Color(0xFF0F3B5B)],
                height: Responsive.height(context, isSmallScreen ? 140 : 160),
                onTap: null,
              ),
              SizedBox(height: Responsive.height(context, 18)),
              Text(
                '+ Añadir Tarjeta',
                style: TextStyle(
                  fontSize: Responsive.fontSize(
                    context,
                    isSmallScreen ? 16 : 18,
                  ),
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: Responsive.height(context, 28)),
              PrimaryButton(
                label: 'Finalizar Compra',
                width: double.infinity,
                onPressed: () =>
                    Navigator.of(context).pushNamed('finalizar_compra_user'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PagoYapeUserScreen extends StatelessWidget {
  const PagoYapeUserScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 450;
    final qrSize = isSmallScreen ? 160.0 : 200.0;

    return Scaffold(
      backgroundColor: const Color(0xFFE6F0FA),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text("Pago con Yape", style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: Responsive.all(context, isSmallScreen ? 16.0 : 20.0),
          child: Column(
            children: [
              Text(
                'Escanear QR del Yape',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: Responsive.height(context, 12)),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => QRScannerScreen(
                        title: 'Escanear QR Yape',
                        onScan: (code) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('QR Escaneado correctamente'),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: Responsive.all(context, 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.006),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Image.asset('assets/img/qr yape.jpeg', height: qrSize),
                      Container(
                        padding: Responsive.all(context, 8),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Icon(
                          Icons.qr_code_scanner,
                          color: Colors.white,
                          size: isSmallScreen ? 24 : 30,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: Responsive.height(context, 18)),
              Text(
                'O escanear QR del Plin',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: Responsive.height(context, 12)),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => QRScannerScreen(
                        title: 'Escanear QR Plin',
                        onScan: (code) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('QR Escaneado correctamente'),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: Responsive.all(context, 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.006),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Image.asset('assets/img/qr yape.jpeg', height: qrSize),
                      Container(
                        padding: Responsive.all(context, 8),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Icon(
                          Icons.qr_code_scanner,
                          color: Colors.white,
                          size: isSmallScreen ? 24 : 30,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: Responsive.height(context, 20)),
              PrimaryButton(
                label: 'Finalizar Compra',
                width: double.infinity,
                onPressed: () =>
                    Navigator.of(context).pushNamed('finalizar_compra_user'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PagoEfectivoUserScreen extends StatelessWidget {
  const PagoEfectivoUserScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 450;

    return Scaffold(
      backgroundColor: const Color(0xFFE6F0FA),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text("Pago Efectivo", style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: Padding(
          padding: Responsive.all(context, isSmallScreen ? 16.0 : 20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: Responsive.all(context, isSmallScreen ? 16 : 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.006),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Text(
                  "Estimado cliente acercarse por favor a la tienda para hacer el pago respectivo del producto gracias.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: Responsive.fontSize(
                      context,
                      isSmallScreen ? 12 : 14,
                    ),
                  ),
                ),
              ),
              SizedBox(height: Responsive.height(context, 18)),
              Text(
                "Recoga el producto en la tienda",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: Responsive.fontSize(
                    context,
                    isSmallScreen ? 14 : 16,
                  ),
                ),
              ),
              const Spacer(),
              Padding(
                padding: Responsive.only(context, bottom: 12.0),
                child: PrimaryButton(
                  label: 'Finalizar Compra',
                  width: double.infinity,
                  onPressed: () =>
                      Navigator.of(context).pushNamed('finalizar_compra_user'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FinalizarCompraUserScreen extends StatefulWidget {
  const FinalizarCompraUserScreen({super.key});

  @override
  State<FinalizarCompraUserScreen> createState() =>
      _FinalizarCompraUserScreenState();
}

class _FinalizarCompraUserScreenState extends State<FinalizarCompraUserScreen> {
  Future<void> _savePurchasesForUser() async {
    final prefs = await SharedPreferences.getInstance();
    final currentUser = prefs.getString('current_user') ?? 'user';

    final carrito = CarritoGlobal().productos;
    final List lista = prefs.getString('purchases') != null
        ? jsonDecode(prefs.getString('purchases')!) as List
        : [];

    if (carrito.isNotEmpty) {
      for (final p in carrito) {
        lista.add({
          'producto': p['nombre'] ?? p['producto'] ?? 'Producto',
          'precio': p['precio'] ?? 0.0,
          'fecha': DateTime.now().toIso8601String(),
          'user': currentUser,
          'qrData':
              'Producto: ${p['nombre'] ?? p['producto']}\nUsuario: $currentUser',
        });
      }
    }

    await prefs.setString('purchases', jsonEncode(lista));
    CarritoGlobal().limpiar();

    if (!mounted) return;
    // Go to notifications
    Navigator.of(context).pushNamed('notificaciones_user');
  }

  @override
  Widget build(BuildContext context) {
    // Show a summary from CarritoGlobal or dummy
    final producto = CarritoGlobal().productos.isNotEmpty
        ? CarritoGlobal().productos.last
        : {'nombre': 'Producto', 'precio': 15.0};

    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 450;

    return Scaffold(
      backgroundColor: const Color(0xFFE6F0FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF7DB6F5),
        elevation: 0,
        title: Text("Finalizar Compra", style: TextStyle(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: Responsive.all(context, isSmallScreen ? 16.0 : 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: isSmallScreen ? 25 : 30,
                    backgroundImage: getProductImageProvider(
                      getProductImagePath(producto['nombre'] ?? 'Producto'),
                    ),
                  ),
                  SizedBox(width: Responsive.width(context, 12)),
                  Expanded(
                    child: Text(
                      producto['nombre'] ?? 'Producto',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: Responsive.fontSize(
                          context,
                          isSmallScreen ? 16 : 18,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    'S/${(producto['precio'] ?? 0.0).toStringAsFixed(2)}',
                    style: TextStyle(
                      color: Color(0xFF1A6DFF),
                      fontWeight: FontWeight.bold,
                      fontSize: Responsive.fontSize(
                        context,
                        isSmallScreen ? 14 : 16,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: Responsive.height(context, 16)),
              Text(
                'Nombre: Pedro Lopez',
                style: TextStyle(
                  fontSize: Responsive.fontSize(
                    context,
                    isSmallScreen ? 12 : 14,
                  ),
                ),
              ),
              SizedBox(height: Responsive.height(context, 4)),
              Text(
                'Dirección: AV. Giraldez Nº 274-Tienda S02 - Huancayo',
                style: TextStyle(
                  fontSize: Responsive.fontSize(
                    context,
                    isSmallScreen ? 12 : 14,
                  ),
                ),
              ),
              SizedBox(height: Responsive.height(context, 8)),
              Text(
                'Total con envío: S/${(producto['precio'] ?? 0.0).toStringAsFixed(2)}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: Responsive.fontSize(
                    context,
                    isSmallScreen ? 14 : 16,
                  ),
                ),
              ),
              SizedBox(height: Responsive.height(context, 32)),
              PrimaryButton(
                label: 'Finalizar Compra',
                width: double.infinity,
                onPressed: () async {
                  await _savePurchasesForUser();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NotificacionesUserScreen extends StatelessWidget {
  const NotificacionesUserScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 450;

    return Scaffold(
      backgroundColor: const Color(0xFFE6F0FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF7DB6F5),
        elevation: 0,
        title: Text(
          'Tienes una notificación',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: Responsive.all(context, isSmallScreen ? 16.0 : 24.0),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: isSmallScreen ? 25 : 30,
                    backgroundImage: AssetImage('assets/img/image.png'),
                  ),
                  SizedBox(width: Responsive.width(context, 12)),
                  Expanded(
                    child: Text(
                      '¡Tu pedido está listo para recogerlo en la tienda!',
                      style: TextStyle(
                        fontSize: Responsive.fontSize(
                          context,
                          isSmallScreen ? 14 : 16,
                        ),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: Responsive.height(context, 16)),
              Text(
                'Estimado cliente diríjase por favor a la tienda para recoger su pedido, esperamos que vuelva pronto y que siga comprando nuestros productos gracias.',
                style: TextStyle(
                  fontSize: Responsive.fontSize(
                    context,
                    isSmallScreen ? 12 : 14,
                  ),
                ),
              ),
              SizedBox(height: Responsive.height(context, 32)),
              PrimaryButton(
                label: 'Finalizar',
                width: double.infinity,
                onPressed: () {
                  Navigator.of(context).pushNamed('compra_realizada_user');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CompraRealizadaUserScreen extends StatelessWidget {
  const CompraRealizadaUserScreen({super.key});

  Future<Map<String, dynamic>?> _getLastPurchase() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('purchases');
    final currentUser = prefs.getString('current_user') ?? 'user';
    if (raw == null) return null;
    final List list = jsonDecode(raw) as List;
    final filtered = list.where((e) => e['user'] == currentUser).toList();
    return filtered.isNotEmpty
        ? Map<String, dynamic>.from(filtered.last)
        : null;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: initializeDateFormatting('es_ES', null),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return FutureBuilder<Map<String, dynamic>?>(
          future: _getLastPurchase(),
          builder: (context, snapshot2) {
            final purchase = snapshot2.data;
            final producto = purchase?['producto'] ?? 'Producto';
            final screenWidth = MediaQuery.of(context).size.width;
            final isSmallScreen = screenWidth < 450;
            final qrSize = isSmallScreen ? 140.0 : 160.0;
            final fechaLarga = purchase?['fecha'] != null
                ? DateFormat(
                    "EEEE d 'de' MMMM 'de' yyyy",
                    'es_ES',
                  ).format(DateTime.parse(purchase!['fecha']).toLocal())
                : 'Fecha desconocida';
            final codigo = purchase?['qrData'] != null
                ? () {
                    final hash = purchase!['qrData'].hashCode
                        .toRadixString(36)
                        .toUpperCase();
                    return hash.length >= 8
                        ? hash.substring(0, 8)
                        : hash.padRight(8, 'X');
                  }()
                : 'WLQCRNM';

            return Scaffold(
              backgroundColor: const Color(0xFFE6F0FA),
              appBar: AppBar(
                backgroundColor: const Color(0xFF7DB6F5),
                elevation: 0,
                title: Text(
                  'Compra Realizada',
                  style: TextStyle(color: Colors.white),
                ),
              ),
              body: SingleChildScrollView(
                child: Padding(
                  padding: Responsive.all(context, isSmallScreen ? 16.0 : 24.0),
                  child: Column(
                    children: [
                      Text(
                        'Compra realizada el día: $fechaLarga',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: Responsive.fontSize(context, 14),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: Responsive.height(context, 24)),
                      Text(
                        'Producto: $producto',
                        style: TextStyle(
                          fontSize: Responsive.fontSize(context, 14),
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: Responsive.height(context, 16)),
                      if (purchase?['qrData'] != null)
                        GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => QRScannerScreen(
                                  title: 'Escanear Boleta/Vaucher',
                                  onScan: (code) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Boleta escaneada: $code',
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            );
                          },
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              QrImageView(
                                data: purchase!['qrData'] ?? '',
                                version: QrVersions.auto,
                                size: qrSize,
                              ),
                              Container(
                                padding: Responsive.all(context, 8),
                                decoration: BoxDecoration(
                                  color: Colors.black54,
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Icon(
                                  Icons.qr_code_scanner,
                                  color: Colors.white,
                                  size: isSmallScreen ? 18 : 24,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Image.asset('assets/img/qr.png', height: qrSize),
                      SizedBox(height: Responsive.height(context, 16)),
                      Text('Código de validación: $codigo'),
                      const Text('AV. Giraldez Nº 274-Tienda S02 - Huancayo'),
                      Text('Fecha de recogida: $fechaLarga'),
                      SizedBox(height: Responsive.height(context, 24)),
                      const Text(
                        'Pasos para reclamar tu pedido\n'
                        '1.- Ir a la tienda\n'
                        '2.- Mostrar el QR\n'
                        '3.- Recoger tu pedido',
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: Responsive.height(context, 32)),
                      PrimaryButton(
                        label: 'Finalizar',
                        width: double.infinity,
                        onPressed: () {
                          Navigator.of(
                            context,
                          ).popUntil((route) => route.isFirst);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
