import 'package:flutter/material.dart';

/// Mapeo de nombres de productos a rutas de imágenes
/// Este archivo centraliza la correspondencia entre productos e imágenes

String getProductImagePath(String productName) {
  final String normalized = productName.toLowerCase().trim();

  // Mapeo directo de nombres de productos a imágenes
  const Map<String, String> productImageMap = {
    'mouse gamer x': 'assets/imagenes_para_el_flutter/mouse_gamer_x.jpg',
    'teclado mecánico tkl':
        'assets/imagenes_para_el_flutter/teclado_mecanico_tkl.webp',
    'tinta negra compatible':
        'assets/imagenes_para_el_flutter/tinta_negra.webp',
    'disco duro 1tb': 'assets/imagenes_para_el_flutter/disco_duro.jpg',
    'procesador ryzen 5':
        'assets/imagenes_para_el_flutter/procesador_rysen_5.jpg',
    'ssd 512gb': 'assets/imagenes_para_el_flutter/ssd_512gb.jpg',
    'toner hp genérico': 'assets/imagenes_para_el_flutter/toner_generico.jpg',
    'toner hp generico': 'assets/imagenes_para_el_flutter/toner_generico.jpg',
    'auriculares inalámbricos':
        'assets/imagenes_para_el_flutter/audifonos_inalambricos.jpg',
    'auriculares inalambricos':
        'assets/imagenes_para_el_flutter/audifonos_inalambricos.jpg',
    'monitor 24" fullhd': 'assets/imagenes_para_el_flutter/monitor_full.webp',
    'monitor 24 fullhd': 'assets/imagenes_para_el_flutter/monitor_full.webp',
    'webcam hd': 'assets/imagenes_para_el_flutter/webcam_hd.jpg',
  };

  // Buscar coincidencia exacta
  if (productImageMap.containsKey(normalized)) {
    return productImageMap[normalized]!;
  }

  // Buscar coincidencia parcial (por palabras clave)
  for (final entry in productImageMap.entries) {
    if (normalized.contains(entry.key) || entry.key.contains(normalized)) {
      return entry.value;
    }
  }

  // Fallback: imagen por defecto
  return 'assets/imagenes_para_el_flutter/monitor_full.webp';
}

/// Retorna el proveedor de imagen correcto (Asset o Network)
/// basado en si es una ruta local o una URL
ImageProvider getProductImageProvider(String? imagePath) {
  if (imagePath == null || imagePath.isEmpty) {
    return AssetImage('assets/imagenes_para_el_flutter/monitor_full.webp');
  }

  final String path = imagePath.trim();

  // Si es URL (comienza con http)
  if (path.startsWith('http')) {
    return NetworkImage(path);
  }

  // Si es ruta local
  return AssetImage(path);
}
