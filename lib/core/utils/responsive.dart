import 'package:flutter/material.dart';

/// Utilidad central de diseño responsive del proyecto.
///
/// Todas las medidas (ancho, alto, tamaño de fuente, paddings) se calculan
/// en relación al tamaño de referencia (baseWidth x baseHeight), pero el
/// factor de escala resultante se limita (clamp) entre [_minScale] y
/// [_maxScale]. Esto evita dos problemas comunes al escalar linealmente
/// por el ancho de pantalla:
///
/// 1. En celulares muy pequeños (< 350px de ancho) el texto y los botones
///    se veían demasiado diminutos o se cortaban.
/// 2. En celulares grandes o tablets (> 700px de ancho) el texto y los
///    espacios se veían enormes y desproporcionados.
///
/// La API pública (width, height, fontSize, symmetric, all, only) se
/// mantiene igual para no romper ninguna pantalla que ya la use.
class Responsive {
  static const double baseWidth = 400.0;
  static const double baseHeight = 800.0;

  // Rango seguro de escala: nunca reduce más del 20% ni agranda más del 25%.
  static const double _minScale = 0.80;
  static const double _maxScale = 1.25;

  /// Ancho máximo recomendado para el contenido en pantallas anchas
  /// (tablets / celulares grandes en horizontal). Los formularios y
  /// tarjetas pueden usar este valor para no estirarse de borde a borde.
  static const double maxContentWidth = 480.0;

  static double _widthScale(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final rawScale = screenWidth / baseWidth;
    return rawScale.clamp(_minScale, _maxScale);
  }

  static double _heightScale(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final rawScale = screenHeight / baseHeight;
    return rawScale.clamp(_minScale, _maxScale);
  }

  /// Escala un valor de ancho/espaciado horizontal según el ancho de
  /// pantalla, limitado a un rango seguro.
  static double width(BuildContext context, double px) {
    return px * _widthScale(context);
  }

  /// Escala un valor de alto/espaciado vertical según el alto de
  /// pantalla, limitado a un rango seguro.
  static double height(BuildContext context, double px) {
    return px * _heightScale(context);
  }

  /// Escala un tamaño de fuente. Usa la misma escala que [width] para
  /// mantener proporciones consistentes entre texto y layout.
  static double fontSize(BuildContext context, double px) {
    return width(context, px);
  }

  static EdgeInsets symmetric(
    BuildContext context, {
    double horizontal = 0,
    double vertical = 0,
  }) {
    return EdgeInsets.symmetric(
      horizontal: width(context, horizontal),
      vertical: height(context, vertical),
    );
  }

  static EdgeInsets all(BuildContext context, double px) {
    return EdgeInsets.all(width(context, px));
  }

  static EdgeInsets only(
    BuildContext context, {
    double left = 0,
    double top = 0,
    double right = 0,
    double bottom = 0,
  }) {
    return EdgeInsets.only(
      left: width(context, left),
      top: height(context, top),
      right: width(context, right),
      bottom: height(context, bottom),
    );
  }

  // ==================== Helpers de tipo de dispositivo ====================

  static double screenWidth(BuildContext context) =>
      MediaQuery.of(context).size.width;

  static double screenHeight(BuildContext context) =>
      MediaQuery.of(context).size.height;

  /// true si es un celular angosto (menor a 360px de ancho lógico).
  static bool isSmallPhone(BuildContext context) =>
      screenWidth(context) < 360;

  /// true si es un celular grande (entre 360px y 700px). La mayoría de
  /// los celulares modernos caen en este rango.
  static bool isPhone(BuildContext context) =>
      screenWidth(context) >= 360 && screenWidth(context) < 700;

  /// true si es una tablet o pantalla ancha (700px o más).
  static bool isTablet(BuildContext context) => screenWidth(context) >= 700;

  /// Ancho de contenido recomendado: en celulares usa todo el ancho
  /// disponible; en tablets/pantallas anchas limita a [maxContentWidth]
  /// para que formularios y textos no se estiren de borde a borde.
  static double contentWidth(BuildContext context) {
    final w = screenWidth(context);
    return w < maxContentWidth ? w : maxContentWidth;
  }

  /// Número de columnas recomendado para grillas de productos según el
  /// ancho de pantalla disponible.
  static int gridColumns(BuildContext context) {
    final w = screenWidth(context);
    if (w < 420) return 2;
    if (w < 700) return 3;
    if (w < 1000) return 4;
    return 5;
  }
}
