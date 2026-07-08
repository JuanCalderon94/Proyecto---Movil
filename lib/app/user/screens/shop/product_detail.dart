import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/utils/responsive.dart';
import 'package:flutter_application_1/core/utils/product_image_mapper.dart';
import 'package:flutter_application_1/core/styles/button_styles.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_application_1/models/product.dart';
import 'package:flutter_application_1/models/review.dart';
import 'package:flutter_application_1/app/data/carrito_global.dart';
import 'package:flutter_application_1/services/review_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _currentIndex = 0;
  late List<String> _images;
  late ReviewService _reviewService;
  late Future<List<Review>> _reviewsFuture;
  int _newRating = 5;
  final _reviewController = TextEditingController();
  final _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _reviewService = ReviewService();
    _reviewsFuture = _reviewService.getReviewsByProductId(widget.product.id);
    // Build images list: prefer product.imagenUrl, fallback to mapped asset
    final imagenPreferida = widget.product.imagenUrl;
    final fallback = getProductImagePath(widget.product.nombre);
    _images = [
      if (imagenPreferida != null && imagenPreferida.isNotEmpty)
        imagenPreferida
      else
        fallback,
    ];
  }

  @override
  void dispose() {
    _reviewController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  String _formatDate(String? s) {
    if (s == null || s.isEmpty) return '-';
    try {
      final d = DateTime.parse(s);
      return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
    } catch (e) {
      return s;
    }
  }

  void _submitReview() {
    if (_nameController.text.isEmpty || _reviewController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor completa todos los campos')),
      );
      return;
    }

    final review = Review(
      id: const Uuid().v4(),
      productId: widget.product.id,
      userName: _nameController.text,
      rating: _newRating,
      comment: _reviewController.text,
      date: DateTime.now(),
    );

    _reviewService.addReview(review).then((_) {
      if (!mounted) return;
      setState(() {
        _reviewsFuture = _reviewService.getReviewsByProductId(
          widget.product.id,
        );
        _newRating = 5;
      });
      _nameController.clear();
      _reviewController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reseña agregada exitosamente')),
      );
    });
  }

  Widget _buildImage(String src) {
    return Image(
      image: getProductImageProvider(src),
      fit: BoxFit.cover,
      width: double.infinity,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: Colors.grey[300],
          child: const Icon(Icons.image),
        );
      },
    );
  }

  void _addToCart() {
    final item = {
      'nombre': widget.product.nombre,
      'precio': widget.product.costoUnit,
      'imagen': widget.product.imagenUrl,
      'categoria': widget.product.categoria,
      'marca': widget.product.marca,
      'stock': widget.product.stock,
      'id': widget.product.id,
    };
    CarritoGlobal().agregar(item, cantidad: 1);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${widget.product.nombre} agregado al carrito')),
    );
  }

  void _buyNow() {
    _addToCart();
    Navigator.pushNamed(context, 'shop_cart');
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    return Scaffold(
      appBar: AppBar(
        title: Text(product.nombre),
        backgroundColor: AppColors.primary,
      ),
      body: SingleChildScrollView(
        padding: Responsive.all(context, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Main image
            Container(
              height: Responsive.height(context, 300),
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: const Color.fromRGBO(0, 0, 0, 0.08),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _buildImage(_images[_currentIndex]),
              ),
            ),
            SizedBox(height: Responsive.height(context, 12)),
            // Thumbnails
            SizedBox(
              height: Responsive.height(context, 72),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _images.length,
                separatorBuilder: (_, __) =>
                    SizedBox(width: Responsive.width(context, 8)),
                itemBuilder: (context, i) {
                  final src = _images[i];
                  return GestureDetector(
                    onTap: () => setState(() => _currentIndex = i),
                    child: Container(
                      width: Responsive.width(context, 96),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: i == _currentIndex
                              ? const Color(0xFF1A6DFF)
                              : Colors.transparent,
                          width: Responsive.width(context, 2),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: _buildImage(src),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: Responsive.height(context, 16)),
            Text(
              product.nombre,
              style: TextStyle(
                fontSize: Responsive.fontSize(context, 22),
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: Responsive.height(context, 8)),
            Row(
              children: [
                Chip(label: Text(product.categoria ?? 'General')),
                SizedBox(width: Responsive.width(context, 8)),
                Text(
                  'S/ ${product.costoUnit.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: Responsive.fontSize(context, 18),
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: Responsive.height(context, 8)),
            Row(
              children: [
                Text(
                  'Marca: ${product.marca ?? '-'}',
                  style: TextStyle(fontSize: Responsive.fontSize(context, 14)),
                ),
                SizedBox(width: Responsive.width(context, 12)),
                Text(
                  'Stock: ${product.stock}',
                  style: TextStyle(fontSize: Responsive.fontSize(context, 14)),
                ),
                SizedBox(width: Responsive.width(context, 12)),
                Text(
                  'Último lote: ${_formatDate(product.fechaUltimoLote)}',
                  style: TextStyle(fontSize: Responsive.fontSize(context, 14)),
                ),
              ],
            ),
            SizedBox(height: Responsive.height(context, 16)),
            Text(
              product.descripcion ?? 'Sin descripción',
              style: TextStyle(fontSize: Responsive.fontSize(context, 16)),
            ),
            SizedBox(height: Responsive.height(context, 20)),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: 'Agregar al carrito',
                    width: double.infinity,
                    onPressed: _addToCart,
                  ),
                ),
                SizedBox(width: Responsive.width(context, 12)),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _buyNow,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      side: BorderSide(color: AppColors.primary),
                    ),
                    child: Text(
                      'Comprar ahora',
                      style: TextStyle(color: AppColors.primary),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: Responsive.height(context, 24)),
            Text(
              'Reseñas',
              style: TextStyle(
                fontSize: Responsive.fontSize(context, 18),
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: Responsive.height(context, 12)),
            Container(
              padding: Responsive.all(context, 12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Deja tu reseña',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: Responsive.fontSize(context, 14),
                    ),
                  ),
                  SizedBox(height: Responsive.height(context, 8)),
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      hintText: 'Tu nombre',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      isDense: true,
                    ),
                  ),
                  SizedBox(height: Responsive.height(context, 8)),
                  Row(
                    children: [
                      const Text('Calificación: '),
                      ...List.generate(
                        5,
                        (i) => GestureDetector(
                          onTap: () => setState(() => _newRating = i + 1),
                          child: Icon(
                            Icons.star,
                            color: i < _newRating ? Colors.amber : Colors.grey,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: Responsive.height(context, 8)),
                  TextField(
                    controller: _reviewController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Tu comentario...',
                      contentPadding: Responsive.symmetric(
                        context,
                        horizontal: 8,
                        vertical: 6,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  SizedBox(height: Responsive.height(context, 8)),
                  PrimaryButton(
                    label: 'Enviar reseña',
                    width: Responsive.width(context, 160),
                    onPressed: _submitReview,
                  ),
                ],
              ),
            ),
            SizedBox(height: Responsive.height(context, 16)),
            FutureBuilder<List<Review>>(
              future: _reviewsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Text('Error: ${snapshot.error}');
                }
                final reviews = snapshot.data ?? [];
                if (reviews.isEmpty) {
                  return const Text('No hay reseñas aún. ¡Sé el primero!');
                }
                return Column(
                  children: reviews
                      .map(
                        (r) => Padding(
                          padding: Responsive.only(context, bottom: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                child: Text(
                                  r.userName.substring(0, 1).toUpperCase(),
                                ),
                              ),
                              SizedBox(width: Responsive.width(context, 12)),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          r.userName,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          '${r.date.day}/${r.date.month}/${r.date.year}',
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: Responsive.fontSize(
                                              context,
                                              12,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(
                                      height: Responsive.height(context, 4),
                                    ),
                                    Row(
                                      children: List.generate(
                                        5,
                                        (i) => Icon(
                                          i < r.rating
                                              ? Icons.star
                                              : Icons.star_border,
                                          color: Colors.amber,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      height: Responsive.height(context, 6),
                                    ),
                                    Text(r.comment),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
