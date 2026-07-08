import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/utils/responsive.dart';
import 'package:flutter_application_1/core/utils/product_image_mapper.dart';
import 'package:flutter_application_1/app/data/carrito_global.dart';
import 'package:flutter_application_1/core/styles/button_styles.dart';

class CarritoScreen extends StatefulWidget {
  const CarritoScreen({super.key});

  @override
  State<CarritoScreen> createState() => _CarritoScreenState();
}

class _CarritoScreenState extends State<CarritoScreen> {
  @override
  Widget build(BuildContext context) {
    final carrito = CarritoGlobal();

    return Scaffold(
      backgroundColor: const Color(0xFFE6F0FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF7DB6F5),
        elevation: 0,
        title: const Text("Mi Carrito", style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: carrito.productos.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.shopping_cart_outlined,
                    size: 80,
                    color: Colors.grey,
                  ),
                  SizedBox(height: Responsive.height(context, 16)),
                  Text(
                    "Tu carrito está vacío",
                    style: TextStyle(
                      fontSize: Responsive.fontSize(context, 18),
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: Responsive.height(context, 24)),
                  PrimaryButton(
                    label: 'Continuar comprando',
                    width: Responsive.width(context, 220),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: Responsive.all(context, 12),
                    itemCount: carrito.productos.length,
                    itemBuilder: (context, index) {
                      final producto = carrito.productos[index];
                      final nombre =
                          producto['nombre']?.toString() ?? 'Producto';
                      final precio = (producto['precio'] is num)
                          ? (producto['precio'] as num).toDouble()
                          : 0.0;
                      final cantidad = producto['cantidad'] is int
                          ? producto['cantidad'] as int
                          : 1;

                      return Card(
                        margin: Responsive.symmetric(context, vertical: 8),
                        child: Padding(
                          padding: Responsive.all(context, 12),
                          child: Row(
                            children: [
                              // Imagen del producto
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image(
                                  image: getProductImageProvider(
                                    getProductImagePath(nombre),
                                  ),
                                  width: Responsive.width(context, 80),
                                  height: Responsive.height(context, 80),
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stack) {
                                    return Container(
                                      width: Responsive.width(context, 80),
                                      height: Responsive.height(context, 80),
                                      color: Colors.grey[300],
                                      child: const Icon(Icons.image),
                                    );
                                  },
                                ),
                              ),
                              SizedBox(width: Responsive.width(context, 12)),
                              // Detalles del producto
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      nombre,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: Responsive.fontSize(
                                          context,
                                          16,
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      height: Responsive.height(context, 4),
                                    ),
                                    Text(
                                      producto['descripcion'] ?? '',
                                      style: TextStyle(
                                        fontSize: Responsive.fontSize(
                                          context,
                                          12,
                                        ),
                                        color: Colors.grey,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    SizedBox(
                                      height: Responsive.height(context, 8),
                                    ),
                                    // Precio unitario y subtotal de línea
                                    Text(
                                      'S/${precio.toStringAsFixed(2)}  ·  S/${(precio * cantidad).toStringAsFixed(2)}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1A6DFF),
                                        fontSize: Responsive.fontSize(
                                          context,
                                          14,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Controles de cantidad y eliminar
                              Column(
                                children: [
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.remove_circle_outline,
                                        ),
                                        color: Colors.grey,
                                        onPressed: () {
                                          setState(() {
                                            carrito.decrementarCantidadByName(
                                              nombre,
                                            );
                                          });
                                        },
                                      ),
                                      Text(
                                        '$cantidad',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.add_circle_outline,
                                        ),
                                        color: const Color(0xFF1A6DFF),
                                        onPressed: () {
                                          setState(() {
                                            carrito.incrementarCantidadByName(
                                              nombre,
                                            );
                                          });
                                        },
                                      ),
                                    ],
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        carrito.eliminar(index);
                                      });
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text('Producto eliminado'),
                                          duration: Duration(seconds: 2),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Resumen y botón de compra
                Container(
                  margin: Responsive.only(context, bottom: 48),
                  padding: Responsive.all(context, 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color.fromRGBO(0, 0, 0, 0.1),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Subtotal:",
                            style: TextStyle(
                              fontSize: Responsive.fontSize(context, 16),
                            ),
                          ),
                          Text(
                            'S/${_calcularSubtotal(carrito).toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: Responsive.fontSize(context, 16),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: Responsive.height(context, 8)),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Envío:",
                            style: TextStyle(
                              fontSize: Responsive.fontSize(context, 16),
                            ),
                          ),
                          Text(
                            'S/10.00',
                            style: TextStyle(
                              fontSize: Responsive.fontSize(context, 16),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Total:",
                            style: TextStyle(
                              fontSize: Responsive.fontSize(context, 18),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'S/${(_calcularSubtotal(carrito) + 10).toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: Responsive.fontSize(context, 18),
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A6DFF),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: Responsive.height(context, 16)),
                      PrimaryButton(
                        label: 'Proceder a Pago',
                        width: double.infinity,
                        onPressed: carrito.productos.isEmpty
                            ? null
                            : () {
                                Navigator.pushNamed(
                                  context,
                                  'metodo_pago_user',
                                );
                              },
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  double _calcularSubtotal(CarritoGlobal carrito) {
    double subtotal = 0;
    for (var producto in carrito.productos) {
      final precio = (producto['precio'] is num)
          ? (producto['precio'] as num).toDouble()
          : 0.0;
      final cantidad = producto['cantidad'] is int
          ? producto['cantidad'] as int
          : 1;
      subtotal += precio * cantidad;
    }
    return subtotal;
  }
}
