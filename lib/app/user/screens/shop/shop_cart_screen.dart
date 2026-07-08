import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/utils/responsive.dart';
import 'package:flutter_application_1/core/utils/product_image_mapper.dart';
import 'package:flutter_application_1/core/styles/text_styles.dart';
import 'package:flutter_application_1/core/styles/button_styles.dart';
import 'package:flutter_application_1/app/data/carrito_global.dart';
import 'package:intl/intl.dart';

// Agregar acceso a ver pedidos (AlertScreen)

class ShopCartScreen extends StatefulWidget {
  const ShopCartScreen({super.key});

  @override
  State<ShopCartScreen> createState() => _ShopCartScreenState();
}

class _ShopCartScreenState extends State<ShopCartScreen> {
  int selectedCategory = 0;
  int _selectedIndex = 2;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 110,
        leadingWidth: 50,
        title: Hero(
          tag: "logo",
          child: Image.asset("assets/img/image.png", width: 100),
        ),
        actions: [
          IconButton(
            tooltip: 'Ver mis pedidos',
            icon: const Icon(Icons.history, color: Colors.white),
            onPressed: () {
              Navigator.pushNamed(context, 'alert');
            },
          ),
        ],
        centerTitle: true,
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),

      body: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Builder(
              builder: (context) {
                final carrito = CarritoGlobal().productos;
                if (carrito.isEmpty) {
                  return Expanded(
                    child: Center(
                      child: Padding(
                        padding: Responsive.symmetric(context, horizontal: 20),
                        child: Card(
                          elevation: 5,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          color: AppColors.primaryLight.withAlpha(
                            (0.12 * 255).round(),
                          ),
                          child: Padding(
                            padding: Responsive.all(context, 20.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "No haz agregado productos a tu carrito de compras",
                                  style: AppTextStyles.h3.copyWith(
                                    color: AppColors.primaryDark,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }

                return Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: carrito.length,
                    itemBuilder: (context, index) {
                      final producto = carrito[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.grey,
                          backgroundImage: getProductImageProvider(
                            getProductImagePath(
                              producto["nombre"] ?? 'Producto',
                            ),
                          ),
                        ),
                        title: Text(producto["nombre"]),
                        subtitle: producto['fecha'] != null
                            ? Text(
                                DateFormat('dd/MM/yyyy HH:mm').format(
                                  DateTime.parse(producto['fecha']).toLocal(),
                                ),
                              )
                            : null,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (producto['qrData'] != null ||
                                producto['confirmed'] == true)
                              IconButton(
                                icon: const Icon(
                                  Icons.qr_code,
                                  color: Colors.blue,
                                ),
                                onPressed: () {
                                  final fecha = producto['fecha'] ?? '';
                                  Navigator.pushNamed(
                                    context,
                                    'qr',
                                    arguments: {
                                      'producto': producto['nombre'],
                                      'fecha': fecha,
                                    },
                                  );
                                },
                              ),
                            Text("S/ ${producto["precio"]}"),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                CarritoGlobal().eliminar(index);
                                setState(() {});
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
            //const Text("Al ingresar aceptas los ''Terminos y Condiciones''", style: TextStyle(fontSize: Responsive.fontSize(context, 14),)),
            SizedBox(height: Responsive.height(context, 20)),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.black,
        backgroundColor: AppColors.primary,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal),
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
          switch (index) {
            case 0:
              Navigator.pushReplacementNamed(context, "user");
              break;
            case 1:
              Navigator.pushReplacementNamed(context, "principal");
              break;
            case 2:
              Navigator.pushReplacementNamed(context, "shop_cart");
              break;
            default:
          }
          // Aquí puedes navegar a otras páginas si lo deseas
        },
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Usuario'),
          BottomNavigationBarItem(icon: Icon(Icons.store), label: 'Tienda'),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Carrito',
          ),
        ],
      ),
    );
  }
}
